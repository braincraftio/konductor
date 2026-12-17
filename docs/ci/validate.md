---
cwd: ../..
shell: bash --noprofile --norc
skipPrompts: true
tag: k9:ci:qcow2:validate
runme:
  version: v3
---

# Validation

Deploy VM to KubeVirt, validate SSH, services, and Forgejo runner workflow.

## Contents

- [validate:deploy](#validatedeploy) — Deploy + SSH test
- [validate:services](#validateservices) — tuios-web health checks
- [validate:runner](#validaterunner) — Forgejo runner workflow test

---

## validate:deploy

Deploy VM to KubeVirt and validate SSH access.

**What it does:**

1. Deploys VM to `konductor` namespace via Pulumi (`mise run dev:k8s:konductor:up`)
2. Waits for VM to boot and SSH to be available
3. Verifies provenance file `/.konductor` exists
4. Runs basic validation commands

**Prerequisites:** Cluster running, image pushed to registry

**Duration:** 3-5 minutes

```bash {"name":"k9:ci:qcow2:validate:deploy","excludeFromRunAll":"true","tag":"k9:ci:qcow2:validate,k9:ci:pipeline:all,type:entry,requires:k8s,duration:slow"}
set -e
mise run dev:k8s:konductor:up
mise run dev:k8s:konductor:validate
```

---

## validate:services

Test each per-user tuios-web instance through a port-forward (non-blocking).

konductor-init starts one `konductor-tuios@<user>` instance per user that `services.toml` enables,
on port `port_bases.tuios + (uid - 1000)`. The task asks the VM for the running instances and their
ports, forwards each port, and checks that tuios-web answers HTTPS. tuios-web serves TLS from the
VM's certificate chain and asks every browser for a password, so any HTTP status shows a live
server; no answer at all is the failure.

**Note:** This check is non-blocking. Failures generate warnings but don't fail the pipeline.
Services may still be starting.

**Prerequisites:** VM deployed to KubeVirt (`validate:deploy`)

```bash {"name":"k9:ci:qcow2:validate:services","excludeFromRunAll":"true","tag":"k9:ci:qcow2:validate,k9:ci:pipeline:all,type:entry,requires:k8s"}
set -eo pipefail

NAMESPACE="konductor"
VMI="vmi/konductor"
WARNINGS=0

pkill -f "virtctl port-forward.*konductor" 2>/dev/null || true

cleanup() {
    pkill -f "virtctl port-forward.*konductor" 2>/dev/null || true
}
trap cleanup EXIT

echo "═══════════════════════════════════════════════════════════════════════════"
echo "  validate:services — tuios-web Health Check"
echo "═══════════════════════════════════════════════════════════════════════════"
echo ""
echo "  Note: This check is non-blocking. Failures are warnings only."
echo ""

# One "user port" line per running konductor-tuios@ instance. The port comes
# from the env file konductor-init writes for the instance.
INSTANCES=$(virtctl ssh "kc2admin@${VMI}" -n "$NAMESPACE" -c '
    for unit in $(systemctl list-units --plain --no-legend --state=active "konductor-tuios@*" | cut -d" " -f1); do
        user=${unit#konductor-tuios@}
        user=${user%.service}
        port=$(sed -n "s/^PORT=//p" "/var/lib/konductor/env/konductor-tuios@${user}.env")
        echo "$user $port"
    done' 2>/dev/null) || true

if [ -z "$INSTANCES" ]; then
    echo "⚠ No active konductor-tuios@ instances (services.toml enables none, or they are starting)"
    exit 0
fi

while read -r user port; do
    echo "▶ Testing tuios-web for ${user} (port ${port})..."

    virtctl port-forward --namespace="$NAMESPACE" "$VMI" "${port}:${port}" &
    PF_PID=$!
    sleep 2

    CODE=$(curl -sk --max-time 5 -o /dev/null -w '%{http_code}' "https://localhost:${port}/" 2>/dev/null) || CODE="000"
    if [ "$CODE" != "000" ]; then
        echo "  ✓ ${user}: tuios-web answered HTTPS (status ${CODE})"
    else
        echo "  ⚠ ${user}: tuios-web did not answer"
        ((WARNINGS++)) || true
    fi

    kill $PF_PID 2>/dev/null || true
    wait $PF_PID 2>/dev/null || true
done <<< "$INSTANCES"

echo ""
if [ "$WARNINGS" -eq 0 ]; then
    echo "✅ All tuios-web instances responding"
else
    echo "⚠ ${WARNINGS} instance(s) not responding (non-blocking)"
    echo "  Manual verification:"
    echo "  virtctl ssh kc2admin@vmi/konductor -n konductor -c 'systemctl status \"konductor-tuios@*\"'"
fi
```

---

## validate:runner

Test Forgejo runner by pushing to local git server and validating workflow execution.

**What it does:**

1. Provisions Forgejo user and access token
2. Creates repositories: `containercraft/k9` (main repo) and `containercraft/workspace` (shared
   tooling)
3. Pushes workspace repository
4. Pushes k9 repository
5. Triggers workflow via API: `validate-environment.yaml`
6. Polls workflow status until completion
7. Verifies success

**Why important:** This validates that:

- Forgejo runner can execute workflows in the VM
- VM has network access to pull dependencies
- Workspace pattern works (runner clones workspace repo first)
- Build environment is functional

**Prerequisites:** Cluster running with Forgejo deployed, VM with runner configured

**Duration:** 5-10 minutes

```bash {"name":"k9:ci:qcow2:validate:runner","excludeFromRunAll":"true","tag":"k9:ci:qcow2:validate,k9:ci:pipeline:all,type:entry,requires:k8s,duration:slow"}
set -eox pipefail

echo "═══════════════════════════════════════════════════════════════════════════"
echo "  validate:runner — Validate Forgejo Runner"
echo "═══════════════════════════════════════════════════════════════════════════"
echo ""

[[ "${WORKSPACE_ROOT:-}" == /* ]] || { echo "✗ WORKSPACE_ROOT must be absolute"; exit 1; }

export KUBECONFIG="${WORKSPACE_ROOT}/.config/talos/clusters/docker-dev/generated/kubeconfig"
[ -f "$KUBECONFIG" ] || { echo "✗ KUBECONFIG not found"; exit 1; }

FORGEJO_NS="forgejo"
FORGEJO_DEPLOY="deployment/forgejo-deployment"
REPO_NAME="flake"
REPO_OWNER="containercraft"
TOKEN_NAME="ci-runner-test-$(date +%s)"
BRANCH="${GITHUB_REF_NAME:-main}"
WORKFLOW="validate-environment.yaml"

echo "▶ Phase 1: Provision Forgejo credentials..."
RUNNER_PASSWORD="${FORGEJO_RUNNER_PASSWORD:-admin123}"

TOKEN_OUTPUT=$(kubectl exec -n "$FORGEJO_NS" "$FORGEJO_DEPLOY" -c forgejo -- \
  forgejo admin user generate-access-token \
    --username "$REPO_OWNER" \
    --token-name "$TOKEN_NAME" \
    --scopes "all" \
    --raw 2>&1) && TOKEN="$TOKEN_OUTPUT" || true

if [ -z "$TOKEN" ]; then
  CREATE_OUTPUT=$(kubectl exec -n "$FORGEJO_NS" "$FORGEJO_DEPLOY" -c forgejo -- \
    forgejo admin user create \
      --username "$REPO_OWNER" \
      --email "${REPO_OWNER}@localhost" \
      --password "$RUNNER_PASSWORD" \
      --admin \
      --must-change-password=false \
      --access-token \
      --access-token-name "$TOKEN_NAME" \
      --access-token-scopes "all" 2>&1) || true
  TOKEN=$(echo "$CREATE_OUTPUT" | rg -o '[a-f0-9]{40}' | tail -1)

  if [ -z "$TOKEN" ] && echo "$CREATE_OUTPUT" | grep -q "already exists"; then
    RETRY_TOKEN_NAME="${TOKEN_NAME}-$(date +%s)"
    TOKEN_OUTPUT=$(kubectl exec -n "$FORGEJO_NS" "$FORGEJO_DEPLOY" -c forgejo -- \
      forgejo admin user generate-access-token \
        --username "$REPO_OWNER" \
        --token-name "$RETRY_TOKEN_NAME" \
        --scopes "all" \
        --raw 2>&1) && TOKEN="$TOKEN_OUTPUT" || true
  fi
fi

[ -n "$TOKEN" ] || { echo "✗ Failed to provision credentials"; exit 1; }
echo "✓ Credentials provisioned"

echo ""
echo "▶ Phase 2: Create repositories..."
kubectl exec -n "$FORGEJO_NS" "$FORGEJO_DEPLOY" -c forgejo -- \
  wget -qO- \
    --header="Authorization: token $TOKEN" \
    --header="Content-Type: application/json" \
    --post-data="{\"name\":\"$REPO_NAME\",\"private\":false}" \
    "http://localhost:3000/api/v1/user/repos" 2>&1 || true

kubectl exec -n "$FORGEJO_NS" "$FORGEJO_DEPLOY" -c forgejo -- \
  wget -qO- \
    --header="Authorization: token $TOKEN" \
    --header="Content-Type: application/json" \
    --post-data="{\"name\":\"workspace\",\"private\":false}" \
    "http://localhost:3000/api/v1/user/repos" 2>&1 || true

echo ""
echo "▶ Phase 3-4: Push repositories..."
GIT_CA_CERT="${WORKSPACE_ROOT}/.certs/registry.docker.arpa/ca.crt"
[ -f "$GIT_CA_CERT" ] || { echo "✗ CA cert not found"; exit 1; }

git -C .. remote remove runner-test 2>/dev/null || true
git -C .. remote add runner-test "https://${REPO_OWNER}:${TOKEN}@git.docker.arpa/${REPO_OWNER}/workspace.git"
GIT_SSL_CAINFO="$GIT_CA_CERT" git -C .. push --quiet --force runner-test "HEAD:refs/heads/$BRANCH" 2>&1
git -C .. remote remove runner-test 2>/dev/null || true

git remote remove runner-test 2>/dev/null || true
git remote add runner-test "https://${REPO_OWNER}:${TOKEN}@git.docker.arpa/${REPO_OWNER}/${REPO_NAME}.git"
GIT_SSL_CAINFO="$GIT_CA_CERT" git push --quiet --force runner-test "HEAD:refs/heads/$BRANCH" 2>&1

echo ""
echo "▶ Phase 5: Trigger workflow..."
kubectl exec -n "$FORGEJO_NS" "$FORGEJO_DEPLOY" -c forgejo -- \
  wget -qO- --post-data='{"ref":"'"$BRANCH"'"}' \
    --header="Authorization: token $TOKEN" \
    --header="Content-Type: application/json" \
    "http://localhost:3000/api/v1/repos/${REPO_OWNER}/${REPO_NAME}/actions/workflows/${WORKFLOW}/dispatches" 2>&1 || true

echo ""
echo "▶ Phase 6: Wait for workflow completion..."
MAX_WAIT=5400
POLL_INTERVAL=5
ELAPSED=0
STATUS="unknown"
sleep 3

while [ "$ELAPSED" -lt "$MAX_WAIT" ]; do
  RUN_JSON=$(kubectl exec -n "$FORGEJO_NS" "$FORGEJO_DEPLOY" -c forgejo -- \
    wget -qO- --header="Authorization: token $TOKEN" \
      "http://localhost:3000/api/v1/repos/${REPO_OWNER}/${REPO_NAME}/actions/runs" 2>/dev/null) || true

  if [ -n "$RUN_JSON" ]; then
    RUN_LINE=$(echo "$RUN_JSON" | jq -r ".workflow_runs[] | select(.workflow_id == \"$WORKFLOW\") | \"\(.id) \(.status) \(.html_url)\"" | sort -n | tail -1)
    if [ -n "$RUN_LINE" ]; then
      STATUS=$(echo "$RUN_LINE" | cut -d' ' -f2)
      echo "  Status: ${STATUS} (${ELAPSED}s)"
      case "$STATUS" in success|failure|cancelled|skipped) break ;; esac
    fi
  fi
  sleep "$POLL_INTERVAL"
  ELAPSED=$((ELAPSED + POLL_INTERVAL))
done

git remote remove runner-test 2>/dev/null || true

case "$STATUS" in
  success) echo "✓ Workflow completed successfully" ;;
  *) echo "✗ Workflow failed or timed out"; exit 1 ;;
esac
```

---
cwd: ../..
shell: bash --noprofile --norc
skipPrompts: true
tag: target:build,scope:dev,scope:ci
runme:
  version: v3
---

# Konductor Build

Build everything CI builds for the current system.

## Contents

- [Quick Start](#quick-start)
- [Build Tasks](#build-tasks)

---

## Quick Start

| Task              | Description                                                        |
| ----------------- | ------------------------------------------------------------------ |
| `ci:build`        | Every build task below, in CI order (run before a push)            |
| `build:check`     | Evaluate every output, then `nix flake check`                      |
| `build:packages`  | Build the maintained packages and the k0sctl version test          |
| `build:profile`   | Install the default package into a temporary profile and run Helix |
| `build:devshells` | Build the devshells of the current system                          |

`.github/workflows/nix.yml` runs these tasks on each platform's runner, so a target added here is
built by CI and by a maintainer alike. They build for the system they run on.

---

## Build Tasks

### `ci:build`

Every task runs; the task fails if any failed.

```sh {"name":"ci:build","excludeFromRunAll":"true","tag":"type:entry"}
FAILED=()
for task in build:check build:packages build:profile build:devshells; do
    echo "=== ${task} ==="
    if ! runme run "$task"; then
        FAILED+=("$task")
    fi
    echo ""
done

if [ "${#FAILED[@]}" -gt 0 ]; then
    echo "Failed: ${FAILED[*]}"
    exit 1
fi
echo "All CI builds passed"
```

`runme run ci:build`

---

### `build:check`

Evaluate every flake output for every system, then run the checks. `--keep-going` reports every
failing check in one run.

```sh {"name":"build:check","excludeFromRunAll":"true","tag":"type:entry"}
set -euo pipefail
nix flake show --no-update-lock-file --accept-flake-config
nix flake check --no-update-lock-file --keep-going --accept-flake-config -L
```

`runme run build:check`

---

### `build:packages`

Build the maintained package outputs. k0s is Linux-only and code-server x86_64-linux-only. Push
builds in CI upload the results to the `braincraftio` cache.

```sh {"name":"build:packages","excludeFromRunAll":"true","tag":"type:entry"}
set -euo pipefail
system=$(nix eval --impure --raw --expr builtins.currentSystem)
packages=(
    ci flakehub-push k0sctl k0sctl.tests.version terminal-browser opencode
    ansible python-env pulumi pulumi-cli rtk rtk-engine
)
case "$system" in
    x86_64-linux) packages+=(k0s code-server) ;;
    aarch64-linux) packages+=(k0s) ;;
    aarch64-darwin) ;;
    *)
        echo "Unsupported system ${system}; valid: x86_64-linux, aarch64-linux, aarch64-darwin" >&2
        exit 1
        ;;
esac
nix build --no-link --no-update-lock-file --keep-going --accept-flake-config -L \
    "${packages[@]/#/.#packages.${system}.}"
```

`runme run build:packages`

---

### `build:profile`

Exercise the documented consumer path, `nix profile install`, in a temporary profile.

```sh {"name":"build:profile","excludeFromRunAll":"true","tag":"type:entry"}
set -euo pipefail
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
nix profile install .#default \
    --no-update-lock-file --accept-flake-config --profile "$dir/konductor" -L
"$dir/konductor/bin/hx" --version
```

`runme run build:profile`

---

### `build:devshells`

Build the default and full devshells, plus konductor and frontend on x86_64-linux.

```sh {"name":"build:devshells","excludeFromRunAll":"true","tag":"type:entry"}
set -euo pipefail
system=$(nix eval --impure --raw --expr builtins.currentSystem)
shells=(default full)
if [ "$system" = x86_64-linux ]; then
    shells+=(konductor frontend)
fi
nix build --no-link --no-update-lock-file --keep-going --accept-flake-config -L \
    "${shells[@]/#/.#devShells.${system}.}"
```

`runme run build:devshells`

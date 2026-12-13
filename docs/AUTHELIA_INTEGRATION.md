# Authelia / Envoy Gateway Integration Contract

Deployment-agnostic contract between the Konductor VM's per-user web services and any identity plane
fronting them. Written from upstream sources only — no environment-specific state. Environments
(Pulumi IaC, Ansible domain config) conform **up** to this contract; the VM image implements its
side unconditionally and ships with authentication disabled until the environment satisfies the
preconditions.

Source anchors (verified against upstream clones, 2026-07):

- `authelia/authelia` `docs/content/integration/kubernetes/envoy/gateway.md`
- `authelia/authelia` `docs/content/configuration/security/access-control.md`
- `envoyproxy/gateway` `api/v1alpha1/ext_auth_types.go`
- `Gaurav-Gosain/tuios` `cmd/tuios-web/{main.go,access.go,bindhost.go}` at `e743500`

Authentication layers per service:

| Service     | Gateway (Authelia)            | VM service                                       |
| ----------- | ----------------------------- | ------------------------------------------------ |
| tuios-web   | authorizes the user per route | HTTP Basic, user `tuios`, per-user password file |
| code-server | authorizes the user per route | none (`--auth none`)                             |

tuios-web accepts no identity header and requires a password on every bind (`access.go`
`planWebAccess`). A user therefore passes Authelia, then the tuios-web password prompt. The
authenticated username does not reach the terminal session.

## Architecture

```text
client (any device)
  → edge (Cloudflare tunnel / LAN / any L4 path — untrusted)
    → Envoy Gateway (TLS termination for public hostnames)
      → SecurityPolicy extAuth ──► Authelia ──► LDAP (FreeIPA)
      │     403/302 on failure          │
      │     Remote-* headers on success ┘
      → HTTPRoute per user+service
        → Konductor VM port (11000 + UID−1000 for tuios, 8000 + UID−1000 for vscode)
          → tuios-web --password-file  (Basic auth, user "tuios")
            or code-server --auth none (gateway is the sole authenticator)
```

## Hostname and identity scheme

- Per-user, per-service hostnames: `<service>.<username>.konductor.<apex>` (e.g.
  `tuios.usrbinkat.konductor.example.com`).
- `<username>` is simultaneously: the FreeIPA `uid`, the VM POSIX username, the Authelia subject
  username, and a DNS label. The intersection of those constraints is the mandated charset:

  ```regex
  ^[a-z][a-z0-9-]{0,31}$
  ```

  Rationale: DNS labels forbid `_`; POSIX and LDAP allow it but Authelia applies **no
  normalization** to named-group matches and documents that non-alphanumeric values are not
  recommended (access-control.md §Named Regex Groups). FreeIPA (Ansible layer) MUST enforce this
  charset at user creation.

- Reserved VM UIDs: 1000 `kc2`, 1001 `kc2admin`, 1003 `runner`, 1004 `forgejo`. Domain / cloud-init
  users allocate 1005+. The port formula `base + (UID − 1000)` depends on stable UIDs — FreeIPA
  POSIX UIDs MUST be identical on every host that mounts the same NFS home.

## Authelia contract

### Endpoint

Envoy integrations use the `ExtAuthz` authz implementation (`integration/proxies/envoy.md`
§Implementation):

```yaml
server:
  endpoints:
    authz:
      ext-authz:
        implementation: 'ExtAuthz'
```

Requests are authorized at `/api/authz/ext-authz/`.

### Session cookies

Access-control domains MUST be subdomains of the session cookie domain (access-control.md lines
134-137). With per-user hostnames three labels deep, the cookie domain is the apex (e.g.
`example.com`), and `authelia_url` lives on a sibling subdomain (e.g. `auth.example.com`):

```yaml
session:
  cookies:
    - domain: 'example.com'
      authelia_url: 'https://auth.example.com'
```

### Access control — per-user isolation in one rule

`domain_regex` named group `User` matches **Equals** against the authenticated username
(access-control.md §Named Regex Groups). This is the entire multi-user authorization model:

```yaml
access_control:
  default_policy: 'deny' # recommended default; everything unlisted is denied
  rules:
    # Web terminals + IDE: the user in the hostname must BE the
    # authenticated user. Captured group compared Equals to username.
    - domain_regex:
        - '^(tuios|vscode)\.(?P<User>[a-z][a-z0-9-]{0,31})\.konductor\.example\.com$'
      policy: 'two_factor'
```

Constraints inherited from upstream semantics:

- Named-group rules are **subject-reliant**: they require authentication to evaluate and MUST NOT
  use `policy: bypass` (Rule Matching Concept 2). Any genuine bypass rules (e.g. `OPTIONS`
  preflight) MUST precede them (Rule Matching Concept 1: first match wins, sequential order).
- Group-based escalation (e.g. admins reaching any user's terminal) is an explicit additional rule
  with `subject: 'group:...'` — never a widening of the regex.

## Envoy Gateway contract (SecurityPolicy)

Canonical shape from `authelia/authelia` `integration/kubernetes/envoy/gateway.md`, field semantics
from `envoyproxy/gateway` `api/v1alpha1/ext_auth_types.go`:

```yaml
apiVersion: gateway.envoyproxy.io/v1alpha1
kind: SecurityPolicy
metadata:
  name: authelia-extauthz
spec:
  targetRefs:
    # Scope per HTTPRoute (per user+service), or per Gateway with bypass
    # rules in Authelia for unauthenticated hostnames.
    - group: gateway.networking.k8s.io
      kind: HTTPRoute
      name: <route>
  extAuth:
    headersToExtAuth:
      - 'accept'
      - 'cookie' # REQUIRED — see invariant below
      - 'authorization'
      - 'proxy-authorization'
      - 'x-forwarded-proto'
    failOpen: false # fail closed (also the API default)
    http:
      backendRefs:
        - name: authelia
          namespace: <authelia-ns>
          port: 80
      path: '/api/authz/ext-authz/'
      headersToBackend:
        - Remote-User
        - Remote-Groups
        - Remote-Name
        - Remote-Email
```

Invariants, with mechanism:

1. **`cookie` in `headersToExtAuth` is load-bearing.** For HTTP ext-auth services Envoy forwards
   only `Host, Method, Path, Content-Length, Authorization` by default (`ext_auth_types.go` lines
   27-34). Authelia sessions are cookie-borne — omit `cookie` and every request is anonymous:
   browsers redirect-loop, WebSockets 403.
2. **`headersToBackend`** carries `Remote-User/Groups/Name/Email` to the backend. No VM service
   consumes them: tuios-web authenticates with its own password, and code-server ignores them.
   **Open check:** `headersToExtAuth` forwards `authorization`, and a browser sends tuios-web's
   Basic credentials in that header. Verify how Authelia's `ExtAuthz` implementation treats a Basic
   `Authorization` header it did not issue before enabling the policy on a tuios route, and drop
   `authorization` from `headersToExtAuth` on tuios routes if Authelia rejects it.
3. **`failOpen: false`** — an Authelia outage blocks access; it must never grant it.
4. **WebSocket semantics**: ext-authz evaluates the HTTP upgrade request. An established WS is NOT
   re-authorized when the Authelia session later expires; the connection lives until closed.
   Accepted for interactive terminals; revocation = delete the HTTPRoute or stop the user's service.
5. **Cross-namespace `backendRefs`** require a `ReferenceGrant` in Authelia's namespace (gateway.md
   §Reference Grant).
6. If ext-auth-added headers ever participate in route matching, set `recomputeRoute: true`
   (`ext_auth_types.go` lines 59-65). Not needed for hostname-based routing.
7. Timeout defaults to 10s; `statusOnError` defaults to 403 (`ext_auth_types.go`).

## Konductor VM contract (implemented in this repo)

Configuration surface: `/var/lib/konductor/services.toml` `[port_bases]`, `[user_services.<user>]`
and `[network].trusted_source_cidr`. konductor-init generates each `konductor-tuios@<user>` drop-in
(`src/qcow2/default.nix`):

- tuios-web runs
  `--host 0.0.0.0 --port <base + uid − 1000> --cert/--key <selected tier> --password-file ~/.config/tuios/web-password --default-session k9`.
- An ExecStartPre writes the password file, mode 600, with 18 random bytes in base64 when it is
  absent. tuios-web reads its first line (`access.go` `readPasswordFile`) and asks every browser for
  user `tuios` and that password.
- tuios-web refuses a non-loopback bind without TLS or `--insecure` (`main.go`
  `checkTransportSecurity`) and without a password or `--no-auth` (`access.go` `planWebAccess`).
- code-server runs `--auth none` by design: the gateway is its sole authenticator. It MUST NOT be
  reachable except via the gateway (next section).

### Enforcement invariant — port reachability

code-server has no authentication of its own, and tuios-web's password is a single shared secret per
user. The gateway is the only identity-checked path when the per-user ports are reachable
exclusively from the gateway data plane.

REQUIRED before any environment exposes these routes:

- VM side (implemented): set `[network].trusted_source_cidr = "<gateway-cidr>"` in services.toml —
  every per-user service's nftables accept rule becomes `ip saddr <cidr> tcp dport <port> accept`.
- Environment side: the gateway egress CIDR toward the VM MUST be stable and documented by the IaC
  layer.

## Ansible / FreeIPA contract

- Enforce username charset `^[a-z][a-z0-9-]{0,31}$` at provisioning.
- Publish stable POSIX UIDs (1005+) — identical across NFS home consumers.
- Provide the LDAP backend Authelia binds to; groups intended for Authelia `group:` subjects and
  `Remote-Groups` MUST be POSIX groups visible via that bind.
- 2FA enrollment policy is the identity plane's decision; this contract only fixes `two_factor` as
  the policy for terminal/IDE routes.

## Activation sequence (per environment)

1. Deploy/verify Authelia (`ext-authz` endpoint, session cookie domain, access-control rules above)
   and LDAP bind to FreeIPA.
2. Resolve the open check in Envoy invariant 2, then apply the SecurityPolicy to ONE user's tuios
   HTTPRoute.
3. Verify from outside: unauthenticated `curl -I https://tuios.<u>...` → 302 to `auth.<apex>`; an
   authenticated browser session reaches the tuios-web password prompt and, with the password, the
   terminal; a SECOND user's session against the first user's hostname → 403.
4. Restrict the VM: set `[network].trusted_source_cidr = "<gateway-cidr>"` in services.toml — the
   config watcher reloads konductor-init automatically.
5. Verify enforcement: direct `curl -k https://<vm-lan-ip>:110xx/` from outside the CIDR gets no
   connection; via gateway → the tuios-web password prompt.
6. Roll out to remaining routes/services.

Rollback: remove `trusted_source_cidr` from services.toml (watcher reloads; ports accept any source
again), then detach the SecurityPolicy.

# CLAUDE.md

Guidance for agents working in this repository.

## Project

Konductor is a Nix flake that builds hermetic polyglot development environments and renders the same
package composition as devshells, OCI images, QCOW2 VM images, and NixOS, nix-darwin, and
home-manager modules. `src/lib/versions.nix` is the single source of truth for versions.

## Commands

### Enter a shell

```bash
nix develop              # default: core tools, no languages
nix develop .#full       # all languages + IDE: Python, Go, Node, Rust, Helix
nix develop .#konductor  # full + docker, qemu, libvirt (x86_64-linux)
nix develop .#python     # language shells: python, go, node, rust
nix develop .#dev        # IDE tools: helix, tuios, lazygit
nix develop .#frontend   # konductor + Playwright + Tauri (x86_64-linux)
```

### Lint and format

```bash
runme run lint           # every linter (docs/developer_guide/LINT.md)
runme run fmt            # format every tracked file
runme run fmt:check      # build checks.treefmt
runme run hooks:run:all  # every lefthook pre-commit job over all files
mise run lint            # mise aliases: lint, format, format:check, doctor
nix fmt [paths]          # treefmt over tracked files or the given paths
```

treefmt (`src/config/formatters/treefmt.nix`) owns formatting: nixfmt, ruff (import sort before
format), biome, prettier with the Astro plugin, shfmt, taplo, gofumpt, stylua, and rustfmt. The same
treefmt, statix, and deadnix gates run in lefthook (staged files), runme (`fmt:check`, `lint:nix`),
and `nix flake check` (`checks.treefmt`, `checks.statix`, `checks.deadnix`, every tracked file).
Every linter is a wrapper in `src/config/linters/` that injects its store-path config; call the bare
name (`statix check`, `deadnix --fail`, `shellcheck <file>`).

### Flake

```bash
nix flake check                  # CI gate
nix flake show
nix flake update [input]
nix run .#sync-versions          # rewrite version blocks in docs and manifests
nix run .#sync-versions -- --check
nix build .#qcow2 .#oci          # Linux only
```

### QCOW2 development VM (Linux, KVM)

```bash
runme run k9:ci:dev:start        # boot the dev VM
runme run k9:ci:dev:ssh          # ssh -p ${QCOW2_SSH_PORT:-2222} kc2admin@localhost
runme run k9:ci:dev:stop
runme run k9:ci:qcow2:pipeline   # build, verify, package the image
runme run k9:ci:qcow2:push:image
```

Pipeline tasks live in `docs/ci/*.md`.

### Setup

```bash
runme run setup:verify
mise run doctor
```

## Architecture

### Data flow

```text
src/lib/versions.nix         SSOT: language series, NixOS channel label, release records
    ↓
src/overlays/                pkgs.konductor.* namespace, release-record packages
    ↓
src/packages/*.nix           category composition: core, cli, languages, linters, formatters, ai, ide
    ↓
src/devshells/*.nix          base shell + overrideAttrs per shell
    ↓
flake.nix outputs            devShells, packages, checks, apps, modules, qcow2, oci
```

### Directories

- `src/lib/` versions, users, env, theme, aliases, shell content
- `src/overlays/` `pkgs.konductor.*` (versions.nix), k0sctl, flakehub-push, terminal-browser,
  beautiful-rust, code-server, Rex (`pkgs.superlogical-rex`), `pkgs.unstable`; tuios comes from the
  tuios flake input's `overlays.default`
- `src/packages/` package composition; every target consumes it
- `src/devshells/` shell definitions, `overrideAttrs` per shell
- `src/config/` hermetic linter, formatter, shell, and tool wrappers that inject their store-path
  configs; the `tree` crate
- `src/harness/` shared `skill/` catalog plus Claude Code and OpenCode adapters; read
  `src/harness/README.md` before adding a skill or harness
- `src/programs/` Helix on steelix with Steel plugins, Rex, tuios (`tuios.lib.configure`; tuios-web
  is the web terminal), forgejo runner
- `src/modules/` NixOS, nix-darwin, home-manager, domain, PKI, forgejo-runner modules
- `src/apps/` `sync-versions`, `update-artifacts`, `update-prettier-astro-lock`
- `src/qcow2/` QCOW2 VM, native nixpkgs image building; `src/oci/` nix2container OCI image
- `docs/developer_guide/` runme task definitions; `docs/ci/` the VM pipeline

### Shell hierarchy

<!-- sync-versions:begin shell-hierarchy -->

```text
base (default)
  ├── python    base + Python 3.14 + uv + ruff + mypy
  ├── go        base + Go 1.27 + gopls + delve
  ├── node      base + Node 26 + pnpm + biome
  ├── rust      base + Rust 1.99.1 + cargo + clippy
  ├── dev       base + helix + tuios + IDE tools
  ├── full      all languages + dev
  ├── konductor full + docker + qemu + libvirt, x86_64-linux
  └── frontend  konductor + Playwright + Tauri, x86_64-linux
```

<!-- sync-versions:end shell-hierarchy -->

### Dependency chain

```text
sesameos/nixpkgs sesameos/nightly    patch stack on nixos-unstable (27.05); FORK.md
  ↑ nixpkgs input; home-manager tracks its default branch
flake.nix
  ↑ consumed by
downstream flakes (konductor.url = github:braincraftio/konductor)
```

### Flake source metadata

`flake.nix` threads `self.shortRev` through `sourceInfo` to `src/devshells/default.nix` and
`konductor.nix`, which prints it in the shell banner ("dirty" for an uncommitted tree). `sourceInfo`
also carries `rev`, `lastModifiedDate`, and `narHash` for derivations that record provenance.

## Versions

- Language series and locally built release records (version, source hash, dependency hash, platform
  hashes) live together in `src/lib/versions.nix`. `runme run update` refreshes inputs, records
  (`nix-update`, `update-artifacts`), and synced blocks (docs/developer_guide/UPDATE.md).
- Flake-input revisions and narHashes live in `flake.lock`.
- `nixos.channel` is the release of the locked nixpkgs (`lib.version`). Inputs track master, so a
  lock update that crosses a release changes it; run `nix run .#sync-versions` after. `stateVersion`
  stays fixed through dependency upgrades.
- After any version change, run `nix run .#sync-versions`; `checks.versions-sync` fails on drift.

### Packages pinned by overlay

- **k0sctl**: `kubernetes.k0sctl` record (`version`, `hash`, `vendorHash`), pinned regardless of the
  nixpkgs version.
- **flakehub-push**: `flakehub-push` record; keep the SHA in
  `.github/actions/publish-flake/action.yml` equal to `flakehub-push.rev`.
- **code-server, terminal-browser, pulumi, trzsz, beautiful-rust**: their records in `versions.nix`.
- **steel** (aarch64-linux) and **lldb** (darwin): the newest build cache.nixos.org serves, while
  the nixpkgs default fails on Hydra; each overlay file states when to remove it.

atuin and rtk come from the locked nixpkgs. `pkgs.rtk` is the Apache-2.0 build;
`pkgs.rtk.override { withEngine = true; }` adds the BUSL-1.1 engine (unfree).

### nixpkgs fork

The fork stack: maintainer entry; gssproxy daemon build at 0.9.2 with the `nixos/gssproxy` module
and `nixosTests.nfs4.gssproxy`; lesscpy 0.15.2; freeipa cleanups; rtk `withEngine`. Maintain it in a
nixpkgs clone:

1. `git fetch origin master`, then `git -c core.editor=true rebase origin/master`.
2. Compare stacks with `git range-diff`; `git cherry -v origin/master` marks commits upstream
   absorbed.
3. Build every changed attribute with `nixpkgs-review rev <branch> -b <base> --tests`.
4. Push with `--force-with-lease=<branch>:<published tip>` after a backup branch of the published
   tip is pushed.
5. `nix flake update nixpkgs` here, then build and check.

When the stack is empty, switch `nixpkgs.url` to `github:NixOS/nixpkgs/master`.

## Commits

Conventional Commits, enforced by commitlint on commit-msg
(`src/config/linters/commitlint/commitlint.config.cjs`): types `feat`, `fix`, `perf`, `revert`,
`docs`, `style`, `refactor`, `test`, `build`, `tool`, `ci`, `chore`; lowercase subject.

Derive the body from the full staged diff. Write it exhaustive, objective, and present tense, and
enumerate every meaningful change at the mechanism level, so a reader can reconstruct what changed
and why from the body alone.

## Git hooks

Lefthook owns `.git/hooks`: 19 parallel pre-commit jobs (`lefthook.yml`) plus commitlint on
commit-msg.

- Format: treefmt `--fail-on-change` over staged files
- Nix: statix, deadnix
- Python: ruff, mypy, bandit
- JS/TS/JSON: biome lint
- Shell: shellcheck
- Config: yamllint, taplo, actionlint
- Docs: markdownlint, cspell, lychee (offline)
- Docker: hadolint
- Go: golangci-lint
- Web: htmlhint, stylelint
- Secrets: detect-secrets-hook against `.secrets.baseline`

## MCP servers

`.vscode/mcp.json` configures `deepwiki` (HTTP, mcp.deepwiki.com), `nixos`
(`nix run github:utensils/mcp-nixos`), `github` (`github-mcp-server`,
`GITHUB_PERSONAL_ACCESS_TOKEN`), `gitea` (`gitea-mcp`, `GITEA_URL`, `GITEA_TOKEN`), and `kubernetes`
(`mcp-k8s-go`). The OpenCode harness configures deepwiki and nixos itself
(`src/harness/opencode/config.nix`).

## Environment

direnv (`.envrc`) loads `.env.docker-dev.example` for defaults, then `.env` for local overrides,
from the parent directory and then this one; `.envrc.local` selects the per-machine devshell. Never
commit `.env` or `.envrc.local`.

## Maintainer operating model

### Observe completely

Base every decision on a complete observation. Read command output, file contents, diffs, and commit
logs in full before acting on them. Use `git log --format=fuller` and full diffs; treat `--stat` as
supplementary. Do not filter output with `head`, `tail`, or `grep` before reading it. The file or
output is the source of truth, not the expectation.

### Verify state before mutating it

Remote branches, published packages, and applied system configurations are shared state. Before
changing one, enumerate what exists on both sides and what the operation creates, modifies, and
destroys; confirm the destroyed set holds nothing unrecoverable. Keep verification and mutation as
separate steps.

For git, use `git -C <path>`, never `cd`. Read the full staged diff before committing and the full
divergence before pushing. Before a rebase, reset, or force push, read both sides with
`--format=fuller`, identify cherry-pick equivalents, and confirm nothing unique is lost. Regenerate
lock files from resolved source; never copy one side of a conflict.

### Keep dependencies current

When a version gap, missing tool, or deprecation warning surfaces, update to current rather than
working around the constraint. The delta between what upstream ships and what the flake runs is the
work. Put every tool a maintenance task needs in the devshell; a task that fails for a missing tool
exposes an incomplete devshell.

### Propagate one convention

Match the established form for an operation, or migrate every instance to the better form in the
same change. `--replace` beside `--replace-fail`, or `stdenv.isDarwin` beside
`stdenv.hostPlatform.isDarwin`, leaves two forms the next contributor cannot tell apart.

Write comments that give the next maintainer operational context for a decision ("tracks main;
CI-tested per commit"), not history; history belongs in commit messages.

### Own root causes

A workaround is triage: track it as debt and remove it in the change that fixes its root cause. A
workaround that outlives an available root-cause fix is a defect.

### Decision gates

Before every step:

1. **Information completeness**: can something unread make the decision wrong? Read the file,
   output, diff, or upstream API.
2. **Mutation safety**: does this change shared state? Verify the full input state, read both sides
   of the divergence, and confirm nothing unique is lost.
3. **Convention match**: does this introduce a second form for an existing operation? Match it, or
   migrate every instance.
4. **Toolchain completeness**: can the next maintainer finish with only what the repo provides? Add
   what is missing.
5. **Workaround currency**: does a carried workaround have a fixable root cause now? Fix it and
   remove the workaround.

After every maintenance action: versions are verified against upstream and current, deprecation
warnings and evaluation traces are resolved, superseded workarounds are gone, and build and eval
pass before push.

### Scope and acceptance criteria

Acceptance criteria derived from forcing functions set scope; neither operator preference nor agent
opinion exempts work. `nix flake check`, NixOS VM tests, and build-and-eval verification are tests,
and each observes red before green. Apply the criteria before presenting options and eliminate any
candidate that fails one. Present findings before conclusions; a conclusion that precedes its
evidence is an assertion.

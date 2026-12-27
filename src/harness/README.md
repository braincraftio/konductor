# Harness ownership and skill delivery

```text
src/harness/
  default.nix                  composition root
  skill/
    default.nix                catalog keyed by immediate directory names
    build.nix                  shared artifact construction
    render-tree-skill.nix      tree --help rendered into the tree skill templates
    <id>/
      default.nix              scope and source directory
      SKILL.md                 native frontmatter and instructions
      scripts/                 optional executable resources
      references/              optional reference documents
      assets/                  optional supporting files
  claude-code/                 Claude configuration, hooks, agents, plugin adapter
  opencode/                    OpenCode configuration and skill-path adapter
```

## Identity and source ownership

Each immediate directory under `skill/` defines exactly one identity. The filesystem cannot contain
two entries with the same name. Every directory must provide `default.nix`; malformed definitions
fail evaluation rather than being silently skipped. IDs use lowercase letters, digits, and single
hyphens.

Authored definitions have this shape:

```nix
_:
{
  scope = "practitioner";
  directory = ./.;
}
```

`scope` is `project` for Konductor-specific workflows or `practitioner` for general workflows. Edit
`SKILL.md` directly, including its YAML frontmatter. Its `name` matches the directory ID;
`description` defines its trigger surface and `disable-model-invocation: true` marks explicit-only
invocation. Nix neither interpolates nor serializes Markdown. The complete source directory ships,
preserving relative resources and executable permissions.

Package-owned definitions use the same `scope` and `directory` interface. The directory points to
the complete immutable upstream skill, including its `SKILL.md` and relative resources. Its
dependency pin owns the upstream content; Konductor owns the catalog identity and delivery path. Do
not copy upstream content into another definition or register the same capability under aliases.

Generated definitions render a Konductor-owned template against a tool the harness ships.
`tree-repo` and `tree-workspace` take `{ pkgs, tree }` and call `render-tree-skill.nix`, which
replaces the template's single `@TREE_HELP@` line with the verbatim `tree --help` of
`src/config/tree`. `skill/default.nix` passes each definition the subset of `{ pkgs, tree }` its
argument pattern names.

A new directory under `skill/` reaches Claude Code (by scope) and OpenCode (full catalog) with no
further wiring.

There is no recursive skill search, concatenation of independent skill catalogs, or first/last-wins
merge. The shared builder produces one immutable directory per skill and projections of those exact
directories for each scope.

## Harness boundary

`default.nix` constructs the shared catalog once and injects it into sibling adapters. Claude
materializes the scope projections inside its two plugins because its loader restricts external
symlinks. OpenCode references the full catalog directly. Neither adapter reads another adapter's
output. Shared content uses capabilities and discovered tool names, not a particular harness's MCP
namespace or session ownership conventions.

Hooks, authentication, settings, system prompts, and native agent definitions belong to their
harness. A new harness adds an adapter here and consumes the catalog; it does not copy or
re-register skills. If a harness needs a different wire format, its adapter renders that format from
shared definitions rather than importing another harness's files.

`src/config/default.nix` preserves the existing `config.claude-code` and `config.opencode` consumer
interfaces and exposes the composition as `config.harness`.

## Build outputs

- `nix build .#harness-skills`: complete shared skill directory.
- `nix build .#claude-plugins`: complete local Claude marketplace. The source repository is not a
  marketplace; the build supplies the complete plugin layouts.

Both outputs consume the same skill sources. Installing the wrapped Claude CLI continues to load
both plugins through their immutable store paths.

## Atuin integration

`default.nix` passes one `pkgs.atuin` to both adapters; shells install the same package, so hook
writers, the MCP server, and the history database share one schema version. Each adapter renders
what `atuin hook install` / `atuin mcp install` would write, with store paths, and nothing mutates
`~/.claude` or `~/.config/opencode`:

- Claude Code: `settings.nix` adds `PreToolUse`, `PostToolUse`, and `PostToolUseFailure` hooks
  (matcher `^Bash$`) running `atuin hook claude-code`; the konductor plugin's `.mcp.json` is
  generated with an `atuin` server (`atuin mcp`).
- OpenCode: `atuinPlugin` packages `atuin.v2.ts` from `atuin.src` as a local plugin directory
  (`exports["./server"]`) listed in `plugins`; `config.nix` adds the `atuin` MCP server. The plugin
  spawns `atuin` by name from the wrapper's runtime PATH.

Agent commands are recorded with author `claude-code` / `opencode` and are hidden from interactive
search by default; `atuin search --author '$all-agent'` lists them. Thread and output capture are
enabled in `src/config/shell/atuin.toml` and require the autostarted daemon.

### Atuin options

`konductor.atuin.package` selects the one Atuin build. `konductor.atuin.settings` merges over
`src/config/shell/atuin.toml`; defaults run one per-user daemon and one pty-proxy per interactive
shell (`pty_proxy.enabled = false` removes it, along with output capture).

Sync is off by default. `konductor.atuin.sync.enable` sets `auto_sync`, `sync_address`
(`sync.address`, default `https://api.atuin.sh`) and both sync intervals (`sync.frequency`). History
and agent threads sync end-to-end encrypted; captured output does not sync. Each machine needs a
one-time `atuin login` (or `atuin register`) and the same encryption key. `sync.keyFile` points
`key_path` at a runtime secret path (sops-nix, agenix); it is a string so the key never enters the
store.

```nix
konductor.atuin.sync = {
  enable = true;
  keyFile = "/run/user/1000/secrets/atuin-key";
};
```

## rtk integration (opt-in)

`konductor.rtk.enable` (home-manager, NixOS, nix-darwin) adds rtk command rewriting; `package`
defaults to `pkgs.rtk`, the Apache-2.0 build (no BUSL `rtk-engine`), `settings` merges over
`src/config/shell/rtk.nix` defaults: recall store disabled, telemetry off, no Pro hint, hook warning
suppressed. Home-manager writes `~/.config/rtk/config.toml`; harness wrappers export the matching
`RTK_*` kill switches. Nothing runs `rtk init`.

- Claude Code: `rtk hook claude` is a second `PreToolUse` group after Atuin's. Atuin records the
  command as the agent wrote it; rtk's rewrite runs. rtk reads Claude rules from
  `CLAUDE_CONFIG_DIR`, so its allow verdicts never exceed `permissions.nix`.
- OpenCode: the rtk plugin (from `rtk.src/hooks/opencode/rtk.ts`) loads **before** Atuin's. Atuin
  pairs `execute.before` with `create.before` by exact command text; with rtk second the call is
  never recorded. Atuin therefore records `rtk <cmd>`. rtk declines any rewrite that would change
  the verdict of OpenCode's own rules, so allowed commands (`git status*`) run as typed.
- `src/harness/rtk.md` is added to both harnesses' instructions: full output comes from
  `atuin_output` or `rtk bypass <cmd>`.

`konductor.rtk.posthook.enable` (off by default) adds PostToolUse output compression in Claude Code.
Home-manager writes `~/.config/rtk/pipeline.toml` with `extends = "rtk:posthook"`, and
`settings.nix` adds a `PostToolUse` group running `rtk hook claude` after Atuin's, matching
`^(Bash|Read|Grep|Glob|WebFetch|WebSearch)$` (rtk's `claude_matcher` tools, anchored). The model
reads condensed tool output; Atuin output capture still holds raw Bash output. The engine is
BUSL-1.1, so evaluation fails unless `package` is an engine build, which is unfree and needs
`allowUnfree`:

```nix
konductor.rtk = {
  enable = true;
  package = pkgs.rtk.override { withEngine = true; };
  posthook.enable = true;
};
```

## Rex integration

`pkgs.superlogical-rex` (`src/overlays/rex.nix`) runs the pinned `rex skill setup --agent claude` in
the build sandbox and keeps the `skills/rex` directory it writes. `skill/rex` ships that directory
as the package-owned `rex` skill in the practitioner scope. Its `SKILL.md` runs the installed `rex`
for a guide that matches that version. Nothing runs `rex skill setup` against `~/.claude`,
`~/.agents` or `~/.config/opencode`.

- Claude Code: `settings.nix` adds the two hooks `rex skill setup` writes, with a store path in
  place of bare `rex`. `SessionStart` runs
  `rex __internal session-start --agent claude --feature-session-naming=false`, which reports the
  Rex pane that holds the session (`REX_BLOCK`). `UserPromptSubmit` runs
  `rex __internal prompt-submit --agent claude`, which names the Rex app the user types from. Both
  print nothing outside a Rex terminal, time out after 5 seconds, and never block a prompt.
- OpenCode: the skill only, through the shared catalog. `rex skill setup` installs no OpenCode hook
  ("OpenCode has no command hooks").

## tuios integration

Both adapters take `pkgs.tuios` and deliver what `tuios integration install <harness>` would write,
with store paths; nothing runs `tuios integration install`.

- Claude Code: `tuios integration render claude-code --mcp --statusline` supplies the agent-state
  hooks (appended after Atuin's and Rex's groups), the status line feed chained to Konductor's
  status line, and the `tuios` server in the konductor plugin's `.mcp.json`.
- OpenCode: `tuiosPlugin` holds the plugin files `tuios integration render opencode` prints, and
  `tui.plugins` loads it; it reports agent state, approvals, model and cost for the pane OpenCode
  runs in. `config.nix` adds the `tuios` MCP server.

`src/programs/tuios` declares those store paths in `[agents.integrations.<harness>]`, where
`tuios integration status` and the daemon look for them. `checks.tuios-integrations` requires tuios
to report both as installed and current.

## Claude Code tunables

Home Manager, NixOS, and nix-darwin expose these overrides:

```nix
konductor.claude-code = {
  settings.effortLevel = "high";
  environment.CLAUDE_CODE_USE_BEDROCK = "1";
  flags = [ "--effort" "high" ];
  package = pkgs.claude-code;
};
```

`settings` merges per leaf over `claude-code/settings.nix`; arrays replace whole. `environment`
merges per name over `claude-code/env.nix`; the wrapper exports each value only when the caller's
environment does not define the name, and `null` drops a default. `settings.env` is the forcing
form: Claude Code applies it over the process environment. `flags` follow the harness flags and
precede the caller's arguments. `package` replaces the pinned Claude Code.

NixOS and nix-darwin add `konductor.claude-code.managedSettings`, installed as
`managed-settings.d/10-konductor.json` in the system policy directory, which no user setting
overrides.

The shipped settings hold the auto-compact window at 1,000,000 tokens with idle compaction off.
Values enter the Nix store: credentials use the runtime environment. Adapter consumers can use
`.extend` to override `settings`, `env`, `flags`, or `claudePackage` directly; derived documents and
the wrapper read the extended values. `claude-code/CLAUDE.md` lists every channel and the wrapper's
runtime switches.

## OpenCode V2 configuration

`nix build .#opencode` produces the configured CLI wrapper. Its runtime PATH is the full Konductor
package composition, excluding the wrapper itself to avoid a dependency cycle. Shells, modules, and
the installable environment use this same package. The wrapper exports its built configuration even
when launched outside a developer shell.

`opencode/config.nix` owns native server settings. `opencode/tui.nix` owns native V2 `cli.json`
settings, delivered through `OPENCODE_CLI_CONFIG_CONTENT`. The `tui` Nix attribute remains the
adapter interface; no V1 `tui.json` or migration environment variables are emitted.
`.#opencode.configDrv` and `.#opencode.tuiDrv` expose both documents.

Formatters use the same wrapped packages as developer shells, with disjoint extension assignments.
Unconfigured upstream formatter discovery is disabled. The Nix language server is explicitly named
`nil` and points to its immutable executable.

Compaction keeps 15,000 tokens with an explicit 15% buffer. The percentage deliberately does not
reproduce upstream's implicit 16,000-token minimum reserve for smaller windows. Tool output retains
up to 4,000 lines / 100 KiB. High transcript verbosity, ungrouped tools, and Mini shell output
improve visibility within upstream's supported controls; individual TUI tool renderers still
determine their own previews.

Home Manager, NixOS, and nix-darwin expose these recursive overrides:

```nix
konductor.opencode = {
  settings.compaction.keep.tokens = 20000;
  cli.attention.sound = true;
  environment.OPENCODE_DISABLE_MODELS_FETCH = "1";
};
```

Attrsets merge per leaf; arrays replace whole. Environment values and settings enter the Nix store:
credentials use runtime environment/file references. Adapter consumers can use `.extend` to override
`config`, `tui`, or `env` directly. Derived documents and the wrapper read the extended values.

OpenCode still applies its native project/global/managed configuration precedence. The shared server
retains its launch environment: an existing client can win a restart race with another build. Verify
the running server's configuration and executable paths after a deployment. Desktop presentation
preferences belong to the consuming Home Manager configuration; they are separate from server and
terminal settings.

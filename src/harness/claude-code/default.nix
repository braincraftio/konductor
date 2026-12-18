# src/harness/claude-code/default.nix
# Konductor Claude Code harness — complete, hermetic, collision-resistant.
#
# Two delivery channels, one wrapper:
#
#   1. USER-TIER config (settings.json, CLAUDE.md, rules, output-styles,
#      statusline) → a materialized store directory (configDirDrv). The wrapper
#      seeds a WRITABLE per-user dir (~/.config/konductor-claude), symlinks this
#      read-only content in, and points CLAUDE_CONFIG_DIR at the writable dir.
#
#   2. CAPABILITY content (skills, agents, hooks, MCP/LSP server defs) → two
#      namespaced PLUGINS loaded immutably from the store via `--plugin-dir`:
#        konductor              → /konductor:*              (project)
#        konductor-practitioner → /konductor-practitioner:* (general)
#      Plugins own their own hooks (${CLAUDE_PLUGIN_ROOT}), .mcp.json, .lsp.json.
#
#   3. SYSTEM PROMPT (system-prompt.md, an immutable store path) → dispatched by
#      the wrapper via --system-prompt-file / --append-system-prompt-file,
#      gated by KONDUCTOR_CLAUDE_SYSTEM_PROMPT_{ENABLED,FILE,FILE_MODE} env vars
#      read at wrapper runtime (not build time — set them in .envrc / .env for
#      per-workspace override). Full dispatch table in claude-wrapper.sh. A
#      user's own --system-prompt[-file] / --append-system-prompt[-file] on the
#      CLI always remains live and always composes after the wrapper's own
#      flags in argv (last --system-prompt wins; --append-system-prompt is
#      additive regardless of order — verified against the shipped claude
#      binary, not assumed).
#
#   4. LAUNCH DEFAULTS (env.nix, flags) → a generated store file the wrapper
#      sources: environment defaults the caller's environment overrides, and
#      flags placed ahead of the caller's argv. KONDUCTOR_CLAUDE_SETTINGS adds
#      a --settings layer and KONDUCTOR_CLAUDE_PLUGINS_ENABLED=false drops the
#      Konductor plugins, both read at wrapper runtime.
#
# Tunable → channel:
#   settings.json key            settings            (konductor.claude-code.settings)
#   forced environment value     settings.env
#   default environment value    env                 (konductor.claude-code.environment)
#   CLI flag                     flags               (konductor.claude-code.flags)
#   Claude Code build            claudePackage       (konductor.claude-code.package)
#   system prompt content        systemPromptFile
#   policy no user can override  managed settings    (konductor.claude-code.managedSettings,
#                                                     NixOS and nix-darwin)
#   .claude.json                 not delivered: Claude Code rewrites it (auth, state)
#
# Why a writable seed dir instead of CLAUDE_CONFIG_DIR=<store path> directly:
#   Claude WRITES to CLAUDE_CONFIG_DIR (.claude.json oauth, sessions/, plans/,
#   caches). A read-only /nix/store path fails on first write with EACCES (the
#   same class of bug as cloud-init skel symlinks).
#
# Collision resistance:
#   Dedicated ~/.config/konductor-claude — never touches the user's ~/.claude.
#   Auth is shared via a ~/.claude.json symlink (no re-login); config stays
#   konductor-owned. Capabilities are plugin-namespaced, so /konductor:pulumi
#   can never collide with a user's /pulumi.
#
# Consumers (one wrapper, five contexts):
#   home-manager / qcow2 VM / OCI container / nixos / darwin → install `package`
#   devshell / CI → nativeBuildInputs = [ devshellHook ]  (exports CLAUDE_CONFIG_DIR)
#
# lib.makeExtensible exposes every sub-concern and derived derivation so
# downstream flakes can .extend any layer and have derivations recompute.

{
  pkgs,
  lib,
  skill,
  atuin,
  rtk ? null,
  tuios ? pkgs.tuios,
}:

lib.makeExtensible (
  final:
  let
    jsonFmt = pkgs.formats.json { };

    # Keep resolved files inside their delivery directory: plugins reject external
    # links, and configuration watchers must not watch the store root as a parent.
    materialize =
      name: entries:
      pkgs.runCommand name { } ''
        ${lib.getExe' pkgs.coreutils "cp"} -rL ${pkgs.linkFarm "${name}-layout" entries} "$out"
      '';

    statusline = import ./statusline.nix { inherit pkgs; };

    # settings.json content. statusline flows THROUGH final so a downstream
    # .extend on it recomputes settings → settingsDrv → configDirDrv.
    baseSettings = import ./settings.nix {
      inherit lib atuin rtk;
      rex = pkgs.superlogical-rex;
      inherit (final) statusline;
    };

    # Static servers from .mcp.json plus Atuin's history/output/threads MCP
    # server, launched by store path (the harness may not inherit a PATH with atuin).
    mcpBase = jsonFmt.generate "konductor-mcp-base.json" (
      lib.recursiveUpdate (lib.importJSON ./plugins/konductor/.mcp.json) {
        mcpServers.atuin = {
          command = lib.getExe atuin;
          args = [ "mcp" ];
        };
      }
    );

    # What `tuios integration install claude-code --mcp --statusline --then`
    # writes, from `tuios integration render`: the hooks that report the
    # pane's agent state, the tuios MCP server, and the status line feed
    # chained to Konductor's status line. The skill comes from skill/tuios.
    tuiosRender =
      statusline:
      pkgs.runCommand "claude-code-tuios-render" { nativeBuildInputs = [ tuios ]; } ''
        HOME="$TMPDIR" tuios integration render claude-code \
          --command ${lib.getExe tuios} --mcp --statusline \
          --then ${lib.escapeShellArg "${statusline}/bin/claude-statusline"} --no-skill > $out
      '';

    # Each hook event's matcher groups from the render follow the ones the
    # settings already list; the rendered status line replaces Konductor's,
    # which it runs.
    mergeSettings =
      base: render:
      pkgs.runCommand "claude-settings.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
        jq --slurpfile r ${render} '
          ($r[0].files[] | select(.anchor == "config" and .path == "settings.json") | .content) as $t
          | .statusLine = $t.statusLine
          | .hooks = (reduce ($t.hooks | to_entries[]) as $e (.hooks // {};
              .[$e.key] = ((.[$e.key] // []) + $e.value)))
        ' ${base} > $out
      '';

    mergeMcp =
      base: render:
      pkgs.runCommand "konductor-mcp.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
        jq --slurpfile r ${render} '
          .mcpServers += ($r[0].files[] | select(.path == ".claude.json") | .content.mcpServers)
        ' ${base} > $out
      '';
  in
  {
    # =========================================================================
    # Overlay-able data (downstream .extend targets)
    # =========================================================================
    # settings  settings.json content; Claude Code applies its `env` block over
    #           the process environment.
    # env       launch-environment defaults (env.nix): exported only when the
    #           caller's environment does not define the name; null drops one.
    # flags     arguments placed ahead of the caller's own on every launch.
    # claudePackage  the unwrapped Claude Code the wrapper executes.
    settings = baseSettings;
    inherit statusline;
    claudePackage = pkgs.unstable.claude-code;
    env = import ./env.nix { inherit lib rtk; };
    flags = [ ];

    # Sourced by the wrapper. A separate file, so no value passes through the
    # wrapper's @placeholder@ substitution. Evaluation fails on a name the
    # shell cannot export and on a flag the wrapper dispatches itself, where a
    # second copy would bypass the wrapper's precedence rules.
    launchDefaults =
      let
        invalidNames = lib.filter (name: builtins.match "[A-Za-z_][A-Za-z0-9_]*" name == null) (
          lib.attrNames final.env
        );
        dispatched = lib.filter (
          flag:
          flag == "--settings"
          || lib.hasPrefix "--settings=" flag
          || lib.hasPrefix "--system-prompt" flag
          || lib.hasPrefix "--append-system-prompt" flag
        ) final.flags;
        exportDefault = name: value: ''
          if [[ -z "''${${name}+set}" ]]; then
              export ${name}=${lib.escapeShellArg value}
          fi
        '';
      in
      if invalidNames != [ ] then
        throw "konductor claude-code: env names must match [A-Za-z_][A-Za-z0-9_]*, got: ${lib.concatStringsSep ", " invalidNames}"
      else if dispatched != [ ] then
        throw "konductor claude-code: flags may not carry ${lib.concatStringsSep ", " dispatched}; use settings for --settings, and systemPromptFile or KONDUCTOR_CLAUDE_SYSTEM_PROMPT_* for the system prompt"
      else
        pkgs.writeText "konductor-claude-launch-defaults.sh" (
          lib.concatStrings (
            lib.mapAttrsToList exportDefault (lib.filterAttrs (_: value: value != null) final.env)
          )
          + ''
            konductor_flags=(${lib.escapeShellArgs final.flags})
          ''
        );

    # =========================================================================
    # Explicit adapter layout: shared skills cannot be shadowed by files added
    # to the Claude-specific source directories.
    # =========================================================================
    konductorPlugin = materialize "konductor-plugin" {
      ".claude-plugin" = ./plugins/konductor/.claude-plugin;
      ".mcp.json" = mergeMcp mcpBase (tuiosRender final.statusline);
      ".lsp.json" = ./plugins/konductor/.lsp.json;
      agents = ./plugins/konductor/agents;
      hooks = ./plugins/konductor/hooks;
      skills = skill.scopes.project;
    };
    practitionerPlugin = materialize "konductor-practitioner-plugin" {
      ".claude-plugin" = ./plugins/konductor-practitioner/.claude-plugin;
      hooks = ./plugins/konductor-practitioner/hooks;
      skills = skill.scopes.practitioner;
    };

    marketplace = materialize "konductor-claude-marketplace" {
      ".claude-plugin/marketplace.json" = ./marketplace.json;
      "plugins/konductor" = final.konductorPlugin;
      "plugins/konductor-practitioner" = final.practitionerPlugin;
    };

    # =========================================================================
    # Hermetic system prompt (immutable store path, loaded via
    # --system-prompt-file / --append-system-prompt-file by the wrapper).
    # Runtime on/off/layering is controlled by KONDUCTOR_CLAUDE_SYSTEM_PROMPT_*
    # env vars read in claude-wrapper.sh — see that file's header for the full
    # dispatch table. This derivation only fixes the CONTENT hermetically; the
    # wrapper fixes the DISPATCH deterministically.
    # =========================================================================
    systemPromptFile = ./system-prompt.md;

    # =========================================================================
    # Derived derivations — ALL reference final.* so .extend propagates, and
    # ALL are exposed for a-la-carte downstream consumption.
    # =========================================================================

    # settings.json — formats.json gives a real derivation, jq pretty-print,
    # cacheable, and $schema for editor validation.
    settingsDrv = mergeSettings (jsonFmt.generate "claude-settings-base.json" (
      lib.recursiveUpdate final.settings {
        "$schema" = "https://json.schemastore.org/claude-code-settings.json";
      }
    )) (tuiosRender final.statusline);

    # USER-TIER config dir (no skills/agents/hooks/mcp — those are plugins).
    # Scripts use lib.getExe → ${drv}/bin/<mainProgram>, never the bare drv dir.
    # Claude follows settings symlinks and scans the resolved parent on changes.
    # Keep that parent bounded: https://github.com/anthropics/claude-code/issues/86935
    configDirDrv = materialize "konductor-claude-config" {
      "settings.json" = final.settingsDrv;
      "CLAUDE.md" = ./context.md;
      # rules/ is the source directory plus rtk.md when rtk is enabled.
      "rules" =
        if rtk == null then
          ./rules
        else
          pkgs.symlinkJoin {
            name = "konductor-claude-rules";
            paths = [
              ./rules
              (pkgs.linkFarm "konductor-claude-rules-rtk" { "rtk.md" = ../rtk.md; })
            ];
          };
      "output-styles" = ./output-styles;
      "statusline-command.sh" = lib.getExe final.statusline;
    };

    # Devshell / CI consumer: nativeBuildInputs = [ devshellHook ].
    # makeSetupHook substitutes @configDir@ / @plugin*@ / @systemPromptFile@ in
    # the separate .sh file.
    devshellHook = pkgs.makeSetupHook {
      name = "konductor-claude-code-hook";
      substitutions = {
        configDir = final.configDirDrv;
        inherit (final) konductorPlugin practitionerPlugin systemPromptFile;
      };
    } ./setup-hook.sh;

    # =========================================================================
    # The wrapped `claude` CLI — the binary konductor ships.
    # =========================================================================
    # The wrapper is a REAL bash file (./claude-wrapper.sh) with @placeholders@,
    # slurped and substituted at build time — not bash embedded in a Nix string.
    # A plain wrapper script (not wrapProgram) because the seeding logic — mkdir,
    # per-item symlink refresh, auth passthrough — cannot be expressed as
    # wrapProgram flags. Defense-in-depth layers, each guarding a distinct,
    # historically-real failure:
    #   - HOME:? guard            → container with no $HOME
    #   - launch defaults         → env.nix values yield to the caller's
    #                               environment; baked flags precede the caller's
    #   - plugin / settings hatch → KONDUCTOR_CLAUDE_PLUGINS_ENABLED and
    #                               KONDUCTOR_CLAUDE_SETTINGS hard-error on a
    #                               value they cannot dispatch
    #   - early exec on preset    → --set-default semantics; power-user override
    #   - GNU ln -sfnT           → concurrent link replacement, never nest
    #   - writable seed dir       → EACCES on store-path writes
    #   - ~/.claude.json passthru → shared auth, no re-login, dangling-ok
    #   - --plugin-dir store path → immutable, zero-install plugin load
    #   - system prompt dispatch  → deterministic ENABLED/FILE/FILE_MODE table,
    #                               hard-errors on the ENABLED=true + MODE=replace
    #                               contradiction rather than guessing a winner
    #   - inherit passthru/meta   → keep updateScript, unfree license, platforms
    wrappedClaude =
      pkgs.runCommand "claude"
        {
          nativeBuildInputs = [ pkgs.shellcheck ];
          # patchShebangs --host resolves the wrapper's interpreter against
          # buildInputs; runCommand has no fixup phase to do it implicitly.
          buildInputs = [ pkgs.bash ];
          # substituteAll replaces @name@ with these (paths coerce to store paths).
          configDir = final.configDirDrv;
          inherit (final)
            konductorPlugin
            practitionerPlugin
            systemPromptFile
            launchDefaults
            ;
          claude = final.claudePackage;
          ln = lib.getExe' pkgs.coreutils "ln";
          readlink = lib.getExe' pkgs.coreutils "readlink";

          passthru = (final.claudePackage.passthru or { }) // {
            unwrapped = final.claudePackage;
            configDir = final.configDirDrv;
            settings = final.settingsDrv;
            inherit (final)
              konductorPlugin
              practitionerPlugin
              systemPromptFile
              launchDefaults
              devshellHook
              extend
              ;
          };

          meta = (final.claudePackage.meta or { }) // {
            mainProgram = "claude";
            description = "Konductor-wrapped Claude Code CLI (hermetic ~/.config/konductor-claude harness + plugins)";
          };
        }
        ''
          install -Dm755 ${./claude-wrapper.sh} "$out/bin/claude"
          substituteAllInPlace "$out/bin/claude"
          shellcheck "$out/bin/claude"
          # Store bash, not /usr/bin/env: the wrapper must run in build
          # sandboxes and minimal containers that lack /usr/bin/env.
          patchShebangs --host "$out/bin/claude"
        '';

    # The package consumers install (home.packages / systemPackages / ai.nix).
    package = final.wrappedClaude;

    meta = {
      description = "Konductor Claude Code harness";
      configurable = true;
    };
  }
)

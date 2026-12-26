# src/harness/claude-code/settings.nix
# Konductor's shipped settings.json content (a plain attrset; serialized to a
# derivation by formats.json in default.nix — never builtins.toJSON).
#
# This is USER-TIER settings only. Capability content (skills, agents, hooks,
# MCP server definitions) is delivered by the konductor plugins via --plugin-dir,
# NOT through settings.json. settings.json carries model/behavior, permissions,
# the statusline pointer, and enabledPlugins (official LSP marketplace plugins).
# Environment defaults live in env.nix, not in a settings `env` block.
#
# Consumers override via the konductor.claude-code.settings module option
# (home-manager, nix-darwin, NixOS), merged with lib.recursiveUpdate in
# src/harness/default.nix, or via .extend on config.claude-code. `statusline`
# flows THROUGH final in default.nix so a downstream override recomputes this
# attrset.

{
  lib,
  statusline,
  atuin,
  rex,
  rtk ? null,
}:

let
  effortLevel = "low";

  # Rex's agent context, the hooks `rex skill setup --agent claude` writes
  # with a store path in place of bare rex. SessionStart tells the session
  # which Rex pane holds it (REX_BLOCK); UserPromptSubmit names the Rex app
  # the user types from. Both print nothing outside a Rex terminal, and a
  # failure never blocks a prompt.
  rexHook = event: [
    {
      hooks = [
        {
          type = "command";
          command = "${lib.getExe rex} __internal ${event} 2>/dev/null || true";
          timeout = 5;
        }
      ];
    }
  ];

  # `rtk hook claude` returns updatedInput (`git status` → `rtk git status`)
  # under Claude Code's own permission rules, read from CLAUDE_CONFIG_DIR.
  # Separate matcher group after Atuin's; Atuin pairs PreToolUse/PostToolUse
  # by tool_use_id, so either command text still yields one record.
  rtkHook = lib.optional (rtk != null) {
    matcher = "^Bash$";
    hooks = [
      {
        type = "command";
        command = "${lib.getExe rtk.package} hook claude";
      }
    ];
  };

  # konductor.rtk.posthook.enable: `rtk hook claude` on PostToolUse runs the
  # rtk:posthook pipeline and returns updatedToolOutput. After Atuin's group,
  # so Atuin records before rtk rewrites what the model reads.
  rtkPostHook = lib.optional (rtk != null && rtk.posthook) {
    matcher = rtk.postMatcher;
    hooks = [
      {
        type = "command";
        command = "${lib.getExe rtk.package} hook claude";
      }
    ];
  };

  # `atuin hook claude-code` records each Bash tool call in Atuin history with
  # author claude-code. Same three events and matcher `atuin hook install
  # claude-code` writes (atuin-common json_hooks.rs), with a store path in
  # place of current_exe so no ~/.claude/settings.json mutation is needed.
  atuinHook = [
    {
      matcher = "^Bash$";
      hooks = [
        {
          type = "command";
          command = "${lib.getExe atuin} hook claude-code";
        }
      ];
    }
  ];
in

{
  # ── Model / behavior — konductor defaults ──
  # Default: Claude Opus 5.6, the newest Opus (always 1M context, no suffix
  # needed). Opus 5.6 is always-adaptive at the model level —
  # CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING is a no-op on it, as on every 5.x
  # model. The harness ships the preference where it can hold (Opus 4.6 1M via
  # the `opus` alias, env.nix) but defaults to the newest Opus. `model` is read
  # once at session start; use /model to switch mid-session.
  model = "claude-opus-5-6";

  # ── Explicit model roster — pinned IDs, no implicit aliases. ──
  # availableModels restricts the /model picker to exactly these. It is user-tier
  # here, so it filters the picker but does not constrain the Default option
  # (enforceAvailableModels is managed-settings-only and not shippable from this
  # harness). The ANTHROPIC_DEFAULT_*_MODEL env vars pin what each alias
  # resolves to (env.nix) so `opus`/`sonnet`/`haiku`/`fable` land on exact IDs.
  #
  # 1M context: applied where the model supports it AND is not already always-1M.
  #   - claude-fable-5-2, claude-fable-5      → always 1M; no suffix
  #   - claude-opus-5-6                       → always 1M; no suffix needed
  #   - claude-opus-4-6[1m]                   → 1M forced via suffix (`opus` alias)
  #   - claude-sonnet-5-6, claude-sonnet-5    → always 1M on the API; suffix is
  #                                             neither needed nor accepted
  #   - claude-haiku-5-5                      → 1M; no suffix
  #   - claude-haiku-4-5                      → 200k only, no 1M variant; no suffix
  availableModels = [
    "claude-fable-5-2"
    "claude-fable-5"
    "claude-sonnet-5-6"
    "claude-sonnet-5"
    "claude-opus-5-6"
    "claude-opus-4-6"
    "claude-haiku-5-5"
    "claude-haiku-4-5"
  ];

  # ── Effort — the top-level key is the default for models without an entry of
  # their own (claude-opus-4-6 among them). In the user settings file Claude
  # Code ignores it for Opus 5.5 and newer models, which take their level from
  # a modelSettings entry; each newest-generation roster model carries one. An
  # override of the top-level key does not change the entries. ──
  inherit effortLevel;
  modelSettings =
    lib.genAttrs
      [
        "claude-fable-5-2"
        "claude-sonnet-5-6"
        "claude-opus-5-6"
        "claude-haiku-5-5"
      ]
      (_: {
        inherit effortLevel;
      });
  alwaysThinkingEnabled = false;
  theme = "dark-daltonized";
  editorMode = "vim";

  # ── Attribution — no Co-Authored-By / PII. Empty strings hide attribution;
  # sessionUrl=false omits the Claude-Session trailer. ──
  attribution = {
    commit = "";
    pr = "";
    sessionUrl = false;
  };

  # ── Git workflow — konductor owns commit/PR conventions via the practitioner
  # git-commit skill, so suppress Claude's built-in git instructions snapshot. ──
  includeGitInstructions = false;

  # ── Project MCP servers — auto-approve a trusted repository's own .mcp.json
  # servers; per-server per-machine approval prompts defeat the hermetic
  # harness. The konductor plugin's servers (deepwiki, nixos, atuin, tuios) are
  # plugin-scoped and load through --plugin-dir, not through this key. ──
  enableAllProjectMcpServers = true;

  # ── Compaction window — 1M tokens for every model. Unset, Claude Code's
  # `auto` window is 400K on the native-1M models (Opus 5.5, Sonnet 5, Fable 5),
  # so a session compacts near 367K. The window is capped at each model's
  # context window: claude-haiku-4-5 stays at 200K. A modelSettings.<model>
  # entry in the same file overrides this key for that model; --autocompact and
  # /autocompact override it for one session. ──
  autoCompactWindow = 1000000;

  # ── Idle compaction — off. It rewrites the conversation while the terminal is
  # unfocused, which compacts below autoCompactWindow and invalidates the prompt
  # cache on return. /compact remains available. ──
  idleCompaction = false;

  # ── Checkpointing — disabled. /rewind snapshots add write overhead on every
  # file edit. The git history is the checkpoint mechanism for konductor work. ──
  fileCheckpointingEnabled = false;

  # ── Spell checking — aspell (with the en dictionary) ships beside the wrapped
  # claude in src/packages/ai.nix, so every surface that has claude has the
  # checker. Pinned by name: Claude Code does not fall back from a named checker. ──
  spellcheck = {
    enabled = true;
    checker = "aspell";
  };

  # NOTE: outputStyle is intentionally UNSET (opt-in via /output-style).

  # NOTE: `env` is intentionally UNSET. Claude Code applies settings `env` over
  # the process environment, so a value here would override the caller's shell.
  # Konductor's environment defaults are launch defaults in env.nix, which the
  # caller's environment overrides; a consumer forces a value with
  # konductor.claude-code.settings.env.

  # ── Statusline — absolute store path, hermetic. ──
  statusLine = {
    type = "command";
    command = "${statusline}/bin/claude-statusline";
  };

  # ── Atuin agent-command capture and Rex context (user tier, so they apply
  # in every repo). ──
  hooks = {
    PreToolUse = atuinHook ++ rtkHook;
    PostToolUse = atuinHook ++ rtkPostHook;
    PostToolUseFailure = atuinHook;
    SessionStart = rexHook "session-start --agent claude --feature-session-naming=false";
    UserPromptSubmit = rexHook "prompt-submit --agent claude";
  };

  # ── Permissions (security surface, defined in permissions.nix) ──
  permissions = import ./permissions.nix;

  # ── Official LSP marketplace plugins (code intelligence). These toggle
  # Anthropic's pre-built LSP plugins; the language-server binaries are provided
  # by ide.nix / languages.nix. Konductor's OWN plugins load via --plugin-dir
  # and are not listed here. ──
  enabledPlugins = {
    "pyright-lsp@claude-plugins-official" = true;
    "typescript-lsp@claude-plugins-official" = true;
    "gopls-lsp@claude-plugins-official" = true;
    "rust-analyzer-lsp@claude-plugins-official" = true;
  };
}

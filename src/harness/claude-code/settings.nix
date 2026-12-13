# src/harness/claude-code/settings.nix
# Konductor's shipped settings.json content (a plain attrset; serialized to a
# derivation by formats.json in default.nix — never builtins.toJSON).
#
# This is USER-TIER settings only. Capability content (skills, agents, hooks,
# MCP server definitions) is delivered by the konductor plugins via --plugin-dir,
# NOT through settings.json. settings.json carries model/behavior, permissions,
# the statusline pointer, and enabledPlugins (official LSP marketplace plugins).
#
# Consumers override via the konductor.claude-code.settings module option
# (home-manager, nix-darwin, NixOS), merged with lib.recursiveUpdate in
# src/config/default.nix, or via .extend on config.claude-code. `statusline`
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
  # Default: Opus 5.5 (always 1M context, no suffix needed). Opus 5.5 is
  # always-adaptive at the model level — CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING
  # is a no-op on it, same as Fable 5 and Sonnet 5. The harness ships the
  # preference where it can hold (Opus 4.6 via the `opus` alias below) but
  # defaults to the strongest available model. `model` is read once at session
  # start; use /model to switch mid-session.
  model = "claude-opus-5-5";

  # ── Explicit model roster — one pinned ID per family, no implicit aliases. ──
  # availableModels restricts the /model picker to exactly these. It is user-tier
  # here, so it filters the picker but does not constrain the Default option
  # (enforceAvailableModels is managed-settings-only and not shippable from this
  # harness). The ANTHROPIC_DEFAULT_*_MODEL env vars below pin what each alias
  # resolves to so `opus`/`sonnet`/`haiku`/`fable` land on these exact IDs.
  #
  # 1M context: applied where the model supports it AND is not already always-1M.
  #   - claude-opus-5-5      → always 1M; no suffix needed
  #   - claude-opus-4-6[1m]  → 1M forced via suffix
  #   - claude-sonnet-5      → always 1M on the API; suffix is neither needed nor accepted
  #   - claude-fable-5       → always 1M; no suffix
  #   - claude-haiku-4-5     → 200k only, no 1M variant; no suffix
  availableModels = [
    "claude-fable-5"
    "claude-sonnet-5"
    "claude-opus-5-5"
    "claude-opus-4-6"
    "claude-haiku-4-5"
  ];

  effortLevel = "low";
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

  # ── Project MCP servers — auto-approve .mcp.json servers in trusted repos.
  # Konductor repos ship .mcp.json (deepwiki, nixos, github, gitea, kubernetes);
  # per-server per-machine approval prompts defeat the hermetic harness. ──
  enableAllProjectMcpServers = true;

  # ── Compaction — manual only. Idle compaction rewrites the conversation while
  # the terminal is unfocused, invalidating the prompt cache on return. Disable
  # it so the cache stays warm across focus switches. /compact remains available. ──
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

  # rtk kill switches (recall store, telemetry, missing-hook warning) for
  # Bash commands Claude runs; rtk reads them from its process environment.
  env = lib.recursiveUpdate (lib.optionalAttrs (rtk != null) rtk.env) {
    COLORTERM = "truecolor";

    # ── Pin alias → model-ID resolution explicitly (no implicit "latest"). ──
    # Each family alias resolves to exactly the ID in the roster above, with 1M
    # asserted where the model supports it and isn't already always-1M.
    ANTHROPIC_DEFAULT_FABLE_MODEL = "claude-fable-5";
    ANTHROPIC_DEFAULT_SONNET_MODEL = "claude-sonnet-5";
    ANTHROPIC_DEFAULT_OPUS_MODEL = "claude-opus-4-6[1m]";
    ANTHROPIC_DEFAULT_HAIKU_MODEL = "claude-haiku-4-5";

    # ── Never adaptive thinking (where enforceable). ──
    # Reverts Opus 4.6 / Sonnet 4.6 to the fixed thinking budget instead of
    # adaptive reasoning. No-op on Opus 5.5 / Fable 5 / Sonnet 5, which are
    # always-adaptive at the model level. The harness ships the preference for
    # sessions that select Opus 4.6 via the `opus` alias.
    CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING = "1";
  };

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

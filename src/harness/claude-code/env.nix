# src/harness/claude-code/env.nix
# Konductor's launch-environment defaults for the wrapped `claude`.
#
# The wrapper exports each variable only when the caller's environment does
# not already define it, so a shell export, .envrc or home.sessionVariables
# value wins. That is the reverse of settings.json `env`, which Claude Code
# applies over the process environment: use konductor.claude-code.settings.env
# to force a value, and this set (konductor.claude-code.environment) for a
# default. Variables Claude Code reads only at launch (CLAUDE_CODE_RESTRICTED,
# CLAUDE_CODE_PROJECT_DIR_NAME, …) work here and not in settings `env`.
#
# A null value drops the variable. Values enter the Nix store: no credentials.
#
# Deliberately absent:
#   CLAUDE_CODE_AUTO_COMPACT_WINDOW  outranks --autocompact; the window is the
#                                    settings key autoCompactWindow
#   CLAUDE_CODE_DISABLE_1M_CONTEXT   pins every model to 200K

{
  lib,
  rtk ? null,
}:

# rtk kill switches (recall store, telemetry, missing-hook warning) for Bash
# commands Claude runs; rtk reads them from the environment it inherits.
lib.recursiveUpdate (lib.optionalAttrs (rtk != null) rtk.env) {
  COLORTERM = "truecolor";

  # ── Pin alias → model-ID resolution explicitly (no implicit "latest"). ──
  # Each family alias resolves to exactly the ID in settings.nix's roster, with
  # 1M asserted where the model supports it and isn't already always-1M.
  ANTHROPIC_DEFAULT_FABLE_MODEL = "claude-fable-5-2";
  ANTHROPIC_DEFAULT_SONNET_MODEL = "claude-sonnet-5-6";
  ANTHROPIC_DEFAULT_OPUS_MODEL = "claude-opus-4-6[1m]";
  ANTHROPIC_DEFAULT_HAIKU_MODEL = "claude-haiku-5-5";

  # ── Never adaptive thinking (where enforceable). ──
  # Reverts Opus 4.6 / Sonnet 4.6 to the fixed thinking budget instead of
  # adaptive reasoning. No-op on the 5.x models (Opus 5.6, Fable 5.2,
  # Sonnet 5.6, Haiku 5.5 among them), which are adaptive at the model level.
  # The harness ships the preference for sessions that select Opus 4.6 via the
  # `opus` alias.
  CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING = "1";
}

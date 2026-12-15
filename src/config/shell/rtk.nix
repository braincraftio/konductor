# src/config/shell/rtk.nix
# rtk (Rust Token Killer): rewrites agent shell commands to `rtk <cmd>` so the
# agent reads condensed output. Opt-in; Atuin remains the system of record for
# commands and full output.
#
# Edition: default Apache-2.0 only (no BUSL rtk-engine): command rewriting and
# built-in filters; no pipelines, PostToolUse compression, proxy, or model
# routing. posthook = true requires an engine build and rewrites tool output
# the agent reads (Atuin output capture keeps the raw Bash output).
#
# Delivery:
#   configFile    → ~/.config/rtk/config.toml via home-manager (mkHomeFiles).
#     rtk reads config only from dirs::config_dir()/rtk/config.toml; there is
#     no path override variable.
#   pipelineFile  → ~/.config/rtk/pipeline.toml when posthook is set.
#   env           → kill switches for surfaces without a managed home
#     (devshells, CI, harness wrappers). These match the config defaults.
#
# Defaults (distributable, Atuin-first):
#   retriever.mode = "disabled"  Atuin output capture holds the full output
#   telemetry.enabled = false    no network calls
#   display.pro_hint = false     no upsell line in `rtk gain`
#   hooks.suppress_hook_warning  hooks are rendered by konductor, not `rtk init`
#   tracking kept on             `rtk gain` still reports savings

{
  pkgs,
  lib,
  settings ? { },
  package ? null,
  # konductor.rtk.posthook.enable: PostToolUse output compression through the
  # rtk-engine `rtk:posthook` pipeline. Requires an engine build.
  posthook ? false,
}:

let
  tomlFmt = pkgs.formats.toml { };

  # The locked nixpkgs fork builds rtk without the BUSL-1.1 engine by default
  # (withEngine ? false); pkgs.rtk.override { withEngine = true; } is the
  # unfree engine build.
  defaultPackage = pkgs.rtk;

  finalPackage = if package == null then defaultPackage else package;

  # ~/.config/rtk/pipeline.toml (user scope, first in rtk's load order;
  # pipelines/*.toml and project .rtk/ files still layer on top).
  pipelineFile = tomlFmt.generate "rtk-pipeline.toml" { pipeline.extends = "rtk:posthook"; };

  # The tools rtk composes for the rtk:posthook subjects (rtk 1.3.0
  # src/hooks/constants.rs claude_matcher: Bash|Read|Grep|Glob|WebFetch|WebSearch),
  # anchored so a tool whose name contains one of these is not matched.
  postMatcher = "^(Bash|Read|Grep|Glob|WebFetch|WebSearch)$";

  baseSettings = {
    tracking.enabled = true;
    retriever.mode = "disabled";
    telemetry.enabled = false;
    display.pro_hint = false;
    hooks.suppress_hook_warning = true;
  };

  finalSettings = lib.recursiveUpdate baseSettings settings;
  configFile = tomlFmt.generate "rtk-config.toml" finalSettings;
in
{
  package =
    lib.throwIf (posthook && (finalPackage.buildNoDefaultFeatures or false))
      "konductor.rtk.posthook.enable requires an rtk build with the engine feature (konductor.rtk.package = pkgs.rtk.override { withEngine = true; }, which is unfree)"
      finalPackage;
  settings = finalSettings;
  inherit
    configFile
    posthook
    pipelineFile
    postMatcher
    ;

  env = {
    RTK_RECALL = "0";
    RTK_TELEMETRY_DISABLED = "1";
    RTK_SUPPRESS_HOOK_WARNING = "1";
  };
}

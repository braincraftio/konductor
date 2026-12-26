{
  pkgs,
  lib,
  formatters,
  linters,
  languages,
  # konductor.claude-code module options: settings and environment merge per
  # leaf over the harness defaults, flags append, a non-null package replaces
  # the pinned Claude Code.
  claudeCode ? { },
  opencodeSettings ? { },
  opencodeCliSettings ? { },
  opencodeEnvironment ? { },
  opencodePackage ? pkgs.opencode,
  # src/config/shell/rtk.nix result when konductor.rtk.enable, else null.
  rtk ? null,
  # One atuin for shells, hooks, MCP, and the OpenCode plugin: hook writers and
  # the history database must agree on schema version (konductor.atuin.package).
  atuin ? pkgs.atuin,
  # src/config/tree package; the tree skills render its --help verbatim.
  tree,
}:
let
  skill = import ./skill { inherit pkgs lib tree; };
in
{
  inherit skill;
  claude-code =
    (import ./claude-code {
      inherit
        pkgs
        lib
        skill
        atuin
        rtk
        ;
    }).extend
      (
        _final: prev: {
          settings = lib.recursiveUpdate prev.settings (claudeCode.settings or { });
          env = lib.recursiveUpdate prev.env (claudeCode.environment or { });
          flags = prev.flags ++ (claudeCode.flags or [ ]);
          claudePackage =
            if (claudeCode.package or null) != null then claudeCode.package else prev.claudePackage;
        }
      );
  opencode =
    (import ./opencode {
      package = opencodePackage;
      inherit
        pkgs
        lib
        skill
        atuin
        rtk
        formatters
        linters
        languages
        ;
    }).extend
      (
        _final: prev: {
          config = lib.recursiveUpdate prev.config opencodeSettings;
          tui = lib.recursiveUpdate prev.tui opencodeCliSettings;
          env = lib.recursiveUpdate prev.env opencodeEnvironment;
        }
      );
}

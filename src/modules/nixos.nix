# src/modules/nixos.nix
# NixOS module implementation
#
# Usage in consumer flake.nix:
#   modules = [
#     konductor.nixosModules.default
#     { konductor.enable = true; }
#   ];
#   specialArgs = { inherit (inputs) konductor; };
#
# The konductor flake input is passed via specialArgs to provide
# access to catppuccin theme sources (same pattern as devshells + qcow2).

{
  config,
  pkgs,
  lib,
  konductor,
  ...
}:

let
  common = import ./common.nix { inherit lib; };
  cfg = config.konductor;
  versions = import ../lib/versions.nix;

  # Catppuccin theme sources from catppuccin/nix flake
  # Same pattern as src/devshells/default.nix:34 and src/qcow2/default.nix:36
  catppuccinSources = konductor.inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.konductor = lib.recursiveUpdate (common.mkOptions { inherit pkgs; }) {
    claude-code.managedSettings = common.mkManagedSettingsOption { inherit pkgs; };
  };

  config = lib.mkIf cfg.enable {
    environment = {
      # A copied file (mode set), not a store symlink: Claude Code warns on a
      # managed-settings path that resolves outside /etc/claude-code.
      etc = lib.mkIf (cfg.claude-code.managedSettings != { }) {
        "claude-code/managed-settings.d/10-konductor.json" = {
          source =
            (pkgs.formats.json { }).generate "konductor-managed-settings.json"
              cfg.claude-code.managedSettings;
          mode = "0444";
        };
      };

      systemPackages = common.mkPackages {
        inherit
          pkgs
          lib
          versions
          catppuccinSources
          ;
        claudeCode = common.mkClaudeCode cfg.claude-code;
        opencodeSettings = cfg.opencode.settings;
        opencodeCliSettings = cfg.opencode.cli;
        opencodeEnvironment = cfg.opencode.environment;
        opencodePackage = cfg.opencode.package;
        rtkEnable = cfg.rtk.enable;
        rtkSettings = cfg.rtk.settings;
        rtkPackage = cfg.rtk.package;
        rtkPosthook = cfg.rtk.posthook.enable;
        atuinSettings = common.mkAtuinSettings cfg.atuin;
        atuinPackage = cfg.atuin.package;
      };
      variables = common.mkEnv;
    };
  };
}

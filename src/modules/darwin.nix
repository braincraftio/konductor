# src/modules/darwin.nix
# nix-darwin module implementation
#
# Usage in consumer flake.nix:
#   modules = [
#     konductor.darwinModules.default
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

  managedSettingsFile =
    (pkgs.formats.json { }).generate "konductor-managed-settings.json"
      cfg.claude-code.managedSettings;
  install = lib.getExe' pkgs.coreutils "install";
  rm = lib.getExe' pkgs.coreutils "rm";
in
{
  options.konductor = lib.recursiveUpdate (common.mkOptions { inherit pkgs; }) {
    claude-code.managedSettings = common.mkManagedSettingsOption { inherit pkgs; };
  };

  config = lib.mkIf cfg.enable {
    # Claude Code reads macOS managed settings from /Library, outside
    # environment.etc. Installed as a copy on activation; an emptied option
    # removes the file.
    system.activationScripts.postActivation.text =
      if cfg.claude-code.managedSettings != { } then
        ''
          ${install} -d -m 0755 "/Library/Application Support/ClaudeCode/managed-settings.d"
          ${install} -m 0444 ${managedSettingsFile} "/Library/Application Support/ClaudeCode/managed-settings.d/10-konductor.json"
        ''
      else
        ''
          ${rm} -f "/Library/Application Support/ClaudeCode/managed-settings.d/10-konductor.json"
        '';

    environment.systemPackages = common.mkPackages {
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
    environment.variables = common.mkEnv // {
      SSL_CERT_FILE = "/etc/ssl/cert.pem";
      NIX_SSL_CERT_FILE = "/etc/ssl/cert.pem";
    };
  };
}

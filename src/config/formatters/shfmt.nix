# src/config/formatters/shfmt.nix
# Project EditorConfig properties override the user's shfmt fallback config.
# Seed the packaged fallback only when the user has not supplied one.

{ pkgs }:

let
  inherit (pkgs) lib;

  settings = {
    indent = 4;
    caseIndent = true;
    spaceRedirects = true;
    binaryNextLine = true;
  };

  editorconfig = ''
    [[shell]]
    indent_style = space
    indent_size = ${toString settings.indent}
    switch_case_indent = ${lib.boolToString settings.caseIndent}
    space_redirects = ${lib.boolToString settings.spaceRedirects}
    binary_next_line = ${lib.boolToString settings.binaryNextLine}
  '';

  configFile = pkgs.writeText "shfmt-editorconfig" editorconfig;

  unwrapped = pkgs.shfmt.overrideAttrs (
    finalAttrs: _previousAttrs: {
      version = "3.15.0";
      src = pkgs.fetchFromGitHub {
        owner = "mvdan";
        repo = "sh";
        rev = "v${finalAttrs.version}";
        hash = "sha256-MQthzEJmsdzv3zfUR5CqG800uwvw0Ihvpnoeoq1eJw4=";
      };
      vendorHash = "sha256-ST6qziylJMlZml+Hv6sJSOZIqtYXEHKJcKih/SDJvB4=";
    }
  );
in
{
  package = pkgs.writeShellApplication {
    name = "shfmt";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
        config_dir="''${HOME:?HOME must be set}/Library/Application Support"
      ''}
      ${lib.optionalString (!pkgs.stdenv.hostPlatform.isDarwin) ''
        config_dir="''${XDG_CONFIG_HOME:-''${HOME:?HOME must be set}/.config}"
      ''}
      config_file="$config_dir/shfmt/editorconfig"
      if [[ ! -e "$config_file" && ! -L "$config_file" ]]; then
        mkdir -p "$config_dir/shfmt"
        ln -s ${configFile} "$config_file" || [[ -e "$config_file" || -L "$config_file" ]]
      fi
      exec ${lib.getExe unwrapped} --apply-ignore "$@"
    '';
  };

  inherit
    unwrapped
    configFile
    settings
    editorconfig
    ;

  meta = {
    description = "Shell script formatter with project EditorConfig support and user-overridable defaults";
    configurable = true;
  };
}

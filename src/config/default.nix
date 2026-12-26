# src/config/default.nix
# Aggregates all wrapped tools

{
  pkgs,
  lib,
  versions,
  catppuccinSources ? null,
  # Module options konductor.claude-code.{package,settings,environment,flags};
  # src/harness/default.nix applies each to its harness attribute.
  claudeCode ? { },
  opencodeSettings ? { },
  opencodeCliSettings ? { },
  opencodeEnvironment ? { },
  opencodePackage ? pkgs.opencode,
  # Module options konductor.rtk.{enable,package,settings,posthook.enable}.
  rtkEnable ? false,
  rtkSettings ? { },
  rtkPackage ? null,
  rtkPosthook ? false,
  # Module options konductor.atuin.{package,settings}.
  atuinSettings ? { },
  atuinPackage ? pkgs.atuin,
  ...
}:

let
  atuin = import ./shell/atuin.nix {
    inherit pkgs lib;
    settings = atuinSettings;
    package = atuinPackage;
  };

  # Import languages to get pythonEnv for pyright wrapper.
  # languages.nix depends only on pkgs and versions (no circular dependency).
  languages = import ../packages/languages.nix { inherit pkgs versions lib; };

  # Repository renderer; the harness skill catalog renders its --help into
  # the tree skills, so both read the same build.
  tree = import ./tree {
    inherit pkgs lib;
    inherit (languages) rustToolchain;
  };

  rtk = import ./shell/rtk.nix {
    inherit pkgs lib;
    settings = rtkSettings;
    package = rtkPackage;
    posthook = rtkPosthook;
  };

  harness = import ../harness {
    inherit formatters linters languages;
    rtk = if rtkEnable then rtk else null;
    atuin = atuin.package;
    tree = tree.package;
    inherit
      pkgs
      lib
      claudeCode
      opencodeSettings
      opencodeCliSettings
      opencodeEnvironment
      opencodePackage
      ;
  };

  # ===========================================================================
  # Linters
  # ===========================================================================
  linters = rec {
    shellcheck = import ./linters/shellcheck { inherit pkgs; };
    ruff = import ./linters/ruff { inherit pkgs; };
    yamllint = import ./linters/yamllint { inherit pkgs; };
    hadolint = import ./linters/hadolint { inherit pkgs; };
    golangci-lint = import ./linters/golangci-lint { inherit pkgs; };
    mypy = import ./linters/mypy {
      inherit pkgs versions;
      inherit (languages) pythonEnv;
    };
    bandit = import ./linters/bandit { inherit pkgs versions; };
    markdownlint = import ./linters/markdownlint { inherit pkgs; };
    lychee = import ./linters/lychee { inherit pkgs; };
    commitlint = import ./linters/commitlint { inherit pkgs; };
    stylelint = import ./linters/stylelint { inherit pkgs versions; };
    htmlhint = import ./linters/htmlhint { inherit pkgs; };
    deadnix = import ./linters/deadnix { inherit pkgs; };
    statix = import ./linters/statix { inherit pkgs; };
    cspell = import ./linters/cspell { inherit pkgs; };
    actionlint = import ./linters/actionlint {
      inherit pkgs versions;
      shellcheck = shellcheck.package;
    };
    pyright = import ./linters/pyright {
      inherit pkgs;
      inherit (languages) pythonEnv;
    };
  };

  # ===========================================================================
  # Formatters
  # ===========================================================================
  formatters = rec {
    prettier = import ./formatters/prettier { inherit pkgs versions; };
    shfmt = import ./formatters/shfmt.nix { inherit pkgs; };
    taplo = import ./formatters/taplo { inherit pkgs lib versions; };
    biome = import ./formatters/biome { inherit pkgs; };
    nixfmt = import ./formatters/nixfmt.nix { inherit pkgs; };
    # Single formatting entrypoint (flake `formatter`, checks.treefmt, hooks)
    treefmt = import ./formatters/treefmt.nix {
      inherit pkgs;
      formatters = {
        inherit
          prettier
          shfmt
          taplo
          biome
          nixfmt
          ;
        inherit (linters) ruff;
        inherit (languages) rustToolchain;
      };
    };
  };
in
{
  # ===========================================================================
  # Shell Configuration
  # ===========================================================================
  shell = {
    bash = import ./shell/bash.nix { inherit pkgs lib versions; };
    starship = import ./shell/starship.nix { inherit pkgs; };
    git = import ./shell/git.nix { inherit pkgs lib; };
    ssh = import ./shell/ssh.nix { inherit pkgs; };
    inherit atuin rtk;
  };
  rtkEnabled = rtkEnable;

  # ===========================================================================
  # CLI Tools Configuration
  # ===========================================================================
  inherit tree;

  # ===========================================================================
  # AI Tools Configuration
  # ===========================================================================
  inherit harness;
  inherit (harness) opencode;

  # Claude Code harness — wrapped CLI + user-tier config + two plugins.
  # Exposes .package (the wrapped `claude`), .configDirDrv, .devshellHook,
  # .konductorPlugin, .practitionerPlugin, and .extend (lib.makeExtensible).
  # Every derived derivation reads final.{settings,env,flags,claudePackage},
  # so it rebuilds from the merged values.
  inherit (harness) claude-code;

  # ===========================================================================
  # System Info Tools
  # ===========================================================================
  fastfetch = import ./fastfetch { inherit pkgs; };

  # ===========================================================================
  # Linters
  # ===========================================================================
  inherit linters formatters;
}
# k9s with Catppuccin Frappe theme (requires catppuccin/nix flake)
// lib.optionalAttrs (catppuccinSources != null) {
  k9s = import ./k9s { inherit pkgs catppuccinSources; };
  btop = import ./btop { inherit pkgs catppuccinSources; };
}

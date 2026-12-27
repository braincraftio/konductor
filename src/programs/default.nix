# src/programs/default.nix
# Aggregates program exports
#
# Programs:
#   helix       - Helix editor on steelix with Konductor languages and settings
#   tuios       - Terminal multiplexer, Catppuccin Frappé, tmux-preset keys
#   forgejo     - Git forge tooling for the server, runner and cli
#   rex         - Rex terminal multiplexer and session server, vendor flake
#
# config is src/config with the wrapped formatters, linters and language
# servers that Helix runs. languages is src/packages/languages.nix as the
# caller's src/packages composes it, so a consumer's extraPythonPackages reach
# pyright. rex takes the rex-hx build from helix, so the Rex-side Lua and the
# Helix-side cog come from one derivation.

{
  pkgs,
  lib,
  inputs,
  config,
  languages,
}:

let
  helix = import ./helix {
    inherit
      pkgs
      lib
      config
      languages
      ;
    catppuccinSources = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};
    helixPluginsSrc = inputs.helix-plugins;
    rexHxSrc = inputs.rex-hx;
  };
in
{
  inherit helix;
  tuios = import ./tuios {
    inherit pkgs lib config;
    tuiosLib = inputs.tuios.lib;
  };
  forgejo = import ./forgejo { inherit pkgs lib inputs; };
  rex = import ./rex {
    inherit pkgs lib;
    inherit (helix.package.plugins) rexHx;
  };
}

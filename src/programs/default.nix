# src/programs/default.nix
# Aggregates program exports
#
# Programs:
#   neovim      - NixVim-configured editor
#   tuios       - Terminal multiplexer, Catppuccin Frappé, tmux-preset keys
#   forgejo     - Git forge tooling (server, runner, cli)
#   ttyd        - Web terminal with Catppuccin Frappé theme
#   ghostty-web - Browser-accessible terminal (experimental, requires feature flag)

{
  pkgs,
  lib,
  inputs,
}:

{
  neovim = import ./neovim { inherit pkgs lib inputs; };
  tuios = import ./tuios { inherit pkgs lib; };
  forgejo = import ./forgejo { inherit pkgs lib inputs; };
  ttyd = import ./ttyd { inherit pkgs lib; };
  ghostty-web = import ./ghostty-web { inherit pkgs lib; };
}

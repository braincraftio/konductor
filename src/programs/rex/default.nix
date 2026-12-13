# src/programs/rex/default.nix
# Rex, Superlogical's terminal multiplexer and session server.
# pkgs.superlogical-rex (src/overlays/rex.nix) is the vendor release with
# generated shell completions. Konductor consumes the vendor package and
# modules unchanged.
#
# Every rex command starts a personal server when none runs (--autostart,
# default true). The VM keeps one running per account with the unit the
# vendor's home-manager module defines. The Konductor home-manager module
# drives that module through the opt-in konductor.rex options.
#
# Rex claims the xterm-rex terminal type only when it finds that terminfo
# entry. The shell hook puts the package's terminfo directory ahead of the
# user's TERMINFO_DIRS. A trailing empty element keeps the system defaults
# when TERMINFO_DIRS was unset.

{ pkgs }:

let
  package = pkgs.superlogical-rex;
in
{
  inherit package;
  packages = [ package ];
  shellHook = ''
    export TERMINFO_DIRS="${package}/share/terminfo:''${TERMINFO_DIRS:-}"
  '';
  env = { };
}

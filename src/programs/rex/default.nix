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
#
# Configuration layering. The server reads --config, else REX_CONFIG, else
# rex/init.lua in the account's config directory (rex server start --help,
# rex config --help). Konductor never writes the account's init.lua.
# mkInit renders a store file for REX_CONFIG that runs, in order:
#   1. rex-hx.lua's setup(settings) from the same rex-hx build as the Helix
#      cog, when helix is true, so Rex passes Ctrl-h/j/k/l to a Helix pane
#      and moves Rex focus from every other pane
#   2. the account's own $XDG_CONFIG_HOME/rex/init.lua (~/.config/rex when
#      XDG_CONFIG_HOME is unset) when it exists
# A later rex.bind stacks over an earlier one and rex.unbind removes it, so
# the account's file overrides anything Konductor binds. The units Konductor
# writes (VM, home-manager server) set REX_CONFIG; a REX_CONFIG the account
# sets itself replaces it. Only the personal socket autostarts a server, and
# a running server keeps the file it started with until `rex config reload`,
# so the devshell exports nothing. configPackage installs the default file
# at share/konductor/rex/init.lua, a profile path an account can name in its
# own REX_CONFIG.

{
  pkgs,
  lib,
  rexHx,
}:

let
  package = pkgs.superlogical-rex;

  mkInit =
    {
      helix ? true,
      settings ? { },
    }:
    pkgs.writeText "konductor-rex-init.lua" (
      ''
        -- Konductor Rex configuration (src/programs/rex/default.nix).
      ''
      + lib.optionalString helix ''
        -- rex-hx: Ctrl-h/j/k/l pass to a Helix pane and move Rex focus elsewhere.
        dofile("${rexHx}/${rexHx.luaModule}").setup(${lib.generators.toLua { } settings})
      ''
      + ''
        -- The account's own configuration runs last and overrides the above.
        local config_home = os.getenv("XDG_CONFIG_HOME")
        if config_home == nil or config_home == "" then
          config_home = os.getenv("HOME") .. "/.config"
        end
        local account_init = config_home .. "/rex/init.lua"
        local file = io.open(account_init, "r")
        if file then
          file:close()
          dofile(account_init)
        end
      ''
    );

  init = mkInit { };

  configPackage = pkgs.runCommand "konductor-rex-config" { } ''
    install -Dm 644 ${init} $out/share/konductor/rex/init.lua
  '';
in
{
  inherit
    package
    mkInit
    init
    configPackage
    ;
  packages = [
    package
    configPackage
  ];
  shellHook = ''
    export TERMINFO_DIRS="${package}/share/terminfo:''${TERMINFO_DIRS:-}"
  '';
  env = { };
}

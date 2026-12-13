# src/programs/rex/default.nix
# Rex, Superlogical's terminal multiplexer and session server, from the
# vendor's flake. The flake packages the released binary for x86_64-linux,
# aarch64-linux and aarch64-darwin, and patches it to run from the Nix store.
# Konductor consumes the vendor package and modules unchanged.
#
# The release ships no shell completions. `rex completion bash|zsh|fish`
# prints them without a server, so the build generates each one into the
# layout bash-completion, zsh and fish search under share/.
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

{ pkgs, rex }:

let
  vendor = rex.packages.${pkgs.stdenv.hostPlatform.system}.rex;

  completions = pkgs.runCommand "rex-completions-${vendor.version}" { } ''
    export HOME="$TMPDIR"
    install -d $out/share/bash-completion/completions \
      $out/share/zsh/site-functions $out/share/fish/vendor_completions.d
    ${pkgs.lib.getExe vendor} completion bash > $out/share/bash-completion/completions/rex
    ${pkgs.lib.getExe vendor} completion zsh > $out/share/zsh/site-functions/_rex
    ${pkgs.lib.getExe vendor} completion fish > $out/share/fish/vendor_completions.d/rex.fish
    test -s $out/share/bash-completion/completions/rex
    test -s $out/share/zsh/site-functions/_rex
    test -s $out/share/fish/vendor_completions.d/rex.fish
  '';

  package = pkgs.symlinkJoin {
    pname = "konductor-rex";
    inherit (vendor) version;
    paths = [
      vendor
      completions
    ];
    passthru = { inherit vendor completions; };
    inherit (vendor) meta;
  };
in
{
  inherit package;
  packages = [ package ];
  shellHook = ''
    export TERMINFO_DIRS="${package}/share/terminfo:''${TERMINFO_DIRS:-}"
  '';
  env = { };
}

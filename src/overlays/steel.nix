# src/overlays/steel.nix
# Steel interpreter held at 0.8.2. buildHelixPlugin runs Steel tests with
# pkgs.steel (rex-hx sets doSteelCheck), so every system builds it.
#
# Why: nixpkgs steel 0.8.3 (f9a9dad2bcb0, "steel: 0.8.2 -> 0.8.3") segfaults
# on aarch64-linux when its postInstall runs `$out/bin/steel install.scm`.
# Hydra fails nixpkgs:unstable:steel.aarch64-linux on 0.8.3 at every
# evaluation since 2026-10-30 (latest build 357158722, the same derivation
# f8yy018jx9vf0yhvac71rvwf2nmw0rwb-steel-0.8.3 and the same segfault), and
# succeeded on 0.8.2 through 2026-10-21. x86_64-linux and aarch64-darwin
# build 0.8.3; the pin applies to every system so one Steel runs the plugin
# tests everywhere.
#
# The pin overrides only version, source hash and cargo vendor hash, the
# three values the 0.8.3 bump changed; buildRustPackage derives cargoDeps
# from finalAttrs.{src,version,cargoHash}. Everything else is nixpkgs'.
#
# Removal, once Hydra's nixpkgs:unstable:steel.aarch64-linux succeeds on a
# release above 0.8.2 that the locked nixpkgs carries:
#   delete this file, its entry in src/overlays/default.nix and the steel
#   record in src/lib/versions.nix in one change.

let
  versions = import ../lib/versions.nix;
  inherit (versions) steel;
in

_final: prev: {
  steel = prev.steel.overrideAttrs {
    inherit (steel) version cargoHash;

    src = prev.fetchFromGitHub {
      owner = "mattwparas";
      repo = "steel";
      tag = "v${steel.version}";
      inherit (steel) hash;
    };
  };
}

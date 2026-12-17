# src/overlays/steel.nix
# Steel interpreter on aarch64-linux from the nixpkgs-steel input, the last
# nixpkgs revision whose aarch64-linux steel Hydra built. buildHelixPlugin
# runs Steel tests with pkgs.steel (rex-hx sets doSteelCheck), so every
# system needs it.
#
# Why: nixpkgs steel 0.8.3 (f9a9dad2bcb0, "steel: 0.8.2 -> 0.8.3") segfaults
# on aarch64-linux when its postInstall runs `$out/bin/steel install.scm`.
# Hydra fails nixpkgs:unstable:steel.aarch64-linux on 0.8.3 at every
# evaluation since 2026-10-30 (latest build 357158722, the same derivation
# f8yy018jx9vf0yhvac71rvwf2nmw0rwb-steel-0.8.3 and the same segfault).
#
# nixpkgs-steel is 885ba4d038f10c3d17d7a92e8c3cc185b99c9158, the revision
# of Hydra eval 1830850, whose build 350300721 produced
# /nix/store/kca2p9iqfg1fyla20i0x8l8l09m18qql-steel-0.8.2 for aarch64-linux.
# Importing that revision unmodified evaluates to that store path, so it
# substitutes from cache.nixos.org and nothing is compiled. Rebuilding the
# 0.8.2 source against the locked nixpkgs would give a store path no cache
# holds.
#
# Other systems keep the locked nixpkgs' steel: its derivation is
# upstream's, and cache.nixos.org serves 0.8.3 for x86_64-linux and
# aarch64-darwin.
#
# Removal, once Hydra's nixpkgs:unstable:steel.aarch64-linux succeeds on a
# release the locked nixpkgs carries: delete this file, its entry in
# src/overlays/default.nix, and the nixpkgs-steel input in flake.nix (and
# its argument to src/overlays) in one change.

{ nixpkgs-steel }:

_final: prev:
prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "aarch64-linux") {
  inherit
    (import nixpkgs-steel {
      inherit (prev.stdenv.hostPlatform) system;
    })
    steel
    ;
}

# src/overlays/atuin.nix
# Transitional atuin 18.24.5 pin. Konductor consumes atuin from nixpkgs;
# this overlay exists only until the locked nixpkgs input ships >= 18.24.5.
# Do not bump it. A newer atuin arrives through a nixpkgs lock update.
#
# Why it still exists: 18.24.5 is deployed, and it changes SQLite migrations
# in atuin-client and atuin-octavo. The nixpkgs-unstable base of the locked
# fork ships 18.24.4, which must not open a database that 18.24.5 migrated.
# nixpkgs master and nixpkgs-unstable carry 18.24.8; the pin ends when the
# fork is rebased onto a base that ships >= 18.24.5.
#
# Hydra built this exact derivation for aarch64-darwin and x86_64-linux: the
# 18.24.5 outputs substitute from cache.nixos.org there, so consumers do not
# compile them. aarch64-linux has no cache.nixos.org output and builds locally.
#
# The pin overrides only version, source and the cargo vendor hash of the
# nixpkgs derivation (buildRustPackage derives cargoDeps from
# finalAttrs.{src,version,cargoHash}). Everything else is nixpkgs': its Rust
# toolchain, build and check inputs, the maintained checkFlags skip list, the
# ATUIN_E2E_BASH wrapper that sets NOSYSBASHRC (unsandboxed darwin builds
# otherwise source the host /etc/bashrc, whose nix-darwin PATH reset hides
# the atuin under test), and __darwinAllowLocalNetworking (the e2e sync
# server binds 127.0.0.1 inside the darwin sandbox).
#
# Removal, once this prints >= 18.24.5 (this overlay does not affect it):
#   nix eval --raw --impure --expr \
#     '(builtins.getFlake "git+file://'"$PWD"'").inputs.nixpkgs.legacyPackages.x86_64-linux.atuin.version'
# then delete in one change:
#   - this file and its entry in src/overlays/default.nix
#   - the atuin record in src/lib/versions.nix
#   - the "Build atuin" step in .github/workflows/nix.yml
#   - the .#atuin.cargoDeps note in flake.nix (packages.atuin stays; it
#     re-exports nixpkgs atuin)
#   - the atuin pin text in README.md, CLAUDE.md, and CONTRIBUTING.md

let
  versions = import ../lib/versions.nix;
  inherit (versions) atuin;
in

_final: prev: {
  atuin = prev.atuin.overrideAttrs (old: {
    inherit (atuin) version cargoHash;

    src = prev.fetchFromGitHub {
      owner = "atuinsh";
      repo = "atuin";
      tag = "v${atuin.version}";
      inherit (atuin) hash;
    };

    meta = old.meta // {
      changelog = "https://github.com/atuinsh/atuin/releases/tag/v${atuin.version}";
    };
  });
}

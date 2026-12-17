# src/overlays/tuios.nix
# tuios from the upstream source input (flake.nix `tuios`, flake = false).
# The derivation is upstream's own tuios.nix, evaluated against this
# package set, so the Go toolchain and vendor hash are upstream's and the
# version is the newest docs/release-notes/vX.Y.Z.md in the locked source.
# Upstream requires buildGo127Module (go.mod: go 1.27.3).

{ src }:

final: _prev: {
  tuios = final.callPackage "${src}/tuios.nix" { pkgs = final; };
}

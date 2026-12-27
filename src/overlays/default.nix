# src/overlays/default.nix
# Overlay composition

{
  nixpkgs-unstable,
  k0s-nix,
  tuios,
  rex,
  nixpkgs-steel,
  ...
}:

[
  # Version-pinned packages
  (import ./versions.nix)

  # k0s Kubernetes distribution binaries (pkgs.k0s, pkgs.k0s_1_27..k0s_1_35)
  # from the k0s-nix flake input. Version selection for konductor consumers:
  # pkgs.konductor.k0s (src/overlays/versions.nix). Linux-only packages; Darwin
  # surfaces never reference them (k0sctl is the cross-platform client).
  k0s-nix.overlays.default

  # k0sctl tip-of-spear pin (ahead of both nixpkgs channels)
  (import ./k0s.nix)

  # flakehub-push — FlakeHub publisher pinned to the publish-flake action SHA
  (import ./flakehub-push.nix)

  # terminal-browser — Chromium in terminal via kitty graphics protocol
  (import ./terminal-browser.nix)

  # beautiful-rust — pinned Rust skills, references, and lint presets
  (import ./beautiful-rust.nix)

  # steel on aarch64-linux from nixpkgs-steel, Hydra's last built revision:
  # nixpkgs 0.8.3 segfaults there in its install phase; removal procedure
  # in ./steel.nix.
  (import ./steel.nix { inherit nixpkgs-steel; })

  # lldb on darwin from LLVM 22: nixpkgs' default 23 fails on Hydra there and
  # is in no cache; removal procedure in ./lldb.nix.
  (import ./lldb.nix)

  # tuios terminal multiplexer (pkgs.tuios) from the tuios flake input's
  # overlay: its tuios.nix built against this package set
  tuios.overlays.default

  # Superlogical's Rex with completions and its agent skill
  # (pkgs.superlogical-rex) from the rex flake input
  (import ./rex.nix { inherit rex; })

  # Pre-built code-server binary (avoids 2-4 hour source build)
  (import ./code-server.nix)

  # Unstable packages namespace (pkgs.unstable.*), unmodified nixpkgs so
  # outputs substitute from cache.nixos.org.
  (_final: prev: {
    unstable = import nixpkgs-unstable {
      inherit (prev.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  })
]

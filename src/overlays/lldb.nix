# src/overlays/lldb.nix
# lldb on darwin from LLVM 22, the newest series cache.nixos.org serves there.
# debugpy (a Pulumi SDK dependency) and Helix's Rust debug adapter use it.
#
# Why: the nixpkgs default, lldb 23.1.7, fails on Hydra for aarch64-darwin
# (nixpkgs:unstable:lldb.aarch64-darwin, build 358255468: the link step finds
# no codesign), so no cache holds it.
#
# Other systems keep the locked nixpkgs' lldb, which the cache serves.
#
# Removal, once Hydra's nixpkgs:unstable:lldb.aarch64-darwin succeeds on a
# release the locked nixpkgs carries: delete this file and its entry in
# src/overlays/default.nix in one change.

_final: prev:
prev.lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
  inherit (prev.llvmPackages_22) lldb;
}

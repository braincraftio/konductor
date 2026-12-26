# Each immediate directory is one skill identity. Every directory must supply
# default.nix; there is no recursive discovery, implicit override, or merge order.
# Each definition receives the subset of { pkgs, tree } its argument pattern names.
{
  pkgs,
  lib,
  tree,
}:
let
  inputs = { inherit pkgs tree; };
  directories = lib.filterAttrs (_: kind: kind == "directory") (builtins.readDir ./.);
  definitions = lib.mapAttrs (
    id: _:
    let
      definition = import (./. + "/${id}");
    in
    definition (builtins.intersectAttrs (builtins.functionArgs definition) inputs)
  ) directories;
in
import ./build.nix { inherit pkgs lib definitions; }

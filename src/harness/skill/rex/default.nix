{ pkgs }:
{
  scope = "practitioner";
  # The skill the pinned rex writes with `rex skill setup` (src/overlays/rex.nix).
  directory = "${pkgs.superlogical-rex}/${pkgs.superlogical-rex.skillsDir}/rex";
}

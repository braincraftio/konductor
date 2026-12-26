{ pkgs, tree }:
{
  scope = "practitioner";
  directory = import ../render-tree-skill.nix {
    inherit pkgs tree;
    name = "tree-workspace";
    template = ./SKILL.template.md;
  };
}

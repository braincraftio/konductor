{ pkgs, tree }:
{
  scope = "practitioner";
  directory = import ../render-tree-skill.nix {
    inherit pkgs tree;
    name = "tree-repo";
    template = ./SKILL.template.md;
  };
}

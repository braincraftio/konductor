# Renders a tree skill: the template's single @TREE_HELP@ line becomes the
# verbatim `tree --help` of the tree package the harness ships, so the skill and
# the binary on PATH come from one build.
#
# A file, not a directory: skill/default.nix registers directories only.
{
  pkgs,
  tree,
  name,
  template,
}:
pkgs.runCommand "skill-${name}" { } ''
  ${pkgs.lib.getExe tree} --help > help
  test -s help
  if [ "$(grep -cx '@TREE_HELP@' ${template})" -ne 1 ]; then
    echo "skill ${name}: template must hold exactly one @TREE_HELP@ line" >&2
    exit 1
  fi
  mkdir -p $out
  sed -e '/^@TREE_HELP@$/{r help' -e 'd}' ${template} > $out/SKILL.md
''

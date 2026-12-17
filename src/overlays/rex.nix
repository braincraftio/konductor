# src/overlays/rex.nix
# Superlogical's Rex as pkgs.superlogical-rex. nixpkgs' rex attribute is the
# Perl automation framework, so the attribute name carries the vendor.
#
# The vendor flake builds the released binary with its own unfree allowance
# for Rex alone, against this flake's nixpkgs through follows. The release
# ships no shell completions, and its agent skill exists only as output of
# `rex skill setup`. The build runs the pinned binary in the sandbox for both:
#   completions  `rex completion bash|zsh|fish` into the share/ layouts that
#                bash-completion, zsh and fish search
#   skills       the skills/rex directory that `rex skill setup --agent claude`
#                writes, at share/rex/skills/rex (passthru.skillsDir). Its
#                SKILL.md runs the installed rex for a guide that matches that
#                version. src/harness/skill/rex ships it.

{ rex }:

final: _prev:

let
  vendor = rex.packages.${final.stdenv.hostPlatform.system}.rex;
  exe = final.lib.getExe vendor;

  completions = final.runCommand "rex-completions-${vendor.version}" { } ''
    export HOME="$TMPDIR"
    install -d $out/share/bash-completion/completions \
      $out/share/zsh/site-functions $out/share/fish/vendor_completions.d
    ${exe} completion bash > $out/share/bash-completion/completions/rex
    ${exe} completion zsh > $out/share/zsh/site-functions/_rex
    ${exe} completion fish > $out/share/fish/vendor_completions.d/rex.fish
    test -s $out/share/bash-completion/completions/rex
    test -s $out/share/zsh/site-functions/_rex
    test -s $out/share/fish/vendor_completions.d/rex.fish
  '';

  skillsDir = "share/rex/skills";

  skills = final.runCommand "rex-skills-${vendor.version}" { } ''
    export HOME="$TMPDIR/home" CLAUDE_CONFIG_DIR="$TMPDIR/claude" XDG_RUNTIME_DIR="$TMPDIR"
    mkdir -p "$HOME" "$CLAUDE_CONFIG_DIR" $out/${skillsDir}
    ${exe} --autostart=false skill setup --agent claude
    cp -r "$CLAUDE_CONFIG_DIR/skills/rex" $out/${skillsDir}/rex
    grep -q '^name: rex$' $out/${skillsDir}/rex/SKILL.md
  '';
in
{
  superlogical-rex = final.symlinkJoin {
    pname = "superlogical-rex";
    inherit (vendor) version;
    paths = [
      vendor
      completions
      skills
    ];
    passthru = {
      inherit vendor skillsDir;
    };
    inherit (vendor) meta;
  };
}

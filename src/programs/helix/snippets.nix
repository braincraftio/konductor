# src/programs/helix/snippets.nix
# friendly-snippets for simple-completion-language-server, delivered through
# the external-snippets mechanism in scls src/main.rs and
# src/snippets/config.rs load_snippets. scls resolves each source under
# dirname(EXTERNAL_SNIPPETS_CONFIG)/external-snippets/<git host path>/, and
# each [[sources.paths]] entry loads one file with an explicit scope list.
#
# The store tree places external-snippets.toml beside
# external-snippets/github.com/rafamadriz/friendly-snippets, a link to the
# nixpkgs friendly-snippets source. Nothing clones or writes at run time. The
# build generates the paths and scopes from the contributes.snippets list in
# friendly-snippets' package.json. Scopes are LSP language ids, and Helix
# sends its [[language]] name unless language-id overrides it, so helixIds
# adds the Helix name beside the VS Code id that friendly-snippets uses.
# validate-snippets parses every entry, and a parse failure fails the build.

{ pkgs }:

let
  friendlySnippets = pkgs.vimPlugins.friendly-snippets;
  scls = pkgs.simple-completion-language-server;

  # helixIds maps a VS Code language id to the Helix language name that Helix
  # sends as the LSP language id.
  helixIds = (pkgs.formats.json { }).generate "helix-language-ids.json" {
    shellscript = "bash";
    gitcommit = "git-commit";
    tex = "latex";
  };
in
pkgs.runCommand "konductor-scls-snippets"
  {
    nativeBuildInputs = [
      pkgs.jq
      pkgs.remarshal
      scls
    ];
    passthru = {
      configFile = "external-snippets.toml";
    };
  }
  ''
    # SNIPPETS_PATH names the empty user/ directory, so only the external
    # source loads and scls never reads ~/.config/helix/snippets.
    mkdir -p $out/user $out/external-snippets/github.com/rafamadriz
    ln -s ${friendlySnippets} $out/external-snippets/github.com/rafamadriz/friendly-snippets

    jq --slurpfile helixIds ${helixIds} '{
      sources: [{
        name: "friendly-snippets",
        git: "https://github.com/rafamadriz/friendly-snippets",
        paths: [
          .contributes.snippets[]
          | (if (.language | type) == "array" then .language else [.language] end) as $languages
          | {
              scope: ($languages + [$languages[] | $helixIds[0][.] // empty]),
              path: (.path | ltrimstr("./"))
            }
        ]
      }]
    }' ${friendlySnippets}/package.json > external-snippets.json
    json2toml external-snippets.json $out/external-snippets.toml

    mkdir -p $TMPDIR/home $TMPDIR/empty
    HOME=$TMPDIR/home \
      SNIPPETS_PATH=$TMPDIR/empty \
      EXTERNAL_SNIPPETS_CONFIG=$out/external-snippets.toml \
      simple-completion-language-server validate-snippets
  ''

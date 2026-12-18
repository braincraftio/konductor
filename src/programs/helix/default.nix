# src/programs/helix/default.nix
# Helix with Steel plugin support from nixpkgs steelix, configured for
# Konductor. Delivery writes nothing to ~/.config. The launcher sets
# HELIX_RUNTIME, HELIX_STEEL_CONFIG and STEEL_SEARCH_PATHS, which only Helix
# and Steel read. Language servers, formatters and :sh commands inherit them
# without effect, and XDG_CONFIG_HOME and PATH stay unchanged.
#
# Configuration delivery:
#   languages  The build merges languages.nix into the languages.toml that
#              Helix compiles in, through Helix's own merge_toml_values at
#              depth 3. Helix then merges ~/.config/helix/languages.toml and a
#              trusted workspace's .helix/languages.toml over the result, so
#              user and project layering stays intact. Helix offers no flag or
#              variable for this file in helix-loader lang_config_file.
#   settings   settings.nix renders config.toml. The launcher passes it as
#              --config unless ~/.config/helix/config.toml exists, so a
#              user-owned config.toml replaces the Konductor one, as a
#              user-owned tuios config.toml does. An explicit --config on the
#              command line comes later and wins.
#   steel      The launcher always sets HELIX_STEEL_CONFIG. Steelix reads
#              helix.scm and init.scm from it first, then from the workspace's
#              .helix/ without a trust check, then from ~/.config/helix, in
#              helix-term steel/mod.rs preferred_config_path. The variable names
#              ~/.config/helix when both files exist there and the Konductor
#              files otherwise, so a workspace's .helix/*.scm never loads.
#   plugins    plugins/default.nix links every cog into one store directory
#              that the launcher prepends to STEEL_SEARCH_PATHS. The Konductor
#              init.scm requires the cogs, and a user-owned init.scm sees the
#              same search path.

{
  pkgs,
  lib,
  config,
  languages,
  catppuccinSources,
  helixPluginsSrc,
  rexHxSrc,
}:

let
  toml = pkgs.formats.toml { };

  plugins = import ./plugins {
    inherit pkgs lib rexHxSrc;
    src = helixPluginsSrc;
  };

  # init.scm lists the plugin requires first and the Konductor body after.
  # rex-hx resolves rex from REX_BIN_DIR, which Rex sets in every block to the
  # binary of the server that runs it, so Helix never pins a rex of another
  # version than its server.
  initFile = pkgs.writeText "init.scm" (
    lib.concatMapStrings (path: ''
      (require "${path}")
    '') plugins.requires
    + builtins.readFile ./steel/init.scm
  );

  konductorLanguages = toml.generate "konductor-languages.toml" (
    import ./languages.nix {
      inherit
        pkgs
        lib
        config
        languages
        ;
    }
  );

  settingsFile = toml.generate "config.toml" (import ./settings.nix);

  steelConfig = pkgs.linkFarm "konductor-helix-steel" [
    {
      name = "helix.scm";
      path = ./steel/helix.scm;
    }
    {
      name = "init.scm";
      path = initFile;
    }
  ];

  # yank-flash switches to the theme "yank_flash/<theme>__yank_flash" and
  # writes it beside init.scm when the name does not resolve. HELIX_STEEL_CONFIG
  # is read-only, so the runtime ships the variant and the name always
  # resolves. The content repeats yank-flash's flash-theme-template.
  yankFlashTheme = pkgs.writeText "catppuccin-frappe__yank_flash.toml" ''
    inherits = "catppuccin-frappe"

    "ui.selection" = { bg = "bg", modifiers = ["reversed"] }
    "ui.selection.primary" = { bg = "bg", modifiers = ["reversed"] }
  '';

  # The patched build pins debug adapters inside upstream's own debugger
  # tables, because the merge replaces a language's debugger table whole.
  # The pins keep upstream's transport, port argument and launch templates.
  # Each --replace-fail stops the build when upstream rewrites the text it
  # matches.
  #
  # steel-sesameos.patch re-pins steel-core and steel-doc to sesameos/steel
  # 0a4cd34, mattwparas/steel 24cd215 plus the fix for the deadlock between
  # two threads writing Steel globals concurrently. fetchCargoVendor passes
  # patches through to its vendor staging, so the vendored crates and the
  # build read the same patched Cargo.lock. plugins/default.nix pins native
  # plugins to the same revision.
  #
  # steel-selection-coalesce.patch keeps one queued selection-did-change
  # callback per view. Without it a burst of selection changes (a mouse-wheel
  # flood scrolls one step per event) fills the 1024-slot job channel that only
  # the main thread drains, and send_blocking spins the main thread at 100%
  # CPU with input stalled. The patch leaves Cargo.lock untouched.
  unwrapped = pkgs.steelix.passthru.unwrapped.overrideAttrs (
    finalAttrs: previousAttrs: {
      pname = "konductor-steelix-unwrapped";
      patches = (previousAttrs.patches or [ ]) ++ [
        ./steel-sesameos.patch
        ./steel-selection-coalesce.patch
      ];
      cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
        inherit (finalAttrs)
          src
          pname
          version
          patches
          ;
        hash = "sha256-D+9DJDSC27ueUnARLD4fdtHLimmSODtDn2lsifzZQD8=";
      };
      postPatch = (previousAttrs.postPatch or "") + ''
        substituteInPlace languages.toml \
          --replace-fail 'command = "dlv"' 'command = "${lib.getExe pkgs.delve}"' \
          --replace-fail 'command = "lldb-dap"' 'command = "${lib.getExe' pkgs.lldb "lldb-dap"}"'
        cp ${konductorLanguages} konductor-languages.toml
        substituteInPlace helix-loader/src/config.rs --replace-fail \
          '    toml::from_str(from_utf8(default_config).unwrap())
                .expect("Could not parse built-in languages.toml to valid toml")' \
          '    let upstream: toml::Value = toml::from_str(from_utf8(default_config).unwrap())
                .expect("Could not parse built-in languages.toml to valid toml");
            let konductor: toml::Value =
                toml::from_str(from_utf8(include_bytes!("../../konductor-languages.toml")).unwrap())
                    .expect("Could not parse konductor-languages.toml to valid toml");
            crate::merge_toml_values(upstream, konductor, 3)'
      '';
    }
  );

  # catppuccin/nix sources provide catppuccin/helix, the theme source k9s and
  # btop also use. The name catppuccin-frappe follows catppuccin/nix and never
  # collides with Helix's bundled catppuccin_frappe.
  themeFile = "${catppuccinSources.sources.helix}/themes/default/catppuccin_frappe.toml";

  # The runtime joins nixpkgs' locked grammars and queries with Konductor's
  # queries and themes. HELIX_RUNTIME ranks above the compiled-in default
  # runtime and below ~/.config/helix/runtime.
  runtime = pkgs.symlinkJoin {
    name = "konductor-helix-runtime";
    paths = [ pkgs.steelix.passthru.runtime ];
    postBuild = ''
      for dir in ${./runtime/queries}/*; do
        ln -s "$dir" $out/queries/''${dir##*/}
      done
      mkdir -p $out/themes/yank_flash
      ln -s ${themeFile} $out/themes/catppuccin-frappe.toml
      ln -s ${yankFlashTheme} $out/themes/yank_flash/catppuccin-frappe__yank_flash.toml
    '';
  };

  # steelix wraps the patched build with the joined runtime, in the shape of
  # nixpkgs helix/package.nix. symlinkJoin renders postBuild into its build
  # script when the package is defined, so an overrideAttrs on pkgs.steelix
  # cannot replace the nixpkgs runtime. This wrapper is built directly.
  steelix = pkgs.symlinkJoin {
    pname = "steelix";
    inherit (unwrapped) version;
    paths = [ unwrapped ];
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
    postBuild = ''
      wrapProgram $out/bin/hx --set HELIX_RUNTIME "${runtime}"
    '';
    passthru = {
      inherit unwrapped runtime;
    };
    inherit (pkgs.steelix) meta;
  };

  launcher = pkgs.writeShellApplication {
    name = "hx";
    text = ''
      config_dir="''${XDG_CONFIG_HOME:-''${HOME:?HOME must be set}/.config}/helix"
      args=()
      if [ ! -e "$config_dir/config.toml" ]; then
        args=(--config ${settingsFile})
      fi
      if [ -e "$config_dir/helix.scm" ] && [ -e "$config_dir/init.scm" ]; then
        export HELIX_STEEL_CONFIG="$config_dir"
      else
        export HELIX_STEEL_CONFIG=${steelConfig}
      fi
      export STEEL_SEARCH_PATHS="${plugins.cogs}''${STEEL_SEARCH_PATHS:+:$STEEL_SEARCH_PATHS}"
      # Steel loads native plugin libraries only from $STEEL_HOME/native. The
      # launcher resolves STEEL_HOME as steel-core compiler/modules.rs does and
      # links each library whose name is absent or already a symlink. A file
      # the user placed there stays.
      if [ -n "''${STEEL_HOME:-}" ]; then
        steel_home="$STEEL_HOME"
      elif [ -d "$HOME/.steel" ]; then
        steel_home="$HOME/.steel"
      else
        steel_home="''${XDG_DATA_HOME:-$HOME/.local/share}/steel"
      fi
      ${lib.getExe' pkgs.coreutils "mkdir"} -p "$steel_home/native"
      for library in ${plugins.native}/*; do
        [ -e "$library" ] || continue
        target="$steel_home/native/''${library##*/}"
        if [ ! -e "$target" ] || [ -L "$target" ]; then
          ${lib.getExe' pkgs.coreutils "ln"} -sfn "$library" "$target"
        fi
      done
      exec ${lib.getExe steelix} "''${args[@]}" "$@"
    '';
  };

  package = pkgs.symlinkJoin {
    name = "konductor-helix-${steelix.version}";
    paths = [ steelix ];
    postBuild = ''
      rm $out/bin/hx
      ln -s ${lib.getExe launcher} $out/bin/hx
    '';
    passthru = {
      inherit
        steelix
        unwrapped
        settingsFile
        steelConfig
        konductorLanguages
        plugins
        ;
    };
    meta = steelix.meta // {
      mainProgram = "hx";
    };
  };
in
{
  packages = [ package ];
  inherit package;
  shellHook = "";
  env = { };
}

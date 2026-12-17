# src/programs/helix/plugins/default.nix
# Steel plugins, called cogs, for Helix. The helix-plugins flake input
# provides helix-plugins-nix, which this file instantiates against the
# Konductor package set. ../steel/konductor holds the Konductor-owned cogs.
#
# Delivery:
#   cogs    One store directory links every cog in the dependency closure as
#           <cogName>/. The launcher prepends it to STEEL_SEARCH_PATHS, and
#           steel-core compiler/modules.rs steel_search_dirs resolves
#           (require "<cogName>/<file>.scm") from it.
#   native  Steel loads native libraries only from $STEEL_HOME/native by file
#           stem, in steel-core steel_vm/dylib.rs. Helix writes generated
#           modules under $STEEL_HOME/cogs, so STEEL_HOME stays the user's
#           directory. The launcher links each library into $STEEL_HOME/native.
#           Native plugins build against steelix's exact steel revision,
#           because dylib.rs rejects abi_stable layout differences.
#
# Each enabled entry names the plugin derivation, the module init.scm
# requires, and any cog dependencies that helix-plugins-nix leaves undeclared.

{
  pkgs,
  lib,
  src,
  rexHxSrc,
}:

let
  helixPlugins = pkgs.callPackage "${src}/pkgs" { };

  # rex-hx drives Rex from Helix: pane focus at the editor edge, runner pane,
  # agent relay and health. The cog root holds rex.scm and rex/, so
  # (require "rex-hx/rex.scm") resolves its relative rex/*.scm requires. The
  # Rex-side module rex/rex-hx.lua ships beside the Steel files at
  # passthru.luaModule. The check runs the repository's tests/run.sh with the
  # rex Konductor ships on PATH, so `rex config check` validates rex-hx.lua
  # against the pinned Rex instead of being skipped.
  rexHx = helixPlugins.buildHelixPlugin {
    pname = "rex-hx";
    version = "0.1.0-unstable-${builtins.substring 0 8 (rexHxSrc.lastModifiedDate or "19700101")}";
    src = rexHxSrc;

    doSteelCheck = true;
    nativeCheckInputs = [
      pkgs.lua
      pkgs.superlogical-rex
    ];
    checkPhase = ''
      runHook preCheck
      export HOME="$TMPDIR" STEEL_HOME="$TMPDIR/steel" XDG_CONFIG_HOME="$TMPDIR/config"
      bash tests/run.sh
      runHook postCheck
    '';

    postInstall = ''
      install -Dm 644 rex/rex-hx.lua "$out/rex/rex-hx.lua"
    '';

    passthru.luaModule = "rex/rex-hx.lua";

    meta = {
      description = "Helix (Steel) integration for the Rex terminal workspace";
      homepage = "https://github.com/sesameos/rex-hx";
      license = lib.licenses.mit;
    };
  };

  # nova-helix-file-watcher (Yazelix's fork of mattwparas/helix-file-watcher
  # 8cd0726) writes no Steel global on its native thread: the event loop
  # reaches editor state through hx.block-on-task and hx.with-context, and
  # spawn-watcher sets *started* on the spawning thread. Rust owns
  # non-recursive parent-directory watches, so atomic saves keep their
  # subscription and closed files are unwatched; dirty buffers are kept with
  # a warning. The patch is `cargo update -p steel-core` moving steel-core from
  # mattwparas/steel 1b785a4 to sesameos/steel 0a4cd34, the revision
  # ../default.nix builds steelix against. buildRustPackage reads cargoPatches
  # from its arguments for both the vendor fetch and patchPhase, so this file
  # constructs the plugin and never overrides it. doCheck runs the upstream
  # native filesystem regression and the Steel engine reload test.
  novaFileWatcher = helixPlugins.buildHelixPluginWithNative {
    pname = "nova-helix-file-watcher";
    version = "0.1.0-unstable-2026-10-12";

    src = pkgs.fetchFromGitHub {
      owner = "Yazelix";
      repo = "nova-helix-file-watcher";
      rev = "4dd2a426aef7125b39f1e5fb29846e9d5716e3cc";
      hash = "sha256-YLEpPKKqxH3B2V3rLFZQQJAWnv44zPxqtd38uTUQXUk=";
    };

    cargoPatches = [ ./nova-helix-file-watcher-steel-sesameos.patch ];
    # The vendor hash covers Cargo.lock after cargoPatches applies.
    cargoHash = "sha256-cuJYJAXPIjyuEWH2078RpYSQ8hSMcNRT5JwFN3+lWik=";

    meta = {
      description = "Reload clean Helix buffers changed on disk and keep dirty ones";
      homepage = "https://github.com/Yazelix/nova-helix-file-watcher";
      license = lib.licenses.mit;
    };
  };

  enabled = [
    # notify shows notification popups for who, oil and other plugins.
    {
      plugin = helixPlugins.notify-hx;
      require = "notify/notify.scm";
    }
    # yank-flash flashes the selection after each yank. The runtime ships its
    # catppuccin-frappe theme variant.
    {
      plugin = helixPlugins.yank-flash-hx;
      require = "yank-flash/yank-flash.scm";
    }
    # who shows git blame for the cursor line, toggled by space v b. who
    # requires notify, which helix-plugins-nix leaves undeclared.
    {
      plugin = helixPlugins.who-hx;
      require = "who/who.scm";
      extraDependencies = [ helixPlugins.notify-hx ];
    }
    # smooth-scroll animates C-d, C-u, pageup and pagedown.
    {
      plugin = helixPlugins.smooth-scroll-hx;
      require = "smooth-scroll/smooth-scroll.scm";
    }
    # zen-mode centers a single window, toggled by space z.
    {
      plugin = helixPlugins.zen-mode-hx;
      require = "zen-mode/zen-mode.scm";
    }
    # scopeline draws a breadcrumb bar of the scopes around the cursor from
    # per-language tree-sitter queries. scopeline depends on glyph.
    {
      plugin = helixPlugins.scopeline-hx;
      require = "scopeline/scopeline.scm";
    }
    # oil edits the filesystem as a buffer and marks git status, under space o.
    {
      plugin = helixPlugins.oil-hx;
      require = "oil/oil.scm";
    }
    # forest draws the file tree as a left sidebar, opened on demand by space e.
    # forest depends on glyph and notify.
    {
      plugin = helixPlugins.forest-hx;
      require = "forest/forest.scm";
    }
    # showkeys displays pressed keys on screen, toggled by space u k.
    {
      plugin = helixPlugins.show-keys-hx;
      require = "showkeys/showkeys.scm";
    }
    # trail picks recent projects beside a file pane, on space t.
    {
      plugin = helixPlugins.trail-hx;
      require = "trail/trail.scm";
    }
    # previously picks from yank, command and search history, on C-p.
    {
      plugin = helixPlugins.previously-hx;
      require = "previously.hx/previously.scm";
    }
    # nova-helix-file-watcher reloads clean buffers whose files change on disk
    # without a Helix write. init.scm starts it with (spawn-watcher).
    {
      plugin = novaFileWatcher;
      require = "nova-helix-file-watcher/file-watcher.scm";
    }
    # rex-hx provides the Rex commands under space x and the Rex branch of
    # konductor/navigator.scm.
    {
      plugin = rexHx;
      require = "rex-hx/rex.scm";
    }
  ];

  cogName = plugin: plugin.passthru.cogName;

  # closure lists every enabled plugin and its dependencies once each.
  closure = map (item: item.plugin) (
    builtins.genericClosure {
      startSet = map (entry: {
        key = cogName entry.plugin;
        inherit (entry) plugin;
        extra = entry.extraDependencies or [ ];
      }) enabled;
      operator =
        item:
        map (dep: {
          key = cogName dep;
          plugin = dep;
          extra = [ ];
        }) ((item.plugin.passthru.pluginDependencies or [ ]) ++ item.extra);
    }
  );

  cogs = pkgs.linkFarm "konductor-helix-cogs" (
    map (plugin: {
      name = cogName plugin;
      path = plugin;
    }) closure
    ++ [
      {
        name = "konductor";
        path = ../steel/konductor;
      }
    ]
  );

  # native joins the native output of every plugin built with
  # buildHelixPluginWithNative.
  native = pkgs.symlinkJoin {
    name = "konductor-helix-native";
    paths = map (plugin: plugin.native) (lib.filter (plugin: plugin ? native) closure);
  };
in
{
  inherit
    cogs
    native
    helixPlugins
    rexHx
    ;
  plugins = closure;
  requires = map (entry: entry.require) enabled;
}

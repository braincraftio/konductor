# flake.nix
# Konductor multi-target development orchestration
# Orchestration layer - implementation in src/

{
  description = "Konductor: Polyglot Development Environment";

  # ===========================================================================
  # Flake Inputs
  # ===========================================================================
  # nixpkgs and home-manager track the unstable release together. The release of
  # the locked nixpkgs is recorded as nixos.channel in src/lib/versions.nix.
  # ===========================================================================
  inputs = {
    # SesameOS fork of nixpkgs on upstream nixos-unstable, published as
    # sesameos/nightly; branches, tags and carry: FORK.md in sesameos/nixpkgs.
    # home-manager tracks its default branch to match the unstable release.
    nixpkgs.url = "github:sesameos/nixpkgs/sesameos/nightly";
    nixpkgs-unstable.follows = "nixpkgs";

    # steel for aarch64-linux only (src/overlays/steel.nix): the nixpkgs
    # revision of Hydra eval 1830850, whose aarch64-linux steel 0.8.2 is on
    # cache.nixos.org. The locked nixpkgs' steel 0.8.3 segfaults there and
    # has no cached build. Imported unmodified so the store path matches
    # Hydra's; never follows nixpkgs. Remove with src/overlays/steel.nix.
    nixpkgs-steel.url = "github:NixOS/nixpkgs/885ba4d038f10c3d17d7a92e8c3cc185b99c9158";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    nixlib.url = "github:nix-community/nixpkgs.lib";

    nix2container = {
      url = "git+https://github.com/nlewo/nix2container";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nixos-generators removed - using native nixpkgs image building
    # (nixos-generators deprecated in NixOS 25.05, mainlined to nixpkgs)

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Default branch, matching the nixpkgs fork's unstable release
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Catppuccin themes for k9s and other applications
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Open Sesame: headless encrypted secret vaults with SSH agent unlock
    # No follows — derivation hashes must match scopecreep-zip.cachix.org
    # Pinned to a semantic-release tag; the helper and the daemons in the
    # image come from that one release. Bump: change the tag, then
    # nix flake update open-sesame.
    open-sesame = {
      url = "github:ScopeCreep-zip/open-sesame/v1.29.3";
    };

    # Forked Forgejo runner with workspace isolation (pre-release).
    # Single switch: declaring this input builds the fork
    # (src/programs/forgejo/runner.nix), enables konductor.forgejoRunner in
    # the qcow2 image, and exports packages.forgejo-runner. Commented out,
    # nothing references it and git.braincraft.io is never contacted.
    # Enable: uncomment, then nix flake lock.
    # forgejo-runner-src = {
    #   url = "git+https://git.braincraft.io/braincraft/runner";
    #   flake = false;
    # };

    # k0s Kubernetes distribution: binary packages (k0s_1_27..k0s_1_35) +
    # services.k0s NixOS module. Tracks main (maintainers treat main as
    # stable; CI-tested per commit). MIT-licensed for nixpkgs
    # upstreamability — issues we hit get contributed upstream rather
    # than forked around.
    # Update: nix flake update k0s-nix
    k0s-nix = {
      url = "github:nix-community/k0s-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # tuios terminal multiplexer: the sesameos fork's nix/downstream-consumption
    # branch, which carries the Nix packaging (overlays.default, lib.configure,
    # NixOS, Home Manager and nix-darwin modules) ahead of upstream
    # Gaurav-Gosain/tuios. tuios.nix builds against this flake's nixpkgs.
    # Update: nix flake update tuios
    tuios = {
      url = "github:sesameos/tuios/nix/downstream-consumption";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # helix-plugins-nix provides the Steel plugin derivations and the
    # buildHelixPlugin builders. src/programs/helix/plugins/default.nix
    # instantiates them against this flake's package set. The input tracks
    # main, and upstream refreshes its pins with update.sh. Fetched as an
    # archive: a git+https input clones the full history, which the server
    # answers with HTTP 504 on CI runners. flake.lock records the immutable
    # per-revision archive that the branch URL names.
    # Update: nix flake update helix-plugins
    helix-plugins = {
      url = "https://codeberg.org/maxschipper/helix-plugins-nix/archive/main.tar.gz";
      flake = false;
    };

    # rex-hx: Helix (Steel) integration for Rex panes, runner and agent relay,
    # plus its Rex-side Lua module. The sesameos fork carries Konductor's
    # fixes ahead of upstream schlich/rex-hx and follows Rex's API revisions.
    # src/programs/helix/plugins/default.nix builds it as the rex-hx cog.
    # Update: nix flake update rex-hx
    rex-hx = {
      url = "github:sesameos/rex-hx";
      flake = false;
    };

    # Superlogical's Rex flake: the prebuilt rex binary, its NixOS module and
    # its home-manager module. The preview channel tracks Rex's newest release
    # line. flake.lock records the immutable per-release tarball the channel
    # URL names. Rex's rpath uses Konductor's glibc and PAM through follows.
    # Update: nix flake update rex
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://braincraftio.cachix.org"
      "https://scopecreep-zip.cachix.org"
      "https://usrbinkat.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "braincraftio.cachix.org-1:VOGTfDaVaeIOMpeYYKjBhXxT5gGF2iFCKm9HA7j3WFM="
      "scopecreep-zip.cachix.org-1:LPiVDsYXJvgljVfZPN43zBWB7ZCGFr2jZ/lBinnPGvU="
      "usrbinkat.cachix.org-1:+DqaVRWbHXiXIgqBOk0+zr2rsyp+RWPe+pKm7BRROUE="
    ];
    download-buffer-size = 268435456; # 256MB — suppress "download buffer is full" warnings
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;

      # Import overlays
      overlays = import ./src/overlays {
        inherit lib;
        inherit (inputs)
          nixpkgs-unstable
          k0s-nix
          tuios
          rex
          nixpkgs-steel
          ;
      };

      # Flake source metadata — available at eval time, not runtime
      sourceInfo = {
        rev = self.rev or null;
        shortRev = self.shortRev or "dirty";
        lastModifiedDate = self.lastModifiedDate or "19700101000000";
        inherit (self) narHash;
      };

      # Single system list — one source of truth for all per-system outputs,
      # iterated with lib.genAttrs.
      # x86_64-darwin removed: nixpkgs dropped x86_64-darwin in 26.11.
      # The unstable overlay imports nixpkgs-unstable at eval time, which
      # throws on x86_64-darwin regardless of whether unstable packages are
      # used. Re-evaluate when nixpkgs-unstable re-adds x86_64-darwin or the
      # unstable overlay gains a platform guard.
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      # Per-system bindings computed once via genAttrs, indexed everywhere.
      # Both forAllSystems and nixosConfigurations read from this table,
      # sharing thunks instead of re-evaluating pkgs/overlays/src imports.
      systemBindings = lib.genAttrs supportedSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              inputs.rust-overlay.overlays.default
            ]
            ++ overlays;
            config = {
              allowUnfree = true;
            };
          };
          versions = import ./src/lib/versions.nix;

          # Website data derivation: versions.nix as JSON, cached and
          # content-addressed. Replaces nix eval --json shell commands
          # in CI and mise tasks with a single nix build .#versions-json.
          versionsJson = pkgs.writeText "versions.json" (builtins.toJSON versions);

          catppuccinSources = inputs.catppuccin.packages.${system};
          konductorConfig = import ./src/config {
            inherit
              pkgs
              versions
              catppuccinSources
              lib
              ;
          };
          packages = import ./src/packages {
            inherit pkgs versions lib;
            config = konductorConfig;
          };
          programs = import ./src/programs {
            inherit pkgs inputs lib;
            config = konductorConfig;
            inherit (packages) languages;
          };
          devshells = import ./src/devshells {
            inherit
              pkgs
              inputs
              versions
              programs
              sourceInfo
              lib
              ;
          };
          qcow2 = import ./src/qcow2 {
            inherit
              pkgs
              nixpkgs
              inputs
              system
              versions
              programs
              devshells
              lib
              ;
          };
          oci = import ./src/oci {
            inherit pkgs inputs lib;
            inherit (inputs.nix2container.packages.${system}) nix2container;
          };

          # Installable package: nix profile install github:braincraftio/konductor
          # Same composition as the full devshell: fullPackages + helix + tuios + rex + atuin
          konductorEnv = pkgs.buildEnv {
            name = "konductor-env";
            paths =
              packages.fullPackages
              ++ programs.helix.packages
              ++ programs.tuios.packages
              ++ programs.rex.packages
              ++ konductorConfig.shell.atuin.packages;
            meta.description = "Konductor polyglot development environment";
          };

          # CI runner toolchain: nix profile install .#ci
          # Consumed by .github/actions/setup-devshell. Node is the versions.nix pin.
          ciEnv = pkgs.buildEnv {
            name = "konductor-ci";
            paths = [
              pkgs.konductor.nodejs
              pkgs.pnpm
              pkgs.git
              pkgs.jq
              pkgs.cachix
              pkgs.actionlint
              pkgs.gh
              pkgs.unstable.runme
              pkgs.nix-update
            ];
            meta.description = "Konductor CI runner toolchain";
          };

          # Starts the Helix launcher in a pty and asserts every native Steel
          # plugin registers (src/programs/helix/plugin-check.py).
          helixPluginCheck = pkgs.writeShellApplication {
            name = "helix-plugin-check";
            runtimeInputs = [ pkgs.konductor.pythonPackages.python ];
            text = ''
              exec python ${./src/programs/helix/plugin-check.py} "$@"
            '';
          };

          # Floods the Helix launcher with mouse-wheel events and asserts it
          # keeps reading input and quits (src/programs/helix/wheel-check.py).
          helixWheelCheck = pkgs.writeShellApplication {
            name = "helix-wheel-check";
            runtimeInputs = [ pkgs.konductor.pythonPackages.python ];
            text = ''
              exec python ${./src/programs/helix/wheel-check.py} "$@"
            '';
          };

          # Per-tool version checks: each depends only on its own package
          # closure, so bumping one tool does not invalidate other checks.
          # Follows nixpkgs testers.testVersion pattern.
          toolChecks = {
            # The launcher must load the Konductor config.toml and the
            # languages compiled into the defaults: --health resolves each
            # configured server and formatter to the wrapped store path.
            helix =
              pkgs.runCommand "check-helix"
                {
                  nativeBuildInputs = programs.helix.packages;
                  meta.timeout = 60;
                }
                ''
                  # meta.timeout binds only Hydra: `timeout` bounds each hx
                  # run here, and set -x names the command in the build log.
                  set -x
                  export HOME="$TMPDIR" XDG_CONFIG_HOME="$TMPDIR/config" \
                    XDG_DATA_HOME="$TMPDIR/data" XDG_CACHE_HOME="$TMPDIR/cache"
                  timeout -k 5 30 hx --version > /dev/null
                  timeout -k 5 30 hx --health python > python
                  grep -qF ${lib.getExe konductorConfig.linters.ruff.package} python
                  timeout -k 5 30 hx --health nix > nix
                  grep -qF ${lib.getExe pkgs.nil} nix
                  grep -qF ${lib.getExe pkgs.nixd} nix
                  grep -qF ${lib.getExe konductorConfig.formatters.nixfmt.package} nix
                  # Debug adapters pinned in upstream's tables.
                  timeout -k 5 30 hx --health go > go
                  grep -qF ${lib.getExe pkgs.delve} go
                  timeout -k 5 30 hx --health rust > rust
                  grep -qF ${lib.getExe' pkgs.lldb "lldb-dap"} rust
                  # The wrapper must point HELIX_RUNTIME at the Konductor
                  # runtime that carries the theme and Konductor's queries.
                  grep -aqF ${programs.helix.package.steelix.runtime} \
                    ${programs.helix.package.steelix}/bin/hx
                  test -f ${programs.helix.package.steelix.runtime}/themes/catppuccin-frappe.toml
                  touch $out
                '';
            # Every native Steel plugin registers and Steel init finishes
            # without errors. steel-core dylib.rs compares the plugin's
            # abi_stable layout with steelix's, not the steel revision: a
            # version-only difference loads with a warning, and an
            # incompatible layout panics the editor during init. The build
            # cannot see either; only starting the launcher does.
            helix-plugins =
              pkgs.runCommand "check-helix-plugins"
                {
                  nativeBuildInputs = [ helixPluginCheck ];
                  meta.timeout = 120;
                }
                ''
                  set -x
                  timeout -k 10 120 helix-plugin-check ${lib.getExe programs.helix.package} \
                    ${programs.helix.package.plugins.native}
                  touch $out
                '';
            # The plugin check fails when a native library does not load:
            # libz (the platform's shared-library suffix) under the first
            # library's name has no abi_stable header, so steel-core dylib.rs
            # panics during init. A report of no native libraries at all
            # does not count as detection. The panic ends the editor before
            # the deadline, so the report must name the early exit, not a
            # timeout.
            helix-plugins-detects-abi-break =
              pkgs.runCommand "check-helix-plugins-detects-abi-break"
                {
                  nativeBuildInputs = [ helixPluginCheck ];
                  meta.timeout = 120;
                }
                ''
                  set -x
                  status=0
                  timeout -k 10 120 helix-plugin-check ${lib.getExe programs.helix.package} \
                    ${programs.helix.package.plugins.native} \
                    ${lib.getLib pkgs.zlib}/lib/libz${pkgs.stdenv.hostPlatform.extensions.sharedLibrary} \
                    > report 2>&1 || status=$?
                  cat report
                  if [ "$status" -eq 0 ]; then
                    echo "plugin check passed with an incompatible library" >&2
                    exit 1
                  fi
                  if [ "$status" -ge 124 ]; then
                    echo "plugin check timed out (exit $status) instead of reporting the break" >&2
                    exit 1
                  fi
                  grep -q '^FAIL: ' report
                  if grep -q '^FAIL: no native libraries' report; then
                    echo "plugin check found no native libraries to break" >&2
                    exit 1
                  fi
                  if ! grep -q '^FAIL: editor exited after ' report; then
                    echo "plugin check did not report the editor's early exit" >&2
                    exit 1
                  fi
                  touch $out
                '';
            # A wheel scroll changes the selection on every step, and each
            # change queues a Steel selection-did-change callback (scopeline
            # registers one). The main thread drains that bounded job channel
            # itself, so without steel-selection-coalesce.patch a 2000-event
            # flood fills it and the editor spins in send_blocking with input
            # stalled. The editor must accept every event and quit on :q!.
            helix-wheel-flood =
              pkgs.runCommand "check-helix-wheel-flood"
                {
                  nativeBuildInputs = [ helixWheelCheck ];
                  meta.timeout = 300;
                }
                ''
                  set -x
                  timeout -k 10 270 helix-wheel-check ${lib.getExe programs.helix.package} 2000
                  touch $out
                '';
            # The wrapper must load the Konductor config: every key in
            # nix.toml (tuios.lib.configure) is attributed to it, with no
            # local override.
            tuios =
              pkgs.runCommand "check-tuios"
                {
                  nativeBuildInputs = programs.tuios.packages;
                  meta.timeout = 60;
                }
                ''
                  export HOME="$TMPDIR" XDG_CONFIG_HOME="$TMPDIR/config" XDG_STATE_HOME="$TMPDIR/state"
                  tuios --version > /dev/null
                  tuios config origin > origin
                  grep -q '^keybindings.leader_key  *nix.toml$' origin
                  grep -q '^appearance.nvim_navigation  *nix.toml$' origin
                  grep -q '^startup.session  *nix.toml$' origin
                  touch $out
                '';
            # The Claude Code settings carry tuios's integration as
            # `tuios integration render` gives it: tuios reads the hooks and
            # the status line feed as installed and current, Atuin's and Rex's
            # hook groups stay first, the feed runs Konductor's status line,
            # and the konductor plugin serves the tuios MCP server.
            claude-code-tuios =
              let
                cc = konductorConfig.claude-code;
                tuiosExe = lib.getExe pkgs.tuios;
              in
              pkgs.runCommand "check-claude-code-tuios"
                {
                  nativeBuildInputs = [
                    pkgs.jq
                    pkgs.tuios
                  ];
                  meta.timeout = 60;
                }
                ''
                  export HOME="$TMPDIR" CLAUDE_CONFIG_DIR="$TMPDIR/claude"
                  mkdir -p "$CLAUDE_CONFIG_DIR"
                  cp ${cc.settingsDrv} "$CLAUDE_CONFIG_DIR/settings.json"
                  tuios integration status claude-code --command ${tuiosExe} --json > status
                  cat status
                  jq -e '.[0].installed and .[0].current' status
                  jq -e '.[0].status_line.current' status
                  jq -e '.hooks.PreToolUse[0].hooks[0].command | contains("atuin")' ${cc.settingsDrv}
                  jq -e '.hooks.SessionStart[0].hooks[0].command | contains("rex")' ${cc.settingsDrv}
                  jq -e --arg s ${cc.statusline}/bin/claude-statusline \
                    '.statusLine.command | contains($s)' ${cc.settingsDrv}
                  jq -e --arg t ${tuiosExe} \
                    '.mcpServers.tuios.command == $t and .mcpServers.atuin != null' \
                    ${cc.konductorPlugin}/.mcp.json
                  touch $out
                '';
            # The configured tuios finds both harness integrations where
            # Konductor delivers them, in the store, through the
            # [agents.integrations] tables of its nix.toml: nothing is written
            # under HOME. OpenCode's CLI configuration loads the same plugin
            # directory tuios judged.
            tuios-integrations =
              let
                inherit (konductorConfig) opencode;
                tuiosExe = lib.getExe pkgs.tuios;
              in
              pkgs.runCommand "check-tuios-integrations"
                {
                  nativeBuildInputs = programs.tuios.packages ++ [ pkgs.jq ];
                  meta.timeout = 60;
                }
                ''
                  export HOME="$TMPDIR" XDG_CONFIG_HOME="$TMPDIR/config" XDG_STATE_HOME="$TMPDIR/state"
                  for harness in opencode claude-code; do
                    tuios integration status "$harness" --command ${tuiosExe} --json > "$harness"
                    cat "$harness"
                    jq -e '.[0].installed and .[0].current and .[0].declared' "$harness"
                    jq -e '.[0].mcp.installed and .[0].mcp.current' "$harness"
                  done
                  plugin=$(jq -er '.[0].path' opencode)
                  plugin=''${plugin%.js}
                  test -f "$plugin/tui.js"
                  jq -e --arg p "$plugin" 'any(.plugins[]; .package == $p)' ${opencode.tuiDrv}
                  jq -e '.exports["./tui"] == "./tui.js"' "$plugin/package.json"
                  touch $out
                '';
            # The binary starts, both terminfo names resolve from the
            # package, and the generated completions name the command. The
            # vendor flake's own checks cover the ELF patching.
            rex =
              pkgs.runCommand "check-rex"
                {
                  nativeBuildInputs = programs.rex.packages ++ [ pkgs.ncurses ];
                  meta.timeout = 60;
                }
                ''
                  export HOME="$TMPDIR" XDG_RUNTIME_DIR="$TMPDIR"
                  rex version > /dev/null
                  rex --autostart=false server device-policy > /dev/null
                  TERMINFO_DIRS=${programs.rex.package}/share/terminfo infocmp -1 xterm-rex > /dev/null
                  TERMINFO_DIRS=${programs.rex.package}/share/terminfo infocmp -1 rex > /dev/null
                  grep -q 'complete .*rex' ${programs.rex.package}/share/bash-completion/completions/rex
                  test -s ${programs.rex.package}/share/zsh/site-functions/_rex
                  test -s ${programs.rex.package}/share/fish/vendor_completions.d/rex.fish
                  grep -q '^Match exec' ${programs.rex.package}/share/rex/ssh_config.d/50-rex.conf
                  # Konductor's layered init loads rex-hx's four focus bindings
                  # and its three actions without errors (exit 1 on an error).
                  rex config check ${programs.rex.init} > init-check
                  grep -q '^bindings: 4$' init-check
                  grep -q '^actions: 3$' init-check
                  touch $out
                '';
            git =
              pkgs.runCommand "check-git"
                {
                  nativeBuildInputs = [ pkgs.git ];
                  meta.timeout = 60;
                }
                ''
                  git --version > /dev/null && touch $out
                '';
            jq =
              pkgs.runCommand "check-jq"
                {
                  nativeBuildInputs = [ pkgs.jq ];
                  meta.timeout = 60;
                }
                ''
                  jq --version > /dev/null && touch $out
                '';
            rg =
              pkgs.runCommand "check-rg"
                {
                  nativeBuildInputs = [ pkgs.ripgrep ];
                  meta.timeout = 60;
                }
                ''
                  rg --version > /dev/null && touch $out
                '';
            atuin =
              pkgs.runCommand "check-atuin"
                {
                  nativeBuildInputs = [ pkgs.atuin ];
                  meta.timeout = 60;
                }
                ''
                  atuin --version > /dev/null && touch $out
                '';
            starship =
              pkgs.runCommand "check-starship"
                {
                  nativeBuildInputs = [ pkgs.starship ];
                  meta.timeout = 60;
                }
                ''
                  starship --version > /dev/null && touch $out
                '';
            kubectl =
              pkgs.runCommand "check-kubectl"
                {
                  nativeBuildInputs = [ pkgs.unstable.kubectl ];
                  meta.timeout = 60;
                }
                ''
                  kubectl version --client > /dev/null && touch $out
                '';
            # The renderer's build runs cargo test, then tests/spec.sh as its
            # install check (src/config/tree/default.nix).
            tree = konductorConfig.tree.package;
            # rustfmt and clippy -D warnings on the same vendored sources.
            tree-lint = konductorConfig.tree.package.overrideAttrs {
              pname = "konductor-tree-lint";
              buildPhase = ''
                runHook preBuild
                cargo fmt --check -p konductor-tree
                cargo clippy -p konductor-tree --offline --all-targets --all-features -- -D warnings
                runHook postBuild
              '';
              doCheck = false;
              doInstallCheck = false;
              installPhase = "touch $out";
            };
          };

          # Bundle integration: verifies buildEnv composition succeeds without
          # collisions and the resulting env is a valid store path. This rebuilds
          # on any constituent change but catches collision regressions that
          # per-tool checks cannot detect.
          bundleCheck =
            pkgs.runCommand "check-bundle"
              {
                nativeBuildInputs = [ konductorEnv ];
                meta.timeout = 120;
              }
              ''
                test -d ${konductorEnv}/bin && touch $out
              '';

          # BeautifulRust upstream checks, Rust template policy, and skill
          # delivery, all on the pinned toolchain (src/checks/rust.nix).
          rustChecks = import ./src/checks/rust.nix {
            inherit pkgs lib;
            inherit (packages.languages) rustToolchain;
            inherit (konductorConfig.claude-code) practitionerPlugin;
            claude = konductorConfig.claude-code.package;
          };

          # Claude Code harness tunables: the shipped settings, the wrapper's
          # launch dispatch against a stub claude, and delivery of the module
          # options through each module (src/checks/claude-code.nix).
          claudeCodeChecks = import ./src/checks/claude-code.nix {
            inherit pkgs lib nixpkgs;
            inherit (konductorConfig) claude-code;
            inherit (inputs) home-manager;
            konductor = self;
          };

          # The OpenCode background service replaces a server a client started
          # while the unit was down (src/checks/opencode-service.nix).
          opencodeServiceChecks = import ./src/checks/opencode-service.nix {
            inherit pkgs lib;
            inherit (inputs) home-manager;
            konductor = self;
          };

          # Version blocks in docs and crate manifests (src/apps/sync-versions.nix):
          # apps.sync-versions rewrites them, checks.versions-sync gates drift.
          syncVersions = import ./src/apps/sync-versions.nix { inherit pkgs versions; };

          # Source quality gates: the same wrapped tools lefthook and runme
          # invoke. The flake source is git-tracked content only, so gitignored
          # trees (_sources/) are absent by construction. Filesets narrow each
          # check's input hash to the files it reads.
          nixSources = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.fileFilter (file: file.hasExt "nix") ./.;
          };
          lintChecks = {
            # treefmt --ci formats in place and fails on change, so it runs on a
            # writable copy. The sandbox has no .git: walk the filesystem. The
            # root is resolved by the config's tree-root-file (flake.nix) from
            # --working-dir; passing --tree-root as well is rejected by treefmt.
            treefmt = pkgs.runCommand "check-treefmt" { } ''
              cp -r --no-preserve=mode ${./.} source
              export HOME="$TMPDIR"
              ${lib.getExe konductorConfig.formatters.treefmt.package} \
                --ci --walk filesystem --working-dir source
              touch $out
            '';
            statix =
              pkgs.runCommand "check-statix" { nativeBuildInputs = [ konductorConfig.linters.statix.package ]; }
                ''
                  statix check ${nixSources}
                  touch $out
                '';
            deadnix =
              pkgs.runCommand "check-deadnix" { nativeBuildInputs = [ konductorConfig.linters.deadnix.package ]; }
                ''
                  deadnix --fail -- ${nixSources}
                  touch $out
                '';
            versions-sync = pkgs.runCommand "check-versions-sync" { } ''
              ${lib.getExe syncVersions.run} --check --root ${./.}
              touch $out
            '';
            # versions.nix names the locked nixpkgs' default Python series, the
            # one cache.nixos.org serves in full; another compiles from source.
            python-series =
              let
                pinned = versions.languages.python.version;
                default = pkgs.python3.pythonVersion;
              in
              pkgs.runCommand "check-python-series" { } ''
                if [ ${pinned} != ${default} ]; then
                  echo "languages.python.version is ${pinned}; the locked nixpkgs default is ${default}" >&2
                  echo "update src/lib/versions.nix, then run nix run .#sync-versions" >&2
                  exit 1
                fi
                touch $out
              '';
            # Keep repository formatting aligned with the packaged shfmt defaults.
            editorconfig =
              let
                expected = pkgs.writeText "editorconfig" (
                  "root = true\n\n" + konductorConfig.formatters.shfmt.editorconfig
                );
              in
              pkgs.runCommand "check-editorconfig" { } ''
                if ! diff -u ${expected} ${./.editorconfig}; then
                  echo ".editorconfig differs from src/config/formatters/shfmt.nix editorconfig" >&2
                  exit 1
                fi
                touch $out
              '';
            shfmt =
              pkgs.runCommand "check-shfmt"
                {
                  nativeBuildInputs = [ pkgs.bash ];
                }
                ''
                  ${lib.getExe pkgs.python3} ${./src/config/formatters/shfmt_test.py} \
                    ${lib.getExe konductorConfig.formatters.shfmt.package}
                  touch $out
                '';
            # Every extensionless script shfmt detects (shebang) is formatted by
            # treefmt, which matches paths, not shebangs.
            shell-discovery =
              pkgs.runCommand "check-shell-discovery"
                { nativeBuildInputs = [ konductorConfig.formatters.shfmt.package ]; }
                ''
                  listed=(${lib.escapeShellArgs konductorConfig.formatters.treefmt.shellIncludes})
                  missing=()
                  cd ${./.}
                  while IFS= read -r -d "" path; do
                    path=''${path#./}
                    case "$path" in
                      *.sh | *.bash) continue ;;
                    esac
                    found=0
                    for entry in "''${listed[@]}"; do
                      if [ "$entry" = "$path" ]; then
                        found=1
                      fi
                    done
                    if [ "$found" -eq 0 ]; then
                      missing+=("$path")
                    fi
                  done < <(shfmt -f=0 .)
                  if [ "''${#missing[@]}" -gt 0 ]; then
                    printf 'shell script missing from treefmt shellIncludes: %s\n' "''${missing[@]}" >&2
                    exit 1
                  fi
                  touch $out
                '';
          };
        in
        {
          inherit
            pkgs
            versions
            versionsJson
            packages
            programs
            devshells
            qcow2
            oci
            konductorConfig
            konductorEnv
            ciEnv
            toolChecks
            bundleCheck
            lintChecks
            rustChecks
            claudeCodeChecks
            opencodeServiceChecks
            syncVersions
            ;
        }
      );

      # Per-system output builder using the shared systemBindings table
      forAllSystems = f: lib.genAttrs supportedSystems (system: f system systemBindings.${system});

    in

    # Per-system outputs (devShells, packages, checks)
    {
      devShells = forAllSystems (
        system: sb:
        {
          # Independent of the renderer and harness closures, including during
          # deliberately failing regressions and compiler errors.
          tree-development = sb.pkgs.mkShell {
            packages = [
              sb.packages.languages.rustToolchain
              sb.pkgs.git
              sb.pkgs.eza
              sb.pkgs.ripgrep
              sb.pkgs.jq
              sb.pkgs.python3
              sb.pkgs.time
            ]
            ++ lib.optionals sb.pkgs.stdenv.hostPlatform.isLinux [
              sb.pkgs.strace
              sb.pkgs.heaptrack
              sb.pkgs.perf
            ];
          };
          inherit (sb.devshells)
            default
            python
            go
            node
            rust
            dev
            full
            ;
        }
        // lib.optionalAttrs (system == "x86_64-linux") {
          inherit (sb.devshells) konductor frontend;
        }
      );

      packages = forAllSystems (
        system: sb:
        {
          default = sb.konductorEnv;
          ci = sb.ciEnv;
          # Website data: nix build .#versions-json
          # Replaces nix eval --json shell commands in CI and mise tasks.
          versions-json = sb.versionsJson;

          # Maintenance targets reuse the exact devshell package set. Dependency
          # hashes can be refreshed with .#k0sctl.goModules.
          inherit (sb.pkgs)
            atuin
            beautiful-rust
            biome
            flakehub-push
            k0sctl
            rtk
            terminal-browser
            ;
          # The edition consumers opt into through konductor.rtk.package. The
          # expression must stay the documented override (src/modules/common.nix)
          # for its store path to match theirs in the cache.
          rtk-engine = sb.pkgs.rtk.override { withEngine = true; };
          opencode = sb.packages.opencode;
          claude-code = sb.konductorConfig.claude-code.package;
          ansible = sb.packages.ansible.package;
          python-env = sb.packages.pythonEnv;
          pulumi = sb.packages.languages.pulumiPkg.package;
          pulumi-cli = sb.packages.languages.pulumiPkg.cli;
          prettier-plugin-astro = sb.konductorConfig.formatters.prettier.astroPlugin;
          helix = sb.programs.helix.package;
          rex = sb.programs.rex.package;
          treefmt = sb.konductorConfig.formatters.treefmt.package;
          shfmt = sb.konductorConfig.formatters.shfmt.package;
          tree = sb.konductorConfig.tree.package;
          rust-toolchain = sb.packages.languages.rustToolchain;
          harness-skills = sb.konductorConfig.harness.skill.directory;
          claude-plugins = sb.konductorConfig.claude-code.marketplace;
        }
        # Present only when the forgejo-runner-src input is declared.
        // lib.optionalAttrs (sb.programs.forgejo.runner != null) {
          forgejo-runner = sb.programs.forgejo.runner;
        }
        // lib.optionalAttrs sb.pkgs.stdenv.hostPlatform.isLinux {
          oci = sb.oci.image;
          k0s = sb.pkgs.konductor.k0s;
        }
        // lib.optionalAttrs (system == "x86_64-linux") {
          qcow2 = sb.qcow2.image;
          code-server = sb.pkgs.code-server;
        }
      );

      # Functional checks: nix flake check
      # Per-tool checks depend only on their own closure (per-tool cache invalidation).
      # Bundle check verifies buildEnv composition (catches collisions).
      # Lint checks gate formatting (treefmt), Nix lints (statix), and dead
      # code (deadnix).
      checks = forAllSystems (
        _system: sb:
        sb.toolChecks
        // sb.lintChecks
        // sb.rustChecks
        // sb.claudeCodeChecks
        // sb.opencodeServiceChecks
        // {
          inherit (sb) bundleCheck;
        }
      );

      # nix fmt [paths] / nix fmt -- --ci: treefmt bound to every konductor
      # formatter, the same binary checks.treefmt and lefthook run.
      formatter = forAllSystems (_system: sb: sb.konductorConfig.formatters.treefmt.package);

      apps = forAllSystems (
        _system: sb: {
          update-artifacts =
            let
              app = import ./src/apps/update-artifacts.nix { inherit (sb) pkgs versions; };
            in
            {
              type = "app";
              program = lib.getExe app;
              meta.description = app.meta.description;
            };
          update-prettier-astro-lock =
            let
              app = import ./src/apps/update-prettier-astro-lock.nix { inherit (sb) pkgs versions; };
            in
            {
              type = "app";
              program = lib.getExe app;
              meta.description = app.meta.description;
            };
          sync-versions = {
            type = "app";
            program = lib.getExe sb.syncVersions;
            meta.description = sb.syncVersions.meta.description;
          };
        }
      );
    }

    # Cross-system outputs (modules, overlays, nixosConfigurations)
    // {
      overlays.default = lib.composeManyExtensions overlays;

      # NixOS configurations for live rebuilds on running VMs
      # Usage: sudo nixos-rebuild switch --flake .#konductor
      nixosConfigurations.konductor =
        let
          inherit (systemBindings."x86_64-linux") qcow2;
        in
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ qcow2.konductorModule ];
        };

      # NixOS module - standard flake output per `nix flake check --help`
      nixosModules = {
        konductor = import ./src/modules/nixos.nix;
        default = import ./src/modules/nixos.nix;
        # k0s Kubernetes distribution (services.k0s.*) — re-exported from
        # k0s-nix so konductor consumers get the module from one flake.
        # Disabled by default (mkEnableOption); on-demand capability.
        k0s = inputs.k0s-nix.nixosModules.default;
        # Forgejo Actions runner daemon (konductor.forgejoRunner.*); disabled
        # by default, consumer supplies konductor.forgejoRunner.package.
        forgejo-runner = import ./src/modules/forgejo-runner.nix;
      };

      # Home Manager module. `homeModules` is the output name `nix flake check`
      # recognizes (Nix 2.34 known-output list), so it is type-checked as a
      # module set instead of warning "unknown flake output".
      homeModules = {
        konductor = import ./src/modules/home-manager.nix;
        default = import ./src/modules/home-manager.nix;
      };

      # nix-darwin module; `darwinModules` is a known flake output name.
      darwinModules = {
        konductor = import ./src/modules/darwin.nix;
        default = import ./src/modules/darwin.nix;
      };

      # Project scaffolding: nix flake init -t github:braincraftio/konductor
      templates = {
        konductor = {
          path = ./templates/konductor;
          description = "Konductor standalone project with full devshell";
          welcomeText = ''
            # Konductor Project

            Run `direnv allow` to activate the development environment.

            First run will prompt to trust the cachix substituters.
            Accept to enable binary cache downloads.
          '';
        };
        workspace = {
          path = ./templates/workspace;
          description = "Konductor multi-repo workspace with child inheritance";
          welcomeText = ''
            # Konductor Workspace

            Run `direnv allow` to activate the development environment.

            Clone repos into this directory. Each repo with its own .envrc
            inherits WORKSPACE_ROOT, vault injection, and nix auth from
            this workspace via source_up_if_exists.
          '';
        };
        rust-application = {
          path = ./templates/rust-application;
          description = "Rust application on Konductor's Rust defaults (BeautifulRust lints)";
          welcomeText = ''
            # Konductor Rust application

            Run `direnv allow`, rename the package in Cargo.toml, then
            `cargo clippy --all-targets --all-features -- -D warnings`.
            Lints follow BeautifulRust; library-only lints are omitted.
          '';
        };
        rust-library = {
          path = ./templates/rust-library;
          description = "Rust library on Konductor's Rust defaults (BeautifulRust lints)";
          welcomeText = ''
            # Konductor Rust library

            Run `direnv allow`, rename the package in Cargo.toml, then
            `cargo clippy --all-targets --all-features -- -D warnings`.
            Lints are BeautifulRust's complete table.
          '';
        };
        default = self.templates.konductor;
      };
    };
}

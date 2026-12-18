# src/modules/home-manager.nix
# Home Manager module - full konductor development environment
#
# Provides the complete konductor experience in a persistent user environment:
# packages, IDE tools (helix, tuios), hermetic shell configuration
# (bash, starship, atuin, git), and environment variables.
#
# Rex is opt-in. A host may already run Rex from Superlogical's apt or rpm
# package, whose rex.socket starts the server, or from Rex.app on macOS,
# which runs the server and ships the CLI. A second rex on PATH, or a unit
# in ~/.config/systemd/user that shadows the packaged rex.service, breaks
# those setups. konductor.rex drives the vendor's home-manager module,
# imported from the rex input:
#   konductor.rex.enable         programs.rex: the CLI, ~/.terminfo entries
#                                and the ssh guard (needs programs.ssh.enable)
#   konductor.rex.package        the rex to install; null when Rex comes from
#                                elsewhere, which installs no binary or entry
#   konductor.rex.server.enable  services.rex: the personal server as a
#                                systemd user service, Linux only
#   konductor.rex.helix.enable   with the server: REX_CONFIG names
#                                Konductor's layered init, which loads
#                                rex-hx (Ctrl-h/j/k/l between Rex panes and
#                                Helix) and then ~/.config/rex/init.lua; the
#                                account's file stays its own
#   konductor.rex.helix.settings rex-hx setup{} options (move, resize,
#                                close, editor_names, wrap, …)
# services.rex.environment.REX_CONFIG set by the account replaces Konductor's.
#
# Usage in consumer flake.nix:
#   inputs.konductor.url = "github:braincraftio/konductor";
#
#   homeConfigurations."user" = home-manager.lib.homeManagerConfiguration {
#     modules = [
#       konductor.homeModules.default
#       { konductor.enable = true; }
#     ];
#     extraSpecialArgs = { inherit (inputs) konductor; };
#   };
#
# The konductor flake input is passed via extraSpecialArgs to provide
# access to catppuccin theme sources (same pattern as devshells + qcow2).

{
  config,
  pkgs,
  lib,
  konductor,
  ...
}:

let
  common = import ./common.nix { inherit lib; };
  cfg = config.konductor;
  versions = import ../lib/versions.nix;

  # Catppuccin theme sources from catppuccin/nix flake
  # Same pattern as src/devshells/default.nix:34 and src/qcow2/default.nix:36
  catppuccinSources = konductor.inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};

  # Config provides wrapped tools with hermetic configuration
  konductorConfig = import ../config {
    inherit
      pkgs
      lib
      versions
      catppuccinSources
      ;
    claudeCode = common.mkClaudeCode cfg.claude-code;
    opencodeSettings = cfg.opencode.settings;
    opencodeCliSettings = cfg.opencode.cli;
    opencodeEnvironment = cfg.opencode.environment;
    opencodePackage = cfg.opencode.package;
    rtkEnable = cfg.rtk.enable;
    rtkSettings = cfg.rtk.settings;
    rtkPackage = cfg.rtk.package;
    rtkPosthook = cfg.rtk.posthook.enable;
    atuinSettings = common.mkAtuinSettings cfg.atuin;
    atuinPackage = cfg.atuin.package;
  };

  # Programs (helix, tuios, rex) — needs flake inputs (catppuccin, helix-plugins, forgejo, rex)
  programs = import ../programs {
    inherit pkgs;
    inherit (konductor) inputs;
    inherit (konductor.inputs.nixpkgs) lib;
    config = konductorConfig;
    inherit (packages) languages;
  };

  # Packages for IDE tools
  packages = import ../packages {
    inherit pkgs lib versions;
    config = konductorConfig;
  };
in
{
  imports = [ konductor.inputs.rex.homeManagerModules.default ];

  options.konductor = lib.recursiveUpdate (common.mkOptions { inherit pkgs; }) {
    rex = {
      enable = lib.mkEnableOption "Rex through the vendor's home-manager module (CLI, terminfo, ssh guard)";
      package = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = programs.rex.package;
        defaultText = lib.literalExpression "konductor.packages.\${system}.rex";
        description = ''
          The rex to install: Konductor's build of the vendor release with
          shell completions. null when Rex is installed another way, such as
          the apt or rpm package or Rex.app; the module then installs no
          binary, terminfo entry or ssh guard.
        '';
      };
      server.enable = lib.mkEnableOption ''
        the personal Rex server as a systemd user service (Linux only). Leave
        off on a host whose distro package provides rex.socket and
        rex.service; this unit would shadow them
      '';
      helix = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = ''
            Whether Konductor's Rex configuration loads rex-hx, so Ctrl-h/j/k/l
            pass to a Helix pane and move Rex focus from every other pane. The
            configuration reaches the server that konductor.rex.server.enable
            runs, and loads ~/.config/rex/init.lua after Konductor's bindings,
            so that file can rebind or unbind them.
          '';
        };
        settings = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          example = lib.literalExpression ''
            {
              move = true;
              resize = true;
              close = "alt+w";
            }
          '';
          description = ''
            Options for rex-hx's setup() in rex/rex-hx.lua: focus, move, resize
            and close keys, wrap, prevent_zoom_exit, resize_amount,
            editor_names and ps_fallback. Rendered with lib.generators.toLua.
          '';
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.rex.server.enable -> cfg.rex.enable;
        message = "konductor.rex.server.enable requires konductor.rex.enable.";
      }
      {
        assertion = cfg.rex.server.enable -> cfg.rex.package != null;
        message = ''
          konductor.rex.server.enable requires konductor.rex.package. With
          package = null, Rex comes from elsewhere, and its own units run the
          server.
        '';
      }
    ];

    services.rex = {
      inherit (cfg.rex.server) enable;
      environment.REX_CONFIG = lib.mkDefault (
        toString (
          programs.rex.mkInit {
            helix = cfg.rex.helix.enable;
            inherit (cfg.rex.helix) settings;
          }
        )
      );
    };

    home = {
      # Full devshell packages (SSOT: packages/default.nix fullPackages)
      packages =
        common.mkPackages {
          inherit
            pkgs
            lib
            versions
            catppuccinSources
            ;
          claudeCode = common.mkClaudeCode cfg.claude-code;
          opencodeSettings = cfg.opencode.settings;
          opencodeCliSettings = cfg.opencode.cli;
          opencodeEnvironment = cfg.opencode.environment;
          opencodePackage = cfg.opencode.package;
          rtkEnable = cfg.rtk.enable;
          rtkSettings = cfg.rtk.settings;
          rtkPackage = cfg.rtk.package;
          rtkPosthook = cfg.rtk.posthook.enable;
          atuinSettings = common.mkAtuinSettings cfg.atuin;
          atuinPackage = cfg.atuin.package;
        }
        # IDE programs: helix, tuios
        ++ common.mkPrograms { inherit programs packages; }
        # Atuin shell history (mirrors konductor.nix:47)
        ++ konductorConfig.shell.atuin.packages;

      # Config files: starship, atuin (bash/readline/inputrc via programs.bash)
      file = common.mkHomeFiles { config = konductorConfig; };

      # Full environment — mirrors konductor.nix env (lines 138-161) + shellHook exports (lines 60-110)
      sessionVariables =
        common.mkFullEnv {
          config = konductorConfig;
          sslCertFile =
            if pkgs.stdenv.hostPlatform.isDarwin then
              "/etc/ssl/cert.pem"
            else
              "/etc/ssl/certs/ca-certificates.crt";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux (packages.konductor.env pkgs)
        // konductorConfig.shell.ssh.env
        // programs.tuios.env
        # LD_LIBRARY_PATH disabled in home.sessionVariables — on non-NixOS the
        # nix glibc 2.42 libpthread poisons system binaries (glibc 2.39),
        # crashing the compositor and display manager. Devshells set this
        # via shellHook where the entire environment is nix-controlled.
        # // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        #   LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath [
        #     pkgs.stdenv.cc.cc.lib
        #     pkgs.xz
        #     pkgs.zstd
        #   ]}";
        # }
        // konductorConfig.opencode.env
        // {
          # Language env vars — mirrors konductor.nix:144-153
          UV_SYSTEM_PYTHON = "1";
          PYTHONDONTWRITEBYTECODE = "1";
          GO111MODULE = "on";
          CGO_ENABLED = "1";
          NODE_ENV = "development";
          RUST_BACKTRACE = "1";
          # Shell identity
          KONDUCTOR_SHELL = "konductor";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          # Docker — mirrors konductor.nix:101 and packages/konductor.nix:55
          DOCKER_HOST = "unix:///var/run/docker.sock";
        };

      shellAliases = common.mkAliases;
    };

    programs = {
      bash = common.mkBashConfig;
      readline = common.mkReadlineConfig;
      rex = {
        inherit (cfg.rex) enable package;
      };
    };
  };
}

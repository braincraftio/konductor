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
# konductor.opencode.service runs the wrapped opencode as the OpenCode
# background service (`opencode serve --service`, the server plain `opencode`
# clients discover and attach to) in the `opencode` systemd user unit, Linux
# only. hostname/port/cors become serve flags, which override
# ~/.config/opencode/service.json; the server password stays OpenCode-managed
# in that file. Exposing it beyond loopback (e.g. tailscale serve) is the
# host's concern.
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
    opencode.service = {
      enable = lib.mkEnableOption ''
        the OpenCode background service as a systemd user unit (Linux only):
        Konductor's wrapped `opencode serve --service`, the server a plain
        `opencode` discovers through its registration under
        $XDG_STATE_HOME/opencode and attaches to. Restarted whenever it exits;
        with lingering it runs from boot and across logout
      '';
      hostname = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "0.0.0.0";
        description = ''
          Listen address (--hostname). null keeps OpenCode's service.json value,
          else 127.0.0.1. A value here overrides `opencode service set hostname`.
        '';
      };
      port = lib.mkOption {
        type = lib.types.nullOr lib.types.port;
        default = null;
        description = ''
          Listen port (--port). null keeps OpenCode's service.json value, else
          the channel default (49374 for release builds). A value here overrides
          `opencode service set port`.
        '';
      };
      cors = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [ "https://quartz.example.ts.net" ];
        description = "Additional allowed CORS origins (--cors, repeated); empty keeps service.json.";
      };
      environmentFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "/run/user/1000/secrets/opencode";
        description = ''
          Runtime path to a systemd EnvironmentFile (KEY=VALUE lines), for
          provider credentials. A string, never a Nix path, so the file is not
          copied into the store. The server password is not set here: OpenCode
          generates it once and keeps it in ~/.config/opencode/service.json,
          where discovering clients read it.
        '';
      };
    };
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
        assertion = cfg.opencode.service.enable -> pkgs.stdenv.hostPlatform.isLinux;
        message = "konductor.opencode.service.enable is Linux only (systemd user unit).";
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

    # The unit's environment is systemd's, not a login shell's: the launcher
    # sources hm-session-vars.sh so the server, and every tool shell it spawns,
    # sees the same Konductor environment and profile PATH as an interactive
    # shell. ExecStart is the wrapped opencode (packages.opencode), which also
    # exports OPENCODE_CONFIG and the harness variables itself.
    #
    # An open client starts its own server as soon as the registration is gone,
    # which includes every restart of this unit. `serve --service` exits 0 when
    # it finds a registered server, so without the stop the unit would restart
    # forever beside a server running the client's version and environment. The
    # stop ends that server and its persistent terminals; it is a no-op when
    # none is registered. If a client wins the port again, Restart repeats it.
    systemd.user.services.opencode = lib.mkIf cfg.opencode.service.enable {
      Unit = {
        Description = "OpenCode background service (opencode serve --service)";
        After = [ "network.target" ];
      };
      Service = {
        ExecStart = lib.getExe (
          pkgs.writeShellApplication {
            name = "konductor-opencode-service";
            text = ''
              # hm-session-vars.sh expands unset variables (XCURSOR_PATH,
              # XDG_DATA_DIRS, ...) without defaults; source it without nounset.
              set +u
              # shellcheck disable=SC1091
              . "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
              set -u
              export PATH="${config.home.profileDirectory}/bin''${PATH:+:''${PATH}}"
              ${lib.getExe packages.opencode} service stop
              exec ${
                lib.escapeShellArgs (
                  [
                    (lib.getExe packages.opencode)
                    "serve"
                    "--service"
                  ]
                  ++ lib.optionals (cfg.opencode.service.hostname != null) [
                    "--hostname"
                    cfg.opencode.service.hostname
                  ]
                  ++ lib.optionals (cfg.opencode.service.port != null) [
                    "--port"
                    (toString cfg.opencode.service.port)
                  ]
                  ++ lib.concatMap (origin: [
                    "--cors"
                    origin
                  ]) cfg.opencode.service.cors
                )
              }
            '';
          }
        );
        Restart = "always";
        RestartSec = 5;
      }
      // lib.optionalAttrs (cfg.opencode.service.environmentFile != null) {
        EnvironmentFile = cfg.opencode.service.environmentFile;
      };
      Install.WantedBy = [ "default.target" ];
    };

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
        # hm-session-vars.sh writes each value inside double quotes unescaped;
        # the harness values carry JSON (OPENCODE_CLI_CONFIG_CONTENT, with
        # quotes and "$schema"), escaped as home-manager's programs.opencode
        # does for the same variables.
        // lib.mapAttrs (
          _:
          lib.escape [
            "\\"
            "\""
            "$"
            "`"
          ]
        ) konductorConfig.opencode.env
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

# src/checks/opencode-service.nix
# Offline check of konductor.opencode.service (src/modules/home-manager.nix).
#
#   opencode-service-takeover  the launcher the module puts in ExecStart
#                              replaces an OpenCode server that already holds
#                              the registration and port, and stays running as
#                              the registered server
#
# Linux only: the option is a systemd user unit.

{
  pkgs,
  lib,
  # The Konductor flake (modules, inputs) and the evaluator for its module.
  konductor,
  home-manager,
}:

let
  # The launcher sources hm-session-vars.sh by absolute profile path, so the
  # home directory is one the build sandbox can create.
  homeDirectory = "/tmp/opencode-service-check";

  home =
    (home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = { inherit konductor; };
      modules = [
        konductor.homeModules.default
        {
          konductor = {
            enable = true;
            opencode.service.enable = true;
          };
          home = {
            username = "check";
            inherit homeDirectory;
            stateVersion = "25.11";
          };
        }
      ];
    }).config;

  launcher = toString home.systemd.user.services.opencode.Service.ExecStart;
in
lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  opencode-service-takeover =
    pkgs.runCommand "check-opencode-service-takeover"
      {
        nativeBuildInputs = [ pkgs.jq ];
        meta.timeout = 180;
      }
      ''
        export HOME=${homeDirectory}
        profile=${home.home.profileDirectory}
        mkdir -p "$HOME" "$profile/etc/profile.d"
        touch "$profile/etc/profile.d/hm-session-vars.sh"
        registration="$HOME/.local/state/opencode/service.json"

        registered_pid() {
          jq -r '.pid' "$registration" 2> /dev/null || true
        }

        # await <pid> <log>: <pid> becomes the registered server while alive.
        await() {
          for _ in $(seq 600); do
            if [ "$(registered_pid)" = "$1" ]; then
              return 0
            fi
            if ! kill -0 "$1" 2> /dev/null; then
              echo "$2: server $1 exited without registering" >&2
              cat "$2" >&2
              return 1
            fi
            sleep 0.1
          done
          echo "$2: server $1 did not register within 60 s" >&2
          cat "$2" >&2
          return 1
        }

        trap 'kill $(jobs -p) 2> /dev/null || true' EXIT

        # The server an open client starts while the unit is stopped.
        ${lib.getExe pkgs.opencode} serve --service > incumbent.log 2>&1 &
        incumbent=$!
        await "$incumbent" incumbent.log

        ${launcher} > unit.log 2>&1 &
        unit=$!
        await "$unit" unit.log

        if kill -0 "$incumbent" 2> /dev/null; then
          echo "the previous server $incumbent is still running" >&2
          exit 1
        fi
        touch $out
      '';
}

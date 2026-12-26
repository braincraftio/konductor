# src/checks/claude-code.nix
# Offline checks of the Claude Code harness tunables (src/harness/claude-code).
#
#   claude-code-settings  the shipped settings.json holds the 1M auto-compact
#                         window with idle compaction off, and carries no `env`
#                         block (Konductor's environment defaults are launch
#                         defaults, which the caller's environment overrides)
#   claude-code-wrapper   claude-wrapper-test.sh against the wrapper built
#                         around a stub `claude`: launch-environment defaults,
#                         baked flags, the plugin switch, the runtime settings
#                         layer and a preset CLAUDE_CONFIG_DIR
#   claude-code-rejects   evaluation refuses a flag the wrapper dispatches
#                         itself and a launch variable that is not a shell name
#   claude-code-{home,nixos,darwin}-module
#                         konductor.claude-code.{package,settings,environment,
#                         flags} declared in each module reach the wrapper it
#                         installs; managedSettings reaches the system path
#
# Not covered here (needs credentials): a model session that reports the
# effective window. `/context` in a session shows it.

{
  pkgs,
  lib,
  claude-code,
  # The Konductor flake (modules, inputs) and the evaluators for its modules.
  konductor,
  nixpkgs,
  home-manager,
}:

let
  # Prints its arguments and exported environment, one line each.
  stub = pkgs.writeShellApplication {
    name = "claude";
    text = ''
      for argument in "$@"; do
        printf 'ARG:%s\n' "$argument"
      done
      while IFS= read -r assignment; do
        printf 'ENV:%s\n' "$assignment"
      done < <(${lib.getExe' pkgs.coreutils "env"})
    '';
  };

  # Fixture values claude-wrapper-test.sh asserts on.
  fixture = claude-code.extend (
    _final: prev: {
      claudePackage = stub;
      env = lib.recursiveUpdate prev.env {
        KONDUCTOR_CHECK_VALUE = ''it's $HOME "quoted"'';
        COLORTERM = null;
      };
      flags = prev.flags ++ [
        "--effort"
        "two words"
      ];
    }
  );

  evaluates =
    change: (builtins.tryEval (claude-code.extend (_final: _prev: change)).package.drvPath).success;

  # Runs one assertion; on failure its command line is the last log line.
  expect = ''
    expect() {
      if ! "$@" > /dev/null; then
        echo "check failed: $*" >&2
        exit 1
      fi
    }
  '';

  # One declaration, given to every module; each must deliver it to the wrapper.
  declared = {
    konductor = {
      enable = true;
      claude-code = {
        package = stub;
        settings.effortLevel = "high";
        environment = {
          KONDUCTOR_MODULE_CHECK = "declared";
          COLORTERM = null;
        };
        flags = [
          "--effort"
          "max"
        ];
      };
    };
  };
  managed.konductor.claude-code.managedSettings.enforceAvailableModels = true;

  wrapperIn =
    packages:
    lib.findFirst (
      package: package ? launchDefaults
    ) (throw "no Konductor claude wrapper in the module's packages") packages;

  # The wrapper a module installs carries the declaration.
  delivers =
    name: wrapper:
    assert lib.assertMsg (
      wrapper.unwrapped == stub
    ) "${name}: konductor.claude-code.package did not reach the wrapper";
    pkgs.runCommand "check-claude-code-${name}"
      {
        nativeBuildInputs = [ pkgs.jq ];
        meta.timeout = 60;
      }
      ''
        ${expect}
        expect jq -e '.effortLevel == "high"' ${wrapper.settings}
        expect jq -e '.autoCompactWindow == 1000000' ${wrapper.settings}
        expect grep -xF '    export KONDUCTOR_MODULE_CHECK=declared' ${wrapper.launchDefaults}
        expect grep -F 'ANTHROPIC_DEFAULT_OPUS_MODEL' ${wrapper.launchDefaults}
        if grep -F 'COLORTERM' ${wrapper.launchDefaults}; then
          echo "check failed: a null environment value did not remove COLORTERM" >&2
          exit 1
        fi
        expect grep -xF 'konductor_flags=(--effort max)' ${wrapper.launchDefaults}
        touch $out
      '';

  home =
    (home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = { inherit konductor; };
      modules = [
        konductor.homeModules.default
        declared
        {
          home = {
            username = "check";
            homeDirectory = "/home/check";
            stateVersion = "25.11";
          };
        }
      ];
    }).config;

  nixos =
    (nixpkgs.lib.nixosSystem {
      specialArgs = { inherit konductor; };
      modules = [
        konductor.nixosModules.default
        declared
        managed
        { nixpkgs.pkgs = pkgs; }
      ];
    }).config;

  # nix-darwin is not a flake input: the module is evaluated against the three
  # options it sets.
  darwin =
    (lib.evalModules {
      specialArgs = { inherit pkgs konductor; };
      modules = [
        konductor.darwinModules.default
        declared
        managed
        {
          options = {
            environment.systemPackages = lib.mkOption { type = lib.types.listOf lib.types.package; };
            environment.variables = lib.mkOption { type = lib.types.attrsOf lib.types.str; };
            system.activationScripts.postActivation.text = lib.mkOption { type = lib.types.lines; };
          };
        }
      ];
    }).config;

  nixosManaged = nixos.environment.etc."claude-code/managed-settings.d/10-konductor.json";
in
{
  claude-code-home-module = delivers "home-module" (wrapperIn home.home.packages);

  claude-code-darwin-module =
    assert lib.assertMsg (
      builtins.match ".*install -m 0444 /nix/store/[^ ]*-konductor-managed-settings\\.json \"/Library/Application Support/ClaudeCode/managed-settings\\.d/10-konductor\\.json\"\n.*" darwin.system.activationScripts.postActivation.text
      != null
    ) "darwin: managed settings are not installed on activation";
    delivers "darwin-module" (wrapperIn darwin.environment.systemPackages);
}
// lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  claude-code-nixos-module =
    assert lib.assertMsg (nixosManaged.mode == "0444") "nixos: managed settings must be a copied file";
    (delivers "nixos-module" (wrapperIn nixos.environment.systemPackages)).overrideAttrs (previous: {
      buildCommand = ''
        ${expect}
        expect jq -e '.enforceAvailableModels == true' ${nixosManaged.source}
      ''
      + previous.buildCommand;
    });
}
// {
  claude-code-settings =
    pkgs.runCommand "check-claude-code-settings"
      {
        nativeBuildInputs = [ pkgs.jq ];
        meta.timeout = 60;
      }
      ''
        ${expect}
        expect jq -e '.autoCompactWindow == 1000000' ${claude-code.settingsDrv}
        expect jq -e '.idleCompaction == false' ${claude-code.settingsDrv}
        expect jq -e '.model == "claude-opus-5-6"' ${claude-code.settingsDrv}
        expect jq -e '.modelSettings[.model].effortLevel == .effortLevel' ${claude-code.settingsDrv}
        expect jq -e 'has("env") | not' ${claude-code.settingsDrv}
        expect jq -e '.permissions.ask | index("Bash(git -C:*)")' ${claude-code.settingsDrv}
        expect jq -e '[.permissions.allow[] | select(startswith("Bash(git -C") or . == "Bash" or . == "Bash(*)" or . == "Bash(git:*)" or . == "Bash(git *)")] == []' ${claude-code.settingsDrv}
        expect jq -e '.["$schema"] | startswith("https://")' ${claude-code.settingsDrv}
        touch $out
      '';

  claude-code-wrapper =
    pkgs.runCommand "check-claude-code-wrapper"
      {
        meta.timeout = 60;
      }
      ''
        bash ${./claude-wrapper-test.sh} ${lib.getExe fixture.package}
        touch $out
      '';

  claude-code-rejects =
    assert lib.assertMsg (evaluates { }) "the unmodified harness must evaluate";
    assert lib.assertMsg (
      !evaluates {
        flags = [
          "--settings"
          "x"
        ];
      }
    ) "flags accepted --settings";
    assert lib.assertMsg (
      !evaluates { flags = [ "--append-system-prompt=x" ]; }
    ) "flags accepted --append-system-prompt";
    assert lib.assertMsg (!evaluates { env."BAD-NAME" = "1"; }) "env accepted a non-shell name";
    pkgs.runCommand "check-claude-code-rejects" { } "touch $out";
}

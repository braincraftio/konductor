# src/devshells/dev.nix
# Human workflow shell with IDE tools
# Adds helix + tuios + rex + forgejo-cli for interactive development
#
# Package composition defined in: ../packages/
# SSH config from: ../config/shell/ssh.nix
# OpenCode theme from: ../harness/opencode/

{
  baseShell,
  packages,
  programs,
  config,
  ...
}:

baseShell.overrideAttrs (old: {
  name = "dev";

  # packages.idePackages from ./packages.nix (single source of truth)
  # plus helix, tuios, rex, and forgejo-cli from programs
  # Using nativeBuildInputs (where mkShell's `packages` attribute is merged)
  nativeBuildInputs =
    old.nativeBuildInputs
    ++ programs.helix.packages
    ++ programs.tuios.packages
    ++ programs.rex.packages
    ++ programs.forgejo.cliPackages
    ++ packages.idePackages;

  shellHook = old.shellHook + ''
    # SSH identity detection (dynamic, needs $HOME)
    ${config.shell.ssh.shellHook}

    # OpenCode theme (empty hook, config in opencode.json)
    ${config.opencode.shellHook}

    # Program hooks (helix and tuios are empty; rex sets TERMINFO_DIRS)
    ${programs.helix.shellHook}
    ${programs.tuios.shellHook}
    ${programs.rex.shellHook}

    echo "IDE ready: hx, tuios, rex, forgejo-cli"

    # Clean up shellHook from env output
    unset shellHook
  '';

  # Note: `name` cannot be in env (conflicts with mkShell's name attribute)
  env =
    old.env
    // {
      KONDUCTOR_SHELL = "dev";
    }
    // config.shell.ssh.env
    // config.opencode.env
    // programs.tuios.env;
})

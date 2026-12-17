# src/devshells/dev.nix
# Human workflow shell with IDE tools
# Adds neovim + tuios + forgejo-cli for interactive development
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
  # plus neovim, tuios, and forgejo-cli from programs
  # Using nativeBuildInputs (where mkShell's `packages` attribute is merged)
  nativeBuildInputs =
    old.nativeBuildInputs
    ++ programs.neovim.packages
    ++ programs.tuios.packages
    ++ programs.forgejo.cliPackages
    ++ packages.idePackages;

  shellHook = old.shellHook + ''
    # SSH identity detection (dynamic, needs $HOME)
    ${config.shell.ssh.shellHook}

    # OpenCode theme (empty hook, config in opencode.json)
    ${config.opencode.shellHook}

    # Program hooks (neovim and tuios are empty now)
    ${programs.neovim.shellHook}
    ${programs.tuios.shellHook}

    echo "IDE ready: nvim, tuios, forgejo-cli"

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

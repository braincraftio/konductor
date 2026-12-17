# src/lib/shell-content.nix
# SSOT for shell configuration content strings
# Uses centralized env.nix and aliases.nix

let
  versions = import ./versions.nix;
  env = import ./env.nix;
  aliases = import ./aliases.nix;

in
{ lib }:
let
  # Convert aliases attrset to shell alias commands
  aliasesToShellCommands = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: value: "    alias ${name}='${value}'") aliases
  );

  # Common shell setup (history, options, prompts)
  commonShellSetup = ''
        [[ $- != *i* ]] && return

        # Shell history settings
        shopt -s histappend

        # Shell options
        shopt -s checkwinsize
        shopt -s globstar 2>/dev/null || true
        shopt -s cdspell 2>/dev/null || true

        # Aliases
    ${aliasesToShellCommands}

        # Starship prompt (skip on dumb terminals)
        if command -v starship >/dev/null 2>&1 && [ -t 0 ] && [[ "''${TERM:-dumb}" != "dumb" ]]; then
          eval "$(starship init bash)"
        fi

        # Direnv
        if command -v direnv >/dev/null 2>&1; then
          eval "$(direnv hook bash)"
        fi

        # Atuin shell history (must be after other shell integrations)
        if command -v atuin >/dev/null 2>&1; then
          eval "$(atuin init bash)"
        fi
  '';

  # Environment variable exports for standalone shells (containers, VMs)
  envExports = ''
    # Locale (hardcoded for hermetic environments without /etc/default/locale)
    export LANG=C.UTF-8
    export LC_ALL=C.UTF-8

    # Editor
    export EDITOR=${env.EDITOR}
    export VISUAL=${env.VISUAL}
    export PAGER=${env.PAGER}
    export BAT_STYLE=${env.BAT_STYLE}

    # Terminal
    export TERM=${env.TERM}

    # History
    export HISTSIZE=${env.HISTSIZE}
    export HISTFILESIZE=${env.HISTFILESIZE}
    export HISTCONTROL=${env.HISTCONTROL}
  '';

in
{
  # Bashrc for devshells - env vars set by mkShell
  bashrcContentDevshell = commonShellSetup;

  # Bashrc for containers/VMs - includes env var exports
  bashrcContentStandalone = envExports + "\n" + commonShellSetup;

  # Bash profile content
  bashProfileContent = ''
    # Source system profile for environment setup (proxy, paths, etc.)
    # On macOS with nix-darwin, /etc/bashrc already sources set-environment
    # which sets PATH, env vars, etc. Re-sourcing /etc/profile would re-run
    # /usr/libexec/path_helper which puts /usr/bin:/bin before Nix paths,
    # undoing the correct PATH ordering set by nix-darwin.
    # If nix paths are already on PATH (inherited from the desktop session
    # via systemd environment generators or PAM), pre-set the nix-daemon.sh
    # guard so /etc/profile doesn't prepend them again. The guard is a plain
    # shell variable in nix-daemon.sh (not exported), so it resets in every
    # new process — we must set it before sourcing /etc/profile.
    if [[ ":$PATH:" == *"/.nix-profile/bin:"* ]]; then
      __ETC_PROFILE_NIX_SOURCED=1
    fi

    if [ -f /etc/profile ] && [ "$(uname)" != "Darwin" ]; then
      source /etc/profile
    fi

    # Export the guard so child processes (tuios panes, subshells) that
    # re-source /etc/profile also skip the nix-daemon.sh PATH prepend.
    export __ETC_PROFILE_NIX_SOURCED=1

    # Source home-manager session variables (ATUIN_CONFIG_DIR, BASH_ENV, etc.)
    # Required for standalone home-manager; NixOS/darwin set these via PAM
    if [ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]; then
      source "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
    elif [ -f "$HOME/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh" ]; then
      source "$HOME/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh"
    elif [ -f "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh" ]; then
      source "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh"
    fi

    # Deduplicate XDG_DATA_DIRS — nix.sh and hm-session-vars.sh both prepend
    # nix store paths, and hm-session-vars re-sources nix.sh, causing 7x
    # duplication of .nix-profile/share and nix/profiles/default/share.
    # The COSMIC launcher indexes each XDG_DATA_DIRS entry independently,
    # so duplicates produce duplicate entries in the application launcher.
    if [ -n "''${XDG_DATA_DIRS:-}" ]; then
      XDG_DATA_DIRS="$(printf '%s' "$XDG_DATA_DIRS" | awk -v RS=: -v ORS=: '!seen[$0]++')"
      XDG_DATA_DIRS="''${XDG_DATA_DIRS%:}"
      export XDG_DATA_DIRS
    fi

    # Source user bashrc for aliases and shell config
    if [ -f ~/.bashrc ]; then
      source ~/.bashrc
    fi
  '';

  # Inputrc content
  inputrcContent = ''
    set enable-keypad on
    set input-meta on
    set output-meta on
    set convert-meta off
    "\e[A": previous-history
    "\e[B": next-history
    "\e[C": forward-char
    "\e[D": backward-char
    "\e[H": beginning-of-line
    "\e[F": end-of-line
    "\e[3~": delete-char
    set completion-ignore-case on
    set show-all-if-ambiguous on
    set colored-stats on
  '';

  # Gitconfig content
  gitconfigContent = ''
    [init]
        defaultBranch = main
    [core]
        editor = ${env.EDITOR}
        pager = bat
    [color]
        ui = auto
    [pull]
        rebase = true
    [credential]
        helper =
        helper = cache --timeout=3600
    [credential "https://github.com"]
        helper =
        helper = !gh auth git-credential
    [credential "https://git.braincraft.io"]
        helper =
        helper = cache --timeout=3600
    [alias]
        st = status
        co = checkout
        br = branch
        ci = commit
        lg = log --oneline --graph --decorate
    [safe]
        directory = /opt/konductor
        directory = /workspace
        directory = *
  '';

  # NOTE: Starship config is SSOT in src/config/shell/starship.toml
  # Access via: config.shell.starship.configContent

  # Welcome message content
  welcomeMessageContent = ''
    echo ""
    echo "╔══════════════════════════════════════════════╗"
    echo "║        Konductor Development Container       ║"
    echo "╚══════════════════════════════════════════════╝"
    echo ""
    echo "Languages:"
    echo "  Python ${versions.languages.python.version}  |  Go ${versions.languages.go.version}"
    echo "  Node.js ${versions.languages.node.version}  |  Rust ${versions.languages.rust.version}"
    echo ""
    echo "Editor: ${env.EDITOR} (Helix with LSP, pickers, Steel plugins)"
    echo "Tools:  git, gh, lazygit, fzf, ripgrep, fd, bat"
    echo ""
    echo "Commands:"
    echo "  mise run help    - All available tasks"
    echo "  hx               - Launch Helix"
    echo ""
  '';
}

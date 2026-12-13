# src/programs/tuios/default.nix
# tuios terminal multiplexer with the Konductor configuration.
#
# Configuration delivery:
#   tuios has no --config flag. It resolves tuios/config.toml through
#   XDG_CONFIG_HOME, then XDG_CONFIG_DIRS (internal/config/userconfig.go,
#   GetConfigPath). The wrapper prefixes XDG_CONFIG_DIRS with a store
#   directory whose tuios/config.toml includes, in order:
#     1. konductor.toml          read-only Konductor settings (this file)
#     2. ?~/.config/tuios/local.toml   optional, writable, wins over 1
#   Settings-page and set-config writes go to local.toml when it exists
#   (CONFIGURATION.md "Where tuios writes a change"). A user-owned
#   ~/.config/tuios/config.toml takes precedence over the whole store
#   config, as `tmux -f` bypassed the tmux wrapper.
#
# Pane navigation:
#   Ctrl-h/j/k/l are the terminal-mode focus keys. With nvim_navigation on,
#   tuios forwards them to a focused pane whose program announced itself over
#   the navigator protocol. That program moves inside its own splits and hands
#   the edge back with OSC 7777;tuios-nvim-navigator;focus;<direction>, as
#   KEYBINDINGS.md "Neovim pane navigation" specifies. Every other pane moves
#   tuios focus directly.

{ pkgs, lib, ... }:

let
  theme = import ../../lib/theme.nix;
  toml = pkgs.formats.toml { };

  # Pane shell: no preferred_shell. The attaching client's $SHELL becomes the
  # session's shell (internal/session/daemon_handlers.go handleAttach), and
  # tuios starts bash/zsh with its own rc file, which reads ~/.bashrc and adds
  # the OSC 133 prompt marks that `tuios run`, `capture-pane --last-command`
  # and `wait-for` read (internal/shellinteg). Marks are added only for a
  # shell named bash or zsh, so a wrapper script would lose them. ~/.bashrc is
  # the Konductor bashrc in the VM, OCI image and home-manager module.

  # Dock components: slow-churn context formerly in the tmux status bar.
  dockGit = pkgs.writeShellApplication {
    name = "konductor-dock-git";
    runtimeInputs = [
      pkgs.git
      pkgs.jq
      pkgs.tuios
    ];
    text = ''
      dir=$(tuios list-windows --json 2>/dev/null |
        jq -r '.windows[] | select(.focused) | .cwd // empty' 2>/dev/null) || dir=""
      [ -n "$dir" ] || exit 0
      branch=$(git -C "$dir" branch --show-current 2>/dev/null) || exit 0
      [ -n "$branch" ] || exit 0
      printf '󰊢 %.20s\n' "$branch"
    '';
  };

  dockKube = pkgs.writeShellApplication {
    name = "konductor-dock-kube";
    runtimeInputs = [ pkgs.unstable.kubectl ];
    text = ''
      ctx=$(kubectl config current-context 2>/dev/null) || exit 0
      [ -n "$ctx" ] || exit 0
      ns=$(kubectl config view --minify -o jsonpath='{..namespace}' 2>/dev/null) || ns=""
      if [ -n "$ns" ] && [ "$ns" != default ]; then
        printf '☸ %s:%s\n' "$ctx" "$ns"
      else
        printf '☸ %s\n' "$ctx"
      fi
    '';
  };

  dockAws = pkgs.writeShellApplication {
    name = "konductor-dock-aws";
    text = ''
      [ -n "''${AWS_PROFILE:-}" ] || exit 0
      printf '󰸏 %s\n' "$AWS_PROFILE"
    '';
  };

  settings = {
    keybindings = {
      preset = "tmux";
      leader_key = "ctrl+a";
      nest_exit_key = "f12";
      # Ctrl-p stays with the program in the pane, such as readline, Helix,
      # fish and fzf. The palette sits on the leader as ctrl+a P.
      global.command_palette = [ ];
      # Ctrl-hjkl reach only a program that announced itself over the
      # navigator protocol. fzf never announces, so fzf moves with
      # Ctrl-n/Ctrl-p and the arrows inside tuios.
      terminal_mode = {
        terminal_focus_left = [ "ctrl+h" ];
        focus_down = [ "ctrl+j" ];
        focus_up = [ "ctrl+k" ];
        terminal_focus_right = [ "ctrl+l" ];
      };
    };
    appearance = {
      theme = "catppuccin_frappe";
      border_focused_color = theme.palette.mauve;
      border_unfocused_color = theme.palette.surface1;
      nvim_navigation = true;
      scrollback_lines = 50000;
      dockbar_position = "top";
    };
    startup = {
      daemon = true;
      tiled = true;
      session = "k9";
    };
    daemon.window_size = "latest";
    dock = {
      left = [
        "mode"
        "workspaces"
        "trail"
        "tape"
      ];
      center = [ "windows" ];
      right = [
        "notifications"
        "copy-help"
        "custom/git"
        "custom/kube"
        "custom/aws"
        "clock"
        "session-controls"
      ];
      clock.format = "03:04";
      custom = {
        git = {
          command = lib.getExe dockGit;
          refresh = "event:after-focus-change,after-attach";
          max-width = 24;
        };
        kube = {
          command = lib.getExe dockKube;
          refresh = "30s";
          max-width = 28;
        };
        aws = {
          command = lib.getExe dockAws;
          refresh = "60s";
          max-width = 20;
        };
      };
    };
  };

  konductorToml = toml.generate "konductor.toml" settings;

  configDir = pkgs.runCommand "konductor-tuios-config" { } ''
    mkdir -p $out/tuios
    cp ${konductorToml} $out/tuios/konductor.toml
    cp ${
      toml.generate "config.toml" {
        include = [
          "konductor.toml"
          "?~/.config/tuios/local.toml"
        ];
      }
    } $out/tuios/config.toml
  '';

  tuiosWrapped = pkgs.symlinkJoin {
    name = "konductor-tuios-${pkgs.tuios.version}";
    paths = [ pkgs.tuios ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in tuios tuios-web; do
        wrapProgram $out/bin/$bin --prefix XDG_CONFIG_DIRS : ${configDir}
      done
    '';
    inherit (pkgs.tuios) meta;
  };

in
{
  packages = [ tuiosWrapped ];
  package = tuiosWrapped;
  shellHook = "";
  env.KONDUCTOR_TUIOS_CONFIG = "${configDir}/tuios/config.toml";
  config = configDir;
}

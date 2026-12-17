# src/programs/neovim/default.nix
# Konductor Neovim - nixvim-native, snacks.nvim powered
#
# Flat architecture (v2):
#   options.nix     - vim.opt settings
#   autocmds.nix    - autocommands
#   plugins.nix     - ALL plugin configurations
#   keymaps.nix     - ALL keybindings
#   extraConfig.nix - raw Lua (minimal)
#
# Design principles:
#   - Native first: use nixvim plugins.* for everything
#   - Snacks consolidation: picker, explorer, terminal, dashboard, etc.
#   - LazyVim conventions: keybinding patterns and UX

{
  pkgs,
  lib,
  inputs,
}:

let
  nixvimPkgs = inputs.nixvim.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  # Import configuration modules
  pluginsCfg = import ./plugins.nix { inherit pkgs lib; };
  keymapsCfg = import ./keymaps.nix { };
  optionsCfg = import ./options.nix { inherit pkgs; };
  autocmdsCfg = import ./autocmds.nix { };
  extraConfigCfg = import ./extraConfig.nix { };

  # Build nixvim configuration
  nixvimConfig = nixvimPkgs.makeNixvim {
    # Allow unfree packages (claude-code)
    nixpkgs.config.allowUnfree = true;

    # Acknowledge that nixvim resolves nixpkgs from our fork via follows,
    # not from nixvim's own pin. Suppresses the nixpkgs.source warning.
    nixpkgs.source = pkgs.path;

    # Colorscheme
    colorschemes.catppuccin = {
      enable = true;
      settings = {
        flavour = "frappe";
        integrations = {
          cmp = true;
          gitsigns = true;
          treesitter = true;
          which_key = true;
          mini = {
            enabled = true;
          };
          snacks = true;
        };
        # Theme-aware dashboard customizations (adapts to any flavor)
        # Palette strategy: warm descriptions, cool structure, green actions
        custom_highlights.__raw = ''
          function(colors)
            return {
              -- BRAND - Mauve header (matches tuios focused border)
              SnacksDashboardHeader = { fg = colors.mauve },

              -- ICONS - Sapphire (blue, distinct from titles)
              SnacksDashboardIcon = { fg = colors.sapphire },

              -- KEYS - Green text (no background box)
              SnacksDashboardKey = { fg = colors.green, bold = true },
              SnacksDashboardSpecial = { fg = colors.overlay2 },

              -- DESCRIPTIONS - Yellow (warm, stands out from cool tones)
              SnacksDashboardDesc = { fg = colors.yellow },

              -- SECTION TITLES - Peach (warm, visible, distinct)
              SnacksDashboardTitle = { fg = colors.peach, bold = true },

              -- FILE PATHS - Overlay2 (muted gray, not white)
              SnacksDashboardFile = { fg = colors.overlay2 },

              -- DIRECTORIES - Dimmed
              SnacksDashboardDir = { fg = colors.overlay0 },

              -- FOOTER/SEPARATOR - Subtle
              SnacksDashboardFooter = { fg = colors.surface1 },
            }
          end
        '';
      };
    };

    # Core settings
    inherit (optionsCfg) opts globals;
    inherit (autocmdsCfg) autoCmd;
    inherit (keymapsCfg) keymaps;

    # All plugins via nixvim native options
    inherit (pluginsCfg) plugins;

    # Extra plugins only for what nixvim doesn't support
    inherit (pluginsCfg) extraPlugins;

    # Runtime modules and Treesitter injection queries
    extraFiles = lib.recursiveUpdate pluginsCfg.extraFiles {
      "lua/opencode/navigation.lua".text = builtins.readFile ./opencode-navigation.lua;
    };

    # Extra Lua packages for plugin dependencies
    # luasql-sqlite3: Required for snacks.picker frecency feature
    extraLuaPackages =
      luaPkgs: with luaPkgs; [
        luasql-sqlite3
      ];

    # Lua configuration
    inherit (extraConfigCfg) extraConfigLua extraConfigLuaPre;

    # Performance optimizations
    performance = {
      byteCompileLua = {
        enable = true;
        initLua = true;
        configs = true;
        plugins = true;
        nvimRuntime = false;
      };
      combinePlugins.enable = false;
    };

    # Clipboard support (wl-copy for Linux/Wayland, macOS uses pbcopy automatically)
    clipboard.providers.wl-copy.enable = pkgs.stdenv.hostPlatform.isLinux;

    # Create vi/vim aliases
    viAlias = true;
    vimAlias = true;
  };

  # Create vimdiff wrapper script (vimdiffAlias only works in Home Manager)
  vimdiffWrapper = pkgs.writeShellScriptBin "vimdiff" ''
    exec ${nixvimConfig}/bin/nvim -d "$@"
  '';

in
{
  packages = [
    nixvimConfig
    vimdiffWrapper
  ];
  shellHook = "";
  env = { };
}

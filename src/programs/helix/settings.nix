# src/programs/helix/settings.nix
# Konductor config.toml for Helix. default.nix renders it with
# pkgs.formats.toml and the launcher passes it as --config. Keys follow
# Helix's own names from https://docs.helix-editor.com/editor.html, and values
# equal to Helix's defaults are left out.

{
  # default.nix ships catppuccin/helix in the runtime as catppuccin-frappe.
  theme = "catppuccin-frappe";

  # steel/init.scm binds every Konductor command so each menu entry carries its
  # ;;@doc label. config.toml keeps the bindings to built-in commands, which
  # carry Helix's own labels, and merges them into Helix's default keymap.
  keys = {
    # jk leaves insert mode.
    insert.j.k = "normal_mode";

    normal = {
      # H and L cycle buffers, as Shift-h and Shift-l did under Neovim's
      # bufferline. Helix leaves both unbound; J and K keep Helix's join and
      # keep-selections. [b and ]b join Helix's other bracket motions.
      H = "goto_previous_buffer";
      L = "goto_next_buffer";
      "[".b = "goto_previous_buffer";
      "]".b = "goto_next_buffer";

      # Alt-j and Alt-k move the selected lines down and up.
      "A-j" = [
        "extend_to_line_bounds"
        "delete_selection"
        "paste_after"
      ];
      "A-k" = [
        "extend_to_line_bounds"
        "delete_selection"
        "move_line_up"
        "paste_before"
      ];
    };
  };

  editor = {
    line-number = "relative";
    cursorline = true;
    scrolloff = 8;
    rulers = [ 100 ];
    bufferline = "multiple";
    color-modes = true;
    true-color = true;
    undercurl = true;
    popup-border = "all";
    # Each language's rainbows.scm colors bracket pairs by depth.
    rainbow-brackets = true;
    # The workspace .editorconfig sets indent, line endings and final newline
    # per file, as shfmt and prettier read it.
    editor-config = true;
    # The gutters add a code-action marker to Helix's default set.
    gutters = [
      "diagnostics"
      "spacer"
      "line-numbers"
      "spacer"
      "diff"
      "code-action-hint"
    ];
    end-of-line-diagnostics = "hint";
    inline-diagnostics.cursor-line = "warning";
    lsp = {
      display-inlay-hints = true;
      display-messages = true;
      display-progress-messages = true;
      # LSP documentHighlight marks references of the symbol under the cursor.
      auto-document-highlight = true;
    };
    # Helix saves when focus leaves it. tuios forwards focus events.
    auto-save.focus-lost = true;
    # Tabs and non-breaking spaces render visibly. Ordinary spaces stay blank.
    whitespace = {
      render = {
        tab = "all";
        nbsp = "all";
        nnbsp = "all";
      };
      characters = {
        tab = "»";
        tabpad = " ";
        nbsp = "␣";
        nnbsp = "␣";
      };
    };
    cursor-shape = {
      normal = "block";
      insert = "bar";
      select = "underline";
    };
    indent-guides = {
      render = true;
      character = "▏";
      skip-levels = 1;
    };
    file-picker.hidden = false;
    statusline = {
      left = [
        "mode"
        "spinner"
        "version-control"
        "file-name"
        "read-only-indicator"
        "file-modification-indicator"
      ];
      right = [
        "code-action-hint"
        "diagnostics"
        "workspace-diagnostics"
        "selections"
        "register"
        "position"
        "file-encoding"
        "file-type"
      ];
      mode = {
        normal = "NORMAL";
        insert = "INSERT";
        select = "SELECT";
      };
    };
    # Language servers start in every workspace, because their commands are
    # store paths compiled into the defaults. A workspace's
    # .helix/config.toml, .helix/languages.toml and .git/config filters load
    # only after :workspace-trust, which pins a hash of .helix/.
    workspace-trust = {
      level = "servers";
      prompt = true;
    };
  };
}

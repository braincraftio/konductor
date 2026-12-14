;; Konductor Steel init for Helix on steelix.
;;
;; Helix runs this file at top level after it requires helix.scm. The launcher
;; points HELIX_STEEL_CONFIG at the directory holding both files, and the build
;; prepends the plugin requires from plugins/default.nix. Top-level defines
;; become typed commands.

(require (only-in "helix/static.scm" cx->current-file))
(require (only-in "helix/misc.scm" enqueue-thread-local-callback))
(require (only-in "helix/keymaps.scm" keymap))
(require "konductor/splash.scm")
(require "konductor/navigator.scm")

;; tuios hands Ctrl-h/j/k/l to this pane once Helix announces itself, and
;; again after focus returns to the terminal. An enqueued callback runs only
;; when the event loop next wakes, which is the first keypress, so the
;; announcement and the navigation keys load synchronously here. They are
;; direct keys with no menu entry, so the doc race below does not apply.
(konductor-navigator-announce)
(register-hook! "terminal-focus-gained" konductor-navigator-announce)
;; Insert mode keeps Helix's own Ctrl-h/j/k editing keys.
(keymap (global)
        (normal (C-h ":konductor-navigate-left")
                (C-j ":konductor-navigate-down")
                (C-k ":konductor-navigate-up")
                (C-l ":konductor-navigate-right"))
        (select (C-h ":konductor-navigate-left")
                (C-j ":konductor-navigate-down")
                (C-k ":konductor-navigate-up")
                (C-l ":konductor-navigate-right")))

;; nova-helix-file-watcher reloads clean buffers whose files change on disk
;; without a Helix write and warns instead of reloading a buffer with unsaved
;; edits. The default 2000 ms delay lets Helix finish its own writes.
(spawn-watcher)

;; forest draws the file tree as a left sidebar in the snacks style. j and k
;; wrap inside the current folder, and h and l leave or enter it. Space inside
;; the tree opens its own key menu. The tree opens only on demand from space e.
;; forest-configure! replaces forest's ignore set, so the list restates
;; forest's default set.
(forest-configure! 'left
                   #:ignore (list ".git" "target" ".direnv" "node_modules" "__pycache__" ".hg"))
(forest-set-style! 'snacks)
(forest-snack-circular-keybinds #t)

;; Every Konductor binding lives here rather than in config.toml. The keymap
;; macro copies each command's ;;@doc first line into the menus, and
;; config.toml bindings to plugin commands show "Undocumented plugin command"
;; because Helix reads config.toml before plugins register. The binding runs
;; as a post-load callback so every plugin's doc is registered first, the
;; pattern zen-mode.hx documents for the same race.
;;
;; Layout: Helix's defaults stay in place except space e, which opens the
;; tree sidebar while space E keeps Helix's explorer popup. Every action has a
;; menu path under space, and common actions also keep a direct key.
(enqueue-thread-local-callback
 (lambda ()
   (keymap (global)
           (normal
            ;; Direct keys for common motions and pickers.
            (C-d ":half-page-down-smooth")
            (C-u ":half-page-up-smooth")
            (pageup ":page-up-smooth")
            (pagedown ":page-down-smooth")
            (C-p ":previously")
            ;; Window mode H/J/K/L swap splits, and the Rex pane at the edge.
            (C-w (H ":konductor-swap-left")
                 (J ":konductor-swap-down")
                 (K ":konductor-swap-up")
                 (L ":konductor-swap-right"))
            (space
             (w (H ":konductor-swap-left")
                (J ":konductor-swap-down")
                (K ":konductor-swap-up")
                (L ":konductor-swap-right"))
             (e ":forest-open")
             (E "file_explorer")
             (t ":trail-open")
             (m ":konductor-markdown-preview")
             (z ":zen-mode")
             ;; space u toggles how the editor displays text.
             (u (h ":konductor-toggle-inlay-hints")
                (w ":konductor-toggle-soft-wrap")
                (n ":konductor-toggle-line-numbers")
                (s ":scopeline-toggle")
                (d ":konductor-toggle-eol-diagnostics")
                (r ":konductor-toggle-rainbow-brackets")
                (k ":showkeys-toggle"))
             ;; space v groups version control.
             (v (b ":who-toggle")
                (g ":konductor-lazygit")
                (o ":konductor-browse-line")
                (l ":konductor-git-log")
                (s ":konductor-git-status"))
             ;; space o edits the filesystem as a buffer with oil.
             (o (o ":oil")
                (e ":oil-enter")
                (b ":oil-up")
                (g ":oil-root")
                (s ":oil-save")
                (r ":oil-refresh")
                (q ":oil-close")
                (h ":oil-toggle-hidden")
                (i ":oil-toggle-git-ignored")
                (t ":oil-toggle-metadata")
                (m (y ":oil-yank")
                   (x ":oil-cut")
                   (p ":oil-paste")
                   (c ":oil-clipboard-clear")))
             ;; space x drives Rex through rex-hx: the runner pane, the
             ;; coding agent pane, zoom and splits. Outside a Rex pane each
             ;; entry reports that REX_BLOCK is unset.
             (x (o ":rex-runner-open")
                (l ":rex-runner-send-line")
                (s ":rex-runner-send-selection")
                (c ":rex-runner-send-command")
                (f ":rex-runner-send-file")
                (g ":rex-runner-focus")
                (k ":rex-runner-clear")
                (q ":rex-runner-kill")
                (r ":rex-relay-ref")
                (R ":rex-relay-ref-focus")
                (v ":rex-relay-selection")
                (V ":rex-relay-selection-focus")
                (y ":rex-relay-yank-ref")
                (z ":rex-zoom")
                ("|" ":rex-split-right")
                ("-" ":rex-split-below")
                (h ":rex-health"))
             ;; space , holds configuration and help.
             ("," (c ":konductor-config-open")
                  (r ":konductor-config-reload")
                  (h ":konductor-toggle-picker-hidden")
                  (i ":konductor-toggle-picker-ignored")
                  (d ":konductor-yank-diagnostic")
                  (k ":konductor-splash"))))
            (select
             (space
              (x (s ":rex-runner-send-selection")
                 (r ":rex-relay-ref")
                 (v ":rex-relay-selection")
                 (V ":rex-relay-selection-focus")
                 (y ":rex-relay-yank-ref")))))))

;; The splash shows on a start with no file open. The callback runs after the
;; editor creates its initial scratch buffer.
(enqueue-thread-local-callback
 (lambda ()
   (unless (cx->current-file)
     (konductor-splash))))

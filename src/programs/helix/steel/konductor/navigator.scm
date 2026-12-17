;; Ctrl-h/j/k/l move across Helix splits and the multiplexer panes around
;; Helix as one surface.
;;
;; Each command jumps to the Helix split in its direction. When focus does not
;; move, Helix is at its edge, and the command hands the move to the
;; multiplexer that holds this pane:
;;
;;   Rex    REX_BLOCK is set. rex-hx asks the Rex server to move focus from
;;          this block, through `rex do` with the session's focus_direction
;;          (rex-hx rex/core.scm rex-navigator-focus-step). Errors from the
;;          server show as a warning.
;;   tuios  Otherwise. tuios forwards its pane focus keys to a pane whose
;;          program announced itself with OSC 7777;tuios-nvim-navigator;state;
;;          active, and accepts OSC 7777;tuios-nvim-navigator;focus;<direction>
;;          from that pane within 500 ms of forwarding the same direction
;;          (tuios docs/KEYBINDINGS.md "Neovim pane navigation",
;;          internal/app/nvim_navigation.go). Leaving the alternate screen, as
;;          Helix does on exit, resets the announcement.
;;
;; The OSC sequences go to the process's stdout, the terminal Helix draws to,
;; from the main thread between frames. Rex and other terminals ignore
;; OSC 7777.

(require (prefix-in helix.static. "helix/static.scm"))
(require (prefix-in helix.editor. "helix/editor.scm"))
(require (only-in "rex-hx/rex.scm"
                  in-rex?
                  rex-focus-left
                  rex-focus-down
                  rex-focus-up
                  rex-focus-right
                  rex-swap-left
                  rex-swap-down
                  rex-swap-up
                  rex-swap-right))

(provide konductor-navigator-announce
         konductor-navigate-left
         konductor-navigate-down
         konductor-navigate-up
         konductor-navigate-right
         konductor-swap-left
         konductor-swap-down
         konductor-swap-up
         konductor-swap-right)

(define (navigator-send command value)
  (define port (stdout))
  (write-string (string-append "\x1b;]7777;tuios-nvim-navigator;" command ";" value "\x7;") port)
  (flush-output-port port))

;;@doc
;; Tell tuios that this pane moves through Helix splits before tuios panes
(define (konductor-navigator-announce)
  (navigator-send "state" "active"))

(define (navigate-tuios jump direction)
  (define before (helix.editor.editor-focus))
  (jump)
  (when (equal? before (helix.editor.editor-focus))
    (navigator-send "focus" direction)))

(define (navigate rex-step jump direction)
  (if (in-rex?)
      (rex-step)
      (navigate-tuios jump direction)))

;;@doc
;; Focus the split to the left, or the Rex or tuios pane to the left at the edge
(define (konductor-navigate-left)
  (navigate rex-focus-left helix.static.jump_view_left "left"))

;;@doc
;; Focus the split below, or the Rex or tuios pane below at the edge
(define (konductor-navigate-down)
  (navigate rex-focus-down helix.static.jump_view_down "down"))

;;@doc
;; Focus the split above, or the Rex or tuios pane above at the edge
(define (konductor-navigate-up)
  (navigate rex-focus-up helix.static.jump_view_up "up"))

;;@doc
;; Focus the split to the right, or the Rex or tuios pane to the right at the edge
(define (konductor-navigate-right)
  (navigate rex-focus-right helix.static.jump_view_right "right"))

;; Swap follows the same rule as focus. Helix's window mode binds H/J/K/L to
;; swap_view_*; inside Rex, rex-hx swaps the Helix split and, when the split
;; area does not move, swaps the Rex pane in that direction. tuios has no
;; swap message, so outside Rex the keys swap Helix splits only.
(define (swap rex-step helix-swap)
  (if (in-rex?)
      (rex-step)
      (helix-swap)))

;;@doc
;; Swap with the split to the left, or with the Rex pane to the left at the edge
(define (konductor-swap-left)
  (swap rex-swap-left helix.static.swap_view_left))

;;@doc
;; Swap with the split below, or with the Rex pane below at the edge
(define (konductor-swap-down)
  (swap rex-swap-down helix.static.swap_view_down))

;;@doc
;; Swap with the split above, or with the Rex pane above at the edge
(define (konductor-swap-up)
  (swap rex-swap-up helix.static.swap_view_up))

;;@doc
;; Swap with the split to the right, or with the Rex pane to the right at the edge
(define (konductor-swap-right)
  (swap rex-swap-right helix.static.swap_view_right))

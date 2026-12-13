;; Ctrl-h/j/k/l move across Helix splits and tuios panes as one surface.
;;
;; tuios forwards its pane focus keys to a pane whose program announced itself
;; with OSC 7777;tuios-nvim-navigator;state;active, and accepts
;; OSC 7777;tuios-nvim-navigator;focus;<direction> from that pane within
;; 500 ms of forwarding the same direction (tuios docs/KEYBINDINGS.md "Neovim
;; pane navigation", internal/app/nvim_navigation.go). Leaving the alternate
;; screen, as Helix does on exit, resets the announcement.
;;
;; Each command jumps to the Helix split in its direction. When focus does not
;; move, Helix is at its edge, and the command asks tuios to move instead. The
;; sequences go to the process's stdout, the terminal Helix draws to, from the
;; main thread between frames. Terminals other than tuios ignore OSC 7777.

(require (prefix-in helix.static. "helix/static.scm"))
(require (prefix-in helix.editor. "helix/editor.scm"))

(provide konductor-navigator-announce
         konductor-navigate-left
         konductor-navigate-down
         konductor-navigate-up
         konductor-navigate-right)

(define (navigator-send command value)
  (define port (stdout))
  (write-string (string-append "\x1b;]7777;tuios-nvim-navigator;" command ";" value "\x7;") port)
  (flush-output-port port))

;;@doc
;; Tell tuios that this pane moves through Helix splits before tuios panes
(define (konductor-navigator-announce)
  (navigator-send "state" "active"))

(define (navigate jump direction)
  (define before (helix.editor.editor-focus))
  (jump)
  (when (equal? before (helix.editor.editor-focus))
    (navigator-send "focus" direction)))

;;@doc
;; Focus the split to the left, or the tuios pane to the left at the edge
(define (konductor-navigate-left)
  (navigate helix.static.jump_view_left "left"))

;;@doc
;; Focus the split below, or the tuios pane below at the edge
(define (konductor-navigate-down)
  (navigate helix.static.jump_view_down "down"))

;;@doc
;; Focus the split above, or the tuios pane above at the edge
(define (konductor-navigate-up)
  (navigate helix.static.jump_view_up "up"))

;;@doc
;; Focus the split to the right, or the tuios pane to the right at the edge
(define (konductor-navigate-right)
  (navigate helix.static.jump_view_right "right"))

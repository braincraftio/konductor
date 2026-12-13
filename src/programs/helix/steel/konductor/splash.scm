;; The Konductor splash screen shows the Konductor banner and key hints when hx
;; starts with no file open. Any key dismisses it. Rendering follows
;; mattwparas/splash.hx and the components.scm frame API.

(require "helix/components.scm")
(require "helix/misc.scm")

(provide konductor-splash)

(define banner
  (list
   "██╗  ██╗ ██████╗ ███╗   ██╗██████╗ ██╗   ██╗ ██████╗████████╗ ██████╗ ██████╗ "
   "██║ ██╔╝██╔═══██╗████╗  ██║██╔══██╗██║   ██║██╔════╝╚══██╔══╝██╔═══██╗██╔══██╗"
   "█████╔╝ ██║   ██║██╔██╗ ██║██║  ██║██║   ██║██║        ██║   ██║   ██║██████╔╝"
   "██╔═██╗ ██║   ██║██║╚██╗██║██║  ██║██║   ██║██║        ██║   ██║   ██║██╔══██╗"
   "██║  ██╗╚██████╔╝██║ ╚████║██████╔╝╚██████╔╝╚██████╗   ██║   ╚██████╔╝██║  ██║"
   "╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝╚═════╝  ╚═════╝  ╚═════╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝"))

;; hints mirror the keymap in init.scm. Each line names a menu entry point, so
;; a reader finds every other action from the menus it opens.
(define hints
  (list "space f   find a file             space ?   every command, searchable"
        "space /   search the project      space e   file tree sidebar"
        "space t   recent projects         space v   version control"
        "space u   display toggles         space ,   config and help"
        "space o   files as a buffer       jk        leave insert mode"
        "space x   Rex runner and agent    C-h/j/k/l splits, then panes"
        ":tutor    learn Helix in ten minutes"))

(define banner-width 78)
(define banner-depth (length banner))

(struct KonductorSplash ())

(define (draw-lines frame x y lines style)
  (let loop ([lines lines]
             [row y])
    (unless (null? lines)
      (frame-set-string! frame x row (car lines) style)
      (loop (cdr lines) (+ row 1)))))

(define (splash-render state rect frame)
  (define x (max 0 (exact (- (round (/ (area-width rect) 2)) (round (/ banner-width 2))))))
  (define y (max 0 (exact (round (/ (area-height rect) 4)))))
  (draw-lines frame x y banner (theme-scope "keyword"))
  (draw-lines frame (+ x 2) (+ y banner-depth 2) hints (theme-scope "ui.text")))

(define (splash-event-handler _ event)
  (if (key-event? event) event-result/ignore-and-close event-result/ignore))

;;@doc
;; Show the Konductor splash screen
(define (konductor-splash)
  (push-component! (new-component! "konductor-splash"
                                   (KonductorSplash)
                                   splash-render
                                   (hash "handle_event" splash-event-handler))))

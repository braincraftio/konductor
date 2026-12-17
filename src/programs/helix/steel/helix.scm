;; Konductor Steel module for Helix on steelix.
;;
;; Helix requires this module before init.scm, from the directory that
;; HELIX_STEEL_CONFIG names. Each function the module provides becomes a typed
;; command, and the first line of its ;;@doc comment labels the command in the
;; space menus and the command palette. init.scm binds these commands, so every
;; Konductor action carries a description instead of a raw command line.

(require (prefix-in helix. "helix/commands.scm"))
(require (prefix-in helix.static. "helix/static.scm"))

(provide konductor-lazygit
         konductor-browse-line
         konductor-git-log
         konductor-git-status
         konductor-markdown-preview
         konductor-toggle-inlay-hints
         konductor-toggle-soft-wrap
         konductor-toggle-line-numbers
         konductor-toggle-eol-diagnostics
         konductor-toggle-rainbow-brackets
         konductor-toggle-picker-hidden
         konductor-toggle-picker-ignored
         konductor-config-open
         konductor-config-reload
         konductor-yank-diagnostic)

;; buffer-path returns the focused buffer's path relative to Helix's working
;; directory, the form %{buffer_name} expands to on the command line.
(define (buffer-path)
  (define path (helix.static.cx->current-file))
  (if path
      (trim-start-matches path (string-append (helix.static.get-helix-cwd) "/"))
      #f))

;; shell-quote wraps a value in single quotes for the shell Helix runs.
(define (shell-quote value)
  (string-append "'" (string-replace value "'" "'\\''") "'"))

;;@doc
;; Open lazygit (saves all buffers first, reloads them after)
(define (konductor-lazygit)
  (helix.write-all)
  (helix.insert-output "lazygit >/dev/tty")
  (helix.redraw)
  (helix.reload-all))

;;@doc
;; Open this line on the forge (opens a terminal-browser pane)
(define (konductor-browse-line)
  (define path (buffer-path))
  (if path
      (helix.run-shell-command
       (string-append "gh browse "
                      (shell-quote (string-append path
                                                  ":"
                                                  (number->string
                                                   (+ 1 (helix.static.get-current-line-number)))))))
      (helix.run-shell-command "gh browse")))

;;@doc
;; Show the last 20 commits that touch this file
(define (konductor-git-log)
  (define path (buffer-path))
  (helix.run-shell-command
   (if path
       (string-append "git log --oneline -20 -- " (shell-quote path))
       "git log --oneline -20")))

;;@doc
;; Show git status for the working tree
(define (konductor-git-status)
  (helix.run-shell-command "git status --short --branch"))

;;@doc
;; Open the live Markdown preview in the browser (mpls)
(define (konductor-markdown-preview)
  (helix.lsp-workspace-command "open-preview"))

;;@doc
;; Toggle inlay hints
(define (konductor-toggle-inlay-hints)
  (helix.toggle-option "lsp.display-inlay-hints"))

;;@doc
;; Toggle soft wrap
(define (konductor-toggle-soft-wrap)
  (helix.toggle-option "soft-wrap.enable"))

;;@doc
;; Toggle relative and absolute line numbers
(define (konductor-toggle-line-numbers)
  (helix.toggle-option "line-number" "relative absolute"))

;;@doc
;; Toggle end-of-line diagnostics
(define (konductor-toggle-eol-diagnostics)
  (helix.toggle-option "end-of-line-diagnostics" "hint disable"))

;;@doc
;; Toggle rainbow brackets
(define (konductor-toggle-rainbow-brackets)
  (helix.toggle-option "rainbow-brackets"))

;;@doc
;; Toggle hidden files in the file picker
(define (konductor-toggle-picker-hidden)
  (helix.toggle-option "file-picker.hidden"))

;;@doc
;; Toggle git-ignored files in the file picker
(define (konductor-toggle-picker-ignored)
  (helix.toggle-option "file-picker.git-ignore"))

;;@doc
;; Open your own config.toml (it replaces Konductor's settings when present)
(define (konductor-config-open)
  (helix.config-open))

;;@doc
;; Reload the config and every open buffer from disk
(define (konductor-config-reload)
  (helix.config-reload)
  (helix.reload-all))

;;@doc
;; Copy the diagnostic under the cursor
(define (konductor-yank-diagnostic)
  (helix.yank-diagnostic))

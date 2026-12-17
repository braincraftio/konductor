; inherits: toml

; mise task files from task_config.includes declare every task as a top-level
; table, and the run key holds the script as a string or an array of strings.
; Each script takes its shebang's language, with bash as the default. The
; query follows Helix's runtime/queries/miseconfig/injections.scm without that
; file's [tasks] table requirement.
;
;    ["lint:nix"]
;    run = "runme run lint:nix"
;
(table
  (pair (bare_key) @key-name (#eq? @key-name "run") [
    ((string) @injection.shebang @injection.content (#set! injection.language "bash"))
    ((array (string) @injection.shebang @injection.content (#set! injection.language "bash")))
  ])
)

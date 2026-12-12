---
name: tuios
description: >-
  tuios workspace integration for pane observation, command execution, and pane management. Use with
  TUIOS_SESSION set for long tasks, build monitoring, logs, and visible command execution. Not for
  simple inline commands.
---

# tuios — workspace-aware terminal collaboration

Konductor's terminal multiplexer is tuios. Inside a tuios pane, `TUIOS_SESSION` and `TUIOS_PANE_ID`
are set. Without them these primitives do not apply. `tuios --skill` prints upstream's full agent
guide; `tuios --skill TOPIC` prints one topic (`panes`, `state`, `mail`, `recipes`, ...).

## Ownership boundary

Each harness session owns only the panes it creates, named `harness:<session-id>:<purpose>`. Use a
unique session identifier, retain it for the session, and never adopt another session's panes. The
user owns everything else.

- Create and close panes **only** for this session
- The user's panes are **read-only structure** — observe with `capture-pane`, act with `send-text`
  or `send-keys`, never `close-window` / `move-window` / `split-window` targeting them
- If the user asks you to mutate their layout, comply — user discretion overrides

## Primitives

### Observe: what exists

```bash
tuios whoami --json                     # this pane, its session, the focused pane
tuios list-windows                      # panes of this session
tuios list-windows --json               # the same, for jq
tuios list-windows --all --text 20 --json   # every session, last 20 lines of each screen
```

Run `list-windows` to learn the workspace shape before acting on any pane.

### Observe: what a pane shows

```bash
tuios capture-pane -w <window>                        # the screen
tuios capture-pane -w <window> --scrollback --lines 50 # last 50 lines, history included
tuios capture-pane -w <window> --last-command         # output of the last finished command
```

`--last-command` needs shell prompt marks (OSC 133), which tuios turns on for new bash panes.

**Neovim panes**: `capture-pane` returns rendered TUI output (statusline, line numbers, gutter).
Useful for seeing what file is open and the cursor position. Not useful for reading file contents —
use the Read tool.

### Act: run a command in a pane

```bash
tuios send-text -w <window> 'command
'                                        # types the line and submits it
tuios send-keys -w <window> ctrl+c       # key names: Enter, Up, PageDown, ctrl+c
tuios run -w <window> --lines 40 -- make # runs at the pane's prompt, exits with its status
```

Before every `send-text`, `send-keys` or `run` to a **user** pane, state in the conversation what
you are about to send and which pane. The user must never be surprised by keystrokes appearing in
their terminal.

Sending to this session's own pane needs no announcement.

### Act: create a session-owned pane

```bash
tuios new-window 'harness:<session-id>:<purpose>' --no-focus
id=$(tuios new-window 'harness:<session-id>:<purpose>' --no-focus --print-id)
tuios new-window 'harness:<session-id>:tests' --no-focus --keep-open --wait -- go test ./...
```

Use descriptive purposes: `build`, `test`, `logs`, or `agent-0`. `--no-focus` leaves the user's
focus where it is.

## Targeting: use the window id

`-w` takes a window id, an id prefix, an index or a name. Capture the id at creation with
`--print-id` and target by it. Names are not unique. Write the literal id into each command: the
konductor guard hook resolves ids to pane names before the shell runs, so it cannot see through an
unexpanded `"$id"`.

```bash
id=$(tuios new-window 'harness:abc:build' --no-focus --print-id)
tuios send-text -w "$id" 'nix flake check; echo "EXIT: $?"
'
tuios capture-pane -w "$id" --scrollback --lines 20
tuios close-window "$id"
```

## Rerun hygiene

Prefer `tuios run -w <id> -- <command>`: it waits for the command and returns its status and output,
so no stale screen is read. With `send-text`, clear first and append a sentinel such as
`echo "EXIT: $?"` so `capture-pane` can detect completion.

## When to use session-owned panes vs inline shell execution

| Scenario                                           | Where                                 |
| -------------------------------------------------- | ------------------------------------- |
| Quick command, output consumed immediately         | Inline Bash tool                      |
| Long-running build or test suite                   | Session-owned build pane              |
| Tailing logs while working on something else       | Session-owned logs pane               |
| Command the user should see executed transparently | `send-text` or `run` to the user pane |
| Subagent doing visible work                        | Subagent-owned pane                   |

## Neovim integration

When `$NVIM` is set (the harness running inside neovim's `:terminal`), prefer the neovim RPC socket
over `send-text` for editor interaction:

```bash
nvim --server "$NVIM" --remote-expr 'getcwd()'
nvim --server "$NVIM" --remote-expr 'expand("%:p")'
nvim --server "$NVIM" --remote +'42' src/foo.nix    # open file at line 42
```

When `$NVIM` is not set (the harness in a tuios pane beside neovim), use `send-text` for editor
commands like `:e <path>`, after checking the mode line with `capture-pane`.

## Cleanup

Close this session's panes when their task is complete and the result is consumed:

```bash
tuios close-window <id>
```

## Anti-patterns

| Anti-pattern                                                   | Correct                                      |
| -------------------------------------------------------------- | -------------------------------------------- |
| Opening or closing the user's panes                            | Create a session-owned pane instead          |
| `send-text` / `send-keys` to a user pane without announcing it | State the target and command first           |
| Polling `capture-pane` in a tight loop                         | `tuios run`, or `new-window --wait`          |
| Typing into an interactive program (nvim, htop) blindly        | Check the mode line via `capture-pane` first |
| Leaving owned panes after task completion                      | `close-window` when done                     |
| Using owned panes for trivial one-off commands                 | Inline shell execution is sufficient         |
| Using these primitives when `TUIOS_SESSION` is not set         | They require a tuios pane                    |
| Targeting panes by name                                        | Target by the id from `--print-id`           |
| Taking the user's focus with a new pane                        | `new-window --no-focus`                      |

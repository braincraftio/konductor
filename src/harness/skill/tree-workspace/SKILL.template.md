---
name: tree-workspace
description: >-
  Locate repositories in the workspace /workspace/<username> with `tree -d -L 3`. Use when the task
  names a repository by host, org or name rather than by path, when the target repository is not yet
  known, or when a path named by one repository's docs or skills is absent from that repository and
  may belong to another repository in the workspace.
---

# tree workspace

The workspace `/workspace/<username>` holds repositories at `<host>/<org>/<repo>`
(`github.com/braincraftio/konductor`) and at `<host>/<repo>` (`git.braincraft.io/braincraft`). It is
not itself a Git repository. This listing locates a repository; tree-repo surveys it.

## Why tree, not ls

One `tree -d -L 3` call shows every host, org and repository directory of the workspace with their
relationships, marks where expansion stops, and lists the ignore rules that hid paths. `ls` needs
one call per directory per level and reports none of the omissions.

## Command

```bash
tree -d -L 3 /workspace/<username>
```

`-d` lists directories only. `-L 3` stops three levels below the workspace root: at the repository
directory for `<host>/<org>/<repo>`, and one level inside the repository for `<host>/<repo>`.

## Output

- Rows for host, org and repository directories. A directory at the depth limit carries `▸`: its
  contents are not expanded.
- No file rows and no `GIT` values: Git status and a repository's own `.tree.toml` apply only when
  that repository is the listed root.
- `LINES` on directories is `0`, `—`, or a lower bound `N+`; it is not a repository's size.
- Footer rows: `collapsed  N  -L: 3` (the depth cut), `hidden` rows with the ignore file and pattern
  that hid each path (including `.gitignore` files inside repositories), and `lines: incomplete` and
  `inventory: incomplete` with their causes.

When the tool output is saved to a file instead of shown inline, read that file with the Read tool
in full before choosing a repository.

## Then

Survey the chosen repository with tree-repo, at its root
(`/workspace/<username>/<host>/<org>/<repo>` or `/workspace/<username>/<host>/<repo>`). A directory
in this listing is a repository candidate; tree-repo on it shows whether it is a Git repository.

## tree --help (verbatim, from the shipped build)

```text
@TREE_HELP@
```

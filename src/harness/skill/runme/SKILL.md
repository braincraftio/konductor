---
name: runme
description: >-
  Konductor runme task pipeline workflows. Use for runme Markdown task runners, docs/ci/ pipelines,
  runme.yaml, and tagged code blocks in the NixOS QCOW2 build pipeline.
---

# Konductor runme

Konductor's CI/build pipeline is driven by [runme](https://runme.dev): executable markdown where
tagged code blocks are tasks. The pipeline lives in `docs/ci/`.

## Layout facts

- `docs/ci/` holds the pipeline (multiple `.md` files, dozens of tagged tasks). Older monolithic
  docs under `docs/developer_guide/qcow2/` are deleted.
- Frontmatter per file is YAML: `cwd`, `shell`, `skipPrompts`, `tag`, `runme.version`.
- `cwd` for `docs/ci/` files is `../..` (two levels up → repo root). `verify.md` uses
  `cwd: /opt/konductor` because it runs inside the VM.
- Cross-file task calls occur in two places: `README.md`'s `k9:ci:qcow2:pipeline` runs tasks from
  the other files (`runme run --all --tag=k9:ci:pipeline:all --filename docs/ci/build.md`, then
  named tasks), and `dev.md` runs `build.md` internal tasks for development. Other files run only
  their own tasks.

## Shell configuration

The `docs/ci/` files set `shell: bash --noprofile --norc`, not
`shell: /run/current-system/sw/bin/bash`. The NixOS absolute path does not exist on Pop!_OS and
other non-NixOS hosts; runme then falls back to a shell whose PATH lacks the user's tool
directories, and child tasks cannot find `rm` and other Coreutils commands. These options suppress
Bash's profile and rc startup files. New `docs/ci/` files set the same `shell` value.

## Workflow

1. Read the file's frontmatter (`cwd`, `shell`, `tag`) before running a task — the working directory
   is almost never the file's own directory.
2. List tasks: `runme list --filename <file>`.
3. Run a single task: `runme run --filename <file> <task>`. Run a tag group:
   `runme run --all --tag <tag>`.
4. When editing a task, preserve the tag and the frontmatter contract; other tasks invoke it by name
   via `--filename`.

## Conventions

- One concern per task, noun-verb task names.
- No debug `echo` lines left in committed tasks (they leak into pipeline output).
- Tasks that operate on the workspace resolve paths from `WORKSPACE_ROOT` and fail unless it is
  absolute (`[[ "${WORKSPACE_ROOT:-}" == /* ]]`, as in `build.md`, `registry.md`, `promote.md`,
  `validate.md`); don't hardcode paths.

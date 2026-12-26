#!/usr/bin/env bash
# PreToolUse(Bash) commit guard — advisory, non-blocking (exit 0 always).
#
# When a `git commit` is about to run, states the staged-diff requirement. It
# fires in every repository; commit format comes from the repository's own
# convention or rules/commits.md, not from this hook.
#
# Kill switch (konductor-namespaced, not a Claude Code var):
#   KONDUCTOR_CLAUDE_HOOKS_DISABLE=1

[[ "${KONDUCTOR_CLAUDE_HOOKS_DISABLE:-0}" = "1" ]] && exit 0

input=$(cat 2> /dev/null || true)

if command -v jq > /dev/null 2>&1; then
    cmd=$(printf '%s' "${input}" | jq -r '.tool_input.command // ""' 2> /dev/null || true)
else
    cmd="${input}"
fi
[[ -z "${cmd}" ]] && exit 0

case "${cmd}" in
    *"git commit"* | *"git "*"commit"*) ;;
    *) exit 0 ;;
esac

printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"Read the entire staged diff before committing: rtk bypass git -C <path> --no-pager diff --staged returns it unfiltered. Exclude AI attribution and PII."}}\n'
exit 0

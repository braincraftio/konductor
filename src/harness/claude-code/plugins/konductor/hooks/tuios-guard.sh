#!/usr/bin/env bash
# Konductor plugin hook — PreToolUse(Bash) tuios guard.
#
# Reads the hook JSON blob on stdin, inspects proposed Bash commands that
# invoke tuios, and emits advisory context (never blocks; exit 0 always)
# when a command changes pane structure outside the harness:* namespace or
# types into a user pane without prior announcement.
#
# Soft guardrail: warns, never rejects. User discretion overrides.
#
# Invoked by hooks/hooks.json as:  bash "${CLAUDE_PLUGIN_ROOT}/hooks/tuios-guard.sh"
#
# Kill switch (konductor-namespaced, NOT a Claude Code var):
#   KONDUCTOR_CLAUDE_HOOKS_DISABLE=1

[[ "${KONDUCTOR_CLAUDE_HOOKS_DISABLE:-0}" = "1" ]] && exit 0

# Not in a tuios pane — hook is inert.
[[ -z "${TUIOS_SESSION:-}" ]] && exit 0

input=$(cat 2> /dev/null || true)

if command -v jq > /dev/null 2>&1; then
    cmd=$(printf '%s' "${input}" | jq -r '.tool_input.command // ""' 2> /dev/null || true)
else
    cmd="${input}"
fi
[[ -z "${cmd}" ]] && exit 0

# Only inspect tuios commands.
printf '%s' "${cmd}" | grep -qE '(^|[;&|])\s*tuios\b' || exit 0

# owned: the command names a harness pane, either by its name
# (harness:<session-id>:<purpose>, the shared tuios skill's ownership rule) or
# by a window id whose pane carries that name. Ids are hex with dashes, at least
# four characters (tuios accepts an id prefix). An unexpanded "$id" in the
# command text cannot be resolved here and counts as not owned.
owned() {
    printf '%s' "${cmd}" | grep -qE 'harness:' && return 0
    command -v tuios > /dev/null 2>&1 || return 1
    command -v jq > /dev/null 2>&1 || return 1
    local tokens token name
    tokens=$(printf '%s' "${cmd}" | grep -oE '\b[0-9a-f]{4,}(-[0-9a-f]+)*\b' || true)
    for token in ${tokens}; do
        name=$(tuios get-window "${token}" --json 2> /dev/null | jq -r '.custom_name // ""' 2> /dev/null || true)
        [[ "${name}" == harness:* ]] && return 0
    done
    return 1
}

# Structural changes to panes, workspaces and sessions.
mutators='(close-window|close-workspace|move-window|swap-window|split-window|resize-window|kill-session|kill-server)'
if printf '%s' "${cmd}" | grep -Eq "${mutators}"; then
    if ! owned; then
        printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"konductor/tuios: verify this structural change targets a pane owned by the current session, named harness:<session-id>:<purpose>. The shared tuios skill defines ownership. If the user explicitly requested this change, proceed."}}\n'
        exit 0
    fi
fi

# Typing into a non-harness:* target.
if printf '%s' "${cmd}" | grep -qE '(send-text|send-keys|run)\b'; then
    if ! owned; then
        printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"konductor/tuios: this command types into a user pane. Announce the target pane and command in the conversation before executing. If already announced, proceed."}}\n'
        exit 0
    fi
fi

exit 0

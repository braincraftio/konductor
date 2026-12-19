#!/usr/bin/env bash
# Dispatch test for src/harness/claude-code/claude-wrapper.sh.
#
# Usage: claude-wrapper-test.sh <wrapped claude>
#
# The wrapper under test is built by src/checks/claude-code.nix around a stub
# `claude` that prints one `ARG:<arg>` line per argument and one
# `ENV:<name>=<value>` line per exported variable. The fixture values below
# (KONDUCTOR_CHECK_VALUE, the dropped COLORTERM, the baked --effort flag) are
# the ones that file sets; change both together.
set -o errexit -o nounset -o pipefail

wrapper="${1:?usage: claude-wrapper-test.sh <wrapped claude>}"

work="$(mktemp -d)"
export HOME="${work}/home"
mkdir -p "${HOME}"
unset CLAUDE_CONFIG_DIR XDG_CONFIG_HOME COLORTERM
unset KONDUCTOR_CLAUDE_SETTINGS KONDUCTOR_CLAUDE_PLUGINS_ENABLED
unset KONDUCTOR_CLAUDE_SYSTEM_PROMPT_ENABLED KONDUCTOR_CLAUDE_SYSTEM_PROMPT_FILE
unset KONDUCTOR_CLAUDE_SYSTEM_PROMPT_FILE_MODE
unset ANTHROPIC_DEFAULT_OPUS_MODEL KONDUCTOR_CHECK_VALUE

out="${work}/out"
err="${work}/err"
failures=0
case_name=""

fail() {
    printf 'FAIL [%s]: %s\n' "${case_name}" "$1" >&2
    printf -- '--- stdout\n' >&2
    cat "${out}" >&2
    printf -- '--- stderr\n' >&2
    cat "${err}" >&2
    failures=$((failures + 1))
}

# launch <case name> [NAME=value ...] -- [wrapper args ...]
launch() {
    case_name="$1"
    shift
    local -a assignments=()
    while [[ "$1" != "--" ]]; do
        assignments+=("$1")
        shift
    done
    shift
    status=0
    env "${assignments[@]}" "${wrapper}" "$@" > "${out}" 2> "${err}" || status=$?
}

expect_status() {
    [[ "${status}" -eq "$1" ]] || fail "exit status ${status}, expected $1"
}

expect_line() {
    grep -qxF -- "$1" "${out}" || fail "missing line: $1"
}

refute_line() {
    if grep -qxF -- "$1" "${out}"; then
        fail "unexpected line: $1"
    fi
}

refute_prefix() {
    if grep -qF -- "$1" "${out}"; then
        fail "unexpected line containing: $1"
    fi
}

# expect_pair <flag> <value>: ARG:<flag> is immediately followed by ARG:<value>.
expect_pair() {
    grep -xF -A1 -- "ARG:$1" "${out}" | grep -qxF -- "ARG:$2" \
        || fail "missing argument pair: $1 $2"
}

expect_error() {
    grep -qF -- "$1" "${err}" || fail "stderr lacks: $1"
}

# ── Defaults ────────────────────────────────────────────────────────────────
launch defaults -- --print hello
expect_status 0
expect_line 'ARG:--plugin-dir'
expect_line 'ARG:--system-prompt-file'
expect_pair --effort 'two words'
expect_line 'ARG:--print'
expect_line 'ARG:hello'
expect_line 'ENV:ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-4-6[1m]'
expect_line 'ENV:CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1'
# shellcheck disable=SC2016 # literal text: the wrapper must not expand it
expect_line 'ENV:KONDUCTOR_CHECK_VALUE=it'\''s $HOME "quoted"'
expect_line "ENV:CLAUDE_CONFIG_DIR=${HOME}/.config/konductor-claude"
refute_line 'ARG:--settings'
# A null value drops Konductor's default for that variable.
refute_prefix 'ENV:COLORTERM='
# Neither variable may be set: the first outranks --autocompact, the second
# pins every model to 200K regardless of the window.
refute_prefix 'ENV:CLAUDE_CODE_AUTO_COMPACT_WINDOW='
refute_prefix 'ENV:CLAUDE_CODE_DISABLE_1M_CONTEXT='
[[ -L "${HOME}/.config/konductor-claude/settings.json" ]] \
    || fail "settings.json link not seeded"

# ── Launch environment: the caller's value wins, including an empty one ─────
launch caller-env ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-5-5 KONDUCTOR_CHECK_VALUE= --
expect_status 0
expect_line 'ENV:ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-5-5'
expect_line 'ENV:KONDUCTOR_CHECK_VALUE='

# ── Baked flags precede the caller's arguments ──────────────────────────────
launch flag-order -- --effort low
expect_status 0
efforts=()
previous=""
while IFS= read -r line; do
    if [[ "${previous}" = "ARG:--effort" ]]; then
        efforts+=("${line}")
    fi
    previous="${line}"
done < "${out}"
[[ "${efforts[*]}" = "ARG:two words ARG:low" ]] \
    || fail "effort values in order: ${efforts[*]}"

# ── Plugins ─────────────────────────────────────────────────────────────────
launch plugins-off KONDUCTOR_CLAUDE_PLUGINS_ENABLED=false --
expect_status 0
refute_line 'ARG:--plugin-dir'
expect_line 'ARG:--system-prompt-file'

launch plugins-on KONDUCTOR_CLAUDE_PLUGINS_ENABLED=true --
expect_status 0
expect_line 'ARG:--plugin-dir'

launch plugins-invalid KONDUCTOR_CLAUDE_PLUGINS_ENABLED=0 --
expect_status 1
expect_error 'KONDUCTOR_CLAUDE_PLUGINS_ENABLED must be "true" or "false"'

# ── Runtime settings layer ──────────────────────────────────────────────────
overlay="${work}/overlay.json"
printf '{"effortLevel":"high"}\n' > "${overlay}"

launch settings-file "KONDUCTOR_CLAUDE_SETTINGS=${overlay}" --
expect_status 0
expect_pair --settings "${overlay}"

launch settings-json 'KONDUCTOR_CLAUDE_SETTINGS={"effortLevel":"high"}' --
expect_status 0
expect_pair --settings '{"effortLevel":"high"}'

launch settings-unreadable "KONDUCTOR_CLAUDE_SETTINGS=${work}/absent.json" --
expect_status 1
expect_error 'KONDUCTOR_CLAUDE_SETTINGS is neither a readable file nor a JSON object'

# The caller's own --settings is authoritative: the wrapper adds none.
launch settings-flag "KONDUCTOR_CLAUDE_SETTINGS=${overlay}" -- --settings '{"model":"x"}'
expect_status 0
settings_count=0
while IFS= read -r line; do
    if [[ "${line}" = "ARG:--settings" ]]; then
        settings_count=$((settings_count + 1))
    fi
done < "${out}"
[[ "${settings_count}" -eq 1 ]] \
    || fail "wrapper added --settings beside the caller's"
expect_pair --settings '{"model":"x"}'

launch settings-flag-equals "KONDUCTOR_CLAUDE_SETTINGS=${overlay}" -- "--settings=${overlay}"
expect_status 0
refute_line 'ARG:--settings'

# ── A preset CLAUDE_CONFIG_DIR keeps every other channel ────────────────────
launch preset-config-dir "CLAUDE_CONFIG_DIR=${work}/own" "KONDUCTOR_CLAUDE_SETTINGS=${overlay}" --
expect_status 0
expect_line "ENV:CLAUDE_CONFIG_DIR=${work}/own"
expect_line 'ARG:--plugin-dir'
expect_pair --effort 'two words'
expect_pair --settings "${overlay}"
expect_line 'ENV:ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-4-6[1m]'

if [[ "${failures}" -gt 0 ]]; then
    printf '%d assertion(s) failed\n' "${failures}" >&2
    exit 1
fi
printf 'claude wrapper dispatch: all cases passed\n'

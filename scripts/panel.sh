#!/usr/bin/env bash
# abbestack cross-CLI dispatch.
# Sourced by tests; run directly for dispatch (see Task 4).
set -uo pipefail

# classify_output <exit_code> <output_text> -> ok | quota | unauthenticated | error
#
# Output patterns are checked BEFORE the exit code, deliberately. A CLI may
# print a quota error and still exit 0, and misreading that as success would
# silently label a failed review as a cross-model one.
classify_output() {
  local code="$1" out="$2" lower
  lower=$(printf '%s' "$out" | tr '[:upper:]' '[:lower:]')

  case "$lower" in
    *"usage limit"*|*"rate limit"*|*"quota exceeded"*|*"exceeded your quota"*|\
    *"out of credits"*|*"insufficient credits"*|*"too many requests"*|*"error 429"*|*"http 429"*)
      printf 'quota\n'; return 0 ;;
    *"not logged in"*|*"please run /login"*|*"not authenticated"*|\
    *unauthorized*|*"invalid api key"*|*"please log in"*)
      printf 'unauthenticated\n'; return 0 ;;
  esac

  if [ "$code" -ne 0 ]; then printf 'error\n'; return 0; fi
  printf 'ok\n'
}

# family_command <family> -> prints the argv template, or returns 1 if unknown
family_command() {
  case "$1" in
    claude) printf 'claude -p\n' ;;
    grok)   printf 'grok -p\n' ;;
    codex)  printf 'codex exec --skip-git-repo-check\n' ;;
    *)      return 1 ;;
  esac
}

emit() {
  # emit <family> <command> <status> <cross_model> <body>
  printf '=== abbestack panel ===\nfamily: %s\ncommand: %s\nstatus: %s\ncross_model: %s\n' \
    "$1" "$2" "$3" "$4"
  if [ "$4" = "no" ]; then
    printf 'note: NOT a cross-model review. Do not present it as one.\n'
  fi
  printf -- '---\n%s\n' "$5"
}

dispatch() {
  local family="$1" prompt_file="$2" cmd bin out code

  if ! cmd=$(family_command "$family"); then
    emit "$family" "unknown" "error" "no" "Unknown family: $family"
    return 1
  fi

  bin=${cmd%% *}
  if ! command -v "$bin" >/dev/null 2>&1; then
    emit "$family" "$cmd" "missing" "no" "$bin is not installed or not on PATH."
    return 1
  fi

  # < /dev/null so a CLI that reads piped stdin cannot block.
  out=$($cmd "$(cat "$prompt_file")" < /dev/null 2>&1)
  code=$?

  local status
  status=$(classify_output "$code" "$out")

  if [ "$status" = "ok" ]; then
    emit "$family" "$cmd" "ok" "yes" "$out"
    return 0
  fi
  emit "$family" "$cmd" "$status" "no" "$out"
  return 1
}

# Only run when executed directly, so tests can source this file safely.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  if [ "$#" -ne 2 ]; then
    printf 'usage: panel.sh <claude|grok|codex> <prompt-file>\n' >&2
    exit 2
  fi
  dispatch "$1" "$2"
fi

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
  local delim
  delim=$(printf '%04x%04x%04x%04x' "$RANDOM" "$RANDOM" "$RANDOM" "$RANDOM")
  printf '=== abbestack panel ===\nfamily: %s\ncommand: %s\nstatus: %s\ncross_model: %s\n' \
    "$1" "$2" "$3" "$4"
  if [ "$4" != "yes" ]; then
    printf 'note: NOT a cross-model review. Do not present it as one.\n'
  fi
  printf 'body_delimiter: %s\n' "$delim"
  printf -- '--- %s ---\n%s\n' "$delim" "$5"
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

  # Guard before expanding $(cat ...): a missing/unreadable prompt must not
  # dispatch an empty prompt and then claim a successful cross-model review.
  # -f is required because -r is true for a readable directory, and cat of a
  # directory still fails with the same counterfeit-success path.
  [ -f "$prompt_file" ] && [ -r "$prompt_file" ] || {
    emit "$family" "$cmd" "error" "no" "Prompt file not readable: $prompt_file"
    return 1
  }

  # < /dev/null so a CLI that reads piped stdin cannot block.
  out=$($cmd "$(cat "$prompt_file")" < /dev/null 2>&1)
  code=$?

  local status
  status=$(classify_output "$code" "$out")

  if [ "$status" = "ok" ]; then
    if [ -z "$out" ]; then
      emit "$family" "$cmd" "error" "no" "CLI produced no output."
      return 1
    fi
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

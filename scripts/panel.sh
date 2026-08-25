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
    *"usage limit"*|*"rate limit"*|*quota*|*429*|*"too many requests"*)
      printf 'quota\n'; return 0 ;;
    *"not logged in"*|*"please run /login"*|*"not authenticated"*|\
    *unauthorized*|*"invalid api key"*|*"please log in"*)
      printf 'unauthenticated\n'; return 0 ;;
  esac

  if [ "$code" -ne 0 ]; then printf 'error\n'; return 0; fi
  printf 'ok\n'
}

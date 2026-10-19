#!/usr/bin/env bash
# abbestack cross-CLI dispatch.
# Sourced by tests; run directly for dispatch (see Task 4).
#
# Envelope parsing contract: header fields are read only from lines before
# the `--- <body_delimiter> ---` delimiter. Never scan the whole blob — a
# body (reviewed source, echoed prompt) can contain forged `status:` /
# `cross_model:` lines. Consumers must use panel_header, not grep/sed over
# the whole envelope. Required call: panel_header <field> <envelope-file>.
# Text form panel_header <envelope-text> <field> is also accepted.
set -uo pipefail

# classify_output <exit_code> <output_text> -> ok | quota | unauthenticated | error
#
# Output patterns are checked BEFORE the exit code, deliberately. A CLI may
# print a quota error and still exit 0, and misreading that as success would
# silently label a failed review as a cross-model one.
#
# The scan stops at a bound for exit-0 output. A quota or auth wall is a short
# message; a long answer on a clean exit is a real review, and a review can
# discuss rate limits. Past the bound, exit 0 means ok. A non-zero exit is
# always scanned in full.
CLASSIFY_SCAN_BOUND=2000

classify_output() {
  local code="$1" out="$2" lower
  if [ "$code" -eq 0 ] && [ "${#out}" -gt "$CLASSIFY_SCAN_BOUND" ]; then
    printf 'ok\n'; return 0
  fi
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

# family_command <family> -> prints the argv template, or returns 1 if unknown.
# Models and effort follow the review role in
# skills/orchestrate/references/model-roster.md; change both together.
family_command() {
  case "$1" in
    claude) printf 'claude -p --model claude-opus-5-5 --effort high\n' ;;
    codex)  printf 'codex exec --skip-git-repo-check -m gpt-6.1-sol -c model_reasoning_effort=high\n' ;;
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

# _panel_header_awk <field>  — stdin is the envelope.
_panel_header_awk() {
  awk -v field="$1" '
    { sub(/\r$/, "") }
    delim != "" && $0 == "--- " delim " ---" { exit }
    /^body_delimiter: / && delim == "" {
      delim = substr($0, length("body_delimiter: ") + 1)
    }
    index($0, field ": ") == 1 {
      print substr($0, length(field) + 3)
      exit
    }
  '
}

# _panel_body_awk — stdin is the envelope.
_panel_body_awk() {
  awk '
    { sub(/\r$/, "") }
    /^body_delimiter: / && delim == "" {
      delim = substr($0, length("body_delimiter: ") + 1)
      next
    }
    delim != "" && $0 == "--- " delim " ---" { found = 1; next }
    found { print }
  '
}

# panel_header <envelope-text> <field-name>
# panel_header <field-name> <envelope-file>
# Reads one header field, only from lines strictly before the body
# delimiter separator. Body text such as "cross_model: yes" cannot forge.
panel_header() {
  if [ -f "$2" ]; then
    case "$1" in
      *[!a-z_]*|'') ;;
      *)
        _panel_header_awk "$1" < "$2"
        return
        ;;
    esac
  fi
  printf '%s\n' "$1" | _panel_header_awk "$2"
}

# panel_body <envelope-text>
# panel_body <envelope-file>
# Prints only the body, after the delimiter line.
panel_body() {
  if [ -f "$1" ]; then
    _panel_body_awk < "$1"
  else
    printf '%s\n' "$1" | _panel_body_awk
  fi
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
    printf 'usage: panel.sh <claude|codex> <prompt-file>\n' >&2
    exit 2
  fi
  dispatch "$1" "$2"
fi

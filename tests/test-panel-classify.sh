#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.."
. tests/assert.sh
. scripts/panel.sh

check "clean success" "ok" "$(classify_output 0 'PONG')"

# Real codex output, 2026-08-25.
codex_quota="ERROR: You've hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/codex/settings/usage to purchase more credits or try again at 1:19 PM."
check "codex quota wall" "quota" "$(classify_output 1 "$codex_quota")"

# The critical case: a CLI may print a quota error and still exit 0.
# Classification must trust the output, not the exit code.
check "quota text with exit 0" "quota" "$(classify_output 0 "$codex_quota")"

# Real claude output, 2026-08-25.
check "claude not logged in" "unauthenticated" \
  "$(classify_output 1 'Not logged in · Please run /login')"

check "generic failure" "error" "$(classify_output 1 'segmentation fault')"
check "rate limit phrasing" "quota" "$(classify_output 1 'Error 429: too many requests')"
check "auth phrasing" "unauthenticated" "$(classify_output 1 'invalid API key provided')"
check "bare 429 in body is not quota" "ok" "$(classify_output 0 'reviewed 429 lines, no issues')"
check "quota in prose is not quota" "ok" "$(classify_output 0 'the quota system looks well designed')"

# Live false positive, 2026-08-25: grok's review of panel.sh named the
# rate-limit flaw, and the whole-output scan dropped grok from the panel.
long_review="$(printf 'Finding %s: the retry loop has no rate limit backoff and no quota check.\n' $(seq 1 40))"
check "long review naming rate limit is ok" "ok" "$(classify_output 0 "$long_review")"
check "long output with failing exit still reads quota" "quota" "$(classify_output 1 "$long_review")"

finish

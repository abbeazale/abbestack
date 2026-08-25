#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.."
. tests/assert.sh

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
LOG="$TMP/decisions.tsv"

bash scripts/log.sh "$LOG" frame "chose bash" "no toolchain wanted" "commit abc123" "done"
check "header written on first use" \
  "ts	phase	decision	why	evidence	result" "$(head -n 1 "$LOG")"
check "one data row" "2" "$(wc -l < "$LOG" | tr -d ' ')"

bash scripts/log.sh "$LOG" build "second row" "because" "file.sh:1" "green"
check "appends, does not rewrite header" "3" "$(wc -l < "$LOG" | tr -d ' ')"

# Spreadsheet formula injection must be neutralised.
bash scripts/log.sh "$LOG" x "=cmd|' /c calc'!A1" "why" "ev" "res"
check "leading = is quote-prefixed" "'=cmd" \
  "$(tail -n 1 "$LOG" | cut -f3 | cut -c1-5)"

# Embedded tabs would corrupt column alignment.
bash scripts/log.sh "$LOG" y "has	a	tab" "why" "ev" "res"
check "row keeps exactly 6 fields" "6" "$(tail -n 1 "$LOG" | awk -F'\t' '{print NF}')"

# Timestamp must be ISO8601 UTC.
bash scripts/log.sh "$LOG" z "ts check" "why" "ev" "res"
check "iso8601 utc timestamp" "yes" \
  "$(tail -n 1 "$LOG" | cut -f1 | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' && echo yes || echo no)"

finish

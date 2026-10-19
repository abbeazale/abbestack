#!/usr/bin/env bash
# Append one decision row to a TSV log. Writes the header on first use.
# usage: log.sh <logfile> <phase> <decision> <why> <evidence> <result>
set -uo pipefail

if [ "$#" -ne 6 ]; then
  printf 'usage: log.sh <logfile> <phase> <decision> <why> <evidence> <result>\n' >&2
  exit 2
fi

LOG="$1"; shift

# Collapse tabs and newlines so one row stays one row, and neutralise
# leading characters a spreadsheet would evaluate as a formula.
clean() {
  local v
  v=$(printf '%s' "$1" | tr '\t\n\r' '   ')
  case "$v" in
    [=+@-]*) printf "'%s" "$v" ;;
    *)       printf '%s' "$v" ;;
  esac
}

mkdir -p "$(dirname "$LOG")"
# Append, never truncate: if the -s check ever misfires, the header lands
# mid-file instead of wiping the log.
if [ ! -s "$LOG" ]; then
  printf 'ts\tphase\tdecision\twhy\tevidence\tresult\n' >> "$LOG"
fi

printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
  "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$(clean "$1")" "$(clean "$2")" "$(clean "$3")" "$(clean "$4")" "$(clean "$5")" \
  >> "$LOG"

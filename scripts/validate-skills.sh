#!/usr/bin/env bash
# Validate every skill in a repo root (default: repo containing this script).
# Exits 0 when clean, 1 on any problem.
set -uo pipefail

ROOT="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
SKILLS="$ROOT/skills"
INDEX="$SKILLS/INDEX.md"
problems=0

fail() { printf 'FAIL %s\n' "$1"; problems=$((problems + 1)); }

[ -d "$SKILLS" ] || { fail "no skills/ directory in $ROOT"; exit 1; }
[ -f "$INDEX" ] || { fail "no skills/INDEX.md"; exit 1; }

# Every skill directory must have a well-formed SKILL.md and an index entry.
while IFS= read -r dir; do
  name=$(basename "$dir")
  file="$dir/SKILL.md"

  if [ ! -f "$file" ]; then
    fail "$name: no SKILL.md"
    continue
  fi

  # Frontmatter must be delimited and carry name: and description:.
  if [ "$(head -n 1 "$file")" != "---" ]; then
    fail "$name: SKILL.md does not open with frontmatter delimiter"
    continue
  fi

  front=$(awk 'NR>1 { if ($0 == "---") exit; print }' "$file")
  printf '%s\n' "$front" | grep -q '^name:'        || fail "$name: frontmatter missing name:"
  printf '%s\n' "$front" | grep -q '^description:' || fail "$name: frontmatter missing description:"

  grep -qx -- "- $name" "$INDEX" || fail "$name: not listed in skills/INDEX.md"
done < <(find "$SKILLS" -mindepth 1 -maxdepth 1 -type d | sort)

# Every index entry must correspond to a real directory.
while IFS= read -r entry; do
  [ -n "$entry" ] || continue
  [ -d "$SKILLS/$entry" ] || fail "index lists '$entry' but skills/$entry does not exist"
done < <(sed -n 's/^- \([a-z0-9-]\+\).*/\1/p' "$INDEX")

# The principle leaves are user-invoked, so the principles router is the only
# way an agent reaches one. Every leaf must have a row there.
ROUTER="$SKILLS/principles/SKILL.md"
if [ -f "$ROUTER" ]; then
  while IFS= read -r dir; do
    leaf=$(basename "$dir")
    grep -qF -- "](../$leaf/SKILL.md)" "$ROUTER" || fail "$leaf: no row in principles/SKILL.md"
  done < <(find "$SKILLS" -mindepth 1 -maxdepth 1 -type d -name 'principle-*' | sort)
fi

# Every relative markdown link to a .md file must resolve. Fenced code blocks
# are skipped: they hold example layouts, not links.
while IFS= read -r file; do
  base=$(dirname "$file")
  while IFS=$'\t' read -r line target; do
    [ -e "$base/$target" ] || fail "${file#"$SKILLS"/}:$line links to missing $target"
  done < <(awk '
    /^[ \t]*```/ { fence = !fence; next }
    fence { next }
    {
      s = $0
      while (match(s, /\]\([^)#: ]+\.md\)/)) {
        printf "%d\t%s\n", NR, substr(s, RSTART + 2, RLENGTH - 3)
        s = substr(s, RSTART + RLENGTH)
      }
    }' "$file")
done < <(find "$SKILLS" -type f -name '*.md' | sort)

if [ "$problems" -ne 0 ]; then
  printf '\n%d problem(s)\n' "$problems"
  exit 1
fi
printf 'skills valid\n'

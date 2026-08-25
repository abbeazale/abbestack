#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.."
. tests/assert.sh

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin"
printf 'test prompt\n' > "$TMP/prompt.txt"

# Stub: succeeds.
cat > "$TMP/bin/grok" <<'EOF'
#!/usr/bin/env bash
echo "REVIEW BODY"
EOF

# Stub: quota-walled, and exits 0 to prove output beats exit code.
cat > "$TMP/bin/codex" <<'EOF'
#!/usr/bin/env bash
echo "ERROR: You've hit your usage limit."
exit 0
EOF
chmod +x "$TMP/bin/grok" "$TMP/bin/codex"

run() { PATH="$TMP/bin:$PATH" bash scripts/panel.sh "$1" "$TMP/prompt.txt" 2>&1; }

out=$(run grok)
check "success status"      "ok"  "$(printf '%s' "$out" | sed -n 's/^status: //p')"
check "success cross_model" "yes" "$(printf '%s' "$out" | sed -n 's/^cross_model: //p')"
check "success body"        "REVIEW BODY" "$(printf '%s' "$out" | sed -n '/^---$/,$p' | tail -n +2)"

out=$(run codex)
check "quota status"      "quota" "$(printf '%s' "$out" | sed -n 's/^status: //p')"
check "quota cross_model" "no"    "$(printf '%s' "$out" | sed -n 's/^cross_model: //p')"

# Absent binary must be its own status, not a generic error.
out=$(env PATH="$TMP/bin:/usr/bin" bash scripts/panel.sh claude "$TMP/prompt.txt" 2>&1)
check "missing binary status" "missing" "$(printf '%s' "$out" | sed -n 's/^status: //p')"

finish

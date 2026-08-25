#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.."
. tests/assert.sh

VALIDATE=scripts/validate-skills.sh
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# A well-formed skill passes.
mkdir -p "$TMP/good/skills/alpha"
cat > "$TMP/good/skills/alpha/SKILL.md" <<'EOF'
---
name: alpha
description: A well-formed skill.
---
Body.
EOF
printf -- '- alpha\n' > "$TMP/good/skills/INDEX.md"
bash "$VALIDATE" "$TMP/good" >/dev/null 2>&1
check "well-formed skill exits 0" "0" "$?"

# Missing description fails.
mkdir -p "$TMP/nodesc/skills/beta"
cat > "$TMP/nodesc/skills/beta/SKILL.md" <<'EOF'
---
name: beta
---
Body.
EOF
printf -- '- beta\n' > "$TMP/nodesc/skills/INDEX.md"
bash "$VALIDATE" "$TMP/nodesc" >/dev/null 2>&1
check "missing description exits 1" "1" "$?"

# A skill dir absent from INDEX.md fails.
mkdir -p "$TMP/unindexed/skills/gamma"
cat > "$TMP/unindexed/skills/gamma/SKILL.md" <<'EOF'
---
name: gamma
description: Not listed in the index.
---
Body.
EOF
: > "$TMP/unindexed/skills/INDEX.md"
bash "$VALIDATE" "$TMP/unindexed" >/dev/null 2>&1
check "skill missing from index exits 1" "1" "$?"

# An INDEX.md entry with no directory fails.
mkdir -p "$TMP/ghost/skills"
printf -- '- ghost\n' > "$TMP/ghost/skills/INDEX.md"
bash "$VALIDATE" "$TMP/ghost" >/dev/null 2>&1
check "index entry with no dir exits 1" "1" "$?"

finish

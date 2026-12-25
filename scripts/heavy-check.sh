#!/usr/bin/env bash
# One foreground check per user across all worktrees on this Linux host.
set -eu
if (( $# == 0 )); then
  echo "usage: heavy-check.sh command [args...]" >&2
  exit 2
fi

: "${XDG_RUNTIME_DIR:?A systemd user session is required}"
if [[ -n ${ABBESTACK_HEAVY_CHECK:-} ]]; then
  echo "Do not nest heavy-check.sh. The outer check already holds the lock." >&2
  exit 2
fi
export ABBESTACK_HEAVY_CHECK=1

# Only flock keeps the lock descriptor. A background child cannot inherit it.
# Limit the whole command tree separately from the agent that launched it.
exec flock --close --timeout 300 "$XDG_RUNTIME_DIR/abbestack-heavy.lock" \
  systemd-run --user --scope --quiet -p MemoryMax=4G -p MemorySwapMax=512M -- "$@"

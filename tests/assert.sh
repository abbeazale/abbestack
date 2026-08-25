#!/usr/bin/env bash
# Minimal test helper. No framework, no install step.

_fails=0

check() {
  local desc="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$desc"
  else
    printf 'FAIL %s\n       expected: %s\n       actual:   %s\n' \
      "$desc" "$expected" "$actual"
    _fails=$((_fails + 1))
  fi
}

finish() {
  if [ "$_fails" -eq 0 ]; then
    printf '\nall passed\n'; exit 0
  fi
  printf '\n%d failed\n' "$_fails"; exit 1
}

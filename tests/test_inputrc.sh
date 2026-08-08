#!/usr/bin/env bash
# Regression tests for the shipped readline defaults.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PASS=0
FAIL=0

assert_contains() {
  local file="$1"
  local needle="$2"
  local label="$3"
  if grep -Fq -- "$needle" "$file"; then
    PASS=$((PASS + 1))
    printf 'ok - %s\n' "$label"
  else
    FAIL=$((FAIL + 1))
    printf 'not ok - %s\n' "$label" >&2
  fi
}

assert_status() {
  local expected="$1"
  local label="$2"
  shift 2
  local status=0
  "$@" >/dev/null 2>&1 || status=$?
  if [ "$status" -eq "$expected" ]; then
    PASS=$((PASS + 1))
    printf 'ok - %s\n' "$label"
  else
    FAIL=$((FAIL + 1))
    printf 'not ok - %s (exit %s)\n' "$label" "$status" >&2
  fi
}

assert_contains "${ROOT}/.inputrc" 'history-search-backward' 'arrow keys search history'
assert_contains "${ROOT}/.inputrc" 'reverse-search-history' 'ctrl-r searches backwards'
assert_contains "${ROOT}/.inputrc" 'set bell-style none' 'bell disabled'
assert_contains "${ROOT}/.inputrc" 'set editing-mode emacs' 'emacs keymap selected'
assert_contains "${ROOT}/.inputrc" 'set history-size 20000' 'history size set'

assert_status 0 'check script passes' "${ROOT}/scripts/check.sh"
assert_status 0 'installer dry run' "${ROOT}/install.sh" --dry-run --target "${TMPDIR:-/tmp}/inputrc-test"
assert_status 2 'installer rejects unknown flag' "${ROOT}/install.sh" --nope

printf '\n%s passed, %s failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]

#!/usr/bin/env bash
# Confirm --dry-run never writes to the target path.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TARGET="${TMPDIR:-/tmp}/inputrc-dry-run-$$"

if [ -e "$TARGET" ]; then
  printf 'unexpected existing target: %s\n' "$TARGET" >&2
  exit 1
fi

"${ROOT}/install.sh" --dry-run --target "$TARGET" >/dev/null

if [ -e "$TARGET" ]; then
  printf 'dry run wrote %s\n' "$TARGET" >&2
  exit 1
fi

printf 'ok - dry run leaves target untouched\n'

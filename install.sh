#!/usr/bin/env bash
# Copy the repository .inputrc into a user's home directory.
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
TARGET="${HOME}/.inputrc"
DRY_RUN=0

usage() {
  printf 'usage: %s [--dry-run] [--target PATH]\n' "$(basename -- "$0")"
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      ;;
    --target)
      shift
      if [ "$#" -eq 0 ]; then
        printf 'missing value for --target\n' >&2
        exit 2
      fi
      TARGET="$1"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

SRC="${SCRIPT_DIR}/.inputrc"

if [ ! -f "$SRC" ]; then
  printf 'missing source file: %s\n' "$SRC" >&2
  exit 1
fi

if [ "$DRY_RUN" -eq 1 ]; then
  printf 'would install %s -> %s\n' "$SRC" "$TARGET"
  exit 0
fi

mkdir -p -- "$(dirname -- "$TARGET")"

if [ -f "$TARGET" ] && cmp -s "$SRC" "$TARGET"; then
  printf 'already up to date: %s\n' "$TARGET"
  exit 0
fi

if [ -f "$TARGET" ]; then
  BACKUP="${TARGET}.bak.$(date +%Y%m%d%H%M%S)"
  cp -- "$TARGET" "$BACKUP"
  printf 'backup written: %s\n' "$BACKUP"
fi

cp -- "$SRC" "$TARGET"
printf 'installed: %s\n' "$TARGET"
printf 'reload with: bind -f %s\n' "$TARGET"

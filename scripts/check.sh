#!/usr/bin/env bash
# Validate the inputrc defaults and repository scripts.
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd -- "${SCRIPT_DIR}/.." && pwd)
STATUS=0

fail() {
  printf 'fail: %s\n' "$1" >&2
  STATUS=1
}

ok() {
  printf 'ok: %s\n' "$1"
}

while IFS= read -r file; do
  rel="${file#"$ROOT"/}"
  if bash -n "$file"; then
    ok "syntax ${rel}"
  else
    fail "syntax ${rel}"
  fi
done < <(find "$ROOT" -type f -name '*.sh' | sort)

INPUTRC="${ROOT}/.inputrc"

if [ ! -f "$INPUTRC" ]; then
  fail 'missing .inputrc'
else
  check_pair() {
    local key="$1"
    local command="$2"
    if grep -Fq -- "$key" "$INPUTRC" && grep -Fq -- "$command" "$INPUTRC"; then
      ok "binding ${key} -> ${command}"
    else
      fail "binding ${key} -> ${command}"
    fi
  }
  check_pair '"\e[A"' history-search-backward
  check_pair '"\e[B"' history-search-forward
  check_pair '"\C-r"' reverse-search-history
  check_pair '"\C-l"' clear-screen
fi

if python3 - "${ROOT}/config/inputrc.yml" <<'PY'
import sys

path = sys.argv[1]
required = {"settings", "bindings", "targets"}
seen = set()
with open(path, encoding="utf-8") as handle:
    for number, line in enumerate(handle, 1):
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if line.startswith((" ", "\t")):
            if ":" not in stripped:
                print("fail: config line %d is not a mapping" % number)
                sys.exit(1)
            continue
        if not stripped.endswith(":"):
            print("fail: config line %d is not a section" % number)
            sys.exit(1)
        seen.add(stripped[:-1])
missing = sorted(required - seen)
if missing:
    print("fail: missing sections %s" % ", ".join(missing))
    sys.exit(1)
PY
then
  ok 'config sections'
else
  fail 'config sections'
fi

if [ "$STATUS" -eq 0 ]; then
  printf 'all checks passed\n'
else
  printf 'checks failed\n' >&2
fi

exit "$STATUS"

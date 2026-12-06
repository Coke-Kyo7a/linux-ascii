#!/usr/bin/env bash
# Fail if the README drifts from the real output.
# Checks two blocks: the usage block (vs `Linux -h`) and the art block
# (vs `Linux -p`). Run from anywhere: tests/readme-sync.sh

set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

# Fenced block that starts at the given line, up to the closing fence.
block_starting_with() { # $1 = first line of the block
  awk -v start="$1" '
    $0 == start            { inside = 1 }
    inside && /^```$/      { exit }
    inside
  ' README.md
}

fail=0
check() { # $1 = label, $2 = documented, $3 = actual
  if [[ $2 == "$3" ]]; then
    printf 'ok: %s\n' "$1"
    return 0
  fi
  fail=1
  printf 'FAIL: %s\n\n' "$1" >&2
  diff <(printf '%s\n' "$3") <(printf '%s\n' "$2") >&2
  return 1
}

usage_doc=$(block_starting_with 'Usage: Linux [OPTIONS]')
check "README usage block matches the help output" "$usage_doc" "$(bash Linux -h)"

art_doc=$(block_starting_with '$ Linux' | sed '1d')
check "README art block matches Linux -p" "$art_doc" "$(bash Linux -p)"

if (( fail )); then
  printf '\nUpdate README.md from the real output of Linux -h and Linux -p.\n' >&2
  exit 1
fi

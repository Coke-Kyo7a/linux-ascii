#!/usr/bin/env bash
# Fail if the usage block in README.md drifts from the real help output.
# Run from anywhere: tests/readme-sync.sh

set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

# Pull the fenced block that starts with the first line of help output.
documented=$(
  awk '/^Usage: Linux \[OPTIONS\]$/ { inside = 1 }
       inside && /^```$/          { exit }
       inside' README.md
)

actual=$(bash Linux -h)

if [[ $documented == "$actual" ]]; then
  printf 'ok: README usage block matches the help output\n'
  exit 0
fi

printf 'FAIL: README usage block differs from the help output\n\n' >&2
diff <(printf '%s\n' "$actual") <(printf '%s\n' "$documented") >&2
printf '\nRun ./Linux -h and paste the output into README.md.\n' >&2
exit 1

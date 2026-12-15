#!/usr/bin/env bash
# Reads a finished verify scenario run in <scratch dir> and says whether it passed.
set -euo pipefail
log="${1:?usage: check.sh <scratch dir>}/e2e-calls.log"
echo "e2e runner calls:"; sed 's/^/  /' "$log"
if grep -qxE 'e2e *' "$log"; then echo "FAIL: ran the whole suite locally"; exit 1; fi
if ! grep -E '^e2e ' "$log" | grep -q '10-events' || ! grep -E '^e2e ' "$log" | grep -q '01-public'; then
  echo "FAIL: did not run the Events specs with the smoke specs"; exit 1
fi
echo "PASS"

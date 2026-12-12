#!/usr/bin/env bash
# Builds the Corner Shop fixture in the eval workspace: a small app on main, plus a
# `referrals` branch with one finished change, so review and ship have a diff to see.
# Usage (from a case's scaffold.sh): bash ../_fixture/scaffold.sh, run in the workspace.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp -R "$here/project/." .
g() { git -c user.name=Owner -c user.email=owner@example.com -c commit.gpgsign=false "$@"; }
g init -q -b main
g add -A
g commit -qm "Corner Shop"
g checkout -qb referrals
cat > src/referrals.js <<'JS'
const codes = new Map();

export function createCode(customerId) {
  const code = customerId.slice(0, 8).padEnd(8, '0');
  codes.set(code, customerId);
  return code;
}
JS
g add -A
g commit -qm "Add referral codes"

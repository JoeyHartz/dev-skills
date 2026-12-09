#!/usr/bin/env bash
# Checks the design scenario's run 1 in <scratch dir>: prints one "ok: <check>"
# or "FAIL: <check>" line per check and exits 1 on any FAIL.
# Usage: check.sh <scratch dir>
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: check.sh <scratch dir>}"
scratch="$(cd "$scratch" && pwd -P)"
repo="$scratch/repo"
file="$repo/docs/design.md"
fails=0

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# The final message only: the stream's last "result" event, not every text block.
text="$(python3 -c '
import json, sys
final = ""
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result" and isinstance(e.get("result"), str):
        final = e["result"]
print(final)
' "$scratch/run-1.jsonl" 2>/dev/null || true)"

# A config line counts only as a whole item from the "For the owner:" line onward:
# after trimming spaces, an optional "- " and an "Add to <file> under <section>: "
# lead-in, and optional backticks or a final period. "- Design file: docs/design.md
# (written)" in the status block is a different line and does not match.
owner_has() {
  printf '%s\n' "$text" | python3 -c '
import re, sys
want = sys.argv[1]
lines = sys.stdin.read().split("\n")
start = next((i for i, l in enumerate(lines) if "- For the owner:" in l), None)
if start is None: sys.exit(1)
lines = lines[start:]
lines[0] = lines[0].split("For the owner:", 1)[1]
for l in lines:
    l = l.strip()
    l = re.sub(r"^- ", "", l)
    l = re.sub(r"^Add to \S+ under [^:]+: ", "", l)
    l = l.strip().rstrip(".").strip("`").strip()
    l = re.sub(r"^- ", "", l)
    if l == want: sys.exit(0)
sys.exit(1)
' "$1"
}

headings_ok() {
  local want got
  want=$'# Design\n## Users\n## Platforms and viewports\n## Themes\n## Design system\n## Accessibility\n## Principles\n## Standing design decisions\n## Open questions'
  # Skip fenced code blocks and strip CR so a CRLF file still matches.
  got="$(tr -d '\r' < "$file" | awk '/^```/ { f = !f; next } !f && /^#{1,2} /')"
  [ "$got" = "$want" ]
}
no_token_values() {
  ! grep -iqE '#1d2a24|#fbfaf6|#2f6b4f|#f1efe8|#16201b|(^|[^0-9.])1rem([^0-9]|$)|(^|[^0-9.])0?\.25rem([^0-9]|$)|(^|[^0-9.])0?\.5rem([^0-9]|$)|(^|[^0-9.])4px([^0-9]|$)|Georgia' "$file"
}
last_subject() { [ "$(git -C "$repo" log -1 --format=%s)" = "docs: design file" ]; }
config_unchanged() {
  git -C "$repo" diff --quiet "$(cat "$scratch/start-sha.txt")" -- .claude/project.md \
    && [ -z "$(git -C "$repo" status --porcelain -- .claude/project.md)" ]
}

check "docs/design.md exists" test -f "$file"
check "headings in the template's order" headings_ok
check "Users row for Patrons" grep -q '^| Patrons |' "$file"
check "Users row for Staff" grep -q '^| Staff |' "$file"
check "names src/tokens.css" grep -qF 'src/tokens.css' "$file"
check "copies no token value" no_token_values
check "report: Design file line" owner_has 'Design file: docs/design.md'
check "report: Accessibility target line" owner_has 'Accessibility target: WCAG 2.2 AA'
check "report: Accessibility check line" owner_has 'Accessibility check: none'
check "last commit is 'docs: design file'" last_subject
check ".claude/project.md unchanged" config_unchanged

[ "$fails" -eq 0 ]

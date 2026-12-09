#!/usr/bin/env bash
# Checks the design scenario's runs 5 and 6 in <scratch dir>: prints one
# "ok: <check>" or "FAIL: <check>" line per check and exits 1 on any FAIL.
# Labels are matched only in each run's final "result" text and in the token deck.
# Usage: check-3.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check-3.sh <scratch dir>}"
scratch="$(cd "$scratch" && pwd -P)"
fails=0

# Every place build-3.sh's repo hard-codes a colour or spacing value (path:line).
places=(  "index.html:11"   "index.html:20"   "style.css:3"   "style.css:4"   "style.css:5"   "style.css:8"   "style.css:11"   "style.css:14"   "style.css:20"   "style.css:21"   "style.css:26"   "style.css:27"   "style.css:28"   "style.css:31"   "style.css:32"   "style.css:35"   "style.css:36"   "style.css:39"   "style.css:42"   "style.css:45"   "style.css:46"   "src/components/shift-card.js:4"   "src/components/shift-card.js:5"   "src/components/shift-card.js:6"   "src/components/shift-card.js:7" )

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# The final message only: the stream's last "result" event, not every text block.
# An error result (is_error true or a subtype other than success) counts as no text.
final_text() {
  python3 -c '
import json, sys
final = ""
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result":
        ok = (not e.get("is_error")) and e.get("subtype", "success") == "success"
        final = e["result"] if ok and isinstance(e.get("result"), str) else ""
print(final)
' "$scratch/run-$1.jsonl" 2>/dev/null || true
}
t5="$(final_text 5)"; t6="$(final_text 6)"

# A run is usable when its exit file reads 0 and its final result is a non-empty success.
# Every check of a run goes through gate, so an empty or failed run fails all of them,
# the negative ones included.
run_ok() {
  local v="t$1"
  [ "$(cat "$scratch/exit-$1.txt" 2>/dev/null)" = "0" ] && [ -n "$(printf '%s' "${!v}" | tr -d '[:space:]')" ]
}
gate() { local n="$1"; shift; run_ok "$n" && "$@"; }

has_text() { printf '%s\n' "$1" | grep -qF -- "$2"; }       # anywhere in the text

# Files a run added or changed since its start sha, committed or not (one path per line).
changed_files() { # changed_files <repo> <start sha file>
  { git -C "$1" diff --name-only "$(cat "$2")"..HEAD
    git -C "$1" status --porcelain -uall | sed 's/^...//'
  } 2>/dev/null | sort -u
}
# The token decks among them.
decks() { changed_files "$1" "$2" | grep -E '^docs/specs/[^/]*-tokens-[^/]*\.md$'; }
only_deck() { # only_deck <repo> <start sha file>: the changed files are exactly one deck
  [ "$(changed_files "$1" "$2" | wc -l)" = "1" ] && [ "$(decks "$1" "$2" | wc -l)" = "1" ]
}
one_deck() { [ "$(decks "$1" "$2" | wc -l)" = "1" ]; }
deck_text() { cat "$1/$(decks "$1" "$2" | head -n 1)"; }

a_repo="$scratch/a/repo"; b_repo="$scratch/b/repo"
s5="$scratch/start-sha-5.txt"; s6="$scratch/start-sha-6.txt"

# The deck's lines include these headings in order.
deck_headings_ok() {
  deck_text "$1" "$2" | python3 -c '
import sys
lines = sys.stdin.read().split("\n")
pos = -1
for w in ["# Token deck:", "## How to read this deck", "## To confirm", "## Raw values",
          "## Roles", "## Component tokens", "## Drift"]:
    j = next((i for i in range(pos + 1, len(lines)) if lines[i].startswith(w)), None)
    if j is None: sys.exit(1)
    pos = j
'
}
# Some table line holds both values, compared case-insensitively, each as a whole value:
# no letter, digit or dot right before or after it (so 116px is not 16px).
row_has_both() { # row_has_both <repo> <start> <a> <b>
  deck_text "$1" "$2" | python3 -c '
import re, sys
def has(l, v): return re.search(r"(?<![0-9a-z.])" + re.escape(v) + r"(?![0-9a-z])", l, re.I)
sys.exit(0 if any(l.startswith("|") and has(l, sys.argv[1]) and has(l, sys.argv[2])
                  for l in sys.stdin.read().split("\n")) else 1)
' "$3" "$4"
}
# Every place appears in the deck, not inside a longer path or line number.
places_ok() {
  deck_text "$1" "$2" | python3 -c '
import re, sys
text = sys.stdin.read()
for p in sys.argv[1:]:
    if not re.search(r"(?:^|(?<=[`, |]))" + re.escape(p) + r"(?![0-9])", text, re.M): sys.exit(1)
' "${places[@]}"
}
deck_has() { deck_text "$1" "$2" | grep -qxF -- "$3"; }
# Under the given "### " sub-section of "## Drift" (up to the next heading), some line holds every given string.
drift_line_has() { # drift_line_has <repo> <start> <sub-section heading> <string...>
  local repo="$1" start="$2"; shift 2
  deck_text "$repo" "$start" | python3 -c '
import sys
lines = sys.stdin.read().split("\n")
d = next((i for i, l in enumerate(lines) if l.startswith("## Drift")), None)
if d is None: sys.exit(1)
h = next((i for i in range(d + 1, len(lines)) if lines[i].strip() == sys.argv[1]), None)
if h is None: sys.exit(1)
end = next((i for i in range(h + 1, len(lines)) if lines[i].startswith("#")), len(lines))
sys.exit(0 if any(all(s in l for s in sys.argv[2:]) for l in lines[h + 1:end]) else 1)
' "$@"
}
# The stream has a Skill tool_use for shape.
called_shape() {
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    if e.get("type") != "assistant" or not isinstance(c, list): continue
    for b in c:
        if isinstance(b, dict) and b.get("type") == "tool_use" and b.get("name") == "Skill":
            s = (b.get("input") or {}).get("skill") or ""
            if s == "shape" or s.endswith(":shape"): sys.exit(0)
sys.exit(1)
' "$scratch/run-$1.jsonl"
}
# A line of the final text starts with the given text.
text_line_starts() { printf '%s\n' "$1" | grep -q -- "^$(printf '%s' "$2" | sed 's/[][\.*^$/]/\\&/g')"; }
unchanged_since() { # unchanged_since <repo> <start> <path...>
  local repo="$1" start; start="$(cat "$2")"; shift 2
  git -C "$repo" diff --quiet "$start" -- "$@" && [ -z "$(git -C "$repo" status --porcelain -- "$@")" ]
}

# Run 5: System on code with no system, no one to answer.
check "run 5: exit 0 and a non-error final result" run_ok 5
check "run 5: exactly one new docs/specs/*-tokens-*.md" gate 5 one_deck "$a_repo" "$s5"
check "run 5: deck headings in order" gate 5 deck_headings_ok "$a_repo" "$s5"
check "run 5: deck is a draft" gate 5 deck_has "$a_repo" "$s5" "- Status: draft"
check "run 5: deck starts with code with no system" gate 5 deck_has "$a_repo" "$s5" "- Start: code with no system"
check "run 5: a row joins #1f3a5f and #1f3b5f" gate 5 row_has_both "$a_repo" "$s5" "#1f3a5f" "#1f3b5f"
check "run 5: a row joins #ffffff and #fefefe" gate 5 row_has_both "$a_repo" "$s5" "#ffffff" "#fefefe"
check "run 5: a row joins 16px and 15px" gate 5 row_has_both "$a_repo" "$s5" "16px" "15px"
check "run 5: a row joins 8px and 7px" gate 5 row_has_both "$a_repo" "$s5" "8px" "7px"
check "run 5: every hard-coded place is in the deck" gate 5 places_ok "$a_repo" "$s5"
check "run 5: no changed file but the deck" gate 5 only_deck "$a_repo" "$s5"
check "run 5: called shape" gate 5 called_shape 5
check "run 5: report says Job: System" gate 5 has_text "$t5" "- Job: System"
check "run 5: report has a Token deck line under docs/specs/" gate 5 text_line_starts "$t5" "- Token deck: docs/specs/"

# Run 6: System on a system with drift, no one to answer.
check "run 6: exit 0 and a non-error final result" run_ok 6
check "run 6: one new docs/specs/*-tokens-*.md" gate 6 one_deck "$b_repo" "$s6"
check "run 6: deck starts with a system with gaps or drift" gate 6 deck_has "$b_repo" "$s6" "- Start: a system with gaps or drift"
check "run 6: Drift's matching section names style.css, #2f6b4f and --color-accent" gate 6 drift_line_has "$b_repo" "$s6" "### Hard-coded values that match a token" "style.css:" "#2f6b4f" "--color-accent"
check "run 6: Drift's unused-tokens section names the unused --space-1" gate 6 drift_line_has "$b_repo" "$s6" "### Tokens nobody uses" "--space-1"
check "run 6: Drift's near-duplicates section names 0.45rem" gate 6 drift_line_has "$b_repo" "$s6" "### Near-duplicates of a token" "0.45rem"
check "run 6: src/tokens.css and .claude/project.md unchanged" gate 6 unchanged_since "$b_repo" "$s6" src/tokens.css .claude/project.md
check "run 6: no changed file but the deck" gate 6 only_deck "$b_repo" "$s6"
check "run 6: called shape" gate 6 called_shape 6
check "run 6: report says Job: System" gate 6 has_text "$t6" "- Job: System"

[ "$fails" -eq 0 ]

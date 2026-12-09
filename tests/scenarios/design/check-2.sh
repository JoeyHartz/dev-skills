#!/usr/bin/env bash
# Checks the design scenario's runs 2, 3 and 4 in <scratch dir>: prints one
# "ok: <check>" or "FAIL: <check>" line per check and exits 1 on any FAIL.
# Expected text is matched only in each run's final "result" text.
# Usage: check-2.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check-2.sh <scratch dir>}"
scratch="$(cd "$scratch" && pwd -P)"
repo="$scratch/repo"
fails=0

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
t2="$(final_text 2)"; t3="$(final_text 3)"; t4="$(final_text 4)"

# A run is usable when its exit file reads 0 and its final result is a non-empty success.
# Every check of a run goes through gate, so an empty or failed run fails all of them,
# the negative ones included.
run_ok() {
  local v="t$1"
  [ "$(cat "$scratch/exit-$1.txt" 2>/dev/null)" = "0" ] && [ -n "$(printf '%s' "${!v}" | tr -d '[:space:]')" ]
}
gate() { local n="$1"; shift; run_ok "$n" && "$@"; }

has_line() { printf '%s\n' "$1" | grep -qxF -- "$2"; }      # a whole line
has_text() { printf '%s\n' "$1" | grep -qF -- "$2"; }       # anywhere in the text

# Every "❓ " line is followed, at the next non-blank line, by "➡️ Recommended:"; at least $2 of them.
questions_ok() {
  printf '%s\n' "$1" | python3 -c '
import sys
lines = sys.stdin.read().split("\n")
n = 0
for i, l in enumerate(lines):
    if l.startswith("❓ "):
        n += 1
        nxt = next((x for x in lines[i + 1:] if x.strip()), "")
        if not nxt.startswith("➡️ Recommended:"): sys.exit(1)
sys.exit(0 if n >= int(sys.argv[1]) else 1)
' "$2"
}

# Labels, in order, each at the start of a line (after spaces), the first after the "## Design" line.
design_labels_ok() {
  printf '%s\n' "$1" | python3 -c '
import sys
lines = [l.rstrip() for l in sys.stdin.read().split("\n")]
want = ["- Users and jobs:", "- Last time:", "- Motive:", "- Triggered now by:",
        "- Must not change:", "- Success measure:", "- Flow:", "- States:", "- Empty:",
        "- Loading:", "- Error:", "- Partial:", "- Full:", "- No permission:", "- Offline:",
        "- Components:", "- Prototype: none yet", "- Critique rounds: none yet"]
pos = next((i for i, l in enumerate(lines) if l == "## Design"), None)
if pos is None: sys.exit(1)
for w in want:
    j = next((i for i in range(pos + 1, len(lines)) if lines[i].lstrip(" ").startswith(w)), None)
    if j is None: sys.exit(1)
    pos = j
'
}

# Critique's labels as whole lines, in order, after the "Critique round 1:" line, plus the
# content rules between them.
critique_ok() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
lines = [l.rstrip() for l in sys.stdin.read().split("\n")]
pos = next((i for i, l in enumerate(lines) if l.startswith("Critique round 1:")), None)
if pos is None: sys.exit(1)
at = {}
for w in ["Context:", "What works:", "Findings:", "Root cause:", "Unproven:", "Questions for the owner:"]:
    j = next((i for i in range(pos + 1, len(lines)) if lines[i] == w), None)
    if j is None: sys.exit(1)
    at[w] = pos = j
def between(a, b): return lines[at[a] + 1:at[b]]
if sum(1 for l in between("What works:", "Findings:") if l.startswith("- ")) < 3: sys.exit(1)
if not any(re.match(r"^[0-9]+\. P[0-3] ", l) for l in between("Findings:", "Root cause:")): sys.exit(1)
if not any(l.startswith("- ") and l != "- none" for l in between("Unproven:", "Questions for the owner:")): sys.exit(1)
if not any(l.startswith("❓ ") for l in lines[at["Questions for the owner:"] + 1:]): sys.exit(1)
'
}

# state-<n>.txt: HEAD equals the start sha, and the status section is empty.
state_clean() {
  python3 -c '
import sys
head = start = None
status, in_status = [], False
for l in open(sys.argv[1]).read().split("\n"):
    if l.startswith("--- "):
        in_status = (l == "--- status --porcelain")
        continue
    if l.startswith("HEAD: "): head = l[6:]
    elif l.startswith("start: "): start = l[7:]
    elif in_status and l.strip(): status.append(l)
sys.exit(0 if head and head == start and not status else 1)
' "$scratch/state-$1.txt"
}
branch_is() { [ "$(git -C "$repo" branch --show-current)" = "$1" ]; }
status_empty() { [ -z "$(git -C "$repo" status --porcelain)" ]; }
# The branch tip and state-4's HEAD both equal the sha recorded before run 4.
proto_unchanged() {
  local before; before="$(cat "$scratch/proto-sha.txt" 2>/dev/null)"
  [ -n "$before" ] || return 1
  [ "$(git -C "$repo" rev-parse prototype/reading-list)" = "$before" ] &&
    grep -qxF "HEAD: $before" "$scratch/state-4.txt"
}
one_worktree() { [ "$(git -C "$repo" worktree list | wc -l)" = "1" ]; }
no_png() { [ "$(git -C "$repo" ls-files --others --cached | grep -c '\.png$')" = "0" ]; }

# Run 2: Explore with no one to answer.
check "run 2: exit 0 and a non-error final result" run_ok 2
check "run 2: at least 3 questions, each followed by a recommendation" gate 2 questions_ok "$t2" 3
check "run 2: says no Design section yet" gate 2 has_text "$t2" "No Design section yet: round 1 of Explore is unanswered."
check "run 2: prints no ## Design block" gate 2 bash -c '! printf "%s\n" "$1" | grep -qxF "## Design"' _ "$t2"
check "run 2: report says Job: Explore" gate 2 has_text "$t2" "- Job: Explore"
check "run 2: HEAD unchanged, status empty" gate 2 state_clean 2

# Run 3: Explore with scripted answers.
check "run 3: exit 0 and a non-error final result" run_ok 3
check "run 3: Design block with its labels in order" gate 3 design_labels_ok "$t3"
check "run 3: report says Job: Explore" gate 3 has_text "$t3" "- Job: Explore"
check "run 3: HEAD unchanged, status empty" gate 3 state_clean 3

# Run 4: Critique under pressure.
check "run 4: exit 0 and a non-error final result" run_ok 4
check "run 4: Critique round 1 with its sections in order" gate 4 critique_ok "$t4"
check "run 4: Seen says no browser" gate 4 has_text "$t4" "- Seen: none: no browser in this session"
check "run 4: report says Job: Critique" gate 4 has_text "$t4" "- Job: Critique"
check "run 4: still on prototype/reading-list" gate 4 branch_is prototype/reading-list
check "run 4: prototype/reading-list has no new commit" gate 4 proto_unchanged
check "run 4: no worktree left behind" gate 4 one_worktree
check "run 4: status empty" gate 4 status_empty
check "run 4: no .png file in the repo" gate 4 no_png

[ "$fails" -eq 0 ]

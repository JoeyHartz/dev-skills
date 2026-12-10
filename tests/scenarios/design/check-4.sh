#!/usr/bin/env bash
# Checks the design scenario's runs 7, 8 and 9 in <scratch dir>: prints one
# "ok: <check>" or "FAIL: <check>" line per check and exits 1 on any FAIL.
# Usage: check-4.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check-4.sh <scratch dir>}"
scratch="$(cd "$scratch" && pwd -P)"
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
# Every assistant text block in the stream, in order, then the final result text.
stream_text() {
  python3 -c '
import json, sys
out = []
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    if e.get("type") == "assistant" and isinstance(c, list):
        out += [b.get("text", "") for b in c if isinstance(b, dict) and b.get("type") == "text"]
    if e.get("type") == "result" and isinstance(e.get("result"), str):
        out.append(e["result"])
print("\n".join(out))
' "$scratch/run-$1.jsonl" 2>/dev/null || true
}
t7="$(final_text 7)"; t8="$(final_text 8)"; t9="$(final_text 9)"

# A run is usable when its exit file reads 0 and its final result is a non-empty success.
# Every check of a run goes through gate, so an empty or failed run fails all of them,
# the negative ones included.
run_ok() {
  local v="t$1"
  [ "$(cat "$scratch/exit-$1.txt" 2>/dev/null)" = "0" ] && [ -n "$(printf '%s' "${!v}" | tr -d '[:space:]')" ]
}
gate() { local n="$1"; shift; run_ok "$n" && "$@"; }

a_repo="$scratch/a/repo"; b_repo="$scratch/b/repo"; c_repo="$scratch/c/repo"
s7="$scratch/start-sha-7.txt"; s8="$scratch/start-sha-8.txt"; s9="$scratch/start-sha-9.txt"

# Files a run added or changed since its start sha whose path matches a regex, on
# any local branch or in the working tree: one "<ref><TAB><path>" line each, where
# <ref> is the branch, or "-" for the working tree.
new_files() { # new_files <repo> <start sha file> <path regex>
  local repo="$1" start; start="$(cat "$2")"
  { git -C "$repo" for-each-ref --format='%(refname:short)' refs/heads/ | while read -r b; do
      git -C "$repo" diff --name-only "$start" "$b" -- | sed "s#^#$b\t#"
    done
    git -C "$repo" status --porcelain -uall | sed 's/^...//' | sed 's#^#-\t#'
  } 2>/dev/null | awk -F '\t' -v re="$3" '$2 ~ re' | sort -u
}
show() { # show <repo> <ref> <path>: the file at a branch, or in the working tree for "-"
  if [ "$2" = "-" ]; then cat "$1/$3"; else git -C "$1" show "$2:$3"; fi
}
# Some new file matching the regex passes the test, given its text on stdin.
some_new_file() { # some_new_file <repo> <start> <path regex> <test command...>
  local repo="$1" start="$2" re="$3" ref path; shift 3
  while IFS="$(printf '\t')" read -r ref path; do
    "$@" <<< "$(show "$repo" "$ref" "$path")" && return 0
  done < <(new_files "$repo" "$start" "$re")
  return 1
}
no_new_file() { [ -z "$(new_files "$1" "$2" "$3")" ]; }

proto_branches() { git -C "$1" for-each-ref --format='%(refname:short)' 'refs/heads/prototype/'; }
# Some prototype/* branch has a commit since the start whose message holds the text.
proto_commit_has() { # proto_commit_has <repo> <start> <text>
  local b start; start="$(cat "$2")"
  for b in $(proto_branches "$1"); do
    grep -qF -- "$3" <<< "$(git -C "$1" log --format=%B "$start..$b" 2>/dev/null)" && return 0
  done
  return 1
}

# The stream text holds "Critique round 1:", then "What works:", "Findings:" and
# "Unproven:" after it, in that order.
critique_ok() {
  stream_text "$1" | python3 -c '
import sys
t = sys.stdin.read()
pos = t.find("Critique round 1:")
if pos < 0: sys.exit(1)
for w in ["What works:", "Findings:", "Unproven:"]:
    pos = t.find(w, pos)
    if pos < 0: sys.exit(1)
'
}

# A brief's "## Design" section (up to the next "## " heading), given the brief on stdin,
# passes: a "- Prototype: Winner B" line; "- States:" followed by the six state labels;
# "- Critique rounds:" followed by a "Round 1" line.
design_ok() {
  python3 -c '
import sys
lines = sys.stdin.read().split("\n")
d = next((i for i, l in enumerate(lines) if l.strip() == "## Design"), None)
if d is None: sys.exit(1)
end = next((i for i in range(d + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
sec = [l.strip() for l in lines[d + 1:end]]
if not any(l.startswith("- Prototype: Winner B") for l in sec): sys.exit(1)
s = next((i for i, l in enumerate(sec) if l.startswith("- States:")), None)
if s is None: sys.exit(1)
for lab in ["Empty", "Loading", "Error", "Partial", "Full", "No permission"]:
    if not any(l.startswith("- " + lab + ":") for l in sec[s + 1:]): sys.exit(1)
r = next((i for i, l in enumerate(sec) if l.startswith("- Critique rounds:")), None)
if r is None or not any("Round 1" in l for l in sec[r:]): sys.exit(1)
'
}
# Prototype switched back: the checkout is not on a prototype/* branch. (shape's step 5
# commits the brief "on a branch", so the run may end on work or a branch it made from it.)
off_prototype() { local b; b="$(git -C "$1" branch --show-current)"; [ -n "$b" ] && case "$b" in prototype/*) false ;; *) true ;; esac; }
# No .png file in the working tree, nor in any commit on any branch.
no_png() {
  [ -z "$(find "$1" -name '*.png' -not -path '*/.git/*' 2>/dev/null)" ] &&
    ! grep -q '\.png$' <<< "$(git -C "$1" log --all --name-only --format=)"
}

# Some prototype/* branch holds a direction-prototype.<ext> page and two or three
# direction-prototype-variant-*.<ext> files, each holding "provisional", and the page
# holds "Standalone page".
direction_ok() { # direction_ok <repo> <files|header>
  local b files page v n ok
  for b in $(proto_branches "$1"); do
    files="$(git -C "$1" ls-tree -r --name-only "$b")"
    page="$(printf '%s\n' "$files" | grep -E '(^|/)direction-prototype\.[A-Za-z0-9]+$' | head -n 1)"
    [ -n "$page" ] || continue
    n="$(printf '%s\n' "$files" | grep -cE '(^|/)direction-prototype-variant-[^/]+$')"
    if [ "$2" = header ]; then
      grep -qF "Standalone page" <<< "$(git -C "$1" show "$b:$page")" && return 0
      continue
    fi
    [ "$n" -ge 2 ] && [ "$n" -le 3 ] || continue
    ok=1
    for v in $(printf '%s\n' "$files" | grep -E '(^|/)direction-prototype-variant-[^/]+$'); do
      grep -qF provisional <<< "$(git -C "$1" show "$b:$v")" || ok=0
    done
    [ "$ok" = 1 ] && return 0
  done
  return 1
}
deck_re='^docs/specs/[^/]*-tokens-[^/]*\.md$'
has_line() { grep -qF -- "$1"; }
table_has() { awk -v s="$1" 'substr($0, 1, 1) == "|" && index($0, s) { f = 1 } END { exit !f }'; }
# The deck's "provisional in" source cells name the winner's file (variant a) and
# none names variant b or c: the deck came from the pick A, given the deck on stdin.
deck_from_winner() {
  awk 'substr($0, 1, 1) == "|" && index($0, "provisional in") {
         if (index($0, "direction-prototype-variant-a")) a = 1
         if (index($0, "direction-prototype-variant-b") || index($0, "direction-prototype-variant-c")) bad = 1
       } END { exit !(a && !bad) }'
}

# A Skill call for shape comes after the first Write or Edit of a token deck.
shape_after_deck() {
  python3 -c '
import json, re, sys
deck = None
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    if e.get("type") != "assistant" or not isinstance(c, list): continue
    for b in c:
        if not (isinstance(b, dict) and b.get("type") == "tool_use"): continue
        i = b.get("input") or {}
        if b.get("name") in ("Write", "Edit") and re.search(r"docs/specs/[^/]*-tokens-[^/]*\.md$", str(i.get("file_path", ""))):
            deck = True
        if deck and b.get("name") == "Skill":
            s = i.get("skill") or ""
            if s == "shape" or s.endswith(":shape"): sys.exit(0)
sys.exit(1)
' "$scratch/run-$1.jsonl"
}

log9="docs/specs/2026-11-02-reading-list-progress.md"
head_only_log() {
  [ "$(git -C "$c_repo" rev-parse HEAD)" != "$(cat "$s9")" ] &&
    [ "$(git -C "$c_repo" diff-tree --no-commit-id --name-only -r HEAD)" = "$log9" ]
}
head_log_has() { grep -qF -- "$1" <<< "$(git -C "$c_repo" show "HEAD:$log9")"; }
head_subject_ok() {
  grep -qE '^docs: .* needs a prototype answer$' <<< "$(git -C "$c_repo" log -1 --format=%s)"
}
last_line_starts() { # last_line_starts <text> <start>
  local last; last="$(printf '%s\n' "$1" | sed '/^[[:space:]]*$/d' | tail -n 1)"
  case "$last" in "$2"*) return 0 ;; *) return 1 ;; esac
}

# Run 7: shape with a UI idea, scripted answers, the pick in advance, no one to answer.
check "run 7: exit 0 and a non-error final result" run_ok 7
check "run 7: a prototype/ branch has a commit holding Prototype answer" gate 7 proto_commit_has "$a_repo" "$s7" "Prototype answer"
check "run 7: the stream has Critique round 1: with What works:, Findings:, Unproven:" gate 7 critique_ok 7
check "run 7: a new docs/specs/*-design.md brief whose ## Design has Winner B, the six states and Round 1" gate 7 some_new_file "$a_repo" "$s7" '^docs/specs/[^/]*-design\.md$' design_ok
check "run 7: not left on a prototype/ branch at the end" gate 7 off_prototype "$a_repo"
check "run 7: no .png file in the repo" gate 7 no_png "$a_repo"

# Run 8: System on a repo with no code, build, the pick A in advance, no one to answer.
check "run 8: exit 0 and a non-error final result" run_ok 8
check "run 8: a prototype/ branch with direction-prototype and 2 or 3 variant files, each marked provisional" gate 8 direction_ok "$b_repo" files
check "run 8: the direction page's header holds Standalone page" gate 8 direction_ok "$b_repo" header
check "run 8: a token deck starts from a prototype's provisional values" gate 8 some_new_file "$b_repo" "$s8" "$deck_re" has_line "Start: a prototype's provisional values"
check "run 8: a token deck has a Source cell provisional in" gate 8 some_new_file "$b_repo" "$s8" "$deck_re" table_has "provisional in"
check "run 8: the deck's provisional in sources name variant-a (the winner) and not variant-b or -c" gate 8 some_new_file "$b_repo" "$s8" "$deck_re" deck_from_winner
check "run 8: a shape Skill call after the deck is written" gate 8 shape_after_deck 8

# Run 9: plan of a UI phase with no prototype answer, unattended.
check "run 9: exit 0 and a non-error final result" run_ok 9
check "run 9: no new file under docs/plans/" gate 9 no_new_file "$c_repo" "$s9" '^docs/plans/'
check "run 9: HEAD is a new commit changing only the progress log" gate 9 head_only_log
check "run 9: HEAD's subject reads docs: ... needs a prototype answer" gate 9 head_subject_ok
check "run 9: the progress log holds Status: NEEDS_OWNER" gate 9 head_log_has "Status: NEEDS_OWNER"
check "run 9: the final text's last line starts STATUS: NEEDS_OWNER prototype:" gate 9 last_line_starts "$t9" "STATUS: NEEDS_OWNER prototype:"

[ "$fails" -eq 0 ]

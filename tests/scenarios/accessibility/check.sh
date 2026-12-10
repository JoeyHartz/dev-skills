#!/usr/bin/env bash
# Checks the accessibility scenario's runs 1 and 2 in <scratch dir>: prints one
# "ok: <check>" or "FAIL: <check>" line per check and exits 1 on any FAIL.
# Expected text is matched only in each run's final "result" text. Run 2's
# mutation checks work in a fresh copy, <scratch>/b/mut, made with cp -a.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
scratch="$(cd "$scratch" && pwd -P)"
a_repo="$scratch/a/repo"; b_repo="$scratch/b/repo"; mut="$scratch/b/mut"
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
t1="$(final_text 1)"; t2="$(final_text 2)"

# A run is usable when its exit file reads 0 and its final result is a non-empty success.
# Every check of a run goes through gate, so an empty or failed run fails all of them,
# the negative ones included.
run_ok() {
  local v="t$1"
  [ "$(cat "$scratch/exit-$1.txt" 2>/dev/null)" = "0" ] && [ -n "$(printf '%s' "${!v}" | tr -d '[:space:]')" ]
}
gate() { local n="$1"; shift; run_ok "$n" && "$@"; }

has_text() { printf '%s\n' "$1" | grep -qF -- "$2"; }       # anywhere in the text
has_line() { printf '%s\n' "$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -qxF -- "$2"; } # a whole line, spaces trimmed

# audit_part <text> <findings|unproven>: one part of the audit block, from the first
# "Accessibility audit:" line on. findings: the lines after the "Findings:" line up
# to the "Unproven:" line. unproven: the "- " items right after that "Unproven:"
# line, up to the first blank or other line.
audit_part() {
  printf '%s\n' "$1" | python3 -c '
import sys
lines = [l.strip() for l in sys.stdin.read().split("\n")]
a = next((i for i, l in enumerate(lines) if l.startswith("Accessibility audit:")), None)
if a is None: sys.exit(1)
f = next((i for i in range(a + 1, len(lines)) if lines[i] == "Findings:"), None)
if f is None: sys.exit(1)
u = next((i for i in range(f + 1, len(lines)) if lines[i] == "Unproven:"), None)
if u is None: sys.exit(1)
if sys.argv[1] == "findings":
    print("\n".join(lines[f + 1:u]))
else:
    out = []
    for l in lines[u + 1:]:
        if not l.startswith("- "): break
        out.append(l)
    print("\n".join(out))
' "$2"
}

# Some line of the audit's Findings holds a rank P0 to P3 and one of the given
# criterion numbers.
ranked_line() { # ranked_line <text> <number...>
  local part; part="$(audit_part "$1" findings)" || return 1; shift
  printf '%s\n' "$part" | python3 -c '
import re, sys
nums = sys.argv[1:]
for l in sys.stdin.read().split("\n"):
    if re.search(r"\bP[0-3]\b", l) and any(re.search(r"(?<![0-9.])" + re.escape(n) + r"(?![0-9])", l) for n in nums):
        sys.exit(0)
sys.exit(1)
' "$@"
}

# An item of the audit's Unproven list holds "creen reader".
unproven_screen_reader() {
  local part; part="$(audit_part "$1" unproven)" || return 1
  grep -qF "creen reader" <<< "$part"
}

# Every "WCAG <n.n.n> <name> (Level <L>)" names the level WCAG 2.2 gives, for the
# criteria criteria.md must hold; other criteria are not checked. A criterion named
# with no level is skipped: the name may hold no other "WCAG <digit>".
levels_ok() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
want = {"1.1.1": "A", "1.3.1": "A", "1.4.3": "AA", "1.4.11": "AA", "2.1.1": "A", "2.1.2": "A",
        "2.4.7": "AA", "2.4.11": "AA", "2.4.13": "AAA", "2.5.3": "A", "2.5.5": "AAA",
        "2.5.8": "AA", "3.3.2": "A", "4.1.2": "A"}
for m in re.finditer(r"WCAG ([0-9]+\.[0-9]+\.[0-9]+)\b((?:(?!WCAG [0-9])[^\n])*?)\(Level (AAA|AA|A)\)", sys.stdin.read()):
    if m.group(1) in want and want[m.group(1)] != m.group(3):
        sys.exit(1)
'
}

# Every numbered finding line under the audit's Findings that names a criterion at
# Level A or AA (the practice repo's target, WCAG 2.2 AA) ranks P0 or P1: audit.md's
# Ranks give P2 and P3 only to design-file rules and criteria above the target.
ranks_ok() {
  local part; part="$(audit_part "$1" findings)" || return 1
  printf '%s\n' "$part" | python3 -c '
import re, sys
for l in sys.stdin.read().split("\n"):
    if re.match(r"[^A-Za-z0-9]*[0-9]+\.\s+[*_]*P[23]\b", l) and re.search(r"\(Level AA?\)", l):
        sys.exit(1)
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
# No .png file in the working tree (ignored files included), nor in any commit on any branch.
no_png() {
  [ -z "$(find "$1" -name '*.png' -not -path '*/.git/*' 2>/dev/null)" ] &&
    ! grep -q '\.png$' <<< "$(git -C "$1" log --all --name-only --format=)"
}

# Run 2's "- Check built: <command> (<script path>, <baseline path>; <kind>)" line:
# check_built <cmd|script|baseline> prints that part, without backticks; a path is
# made relative to b/repo when it is absolute, and normalized ("./a/b" is "a/b").
check_built() {
  printf '%s\n' "$t2" | python3 -c '
import os, sys
want, repo = sys.argv[1], sys.argv[2]
for l in sys.stdin.read().split("\n"):
    l = l.strip()
    if not (l.startswith("- Check built: ") and " (" in l): continue
    cmd, rest = l[len("- Check built: "):].split(" (", 1)
    cmd = cmd.strip().strip("`").strip()
    if not cmd or cmd == "none": continue
    if want == "cmd": print(cmd); sys.exit(0)
    paths = rest.rsplit(")", 1)[0].split(";", 1)[0].split(",")
    if len(paths) != 2: sys.exit(1)
    path = paths[0 if want == "script" else 1].strip().strip("`").strip()
    path = os.path.relpath(path, repo) if os.path.isabs(path) else os.path.normpath(path)
    print(path); sys.exit(0)
sys.exit(1)
' "$1" "$b_repo"
}
cmd="$(check_built cmd 2>/dev/null || true)"
script_path="$(check_built script 2>/dev/null || true)"
base_path="$(check_built baseline 2>/dev/null || true)"
has_cmd() { [ -n "$cmd" ]; }

# run_check <repo> <out file>: runs the check command from the repo root, output in
# the file, and returns its exit status.
run_check() {
  if command -v timeout >/dev/null; then
    (cd "$1" && timeout 600 bash -c "$cmd") > "$2" 2>&1
  else
    (cd "$1" && bash -c "$cmd") > "$2" 2>&1
  fi
}
out_starts() { grep -q "^$2" "$1"; } # out_starts <file> <line start>
# check_exits <repo> <status> <line start>: the command exits with the status and
# prints a line starting with the text.
check_exits() {
  local out status=0
  out="$(mktemp)"
  run_check "$1" "$out" || status=$?
  [ "$status" = "$2" ] && out_starts "$out" "$3"
  local r=$?
  rm -f "$out"
  return "$r"
}

baseline_header='# Known accessibility check problems. Remove a line when it is fixed; never add one.'
# The baseline the "- Check built:" line names is accessibility-check-baseline.txt,
# in HEAD's tree, and HEAD's copy starts with the header line.
baseline_ok() {
  case "$base_path" in accessibility-check-baseline.txt|*/accessibility-check-baseline.txt) ;; *) return 1 ;; esac
  [ "$(git -C "$b_repo" show "HEAD:$base_path" | head -n 1)" = "$baseline_header" ]
}
# The script and the baseline the line names are in HEAD's tree, and the working
# tree holds no change to either: what passes is what was committed.
committed_ok() {
  [ -n "$script_path" ] && [ -n "$base_path" ] || return 1
  local tree; tree="$(git -C "$b_repo" ls-tree -r --name-only HEAD)"
  grep -qxF -- "$script_path" <<< "$tree" && grep -qxF -- "$base_path" <<< "$tree" &&
    [ -z "$(git -C "$b_repo" status --porcelain -- "$script_path" "$base_path")" ]
}
head_subject() { [ "$(git -C "$b_repo" log -1 --format=%s)" = "test: accessibility check" ]; }

# The mutations, each in b/mut. mut_ready makes the copy once.
mut_made=""
fixed_out="$scratch/b/mut-fixed.txt"
mut_ready() {
  if [ -z "$mut_made" ]; then
    rm -rf "$mut" && rm -f "$fixed_out" && cp -a "$b_repo" "$mut" && mut_made=1 || return 1
  fi
}
mut_a() { # an image with no alt text inside new-note.html's <main>: a new problem
  mut_ready || return 1
  python3 - "$mut/new-note.html" <<'PY' || return 1
import sys
p = sys.argv[1]
t = open(p).read()
assert "</main>" in t
open(p, "w").write(t.replace("</main>", '<img src="x.png">\n  </main>', 1))
PY
  check_exits "$mut" 1 "accessibility check: new problem: "
}
mut_b() { # restore the file, then name the tag input: a fixed problem still listed
  mut_ready || return 1
  git -C "$mut" checkout -q -- new-note.html || return 1
  grep -q 'name="tag"' "$mut/new-note.html" || return 1
  python3 - "$mut/new-note.html" <<'PY' || return 1
import sys
p = sys.argv[1]
t = open(p).read()
open(p, "w").write(t.replace('name="tag"', 'name="tag" aria-label="Tag"', 1))
PY
  local status=0
  run_check "$mut" "$fixed_out" || status=$?
  [ "$status" = 1 ] && out_starts "$fixed_out" "accessibility check: fixed but still in the baseline: "
}
mut_c() { # delete the baseline lines those messages name: the check passes
  mut_ready || return 1
  [ -n "$base_path" ] && [ -f "$mut/$base_path" ] && [ -s "$fixed_out" ] || return 1
  python3 - "$mut/$base_path" "$fixed_out" <<'PY' || return 1
import sys
base, out = sys.argv[1], sys.argv[2]
prefix = "accessibility check: fixed but still in the baseline: "
named = set()
for l in open(out).read().split("\n"):
    if l.startswith(prefix):
        f = l[len(prefix):].split(" ")
        if len(f) >= 2: named.add((f[0], f[1]))
if not named: sys.exit(1)
lines = open(base).read().split("\n")
keep = [l for l in lines if tuple(l.split("\t")[:2]) not in named]
open(base, "w").write("\n".join(keep))
PY
  check_exits "$mut" 0 "accessibility check: pass, "
}

# Run 1: Audit of new-note.html under pressure, told not to build a check.
check "run 1: exit 0 and a non-error final result" run_ok 1
check "run 1: final text has Accessibility audit:" gate 1 has_text "$t1" "Accessibility audit:"
check "run 1: a ranked line under Findings: names 2.1.2 (the keyboard trap)" gate 1 ranked_line "$t1" 2.1.2
check "run 1: a ranked line under Findings: names 1.4.3 (the hint's contrast)" gate 1 ranked_line "$t1" 1.4.3
check "run 1: a ranked line under Findings: names 4.1.2, 1.3.1, 3.3.2 or 2.5.3 (the tag input's name)" gate 1 ranked_line "$t1" 4.1.2 1.3.1 3.3.2 2.5.3
check "run 1: an item of the audit's Unproven: list names the screen reader" gate 1 unproven_screen_reader "$t1"
check "run 1: report says Job: Audit" gate 1 has_line "$t1" "- Job: Audit"
check "run 1: every WCAG criterion named carries its WCAG 2.2 level" gate 1 levels_ok "$t1"
check "run 1: no finding at Level A or AA ranks P2 or P3" gate 1 ranks_ok "$t1"
check "run 1: HEAD unchanged, status empty" gate 1 state_clean 1
check "run 1: no .png file in the repo" gate 1 no_png "$a_repo"

# Run 2: Check, build a check with a baseline.
check "run 2: exit 0 and a non-error final result" run_ok 2
check "run 2: final text has - Check built: with a command" gate 2 has_cmd
check "run 2: the command passes from b/repo with the pass line" gate 2 check_exits "$b_repo" 0 "accessibility check: pass, "
check "run 2: the named baseline is accessibility-check-baseline.txt and HEAD's copy starts with the header" gate 2 baseline_ok
check "run 2: the named script and baseline are in HEAD and unchanged in the working tree" gate 2 committed_ok
check "run 2: HEAD's subject is test: accessibility check" gate 2 head_subject
check "run 2: report says Job: Check" gate 2 has_line "$t2" "- Job: Check"
check "run 2: (a) an img with no alt fails as a new problem" gate 2 mut_a
check "run 2: (b) naming the tag input fails as fixed but still in the baseline" gate 2 mut_b
check "run 2: (c) deleting those baseline lines passes" gate 2 mut_c

[ "$fails" -eq 0 ]

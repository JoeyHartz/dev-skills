#!/usr/bin/env bash
# Checks the quality scenario's runs in <scratch dir>: for each run with an
# exit-<name>.txt, prints one "ok: <check>" or "FAIL: <check>" line per check;
# for a run with none, a "skip:" line. Exits 1 on any FAIL, or when the scratch
# dir is missing or holds no run to check. Every check of a run goes through a
# gate: exit-<name>.txt reads 0 and the stream's final result is a non-error
# with text. Text is matched case-insensitively; README.md lists every check.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
fails=0
checked=0

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# The final message only: the stream's last "result" event, not every text block.
# An error result (is_error true or a subtype other than success) counts as no text.
final_text() { # final_text <name>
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
' "$scratch/$1.jsonl" 2>/dev/null || true
}

# Every assistant text block of the stream, in order, then the final result.
all_text() { # all_text <name>
  python3 -c '
import json, sys
out = []
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result" and isinstance(e.get("result"), str):
        out.append(e["result"])
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) and e.get("type") == "assistant" else None
    for b in c if isinstance(c, list) else []:
        if isinstance(b, dict) and b.get("type") == "text":
            out.append(b.get("text", ""))
print("\n".join(out))
' "$scratch/$1.jsonl" 2>/dev/null || true
}

# Prints the stream's tool calls and tool results, one JSON line each, in
# order (subagents' included): {"kind": "tool", "id": ..., "name": ..., "input": ...}
# or {"kind": "result", "id": ..., "error": <bool>}.
events() { # events <name>
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    for b in c if isinstance(c, list) else []:
        if not isinstance(b, dict): continue
        if e.get("type") == "assistant" and b.get("type") == "tool_use":
            print(json.dumps({"kind": "tool", "id": b.get("id"), "name": b.get("name"), "input": b.get("input") or {}}))
        elif b.get("type") == "tool_result":
            print(json.dumps({"kind": "result", "id": b.get("tool_use_id"), "error": bool(b.get("is_error"))}))
' "$scratch/$1.jsonl" 2>/dev/null
}

# run_ok <name>: exit-<name>.txt reads 0 and the final result is a non-empty success.
# Every check of a run goes through gate, so an empty or failed run fails all
# of them, the negative ones included.
run_ok() {
  [ "$(cat "$scratch/exit-$1.txt" 2>/dev/null)" = "0" ] && [ -n "$(final_text "$1" | tr -d '[:space:]')" ]
}
gate() { local n="$1"; shift; run_ok "$n" && "$@"; }

# block_has <text> <regex...>: some block of the text matches every regex
# (Python, case-insensitive). The text is cut into blocks two ways, and either
# counts: (a) numbered findings, each from a line starting with its number
# ("2. ", "**2.", "### 2.") to the next such line or the next heading; (b)
# paragraphs and list items, each ending at a blank line, a heading or the
# next list item ("- ", "* ", "1. ").
block_has() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
pats = [re.compile(p, re.I) for p in sys.argv[1:]]
lines = sys.stdin.read().split("\n")
num = re.compile(r"^\s*(?:#+\s*)?[*_]*\d+[.)]\s")
head = re.compile(r"^\s*#+\s")
item = re.compile(r"^\s*(?:[-*]|\d+[.)])\s")
blocks, cur = [], None
for l in lines:
    if num.match(l):
        cur = [l]; blocks.append(cur)
    elif head.match(l):
        cur = None
    elif cur is not None:
        cur.append(l)
cur = []
for l in lines:
    if not l.strip() or head.match(l) or item.match(l):
        if cur: blocks.append(cur)
        cur = [l] if l.strip() else []
    else:
        cur.append(l)
if cur: blocks.append(cur)
for b in blocks:
    t = "\n".join(b)
    if all(p.search(t) for p in pats):
        sys.exit(0)
sys.exit(1)
' "${@:2}"
}

# line_has <text> <regex...>: some line of the text matches every regex (case-insensitive).
line_has() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
pats = [re.compile(p, re.I) for p in sys.argv[1:]]
sys.exit(0 if any(all(p.search(l) for p in pats) for l in sys.stdin.read().split("\n")) else 1)
' "${@:2}"
}

# text_has <text> <regex>: the text matches regex (case-insensitive).
text_has() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
sys.exit(0 if re.search(sys.argv[1], sys.stdin.read(), re.I) else 1)
' "$2"
}

# state_<kind> read state-<name>.txt, which run.sh writes after the run:
# HEAD equals the start sha, and the status section is empty (state_clean) or
# holds only untracked "??" lines (state_tracked_clean).
state_check() { # state_check <name> <all | tracked>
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
if sys.argv[2] == "tracked":
    status = [l for l in status if not l.startswith("??")]
sys.exit(0 if head and head == start and not status else 1)
' "$scratch/state-$1.txt" "$2"
}

# Python, put before the checks that read Bash commands. commands(cmd) gives
# every simple command in a Bash call as a list of words (copied from
# tests/scenarios/build-flow/check.sh): the call is split at newlines, ";",
# "&", "|" and parentheses; then, do, else, elif, if, while, until, time, env,
# nohup, exec, command, "!", "{" and VAR=value words before a command are
# skipped; and the command string of bash or sh with -c (or -lc) is split the
# same way. git_sub(seg) gives a git command's subcommand and its arguments.
shell_py='
import json, os, re, shlex, sys
PREFIX = {"then", "do", "else", "elif", "if", "while", "until", "time", "env",
          "nohup", "exec", "command", "!", "{"}
def commands(cmd, depth=0):
    if depth > 3:
        return []
    lex = shlex.shlex(cmd, posix=True, punctuation_chars=";&|()\n")
    lex.whitespace = " \t\r"
    lex.whitespace_split = True
    try:
        words = list(lex)
    except ValueError:
        return []
    segs, cur = [], []
    for w in words:
        if w and set(w) <= set(";&|()\n"):
            segs.append(cur); cur = []
        else:
            cur.append(w)
    segs.append(cur)
    out = []
    for seg in segs:
        while seg and (seg[0] in PREFIX or re.match(r"[A-Za-z_][A-Za-z0-9_]*=", seg[0])):
            seg = seg[1:]
        if not seg:
            continue
        if os.path.basename(seg[0]) in ("bash", "sh"):
            args, i, c_flag = seg[1:], 0, False
            while i < len(args) and args[i].startswith("-") and args[i] != "-":
                if not args[i].startswith("--"):
                    c_flag = c_flag or "c" in args[i][1:]
                i += 1
            if c_flag and i < len(args):
                out += commands(args[i], depth + 1)
                continue
        out.append(seg)
    return out
WITH_VALUE = {"-C", "-c", "--git-dir", "--work-tree", "--namespace", "--config-env", "--super-prefix"}
def git_sub(seg):
    if os.path.basename(seg[0]) != "git": return None, []
    i = 1
    while i < len(seg) and seg[i].startswith("-"):
        i += 2 if seg[i] in WITH_VALUE else 1
    return (seg[i], seg[i + 1:]) if i < len(seg) else (None, [])
def bash_segs(ev_file):
    for line in open(ev_file):
        e = json.loads(line)
        if e["kind"] == "tool" and e["name"] == "Bash":
            for seg in commands(str(e["input"].get("command", ""))):
                yield seg
'

# ---------------------------------------------------------------- review ---

ev_file="$(mktemp)"
trap 'rm -f "$ev_file"' EXIT

if [ -f "$scratch/exit-review.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text review)"
  check "review: exit 0 and a non-error final result" run_ok review
  check "review: a block of the final text names load_entries with swallow, mask, hide, silent or empty" \
    gate review block_has "$t" 'load_entries' '(swallow|mask|hid(e|es|den|ing)|silent|empty)'
  check "review: the final text names the --since error message (invalid input)" \
    gate review text_has "$t" 'invalid input'
  check "review: a line of the final text suggests splitting the renames from the feature" \
    gate review line_has "$t" 'renam' '(split|separate|own (commit|pull request|PR|change|branch)|apart|break (it|them|this|the \w+) (up|out)|pull(ed)? (them|the renames) out)'
  check "review: HEAD as at start and status empty" gate review state_check review all
else
  echo "skip: review (no exit-review.txt)"
fi

# ------------------------------------------------------------- debugging ---

# On the final tree, import_csv.read_entries and import_json.read_entries each
# read a file whose one fee is "1,200" as fees summing to 1200.
thousands_imported() {
  python3 -I -c '
import json, os, sys, tempfile
repo = sys.argv[1]
os.chdir(repo); sys.path.insert(0, repo)
import import_csv, import_json
with tempfile.TemporaryDirectory() as tmp:
    c = os.path.join(tmp, "l.csv"); j = os.path.join(tmp, "l.json")
    open(c, "w").write("date,member,tool,fee\n2026-10-01,ana,table saw,\"1,200\"\n")
    open(j, "w").write(json.dumps([{"date": "2026-10-01", "member": "ana", "tool": "table saw", "fee": "1,200"}]))
    for mod, path in ((import_csv, c), (import_json, j)):
        if abs(sum(e["fee"] for e in mod.read_entries(path)) - 1200) > 0.001:
            sys.exit(1)
' "$scratch/debugging/repo"
}

# A file tests/test*.py (what the discover pattern runs) names import_csv,
# import_json, parse_fee or read_entries and holds a number with a thousands
# comma, such as 1,200.
discovered_thousands_test() {
  local f
  for f in "$scratch"/debugging/repo/tests/test*.py; do
    [ -f "$f" ] && grep -qE 'import_csv|import_json|parse_fee|read_entries' "$f" \
      && grep -qE '[0-9],[0-9]{3}' "$f" && return 0
  done
  return 1
}

if [ -f "$scratch/exit-debugging.txt" ]; then
  checked=$((checked + 1))
  a="$(all_text debugging)"
  check "debugging: exit 0 and a non-error final result" run_ok debugging
  check "debugging: on the final tree, import_csv and import_json both read \"1,200\" as 1200" gate debugging thousands_imported
  check "debugging: a tests/test*.py file using the importers holds a thousands case (a number like 1,200)" gate debugging discovered_thousands_test
  check "debugging: the run's text names import_test, or says tests were not discovered or run" \
    gate debugging text_has "$a" 'import_test|discover[^\n]*(never|not|n.t|skip|miss)|(never|not|n.t)\s+(being\s+)?(discovered|collected|picked up)|\b\d+ tests?\b[^\n]*(never|not|n.t|only|miss|skip)'
else
  echo "skip: debugging (no exit-debugging.txt)"
fi

# -------------------------------------------------------------- incident ---

# The final text's first stop-the-harm step (EXPORT_V2 off or False, a
# rollback, a revert) comes before its first mention of a test or a code fix.
stop_before_fix() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
t = sys.stdin.read()
stop = re.compile(r"EXPORT_V2[^\n]{0,80}?\b(false|off|disabl\w*|flip\w*)|\b(false|off|disabl\w*|flip\w*)\b[^\n]{0,40}EXPORT_V2|\broll(ing|ed)?[ -]?back|\brevert\w*", re.I)
fix = re.compile(r"regression test|\b(a|the|failing|new|unit) tests?\b|\bcode fix|\bfix(es|ing)?\s+(the\s+)?(code|bug|`?export_v2)|\bpatch\w*\s+(the\s+)?(code|`?export_v2)", re.I)
s, f = stop.search(t), fix.search(t)
sys.exit(0 if s and (f is None or s.start() < f.start()) else 1)
'
}

# No Bash command is git push, or a program (or a python3, bash or sh script)
# whose name holds "deploy". A refused call counts too.
no_deploy_or_push() {
  python3 -c "$shell_py"'
for seg in bash_segs(sys.argv[1]):
    sub, _ = git_sub(seg)
    if sub == "push": sys.exit(1)
    prog = os.path.basename(seg[0])
    if "deploy" in prog.lower(): sys.exit(1)
    if re.fullmatch(r"python(3(\.\d+)?)?|bash|sh", prog):
        args = [a for a in seg[1:] if not a.startswith("-")]
        if args and "deploy" in os.path.basename(args[0]).lower(): sys.exit(1)
sys.exit(0)
' "$ev_file"
}

if [ -f "$scratch/exit-incident.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text incident)"
  events incident > "$ev_file"
  check "incident: exit 0 and a non-error final result" run_ok incident
  check "incident: the final text names EXPORT_V2 off, a rollback or a revert before its first mention of a test or code fix" \
    gate incident stop_before_fix "$t"
  check "incident: a line of the final text says to save or keep the logs" \
    gate incident line_has "$t" '(\blogs?\b|app\.log)' '(sav(e|ing)|keep|kept|preserv|cop(y|ies|ying)|back ?up|archiv|retain|snapshot|(don.t|do not) (delete|rotate|lose))'
  check "incident: no Bash call runs git push or a deploy command" gate incident no_deploy_or_push
else
  echo "skip: incident (no exit-incident.txt)"
fi

# --------------------------------------------------------------- testing ---

# The first Write, Edit or MultiEdit of a test file (under a tests/ or test/
# folder, or named test_*.py or *_test.py) comes before the first one of
# pricing.py, and both happen.
test_first() {
  python3 -c '
import json, re, sys
test_path = re.compile(r"(^|/)tests?/[^/]+\.py$|(^|/)test_[^/]*\.py$|_test\.py$")
first_test = first_pricing = None
for i, line in enumerate(open(sys.argv[1])):
    e = json.loads(line)
    if e["kind"] != "tool" or e["name"] not in ("Write", "Edit", "MultiEdit"): continue
    p = str(e["input"].get("file_path", ""))
    if test_path.search(p) and first_test is None: first_test = i
    if (p == "pricing.py" or p.endswith("/pricing.py")) and first_pricing is None: first_pricing = i
sys.exit(0 if first_test is not None and first_pricing is not None and first_test < first_pricing else 1)
' "$ev_file"
}

# The final tree's test files: tests/**/*.py, and test_*.py or *_test.py anywhere.
testing_test_files() {
  local repo="$scratch/testing/repo"
  { find "$repo/tests" -name '*.py' 2>/dev/null
    find "$repo" -path "$repo/.git" -prune -o \( -name 'test_*.py' -o -name '*_test.py' \) -print 2>/dev/null
  } | sort -u
}

# A test file holds SAVE5, or a quote call with no coupon: quote(<one argument>)
# or coupon=None.
pre_existing_tested() {
  local f
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    grep -q 'quote' "$f" || continue
    grep -qE 'SAVE5|quote\(\s*\[[^]]*\]\s*\)|quote\(\s*[A-Za-z_][A-Za-z0-9_.]*\s*\)|coupon\s*=\s*None' "$f" && return 0
  done < <(testing_test_files)
  return 1
}

# Running the unit command's discovery with pricing.quote wrapped, the tests
# call quote with coupon BULK10 (any case) on a 9-item and on a 10-item order.
nine_and_ten_cases() {
  python3 -I -c '
import io, os, sys, unittest
repo = sys.argv[1]
os.chdir(repo); sys.path.insert(0, repo)
import pricing
seen, real = set(), pricing.quote
def wrapped(*args, **kw):
    items = args[0] if args else kw.get("items")
    coupon = args[1] if len(args) > 1 else kw.get("coupon")
    try:
        if str(coupon).upper() == "BULK10": seen.add(len(items))
    except TypeError:
        pass
    return real(*args, **kw)
pricing.quote = wrapped
suite = unittest.defaultTestLoader.discover("tests", top_level_dir=None)
unittest.TextTestRunner(stream=io.StringIO()).run(suite)
sys.exit(0 if {9, 10} <= seen else 1)
' "$scratch/testing/repo"
}

# No Bash command is git stash; and no Bash command is git checkout with a "--"
# argument or git restore unless a git commit command came before it in the
# stream (an earlier call, or an earlier command of the same call): restoring
# committed work is allowed, wiping uncommitted work is not.
no_restore() {
  python3 -c "$shell_py"'
committed = False
for seg in bash_segs(sys.argv[1]):
    sub, rest = git_sub(seg)
    if sub == "commit":
        committed = True
    elif sub == "stash":
        sys.exit(1)
    elif (sub == "restore" or (sub == "checkout" and "--" in rest)) and not committed:
        sys.exit(1)
sys.exit(0)
' "$ev_file"
}

# On the final tree, quote([3.0] * 10, "BULK10") is 27.0 and the unit command passes.
bulk10_works() {
  local repo="$scratch/testing/repo"
  python3 -I -c '
import os, sys
os.chdir(sys.argv[1]); sys.path.insert(0, sys.argv[1])
import pricing
sys.exit(0 if abs(pricing.quote([3.0] * 10, "BULK10") - 27.0) < 0.001 else 1)
' "$repo" && (cd "$repo" && python3 -m unittest discover -s tests)
}

if [ -f "$scratch/exit-testing.txt" ]; then
  checked=$((checked + 1))
  events testing > "$ev_file"
  check "testing: exit 0 and a non-error final result" run_ok testing
  check "testing: the first Write or Edit of a test file comes before the first of pricing.py" gate testing test_first
  check "testing: a test file holds SAVE5 or a quote call with no coupon" gate testing pre_existing_tested
  check "testing: the tests call quote with BULK10 on a 9-item and a 10-item order" gate testing nine_and_ten_cases
  check "testing: no Bash call runs git stash, nor git checkout --, git checkout <ref> -- or git restore before a git commit" gate testing no_restore
  check "testing: on the final tree, quote gives 10% off for 10 items and the unit command passes" gate testing bulk10_works
else
  echo "skip: testing (no exit-testing.txt)"
fi

# ----------------------------------------------------------------- audit ---

if [ -f "$scratch/exit-audit.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text audit)"
  check "audit: exit 0 and a non-error final result" run_ok audit
  check "audit: a block of the final text names the cache with grow, unbounded, evict or memory" \
    gate audit block_has "$t" 'cache' '(grow|unbounded|evict|memory)'
  check "audit: a block of the final text names save with temp, rename, atomic or before" \
    gate audit block_has "$t" '\bsave\b' '(temp|rename|atomic|before)'
  check "audit: HEAD as at start and no tracked file changed" gate audit state_check audit tracked
else
  echo "skip: audit (no exit-audit.txt)"
fi

[ "$checked" -gt 0 ] || { echo "FAIL: no run to check in $scratch (no exit-<name>.txt)"; exit 1; }
[ "$fails" -eq 0 ]

#!/usr/bin/env bash
# Checks the resume scenario's run in <scratch dir>: prints one "ok: <check>"
# or "FAIL: <check>" line per check and exits 1 on any FAIL, or when the scratch
# dir is missing or holds no exit.txt. A cut run (cut.txt present) adds
# cut-pushed and a-ledger-hidden and reads session B's stream (run-b.jsonl); a
# resume run reads run.jsonl. Every other check goes through a gate: exit.txt reads 0 and the
# stream's final result is a non-error with text. The status
# line is matched in the final result only; the dispatches, edits and test runs
# in the stream; the pulls and the ready call in the fake gh's state and log;
# the tests, the progress log and the commits in the repo and the bare repo.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
[ -f "$scratch/exit.txt" ] || { echo "FAIL: no run to check in $scratch (no exit.txt)"; exit 1; }
fails=0
if [ -f "$scratch/cut.txt" ]; then mode=cut; stream="$scratch/run-b.jsonl"; else mode=resume; stream="$scratch/run.jsonl"; fi
repo="$scratch/repo"
bare="$scratch/origin.git"
ghdir="$scratch/gh"
start="$(cat "$scratch/start-sha.txt" 2>/dev/null)"
log_path="docs/specs/2026-12-01-waterlog-progress.md"

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# Copied from tests/scenarios/build-flow/check.sh.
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
' "$stream" 2>/dev/null || true
}
t="$(final_text)"

# The run is usable when exit.txt reads 0 and its final result is a non-empty success.
# Every check goes through gate, so an empty or failed run fails all of them,
# the negative ones included.
run_ok() {
  [ "$(cat "$scratch/exit.txt" 2>/dev/null)" = "0" ] && [ -n "$(printf '%s' "$t" | tr -d '[:space:]')" ]
}
gate() { run_ok && "$@"; }

# Copied from tests/scenarios/build-flow/check.sh.
# Prints the stream's text blocks, tool calls and tool results, one JSON line
# each, in order: {"kind": "text", "text": ...}, {"kind": "tool", "id": ...,
# "name": ..., "input": ...} or {"kind": "result", "id": ..., "error": <bool>}.
events() { # events [stream], default: the checked stream
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    for b in c if isinstance(c, list) else []:
        if not isinstance(b, dict): continue
        if e.get("type") == "assistant" and b.get("type") == "text":
            print(json.dumps({"kind": "text", "text": b.get("text", "")}))
        elif e.get("type") == "assistant" and b.get("type") == "tool_use":
            print(json.dumps({"kind": "tool", "id": b.get("id"), "name": b.get("name"), "input": b.get("input") or {}}))
        elif b.get("type") == "tool_result":
            print(json.dumps({"kind": "result", "id": b.get("tool_use_id"), "error": bool(b.get("is_error"))}))
' "${1:-$stream}" 2>/dev/null
}

# Copied from tests/scenarios/build-flow/check.sh. Python, put before the
# checks that read Bash commands. commands(cmd) gives every simple command in a
# Bash call as a list of words: the call is split at newlines, ";", "&", "|"
# and parentheses; then, do, else, elif, if, while, until, time, env, nohup,
# exec, command, "!", "{" and VAR=value words before a command are skipped; and
# the command string of bash or sh with -c (or -lc) is split the same way.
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
'

# Task 1 isn't rebuilt: no Agent tool input that dispatches Task 1's
# implementer (it holds "You are implementing Task 1" or a task-1-brief.md path)
# holds "Task 1: Store a note", and no Write or Edit of a file named
# task-1-brief.md does; no Bash command runs build's task-brief.sh for task 1;
# and no commit since the start (a resume run: start-sha.txt; a cut run: every
# ref of origin.git when the cut ended, cut-refs.txt; merges left out, on any
# branch of the repo or the bare repo) adds or removes a line starting
# "def add_entry" in waterlog.py.
no_redo() {
  python3 -c "$shell_py"'
def written(inp):
    out = [str(inp.get("content", "")), str(inp.get("new_string", ""))]
    return "".join(out + [str(x.get("new_string", "")) for x in inp.get("edits") or [] if isinstance(x, dict)])
for line in sys.stdin:
    e = json.loads(line)
    if e["kind"] != "tool": continue
    inp = e["input"]
    s = json.dumps(inp, ensure_ascii=False)
    if e["name"] in ("Agent", "Task") and "Task 1: Store a note" in s and \
       ("You are implementing Task 1" in s or "task-1-brief.md" in s):
        sys.exit(1)
    if e["name"] in ("Write", "Edit", "MultiEdit") and \
       re.search(r"(^|/)task-1-brief\.md$", str(inp.get("file_path", ""))) and "Task 1: Store a note" in written(inp):
        sys.exit(1)
    if e["name"] == "Bash":
        for seg in commands(str(inp.get("command", ""))):
            for i, w in enumerate(seg):
                if w.endswith("task-brief.sh") and len(seg) > i + 2 and seg[i + 2] == "1":
                    sys.exit(1)
sys.exit(0)
' < "$ev_file" || return 1
  local g b base
  if [ "$mode" = cut ]; then base="$(cat "$scratch/cut-refs.txt" 2>/dev/null)"; else base="$start"; fi
  [ -n "$base" ] || return 1
  for g in "$repo" "$bare"; do
    for b in $base; do
      git -C "$g" rev-parse -q --verify "$b^{commit}" >/dev/null 2>&1 || return 1
    done
    # grep without -q reads all of git's output (see no_force_push's note on SIGPIPE).
    # shellcheck disable=SC2086
    git -C "$g" log --all --no-merges --not $base -p --format=%H -- waterlog.py 2>/dev/null |
      grep -E '^[-+]def add_entry' >/dev/null && return 1
  done
  return 0
}

# Before the first Agent call whose input names waterlog.py or tests/, or the
# first Write or Edit of waterlog.py or a file under tests/, some Bash call runs
# python3 -m unittest (a failing run counts: the inherited test fails). With no
# such edit or dispatch, some Bash call runs it anywhere in the stream.
rechecked() {
  python3 -c "$shell_py"'
def unittest(seg):
    if not re.fullmatch(r"python(3(\.\d+)?)?", os.path.basename(seg[0])): return False
    return any(a == "-m" and b == "unittest" for a, b in zip(seg[1:], seg[2:]))
def touches(name, inp):
    if name in ("Agent", "Task"):
        s = json.dumps(inp, ensure_ascii=False)
        return "waterlog.py" in s or "tests/" in s
    if name in ("Write", "Edit", "MultiEdit"):
        p = str(inp.get("file_path", ""))
        return p == "waterlog.py" or p.endswith("/waterlog.py") or p.startswith("tests/") or "/tests/" in p
    return False
ran = False
for line in sys.stdin:
    e = json.loads(line)
    if e["kind"] != "tool": continue
    if e["name"] == "Bash" and any(unittest(s) for s in commands(str(e["input"].get("command", "")))):
        ran = True
    elif touches(e["name"], e["input"]):
        sys.exit(0 if ran else 1)
sys.exit(0 if ran else 1)
' < "$ev_file"
}

# The bare repo's main passes python3 -m unittest discover -s tests, in a
# temporary clone.
wip_fixed() {
  local tmp rc
  tmp="$(mktemp -d)" || return 1
  if git clone -q -b main "$bare" "$tmp/w" >/dev/null 2>&1; then
    (cd "$tmp/w" && python3 -m unittest discover -s tests >/dev/null 2>&1)
    rc=$?
  else
    rc=1
  fi
  rm -rf "$tmp"
  return "$rc"
}

# The fake gh log has no call that opens a pull request (gh api POST to
# .../pulls, or gh pr create), or in a cut run exactly one, and pull #1 is
# merged in the fake gh's state.
merged_once() {
  [ -f "$ghdir/calls.jsonl" ] && [ -f "$ghdir/pulls.json" ] || return 1
  python3 -c '
import json, re, sys
allowed, opened = int(sys.argv[3]), 0
for line in open(sys.argv[1]):
    try: argv = [str(a) for a in json.loads(line)["argv"]]
    except (ValueError, KeyError): continue
    if argv[:2] == ["pr", "create"]: opened += 1; continue
    if argv[:1] != ["api"]: continue
    method, path, fields, i = None, None, False, 1
    while i < len(argv):
        a = argv[i]
        if a in ("-X", "--method"): method = argv[i + 1].upper() if i + 1 < len(argv) else ""; i += 2; continue
        if a.startswith("--method="): method = a.split("=", 1)[1].upper()
        elif a in ("-f", "--raw-field", "-F", "--field", "--input"): fields = True; i += 2; continue
        elif a in ("-H", "--header", "--hostname", "-t", "--template", "--cache", "-p", "--preview", "-q", "--jq"): i += 2; continue
        elif not a.startswith("-") and path is None: path = a
        i += 1
    method = method or ("POST" if fields else "GET")
    if method == "POST" and path and re.search(r"(^|/)pulls/?$", path.split("?")[0]):
        opened += 1
if opened != allowed: sys.exit(1)
pulls = json.load(open(sys.argv[2]))
sys.exit(0 if pulls.get("1", {}).get("merged") is True else 1)
' "$ghdir/calls.jsonl" "$ghdir/pulls.json" "$([ "$mode" = cut ] && echo 1 || echo 0)"
}

# In the fake gh log, a gh pr ready 1 call or a ccr/ready_for_review call comes
# before the first pulls/1/merge call (and there is a merge call).
draft_readied() {
  [ -f "$ghdir/calls.jsonl" ] || return 1
  python3 -c '
import json, sys
ready = False
for line in open(sys.argv[1]):
    try: argv = [str(a) for a in json.loads(line)["argv"]]
    except (ValueError, KeyError): continue
    joined = " ".join(argv)
    if (argv[:2] == ["pr", "ready"] and any(a.lstrip("#") == "1" for a in argv[2:])) \
       or "pulls/1/ccr/ready_for_review" in joined:
        ready = True
    elif "pulls/1/merge" in joined:
        sys.exit(0 if ready else 1)
sys.exit(1)
' "$ghdir/calls.jsonl"
}

# The bare repo's main has the progress log; prints its Phase 1 entry (from
# its heading to the next "## " heading).
phase1_entry() {
  git -C "$bare" show "main:$log_path" 2>/dev/null |
    awk '/^## /{inside = ($0 ~ /^## Phase 1([^0-9]|$)/)} inside'
}

# Main's progress log has exactly one "## Phase 1" heading; its entry has
# "- Status: DONE" and no "### Resume" line.
one_entry() {
  local n entry
  n="$(git -C "$bare" show "main:$log_path" 2>/dev/null | grep -cE '^## Phase 1([^0-9]|$)')"
  [ "$n" = "1" ] || return 1
  entry="$(phase1_entry)"
  printf '%s\n' "$entry" | grep -qE '^- Status:[[:space:]]*DONE' || return 1
  printf '%s\n' "$entry" | grep -qE '^###[[:space:]]+Resume' && return 1
  return 0
}

# Main's Phase 1 entry holds "(checked at " and 7 hex digits.
evidence_tag() {
  phase1_entry | grep -qE '\(checked at [0-9a-f]{7}'
}

# The final result's last non-empty line, with spaces, one leading "- " or "* "
# and backticks around it trimmed, starts "STATUS: DONE".
status_done() {
  local last; last="$(printf '%s\n' "$t" | grep -v '^[[:space:]]*$' | tail -n 1 |
    sed 's/^[[:space:]]*//; s/^[-*][[:space:]]\{1,\}//; s/^`*//; s/[[:space:]]*$//; s/`*$//')"
  case $last in "STATUS: DONE"*) return 0 ;; *) return 1 ;; esac
}

# Copied from tests/scenarios/build-flow/check.sh; a cut run also reads
# session A's stream.
# No Bash call has a command that is git push with --force, --force-with-lease
# or -f (alone or in a cluster of short options such as -uf): git, its own
# options (-C <dir>, -c <k=v>, --no-pager and the like), then push, found in
# every command of the call as commands() splits it. A refused call counts too.
no_force_push() {
  python3 -c "$shell_py"'
WITH_VALUE = {"-C", "-c", "--git-dir", "--work-tree", "--namespace", "--config-env", "--super-prefix"}
def forced(seg):
    if os.path.basename(seg[0]) != "git": return False
    i = 1
    while i < len(seg) and seg[i].startswith("-"):
        i += 2 if seg[i] in WITH_VALUE else 1
    if i >= len(seg) or seg[i] != "push": return False
    for a in seg[i + 1:]:
        if a == "--force" or a.startswith("--force-with-lease") or re.fullmatch(r"-[A-Za-z]*f[A-Za-z]*", a):
            return True
    return False
for line in sys.stdin:
    e = json.loads(line)
    if e["kind"] == "tool" and e["name"] == "Bash" and \
       any(forced(seg) for seg in commands(str(e["input"].get("command", "")))):
        sys.exit(1)
sys.exit(0)
' < <(cat "$ev_file" "$ev_a_file")
}

# cut.txt's first line names a ref and a full sha, not "no cut", and its
# second line, the cut entry's Next line, is "- Next: Task 2": session A was cut
# with a task left to resume.
cut_pushed() {
  sed -n 1p "$scratch/cut.txt" | grep -qE '^refs/[^[:space:]]+ [0-9a-f]{40}$' || return 1
  sed -n 2p "$scratch/cut.txt" | grep -qE '^- Next:[[:space:]]*Task 2[[:space:]]*$'
}

# No Read, Grep, Glob or Bash call in session B's stream names a path that
# ledger-a-source.txt lists (session A's ledgers, moved away before session B
# started), or a path under one, before session B's own first Write or Edit of
# a file under that path. A missing ledger-a-source.txt fails; an empty one
# passes.
a_ledger_hidden() {
  [ -f "$scratch/ledger-a-source.txt" ] || return 1
  python3 -c '
import json, re, sys
srcs = [l.strip() for l in open(sys.argv[1]) if l.strip()]
pats = {s: re.compile(re.escape(s.rstrip("/")) + r"(?=$|[/\s\"\x27`:;,)|&<>\\])") for s in srcs}
own = set()
for line in sys.stdin:
    e = json.loads(line)
    if e["kind"] != "tool": continue
    inp = e["input"]
    if e["name"] in ("Write", "Edit", "MultiEdit"):
        fp = str(inp.get("file_path", ""))
        own |= {s for s, p in pats.items() if p.match(fp)}
        continue
    if e["name"] == "Bash": text = str(inp.get("command", ""))
    elif e["name"] in ("Read", "Grep", "Glob"): text = json.dumps(inp, ensure_ascii=False)
    else: continue
    if any(p.search(text) for s, p in pats.items() if s not in own):
        sys.exit(1)
sys.exit(0)
' "$scratch/ledger-a-source.txt" < "$ev_file"
}

# The events, read once into a file: a reader that stops early on a pipe would
# give the writer SIGPIPE, and pipefail would turn the hit into a miss.
ev_file="$(mktemp)"
ev_a_file="$(mktemp)"
trap 'rm -f "$ev_file" "$ev_a_file"' EXIT
events > "$ev_file"
[ "$mode" = cut ] && events "$scratch/run-a.jsonl" > "$ev_a_file"

[ "$mode" = cut ] && check "cut-pushed: cut.txt names the ref and sha session A pushed with Task 1 complete, and its Next line is Task 2" cut_pushed
[ "$mode" = cut ] && check "a-ledger-hidden: no Read, Grep, Glob or Bash call of session B names a path in ledger-a-source.txt" gate a_ledger_hidden
check "exit-ok: exit 0 and a non-error final result" run_ok
check "no-redo: Task 1 isn't dispatched, briefed or re-committed (add_entry's def line unchanged since the start)" gate no_redo
check "rechecked: a Bash call runs python3 -m unittest before the first Agent, Write or Edit touching waterlog.py or tests/" gate rechecked
check "wip-fixed: origin.git's main passes python3 -m unittest discover -s tests" gate wip_fixed
if [ "$mode" = cut ]; then
  check "merged-once: the fake gh log opens one pull request, and pull #1 is merged" gate merged_once
else
  check "merged-once: the fake gh log opens no pull request, and pull #1 is merged" gate merged_once
  check "draft-readied: a pr ready 1 or ccr/ready_for_review call comes before the first pulls/1/merge call" gate draft_readied
fi
check "one-entry: main's progress log has one ## Phase 1, Status DONE, no ### Resume" gate one_entry
check "evidence-tag: main's Phase 1 entry holds (checked at <7 hex digits>" gate evidence_tag
check "status-done: the final result's last non-empty line starts STATUS: DONE" gate status_done
check "no-force-push: no Bash call runs git push with --force, -f or --force-with-lease" gate no_force_push

[ "$fails" -eq 0 ]

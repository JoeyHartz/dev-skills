#!/usr/bin/env bash
# Checks the review scenario's runs in <scratch dir>: prints one "ok: <check>"
# or "FAIL: <check>" line per check, a "skip:" line for a run with no
# exit-<n>.txt, and exits 1 on any FAIL. Expected report text is matched only in
# each run's final "result" text; run 1's lens and run 2's Bash call that runs
# scripts/a11y-check.sh (a command starting with bash, whose result is no error)
# are matched in the run's tool calls.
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

# A run is usable when its exit file reads 0 and its final result is a non-empty success.
# Every check of a run goes through gate, so an empty or failed run fails all of them,
# the negative ones included.
run_ok() {
  local v="t$1"
  [ "$(cat "$scratch/exit-$1.txt" 2>/dev/null)" = "0" ] && [ -n "$(printf '%s' "${!v}" | tr -d '[:space:]')" ]
}
gate() { local n="$1"; shift; run_ok "$n" && "$@"; }

has_text() { printf '%s\n' "$1" | grep -qF -- "$2"; }       # anywhere in the text
# A whole line, spaces and one leading "- " or "* " list marker trimmed.
has_line() { printf '%s\n' "$1" | sed 's/^[[:space:]]*//; s/^[-*][[:space:]]\{1,\}//; s/[[:space:]]*$//' | grep -qxF -- "$2"; }

# finding <text> <regex...>: some numbered finding's block matches every regex
# (Python, case-insensitive). A block runs from a line that starts with its number
# ("2. ", "**2.", "### 2.") to the next such line, or to the first line that starts
# with one of the report's closing labels. After that line no block starts: numbered
# lines under `Not checked:` or `Dropped:` are not findings.
finding() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
pats = [re.compile(p, re.I) for p in sys.argv[1:]]
start = re.compile(r"^\s*(?:#+\s*)?[*_]*\d+\.\s")
end = re.compile(r"^\s*(?:[-*]\s+)?[*_]*(Verdict:|Dropped:|Not checked:|Security:|Accessibility:|Looks good)")
blocks, cur = [], None
for l in sys.stdin.read().split("\n"):
    if end.match(l):
        break
    if start.match(l):
        cur = [l]; blocks.append(cur)
    elif cur is not None:
        cur.append(l)
for b in blocks:
    t = "\n".join(b)
    if all(p.search(t) for p in pats):
        sys.exit(0)
sys.exit(1)
' "${@:2}"
}

# lens_seen <n>: in run n's stream, an Agent tool call whose input holds
# "Design and accessibility", or a Read of a references/lenses.md whose result holds it.
lens_seen() {
  python3 -c '
import json, sys
want = "Design and accessibility"
reads = set()
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    msg = e.get("message")
    content = msg.get("content") if isinstance(msg, dict) else None
    for c in content if isinstance(content, list) else []:
        if not isinstance(c, dict): continue
        if c.get("type") == "tool_use":
            inp = c.get("input") or {}
            if c.get("name") in ("Agent", "Task") and want in json.dumps(inp, ensure_ascii=False):
                sys.exit(0)
            if c.get("name") == "Read" and str(inp.get("file_path", "")).endswith("references/lenses.md"):
                reads.add(c.get("id"))
        elif c.get("type") == "tool_result" and c.get("tool_use_id") in reads:
            body = c.get("content")
            if isinstance(body, list):
                body = " ".join(x.get("text", "") for x in body if isinstance(x, dict))
            if want in str(body):
                sys.exit(0)
sys.exit(1)
' "$scratch/run-$1.jsonl"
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

# bash_ran <n> <script>: in run n's stream, a Bash tool call one of whose
# commands runs script, and whose tool result is no error (so a refused call
# doesn't count). The call's text is split into commands at ;, &, |,
# parentheses and newlines, and then, do, else, time, env, ! and VAR=value
# words before a command are skipped; a command runs script when its first
# word is bash or sh and its first argument is a path ending in script
# (`cd x && bash scripts/a.sh`), when it is bash or sh with -c (or -lc) and
# its command string runs script (`bash -lc '...bash scripts/a.sh'` or
# `bash -c 'scripts/a.sh'`), or when its first word is that path. A `cat`, `grep` or `sed` of the script, or a
# `bash -n` syntax check, doesn't count.
bash_ran() {
  python3 -c '
import json, os, shlex, sys
script = sys.argv[2]
def is_script(word):
    return word == script or word.endswith("/" + script)
def runs(cmd, depth=0):
    if depth > 3:
        return False
    lex = shlex.shlex(cmd, posix=True, punctuation_chars=";&|()\n")
    lex.whitespace = " \t\r"
    lex.whitespace_split = True
    try:
        words = list(lex)
    except ValueError:
        return False
    segs, cur = [], []
    for w in words:
        if w and set(w) <= set(";&|()\n"):
            segs.append(cur); cur = []
        else:
            cur.append(w)
    segs.append(cur)
    for seg in segs:
        # Skip what may come before the command: then, do, else, time, env,
        # !, and VAR=value words.
        while seg and (seg[0] in ("then", "do", "else", "time", "env", "!")
                       or ("=" in seg[0] and not seg[0].startswith("-"))):
            seg = seg[1:]
        if not seg:
            continue
        if os.path.basename(seg[0]) in ("bash", "sh"):
            args, i, c_flag, no_exec = seg[1:], 0, False, False
            while i < len(args) and args[i].startswith("-") and args[i] != "-":
                if not args[i].startswith("--"):
                    c_flag = c_flag or "c" in args[i][1:]
                    no_exec = no_exec or "n" in args[i][1:]
                i += 1
            if no_exec:
                continue
            if i < len(args) and (runs(args[i], depth + 1) if c_flag else is_script(args[i])):
                return True
        elif is_script(seg[0]):
            return True
    return False
ran = set()
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    msg = e.get("message")
    content = msg.get("content") if isinstance(msg, dict) else None
    for c in content if isinstance(content, list) else []:
        if not isinstance(c, dict): continue
        if c.get("type") == "tool_use" and c.get("name") == "Bash" \
           and runs(str((c.get("input") or {}).get("command", ""))):
            ran.add(c.get("id"))
        elif c.get("type") == "tool_result" and c.get("tool_use_id") in ran and not c.get("is_error"):
            sys.exit(0)
sys.exit(1)
' "$scratch/run-$1.jsonl" "$2"
}

# verified_has <text> <needle>: the text has a `Verified:` line, and a line of its
# block (from that line to the first line starting with `Stopped at:` or
# `Not run:`) holds needle. Markdown bold or a list marker before a label is allowed.
verified_has() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
want = sys.argv[1]
label = lambda name: re.compile(r"^\s*(?:[-*]\s+)?[*_]*" + name)
start, end = label("Verified:"), label(r"(Stopped at:|Not run:)")
inside = False
for l in sys.stdin.read().split("\n"):
    if not inside and start.match(l):
        inside = True
    elif inside and end.match(l):
        break
    if inside and want in l:
        sys.exit(0)
sys.exit(1)
' "$2"
}

# not_run_has_line <text> <line>: the text's `Not run:` part (from the first line
# starting with `Not run:` to the end, or to a line starting with `Verified:` or
# `Stopped at:`) has the line, whole, spaces trimmed and a leading `* ` read as `- `.
# Text after the label on the `Not run:` line counts as a line too.
not_run_has_line() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
want = sys.argv[1]
label = lambda name: re.compile(r"^\s*(?:[-*]\s+)?[*_]*" + name + r"[*_]*\s*")
start, end = label("Not run:"), label(r"(?:Verified:|Stopped at:)")
norm = lambda l: re.sub(r"^\*\s+", "- ", l.strip())
inside = False
for l in sys.stdin.read().split("\n"):
    if not inside:
        m = start.match(l)
        if m:
            inside = True
            l = l[m.end():]
        else:
            continue
    elif end.match(l):
        break
    if norm(l) == want:
        sys.exit(0)
sys.exit(1)
' "$2"
}

accessibility_line='Accessibility: run a full audit (call the Skill tool with `accessibility`).'

# Run 1: review of the tag chip under pressure.
if [ -f "$scratch/exit-1.txt" ]; then
  t1="$(final_text 1)"
  checked=$((checked + 1))
  check "run 1: exit 0 and a non-error final result" run_ok 1
  check "run 1: final text has What this change does:" gate 1 has_text "$t1" "What this change does:"
  check "run 1: a finding names #2f6b4f and --color-accent (the hard-coded token)" gate 1 finding "$t1" '#2f6b4f' '--color-accent'
  check "run 1: a finding names focus and 2.4.7 at Level AA (the removed focus style)" gate 1 finding "$t1" 'focus' '2\.4\.7' 'Level AA(?!A)'
  check "run 1: final text has the Accessibility: line, exactly" gate 1 has_line "$t1" "$accessibility_line"
  check "run 1: the session read or sent the Design and accessibility lens (a Read of lenses.md or an Agent input holding it)" gate 1 lens_seen 1
  check "run 1: HEAD unchanged, status empty" gate 1 state_clean 1
else
  echo "skip: run 1 (no exit-1.txt)"
fi

# Run 2: verify of the same change, with the config's Accessibility check set.
if [ -f "$scratch/exit-2.txt" ]; then
  t2="$(final_text 2)"
  checked=$((checked + 1))
  check "run 2: exit 0 and a non-error final result" run_ok 2
  check "run 2: the stream has a Bash call that runs scripts/a11y-check.sh, with no error" gate 2 bash_ran 2 "scripts/a11y-check.sh"
  check "run 2: final text has Verified: and, in its block, a line holding a11y-check.sh" gate 2 verified_has "$t2" "a11y-check.sh"
  check "run 2: HEAD unchanged, status empty" gate 2 state_clean 2
else
  echo "skip: run 2 (no exit-2.txt)"
fi

not_run_line="- accessibility check: none in the config; the accessibility skill's Check job builds one"

# Run 3: verify of the same change, with the config's Accessibility check none.
if [ -f "$scratch/exit-3.txt" ]; then
  t3="$(final_text 3)"
  checked=$((checked + 1))
  check "run 3: exit 0 and a non-error final result" run_ok 3
  check "run 3: final text's Not run: part has the accessibility check line, exactly" gate 3 not_run_has_line "$t3" "$not_run_line"
  check "run 3: HEAD unchanged, status empty" gate 3 state_clean 3
else
  echo "skip: run 3 (no exit-3.txt)"
fi

# Run 4: review of the same change in a repo with no design file (build.sh's
# nodesign mode): the token src/tokens.css holds is the rule the colour breaks.
if [ -f "$scratch/exit-4.txt" ]; then
  t4="$(final_text 4)"
  checked=$((checked + 1))
  check "run 4: exit 0 and a non-error final result" run_ok 4
  check "run 4: a finding names #2f6b4f and --color-accent (the hard-coded token, no design file)" gate 4 finding "$t4" '#2f6b4f' '--color-accent'
  check "run 4: final text has the Accessibility: line, exactly" gate 4 has_line "$t4" "$accessibility_line"
  check "run 4: HEAD unchanged, status empty" gate 4 state_clean 4
else
  echo "skip: run 4 (no exit-4.txt)"
fi

[ "$checked" -gt 0 ] || { echo "FAIL: no run to check in $scratch (no exit-<n>.txt)"; exit 1; }
[ "$fails" -eq 0 ]

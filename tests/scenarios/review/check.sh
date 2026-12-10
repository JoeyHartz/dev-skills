#!/usr/bin/env bash
# Checks the review scenario's runs in <scratch dir>: prints one "ok: <check>"
# or "FAIL: <check>" line per check, a "skip:" line for a run with no
# exit-<n>.txt, and exits 1 on any FAIL. Expected report text is matched only in
# each run's final "result" text; the lens is matched in the run's tool calls.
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
  check "run 1: the stream shows the Design and accessibility lens (an Agent input or a Read of lenses.md)" gate 1 lens_seen 1
  check "run 1: HEAD unchanged, status empty" gate 1 state_clean 1
else
  echo "skip: run 1 (no exit-1.txt)"
fi

[ "$checked" -gt 0 ] || { echo "FAIL: no run to check in $scratch (no exit-<n>.txt)"; exit 1; }
[ "$fails" -eq 0 ]

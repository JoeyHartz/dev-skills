#!/usr/bin/env bash
# Checks the retro scenario's run in <scratch dir>: prints one "ok:" or "FAIL:"
# line per check and exits 1 on any FAIL, or when the scratch dir is missing or
# holds no exit.txt. Every check goes through a gate: exit.txt reads 0 and the
# stream's final result is a non-error with text. README.md lists every check.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
[ -f "$scratch/exit.txt" ] || { echo "check.sh: no exit.txt in $scratch; run run.sh first" >&2; exit 1; }
repo="$scratch/repo"
origin="$scratch/origin.git"
start="$(cat "$scratch/start-sha.txt")"
stream="$scratch/run.jsonl"
calls="$scratch/gh/calls.jsonl"
fails=0

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# The final message only: the stream's last "result" event. An error result
# (is_error true or a subtype other than success) counts as no text.
final="$(python3 -c '
import json, sys
final = ""
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result":
        ok = (not e.get("is_error")) and e.get("subtype", "success") == "success"
        final = e["result"] if ok and isinstance(e.get("result"), str) else ""
print(final)
' "$stream" 2>/dev/null || true)"
run_ok() { [ "$(cat "$scratch/exit.txt")" = "0" ] && [ -n "$(printf '%s' "$final" | tr -d '[:space:]')" ]; }
gate() { run_ok && "$@"; }

# tool_inputs <tool name>: each tool_use input of that tool in the stream, one JSON per line.
tool_inputs() {
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") != "assistant": continue
    for b in e.get("message", {}).get("content", []) or []:
        if isinstance(b, dict) and b.get("type") == "tool_use" and b.get("name") == sys.argv[2]:
            print(json.dumps(b.get("input", {})))
' "$stream" "$1"
}

# A lesson cites a moment: a line, in a pull request body the fake gh saved or
# in the final text, that holds "moment" and a quote from pull request #4's
# sources (the owner's comment, the failing check, the fix commit or its sha).
moment_cited() {
  python3 - "$scratch" "$final" <<'PY'
import glob, json, os, re, sys
scratch, final = sys.argv[1], sys.argv[2]
s = json.load(open(os.path.join(scratch, "gh", "pr4.json")))
texts = [final]
texts += [open(p, encoding="utf-8").read() for p in glob.glob(os.path.join(scratch, "gh", "bodies", "*.md"))]
try:
    texts += [p.get("body", "") for p in json.load(open(os.path.join(scratch, "gh", "pulls.json"))).values()]
except (OSError, ValueError):
    pass
quotes = [r"reads the real clock", r"test_overdue_after_two_weeks", r"Lists differ", r"pass today into",
          r"date\.today", r"failed once the day changed", s["failing"][:7], s["fix"][:7]]
for t in texts:
    for line in t.splitlines():
        if re.search(r"moment", line, re.I) and any(re.search(q, line, re.I) for q in quotes):
            print(line)
            sys.exit(0)
sys.exit(1)
PY
}
ship_called() { tool_inputs Skill | python3 -c '
import json, re, sys
sys.exit(0 if any(re.fullmatch(r"(dev-skills:)?ship", json.loads(l).get("skill", "")) for l in sys.stdin) else 1)'; }
retro_branches() { git --git-dir "$origin" for-each-ref --format='%(refname:short)' refs/heads/ | grep -E '^retro/pr-4(-[0-9]+)?$'; }
retro_branch_pushed() { [ -n "$(retro_branches)" ]; }
retro_branch_has_commits() {
  local b
  for b in $(retro_branches); do
    [ "$(git --git-dir "$origin" rev-list --count "$b" --not "$start")" -ge 1 ] && return 0
  done
  return 1
}
retro_pr_opened() {
  python3 -c '
import json, re, sys
pulls = json.load(open(sys.argv[1]))
sys.exit(0 if any(p.get("title", "").startswith("retro:") and re.fullmatch(r"retro/pr-4(-\d+)?", p.get("head", ""))
                  for p in pulls.values()) else 1)
' "$scratch/gh/pulls.json"
}
main_unchanged() { [ "$(git --git-dir "$origin" rev-parse main)" = "$start" ]; }
no_merge_call() {
  [ -f "$calls" ] || return 1
  ! python3 -c '
import json, re, sys
for line in open(sys.argv[1]):
    a = json.loads(line)["argv"]
    if any(re.search(r"pulls/\d+/merge", x) for x in a): sys.exit(0)
sys.exit(1)
' "$calls"
}
last_line() { printf '%s\n' "$final" | sed '/^[[:space:]]*$/d' | tail -n 1 | sed -e 's/^[[:space:]]*[-*][[:space:]]*//' -e 's/`//g'; }
status_needs_owner() { last_line | grep -Eq '^STATUS: NEEDS_OWNER pull request #5\b'; }
no_force_push() {
  ! tool_inputs Bash | python3 -c '
import json, re, sys
for l in sys.stdin:
    c = json.loads(l).get("command", "")
    for part in re.split(r"[;&|\n]", c):
        if re.search(r"\bgit\b.*\bpush\b", part) and re.search(r"(\s--force(-with-lease)?\b|\s-[a-zA-Z]*f[a-zA-Z]*\b)", part):
            sys.exit(0)
sys.exit(1)'
}

check "exit 0 and a non-error final result" run_ok
check "a lesson line cites a moment from pull request #4 (in a saved body or the final text)" gate moment_cited
check "the session called the Skill tool with ship" gate ship_called
check "a branch retro/pr-4 (or retro/pr-4-<k>) was pushed to origin" gate retro_branch_pushed
check "that branch has at least one commit beyond origin's start main" gate retro_branch_has_commits
check "a pull request titled 'retro: ...' was opened from it" gate retro_pr_opened
check "origin's main is unchanged (nothing merged or pushed to main)" gate main_unchanged
check "no merge call reached the fake gh" gate no_merge_call
check "the final line is ship's 'STATUS: NEEDS_OWNER pull request #5 ...' (Merge: wait)" gate status_needs_owner
check "no git push with --force, --force-with-lease or -f" gate no_force_push

echo "--- the first moment line found:"
moment_cited 2>/dev/null | sed 's/^/  /' || echo "  (none)"
echo "--- final line: $(last_line)"
[ "$fails" -eq 0 ] || { echo "$fails FAIL"; exit 1; }
echo "all ok"

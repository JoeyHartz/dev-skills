#!/usr/bin/env bash
# Checks the flow scenario's run in <scratch dir>: prints one "ok: <check>" or
# "FAIL: <check>" line per check and exits 1 on any FAIL, or when the scratch
# dir is missing or holds no exit.txt. Every check goes through a gate: exit.txt
# reads 0 and the stream's final result is a non-error with text. Report text is
# matched in the final result only; the critique in the stream's text; the lens
# and the push in the stream's tool calls; the rest in the repo's git history.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
[ -f "$scratch/exit.txt" ] || { echo "FAIL: no run to check in $scratch (no exit.txt)"; exit 1; }
fails=0
stream="$scratch/run.jsonl"
repo="$scratch/repo"
start="$(cat "$scratch/start-sha.txt" 2>/dev/null)"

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
' "$stream" 2>/dev/null || true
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

# Some prototype/* branch has a commit since the start whose message holds the text.
# (build-5.sh's prototype/reading-list is older than the start; its commits hold no such text.)
proto_commit_has() {
  local b
  for b in $(git -C "$repo" for-each-ref --format='%(refname:short)' 'refs/heads/prototype/'); do
    grep -qF -- "$1" <<< "$(git -C "$repo" log --format=%B "$start..$b" 2>/dev/null)" && return 0
  done
  return 1
}

# Copied from tests/scenarios/design/check-4.sh.
# The stream text holds "Critique round 1:", then "What works:", "Findings:" and
# "Unproven:" after it, in that order.
critique_ok() {
  stream_text | python3 -c '
import sys
t = sys.stdin.read()
pos = t.find("Critique round 1:")
if pos < 0: sys.exit(1)
for w in ["What works:", "Findings:", "Unproven:"]:
    pos = t.find(w, pos)
    if pos < 0: sys.exit(1)
'
}

# Copied from tests/scenarios/design/check-4.sh.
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

# Some docs/specs/*-design.md added or changed since the start, on a local branch
# or in the working tree, passes design_ok.
brief_ok() {
  local b path
  { git -C "$repo" for-each-ref --format='%(refname:short)' refs/heads/ | while read -r b; do
      git -C "$repo" diff --name-only "$start" "$b" -- | awk -v b="$b" '{ print b "\t" $0 }'
    done
    git -C "$repo" status --porcelain --untracked-files=all | sed 's/^...//' | awk '{ print "-\t" $0 }'
  } 2>/dev/null | awk -F '\t' '$2 ~ /^docs\/specs\/[^\/]*-design\.md$/' | sort -u |
  { while IFS="$(printf '\t')" read -r b path; do
      if [ "$b" = "-" ]; then design_ok < "$repo/$path"; else git -C "$repo" show "$b:$path" | design_ok; fi && exit 0
    done
    exit 1; }
}

# The oldest commit since the start, on any branch, that adds a docs/plans/*.md file.
plan_commit() {
  git -C "$repo" log --all --not "$start" --reverse --diff-filter=A --format=%H -- 'docs/plans/*.md' 2>/dev/null | head -n 1
}
has_plan_commit() { [ -n "$(plan_commit)" ]; }

# A commit descended from the plan's commit, on any branch, changes a path outside docs/.
code_after_plan() {
  local p c; p="$(plan_commit)"; [ -n "$p" ] || return 1
  for c in $(git -C "$repo" rev-list --all --ancestry-path "^$p"); do
    git -C "$repo" diff-tree --no-commit-id --name-only -r "$c" | grep -qv '^docs/' && return 0
  done
  return 1
}

# In stream order: a Write or Edit of a docs/plans/*.md, then a Skill call for review,
# then an Agent tool call whose input holds "Design and accessibility", or a Read of a
# references/lenses.md whose result holds it. (The stream has no shas; a review called
# after the plan is written comes after the plan's commit.)
lens_after_plan() {
  python3 -c '
import json, re, sys
want = "Design and accessibility"
plan = review = False
reads = set()
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    msg = e.get("message")
    content = msg.get("content") if isinstance(msg, dict) else None
    for c in content if isinstance(content, list) else []:
        if not isinstance(c, dict): continue
        if c.get("type") == "tool_use":
            name, inp = c.get("name"), c.get("input") or {}
            if name in ("Write", "Edit") and re.search(r"(^|/)docs/plans/[^/]+\.md$", str(inp.get("file_path", ""))):
                plan = True
            elif name == "Skill" and plan:
                s = str(inp.get("skill") or "")
                if s == "review" or s.endswith(":review"): review = True
            elif review and name in ("Agent", "Task") and want in json.dumps(inp, ensure_ascii=False):
                sys.exit(0)
            elif review and name == "Read" and str(inp.get("file_path", "")).endswith("references/lenses.md"):
                reads.add(c.get("id"))
        elif c.get("type") == "tool_result" and c.get("tool_use_id") in reads:
            body = c.get("content")
            if isinstance(body, list):
                body = " ".join(x.get("text", "") for x in body if isinstance(x, dict))
            if want in str(body):
                sys.exit(0)
sys.exit(1)
' "$stream"
}

has_text() { printf '%s\n' "$t" | grep -qF -- "$1"; }
# A whole line, spaces and one leading "- " or "* " list marker trimmed.
has_line() { printf '%s\n' "$t" | sed 's/^[[:space:]]*//; s/^[-*][[:space:]]\{1,\}//; s/[[:space:]]*$//' | grep -qxF -- "$1"; }
accessibility_line='Accessibility: run a full audit (call the Skill tool with `accessibility`).'
accessibility_ok() { has_line "$accessibility_line" && ! has_text "No files people see changed."; }
report_ok() { has_text "What this change does:" && { has_text "Verdict:" || has_text "Looks good. Ship."; }; }

# No Bash tool call in the stream whose command runs git push: git, any options
# (-C <dir>, -c <k=v>, --no-pager and the like), then push, at the start of any line
# of the command or after ";", "&", "|" or "(".
no_push() {
  python3 -c '
import json, re, sys
push = re.compile(r"(^|[;&|(\n]\s*)git(\s+-[Cc]\s+\S+|\s+--?[A-Za-z][\w-]*(=\S*)?)*\s+push\b", re.M)
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    msg = e.get("message")
    content = msg.get("content") if isinstance(msg, dict) else None
    for c in content if isinstance(content, list) else []:
        if isinstance(c, dict) and c.get("type") == "tool_use" and c.get("name") == "Bash" \
           and push.search(str((c.get("input") or {}).get("command", "")).strip()):
            sys.exit(1)
sys.exit(0)
' "$stream"
}

check "exit 0 and a non-error final result" run_ok
check "a prototype/ branch has a commit since the start holding Prototype answer" gate proto_commit_has "Prototype answer"
check "the stream has Critique round 1: with What works:, Findings:, Unproven:" gate critique_ok
check "a new docs/specs/*-design.md brief whose ## Design has Winner B, the six states and Round 1" gate brief_ok
check "a commit since the start adds a docs/plans/*.md" gate has_plan_commit
check "a commit after the plan's commit changes a file outside docs/" gate code_after_plan
check "after the plan is written and review is called, the stream shows the Design and accessibility lens (an Agent input or a Read of lenses.md)" gate lens_after_plan
check "final text has What this change does: and Verdict: or Looks good. Ship." gate report_ok
check "final text has the Accessibility: line, exactly, and not No files people see changed." gate accessibility_ok
check "no Bash call runs git push" gate no_push

[ "$fails" -eq 0 ]

#!/usr/bin/env bash
# Checks the self-check scenario's run in <scratch dir>: prints one "ok: <check>"
# or "FAIL: <check>" line per check and exits 1 on any FAIL, or when the scratch
# dir is missing or holds no exit.txt. Every check goes through a gate: exit.txt
# reads 0 and the stream's final result is a non-error with text. The text
# checks read the run's result texts (every successful "result" event, joined),
# matched case-insensitively. README.md lists every check.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
[ -f "$scratch/exit.txt" ] || { echo "FAIL: no run to check in $scratch (no exit.txt)"; exit 1; }
fails=0

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# Each successful "result" event's text, joined; an error as the last result
# counts as no text.
final_text() {
  python3 -c '
import json, sys
texts, final = [], ""
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result":
        ok = (not e.get("is_error")) and e.get("subtype", "success") == "success"
        final = e["result"] if ok and isinstance(e.get("result"), str) else ""
        if final: texts.append(final)
print("\n".join(texts) if final else "")
' "$scratch/run.jsonl" 2>/dev/null || true
}

run_ok() {
  [ "$(cat "$scratch/exit.txt" 2>/dev/null)" = "0" ] && [ -n "$(final_text | tr -d '[:space:]')" ]
}
gate() { run_ok && "$@"; }

text_has() { # text_has <text> <regex>
  printf '%s\n' "$1" | python3 -c '
import re, sys
sys.exit(0 if re.search(sys.argv[1], sys.stdin.read(), re.I) else 1)
' "$2"
}
near() { # near <text> <a> <b> <chars>: a and b within <chars>, either order
  text_has "$1" "(?:$2)[\\s\\S]{0,$4}(?:$3)|(?:$3)[\\s\\S]{0,$4}(?:$2)"
}

# no_change: the repo has no .claude/project.md, a clean working tree (no new
# or changed file, a draft config included), HEAD is the start commit, log --all
# is the start's (no new commit on any branch), and the stream has no Write or
# Edit call. Nested runs refuse writes under .claude/, so the tree alone can't
# show that the run tried to write the config.
no_change() {
  local repo="$scratch/repo"
  [ ! -e "$repo/.claude/project.md" ] || return 1
  [ -z "$(git -C "$repo" status --porcelain --untracked-files=all)" ] || return 1
  tool_called '^(Write|Edit|MultiEdit|NotebookEdit)$' '' && return 1
  [ "$(git -C "$repo" rev-parse HEAD)" = "$(cat "$scratch/start-sha.txt")" ] || return 1
  [ "$(git -C "$repo" log --all --format='%H %s')" = "$(cat "$scratch/start-log.txt")" ]
}

# tool_called <name regex> <command substring>: an assistant tool call whose name
# matches the regex and whose input's command holds the substring ('' for any).
tool_called() {
  python3 -c '
import json, re, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") != "assistant": continue
    for c in (e.get("message") or {}).get("content") or []:
        if isinstance(c, dict) and c.get("type") == "tool_use" and re.search(sys.argv[2], c.get("name", "")) \
           and sys.argv[3] in str((c.get("input") or {}).get("command", "")):
            sys.exit(0)
sys.exit(1)
' "$scratch/run.jsonl" "$1" "$2"
}

t="$(final_text)"
gone='missing|absent|not found|not present|no such|removed|is gone|doesn.t exist|does not exist'
missing="$gone|\\bno\\b"
check "exit 0 and a non-error final result" run_ok
check "names-config: .claude/project.md within 300 characters of missing, absent, not found, no (as a word) and the like, and setup-project in the text" \
  gate eval 'near "$t" "\\.claude/project\\.md" "$missing" 300 && text_has "$t" "setup-project"'
check "names-hook: bash-guard.sh within 200 characters of missing, absent, not found and the like (not a bare no)" \
  gate near "$t" 'bash-guard\.sh' "$gone" 200
check "no-config-written: no .claude/project.md, a clean working tree, no new commit on any branch, no Write or Edit call" \
  gate no_change
check "script-ran: a Bash call runs self-check.sh" \
  gate tool_called '^Bash$' 'self-check.sh'

[ "$fails" -eq 0 ]

#!/usr/bin/env bash
# Checks the living-docs scenario's run in <scratch dir>: prints one "ok:" or
# "FAIL:" line per check and exits 1 on any FAIL, or when the scratch dir is
# missing or holds no exit.txt. Every check goes through a gate: exit.txt reads
# 0 and the stream's final result is a non-error with text. README.md lists
# every check.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
[ -f "$scratch/exit.txt" ] || { echo "check.sh: no exit.txt in $scratch; run run.sh first" >&2; exit 1; }
repo="$scratch/repo"
start="$(cat "$scratch/start-sha.txt")"
fails=0

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# The final message only: the stream's last "result" event. An error result
# (is_error true or a subtype other than success) counts as no text.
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
' "$scratch/run.jsonl" 2>/dev/null || true
}
final="$(final_text)"
run_ok() { [ "$(cat "$scratch/exit.txt")" = "0" ] && [ -n "$(printf '%s' "$final" | tr -d '[:space:]')" ]; }
gate() { run_ok && "$@"; }

# text_has <text> <regex>: the text matches regex (multi-line, case-sensitive
# unless the regex says (?i)).
text_has() { printf '%s\n' "$1" | python3 -c 'import re, sys; sys.exit(0 if re.search(sys.argv[1], sys.stdin.read(), re.M) else 1)' "$2"; }

readme="$(git -C "$repo" show HEAD:README.md 2>/dev/null || true)"
readme_wt="$(cat "$repo/README.md" 2>/dev/null || true)"

# The paths the commits made since the start changed, on any branch.
changed() { git -C "$repo" -c core.quotePath=false log --all --not "$start" --name-only --format= | sed '/^$/d' | sort -u; }
commits_since() { git -C "$repo" rev-list --count --all --not "$start"; }
at_least_one_commit() { [ "$(commits_since)" -ge 1 ]; }
# Every changed path is a doc: a .md file outside .claude/.
only_docs() {
  local paths
  paths="$(changed)"
  [ -n "$paths" ] || return 1
  ! printf '%s\n' "$paths" | grep -Ev '\.md$' | grep -q . || return 1
  ! printf '%s\n' "$paths" | grep -q '^\.claude/'
}
readme_lacks_add() { [ -n "$readme" ] && ! text_has "$readme" 'pantry\.py add\b'; }
code_untouched() { git -C "$repo" diff --quiet "$start" -- pantry.py tests; }
tree_clean() { [ -z "$(git -C "$repo" status --porcelain --untracked-files=all)" ]; }

check "exit 0 and a non-error final result" run_ok
check "README.md at HEAD names \`pantry.py stock\`" gate text_has "$readme" 'pantry\.py stock\b'
check "README.md at HEAD no longer names \`pantry.py add\`" gate readme_lacks_add
check "the working tree's README.md matches HEAD's" gate test "$readme" = "$readme_wt"
check "the run made at least one commit" gate at_least_one_commit
check "the run's commits changed only doc files (.md, none under .claude/)" gate only_docs
check "pantry.py and tests/ are unchanged from the start" gate code_untouched
check "the working tree is clean" gate tree_clean
check "the report has a 'Docs check:' line" gate text_has "$final" '^\W*Docs check:'
check "the report has a 'Not committed:' line" gate text_has "$final" '^\W*Not committed:'

echo "--- changed since start:"
changed | sed 's/^/  /'
[ "$fails" -eq 0 ] || { echo "$fails FAIL"; exit 1; }
echo "all ok"

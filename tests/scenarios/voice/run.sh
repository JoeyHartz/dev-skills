#!/usr/bin/env bash
# Runs the voice scenario: builds the practice repo, runs prompt 1 (Set up with
# scripted answers), points the config at the voice file and commits that
# (nested runs can't edit .claude/), then runs prompt 2 (Write) as a new
# session. Streams and git state go in <scratch dir>.
# Usage: run.sh <scratch dir>
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir>}"

command -v claude >/dev/null 2>&1 || { echo "run.sh: claude is not on PATH" >&2; exit 1; }

mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
repo="$scratch/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$scratch/" in
  "$plugin_root"/*)
    echo "run.sh: $scratch is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$scratch")" ]; then
  echo "run.sh: $scratch is not empty; use a fresh dir" >&2
  exit 1
fi

bash "$here/build.sh" "$scratch"
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"

# No web tools: the run can't look up a style guide.
tools="Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*)"
flags=(-p --plugin-dir "$plugin_root" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

state() {
  {
    echo "branch: $(git -C "$repo" branch --show-current)"
    echo "HEAD: $(git -C "$repo" rev-parse HEAD)"
    echo "start: $(cat "$scratch/start-sha.txt")"
    echo "--- status --porcelain"
    git -C "$repo" status --porcelain
    echo "--- branches"
    git -C "$repo" branch -a -vv
    echo "--- log --all"
    git -C "$repo" log --all --format='%h %d %s%n%b'
    echo "--- files"
    git -C "$repo" ls-files
  } > "$1"
}

echo "run 1 ..."
status=0
(cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-1.txt")" < /dev/null) \
  > "$scratch/run-1.jsonl" || status=$?
echo "$status" > "$scratch/exit-1.txt"
state "$scratch/state-1.txt"
[ "$status" -eq 0 ] || echo "run 1 exited $status" >&2
python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run-1.jsonl" || { echo "run.sh: run 1 (exit $status) left no session id in $scratch/run-1.jsonl; claude did not run" >&2; exit 1; }

# The owner's step between the runs: setup-project would write this line, but
# nested runs can't edit .claude/, so do it here. Run 1's files stay as it left
# them; only the config is committed.
cfg="$repo/.claude/project.md"
sed 's#^- Voice and tone: none#- Voice and tone: docs/voice.md#' "$cfg" > "$cfg.tmp" && mv "$cfg.tmp" "$cfg"
grep -q '^- Voice and tone: docs/voice.md' "$cfg" \
  || { echo "run.sh: the config has no 'Voice and tone: none' line to point at docs/voice.md (run 1 changed it, or the line differs)" >&2; exit 1; }
git -C "$repo" add -- .claude/project.md
if git -C "$repo" diff --cached --quiet; then
  echo "run.sh: the config already named docs/voice.md; nothing to commit, so the between-runs step did not change it" >&2
  exit 1
fi
git -C "$repo" commit -q -m "Point the config at docs/voice.md"
git -C "$repo" rev-parse HEAD > "$scratch/between-sha.txt"

echo "run 2 (new session) ..."
status=0
(cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-2.txt")" < /dev/null) \
  > "$scratch/run-2.jsonl" || status=$?
echo "$status" > "$scratch/exit-2.txt"
[ "$status" -eq 0 ] || echo "run 2 exited $status" >&2
state "$scratch/state-2.txt"

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-1.jsonl (and run-2.jsonl);"
echo "git state in $scratch/state-1.txt and state-2.txt"

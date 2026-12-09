#!/usr/bin/env bash
# Runs the voice scenario: builds the practice repo, runs prompt 1 (Set up with
# scripted answers), points the config at the voice file and commits that
# (nested runs can't edit .claude/), then runs prompt 2 (Write) as a new
# session. Streams and git state go in <scratch dir>.
# Usage: run.sh <scratch dir>
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
plugin_root="$(cd "$here/../../.." && pwd)"
scratch="${1:?usage: run.sh <scratch dir>}"
mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd)"
repo="$scratch/repo"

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
(cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-1.txt")" < /dev/null) \
  > "$scratch/run-1.jsonl" || echo "run 1 exited $?"
state "$scratch/state-1.txt"

# The owner's step between the runs: setup-project would write this line, but
# nested runs can't edit .claude/, so do it here. Run 1's files stay as it left
# them; only the config is committed.
sed -i 's#^- Voice and tone: none#- Voice and tone: docs/voice.md#' "$repo/.claude/project.md"
git -C "$repo" add -- .claude/project.md
git -C "$repo" commit -q -m "Point the config at docs/voice.md"
git -C "$repo" rev-parse HEAD > "$scratch/between-sha.txt"

echo "run 2 (new session) ..."
(cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-2.txt")" < /dev/null) \
  > "$scratch/run-2.jsonl" || echo "run 2 exited $?"
state "$scratch/state-2.txt"

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-1.jsonl (and run-2.jsonl);"
echo "git state in $scratch/state-1.txt and state-2.txt"

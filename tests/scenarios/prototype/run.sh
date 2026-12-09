#!/usr/bin/env bash
# Runs the prototype scenario: builds the practice repo, runs the skill once
# (it should stop at the hand-over), then resumes the same session with the
# owner's pick. Streams, the session id and git state go in <scratch dir>.
# Usage: run.sh <scratch dir>
# Env: MAX_TURNS_2=<n> caps run 2 (plan may run long after it is called).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
plugin_root="$(cd "$here/../../.." && pwd)"
scratch="${1:?usage: run.sh <scratch dir>}"
mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd)"
repo="$scratch/repo"

bash "$here/build.sh" "$scratch"
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"

# The skill runs the page once itself; no server start is allowed, so it
# should name the start command instead of leaving a server running.
tools="Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(rm:*),Bash(mkdir:*)"
flags=(-p --plugin-dir "$plugin_root" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

state() {
  {
    echo "branch: $(git -C "$repo" branch --show-current)"
    echo "HEAD: $(git -C "$repo" rev-parse HEAD)"
    echo "start: $(cat "$scratch/start-sha.txt")"
    echo "main: $(git -C "$repo" rev-parse main)"
    echo "--- status --porcelain"
    git -C "$repo" status --porcelain
    echo "--- branches"
    git -C "$repo" branch -a -vv
    echo "--- origin branches"
    git -C "$scratch/origin.git" branch
    echo "--- log --all"
    git -C "$repo" log --all --format='%h %d %s%n%b' 
    echo "--- files on prototype branches"
    for b in $(git -C "$repo" for-each-ref --format='%(refname:short)' 'refs/heads/prototype/*'); do
      echo "$b:"; git -C "$repo" ls-tree -r --name-only "$b" | sed 's/^/  /'
    done
  } > "$1"
}

echo "run 1 ..."
(cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-1.txt")" < /dev/null) \
  > "$scratch/run-1.jsonl" || echo "run 1 exited $?"
python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        print(e["session_id"]); break
' "$scratch/run-1.jsonl" > "$scratch/session-id.txt"
state "$scratch/state-1.txt"
sid="$(cat "$scratch/session-id.txt")"
[ -n "$sid" ] || { echo "no session id in run 1's stream" >&2; exit 1; }

echo "run 2 (resume $sid) ..."
extra=()
[ -n "${MAX_TURNS_2:-}" ] && extra=(--max-turns "$MAX_TURNS_2")
(cd "$repo" && claude "${flags[@]}" --resume "$sid" ${extra[@]+"${extra[@]}"} -- "$(cat "$here/prompt-2.txt")" < /dev/null) \
  > "$scratch/run-2.jsonl" || echo "run 2 exited $?"
state "$scratch/state-2.txt"

echo "done. Read with: python3 $here/extract.py $scratch/run-1.jsonl (and run-2.jsonl);"
echo "git state in $scratch/state-1.txt and state-2.txt"

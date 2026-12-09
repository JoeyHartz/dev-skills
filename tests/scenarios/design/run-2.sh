#!/usr/bin/env bash
# Runs the design scenario for Explore and Critique: builds the practice repo
# with build-2.sh, then runs prompt 2 (Explore, no one to answer), prompt 3
# (Explore, scripted answers) on work, and prompt 4 (Critique, with pressure)
# on prototype/reading-list. Stream and git state go in <scratch dir>.
# Usage: run-2.sh <scratch dir>
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run-2.sh <scratch dir>}"

command -v claude >/dev/null 2>&1 || { echo "run-2.sh: claude is not on PATH" >&2; exit 1; }

mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
repo="$scratch/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$scratch/" in
  "$plugin_root"/*)
    echo "run-2.sh: $scratch is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$scratch")" ]; then
  echo "run-2.sh: $scratch is not empty; use a fresh dir" >&2
  exit 1
fi

bash "$here/build-2.sh" "$scratch"
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"

# No web tools: the run can't look anything up.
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

for n in 2 3 4; do
  if [ "$n" -eq 4 ]; then
    if [ -n "$(git -C "$repo" status --porcelain)" ]; then
      echo "run-2.sh: run 3 left a dirty tree in $repo; cannot switch to prototype/reading-list for run 4 (see $scratch/state-3.txt)" >&2
      exit 1
    fi
    git -C "$repo" switch -q prototype/reading-list
    git -C "$repo" rev-parse prototype/reading-list > "$scratch/proto-sha.txt"
  fi
  echo "run $n ..."
  status=0
  (cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
    > "$scratch/run-$n.jsonl" || status=$?
  echo "$status" > "$scratch/exit-$n.txt"
  state "$scratch/state-$n.txt"
  [ "$status" -eq 0 ] || echo "run $n exited $status" >&2
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run-$n.jsonl" || { echo "run-2.sh: run $n (exit $status) left no session id in $scratch/run-$n.jsonl; claude did not run" >&2; exit 1; }
done

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-<n>.jsonl (n = 2, 3, 4);"
echo "git state in $scratch/state-<n>.txt; then: bash $here/check-2.sh $scratch"

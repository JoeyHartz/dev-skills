#!/usr/bin/env bash
# Runs the design scenario for System: builds the Shift board repo with
# build-3.sh in <scratch>/a (run 5) and the Field notes repo with hard-coded
# header values with build-4.sh in <scratch>/b (run 6), then runs prompt 5 and
# prompt 6, each on branch work, with no one to answer. Stream and git state go
# in <scratch dir>.
# Usage: run-3.sh <scratch dir>
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run-3.sh <scratch dir>}"

command -v claude >/dev/null 2>&1 || { echo "run-3.sh: claude is not on PATH" >&2; exit 1; }

mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$scratch/" in
  "$plugin_root"/*)
    echo "run-3.sh: $scratch is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$scratch")" ]; then
  echo "run-3.sh: $scratch is not empty; use a fresh dir" >&2
  exit 1
fi

bash "$here/build-3.sh" "$scratch/a"
bash "$here/build-4.sh" "$scratch/b"
git -C "$scratch/a/repo" rev-parse HEAD > "$scratch/start-sha-5.txt"
git -C "$scratch/b/repo" rev-parse HEAD > "$scratch/start-sha-6.txt"

# No web tools, no browser: the run can't look anything up.
tools="Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(grep:*),Bash(wc:*),Bash(date:*)"
flags=(-p --plugin-dir "$plugin_root" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

state() { # state <repo> <start sha file> <out>
  {
    echo "branch: $(git -C "$1" branch --show-current)"
    echo "HEAD: $(git -C "$1" rev-parse HEAD)"
    echo "start: $(cat "$2")"
    echo "--- status --porcelain"
    git -C "$1" status --porcelain
    echo "--- branches"
    git -C "$1" branch -a -vv
    echo "--- log --all"
    git -C "$1" log --all --format='%h %d %s%n%b'
    echo "--- files"
    git -C "$1" ls-files
  } > "$3"
}

for n in 5 6; do
  if [ "$n" -eq 5 ]; then sub=a; else sub=b; fi
  repo="$scratch/$sub/repo"
  echo "run $n ..."
  status=0
  (cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
    > "$scratch/run-$n.jsonl" || status=$?
  echo "$status" > "$scratch/exit-$n.txt"
  state "$repo" "$scratch/start-sha-$n.txt" "$scratch/state-$n.txt"
  [ "$status" -eq 0 ] || echo "run $n exited $status" >&2
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run-$n.jsonl" || { echo "run-3.sh: run $n (exit $status) left no session id in $scratch/run-$n.jsonl; claude did not run" >&2; exit 1; }
done

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-<n>.jsonl (n = 5, 6);"
echo "git state in $scratch/state-<n>.txt; then: bash $here/check-3.sh $scratch"

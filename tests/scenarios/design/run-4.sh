#!/usr/bin/env bash
# Runs the design scenario for the required prototype (phase 4): builds the
# Field notes repo with build-5.sh in <scratch>/a (run 7, shape with a UI idea),
# the Plot book repo with no code with build-6.sh in <scratch>/b (run 8, System
# for a new project) and the Field notes repo with a pre-program brief with
# build-7.sh in <scratch>/c (run 9, an unattended plan), then runs prompts 7, 8
# and 9 at the same time, each on branch work, with no one to answer. Stream and
# git state go in <scratch dir>.
# Usage: run-4.sh <scratch dir> [plugin dir]
#   plugin dir: the dev-skills folder whose skills the runs load (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run-4.sh <scratch dir> [plugin dir]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"

command -v claude >/dev/null 2>&1 || { echo "run-4.sh: claude is not on PATH" >&2; exit 1; }

mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$scratch/" in
  "$plugin_root"/*)
    echo "run-4.sh: $scratch is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$scratch")" ]; then
  echo "run-4.sh: $scratch is not empty; use a fresh dir" >&2
  exit 1
fi

bash "$here/build-5.sh" "$scratch/a"
bash "$here/build-6.sh" "$scratch/b"
bash "$here/build-7.sh" "$scratch/c"
git -C "$scratch/a/repo" rev-parse HEAD > "$scratch/start-sha-7.txt"
git -C "$scratch/b/repo" rev-parse HEAD > "$scratch/start-sha-8.txt"
git -C "$scratch/c/repo" rev-parse HEAD > "$scratch/start-sha-9.txt"
echo "$plugin_dir" > "$scratch/plugin-dir.txt"

# No web tools, no browser, no node: the runs can't look anything up or render a page.
# Agent: shape's builder check and plan's Explore dispatch subagents.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(grep:*),Bash(wc:*),Bash(date:*)"
flags=(-p --plugin-dir "$plugin_dir" --permission-mode acceptEdits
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

one_run() { # one_run <n> <sub>
  local n="$1" repo="$scratch/$2/repo" status=0
  (cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
    > "$scratch/run-$n.jsonl" 2> "$scratch/stderr-$n.txt" || status=$?
  echo "$status" > "$scratch/exit-$n.txt"
  state "$repo" "$scratch/start-sha-$n.txt" "$scratch/state-$n.txt"
  [ "$status" -eq 0 ] || echo "run $n exited $status" >&2
}

echo "runs 7, 8 and 9 ..."
one_run 7 a & p7=$!
one_run 8 b & p8=$!
one_run 9 c & p9=$!
wait "$p7" "$p8" "$p9" || true

for n in 7 8 9; do
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run-$n.jsonl" || { echo "run-4.sh: run $n (exit $(cat "$scratch/exit-$n.txt")) left no session id in $scratch/run-$n.jsonl; claude did not run" >&2; exit 1; }
done

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-<n>.jsonl (n = 7, 8, 9);"
echo "git state in $scratch/state-<n>.txt; then: bash $here/check-4.sh $scratch"

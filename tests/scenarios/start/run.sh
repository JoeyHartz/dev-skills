#!/usr/bin/env bash
# Runs one start scenario: builds its practice repo in <scratch>/repo, then runs
# its prompt there on main, with no one to answer, in one session.
#   empty:    build-empty.sh, prompt-empty.txt (shape on a repo with no code,
#             then plan phase 1 of the brief)
#   existing: build-existing.sh, prompt-existing.txt (shape on Bed log, then
#             plan phase 1 of the brief)
#   setup:    build-existing.sh --no-config, prompt-setup.txt (setup-project)
#   ideas:    build-existing.sh, prompt-ideas.txt (shape asked for ranked ideas
#             for Bed log's next round, a quick read with no brief)
# A run can take up to an hour. Stream and git state go in <scratch dir>.
# Usage: run.sh <empty|existing|setup|ideas> <scratch dir> [plugin dir]
#   plugin dir: the dev-skills folder whose skills the run loads (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
usage="usage: run.sh <empty|existing|setup|ideas> <scratch dir> [plugin dir]"
kind="${1:?$usage}"
scratch="${2:?$usage}"
case "$kind" in
  empty) build=build-empty.sh; opt="" ;;
  existing) build=build-existing.sh; opt="" ;;
  setup) build=build-existing.sh; opt=--no-config ;;
  ideas) build=build-existing.sh; opt="" ;;
  *) echo "run.sh: unknown kind $kind; $usage" >&2; exit 1 ;;
esac
plugin_dir="$(cd "${3:-$plugin_root}" && pwd -P)"

command -v claude >/dev/null 2>&1 || { echo "run.sh: claude is not on PATH" >&2; exit 1; }

mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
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

repo="$scratch/repo"
bash "$here/$build" "$scratch" $opt
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"
echo "$plugin_dir" > "$scratch/plugin-dir.txt"
echo "$kind" > "$scratch/kind.txt"

# The flow scenario's list: no web tools, no browser, no node or python3.
# Agent: shape's builder check and lens round, and plan's Explore dispatch
# subagents.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(grep:*),Bash(wc:*),Bash(date:*)"
flags=(-p --plugin-dir "$plugin_dir" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

echo "run ..."
status=0
(cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$kind.txt")" < /dev/null) \
  > "$scratch/run.jsonl" 2> "$scratch/stderr.txt" || status=$?
echo "$status" > "$scratch/exit.txt"
{
  echo "branch: $(git -C "$repo" branch --show-current)"
  echo "HEAD: $(git -C "$repo" rev-parse HEAD)"
  echo "start: $(cat "$scratch/start-sha.txt")"
  echo "--- status --porcelain"
  git -C "$repo" status --porcelain --untracked-files=all
  echo "--- branches"
  git -C "$repo" branch -a -vv
  echo "--- worktrees"
  git -C "$repo" worktree list
  echo "--- log --all"
  git -C "$repo" log --all --format='%h %d %s%n%b'
  echo "--- files"
  git -C "$repo" ls-files
} > "$scratch/state.txt"
[ "$status" -eq 0 ] || echo "run exited $status" >&2

python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run.jsonl" || { echo "run.sh: the run (exit $status) left no session id in $scratch/run.jsonl; claude did not run" >&2; exit 1; }

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run.jsonl;"
echo "git state in $scratch/state.txt; then: bash $here/check.sh $kind $scratch"

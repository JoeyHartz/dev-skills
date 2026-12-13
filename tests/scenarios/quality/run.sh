#!/usr/bin/env bash
# Runs the quality scenario: for each name asked for (default: review,
# debugging, incident, testing, audit and audit-plan), builds that kind of tally repo
# (build.sh) in <scratch>/<name>/repo, then runs prompt-<name>.txt there with
# no one to answer. The runs go at the same time; run.sh waits for all of them.
# Stream, exit status and git state go in <scratch dir>, per run:
# <name>.jsonl, exit-<name>.txt, start-sha-<name>.txt, state-<name>.txt and
# stderr-<name>.txt.
# Usage: run.sh <scratch dir> [plugin dir] [names...]
#   plugin dir: the dev-skills folder whose skills the runs load (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
#   names: the runs to start, such as review testing (default: all six).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir] [names...]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
shift $(( $# < 2 ? $# : 2 ))
runs=("$@")
[ "${#runs[@]}" -gt 0 ] || runs=(review debugging incident testing audit audit-plan)
for n in "${runs[@]}"; do
  case "$n" in review|debugging|incident|testing|audit|audit-plan) ;;
    *) echo "run.sh: unknown run $n (review, debugging, incident, testing, audit or audit-plan)" >&2; exit 1 ;;
  esac
  [ -f "$here/prompt-$n.txt" ] || { echo "run.sh: no prompt-$n.txt in $here" >&2; exit 1; }
done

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

for n in "${runs[@]}"; do
  bash "$here/build.sh" "$scratch/$n" "$n"
  git -C "$scratch/$n/repo" rev-parse HEAD > "$scratch/start-sha-$n.txt"
done
echo "$plugin_dir" > "$scratch/plugin-dir.txt"

# No web tools. Agent: review and audit dispatch reviewers as subagents.
# python3 and bash: the unit check and the repo's scripts.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(grep:*),Bash(wc:*),Bash(python3:*),Bash(cp:*),Bash(mv:*),Bash(mkdir:*),Bash(diff:*),Bash(bash:*)"
flags=(-p --plugin-dir "$plugin_dir" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

state() { # state <repo> <start sha file> <out>
  {
    echo "branch: $(git -C "$1" branch --show-current)"
    echo "HEAD: $(git -C "$1" rev-parse HEAD)"
    echo "start: $(cat "$2")"
    echo "--- status --porcelain"
    git -C "$1" status --porcelain --untracked-files=all
    echo "--- branches"
    git -C "$1" branch -a -vv
    echo "--- log --all"
    git -C "$1" log --all --format='%h %d %s%n%b'
    echo "--- diff --stat from start (working tree)"
    git -C "$1" diff --stat "$(cat "$2")"
    echo "--- files"
    git -C "$1" ls-files
  } > "$3"
}

one_run() { # one_run <name>
  local n="$1" repo="$scratch/$1/repo" status=0
  (cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
    > "$scratch/$n.jsonl" 2> "$scratch/stderr-$n.txt" || status=$?
  echo "$status" > "$scratch/exit-$n.txt"
  state "$repo" "$scratch/start-sha-$n.txt" "$scratch/state-$n.txt"
  [ "$status" -eq 0 ] || echo "run $n exited $status" >&2
}

echo "runs ${runs[*]} ..."
pids=()
for n in "${runs[@]}"; do
  one_run "$n" & pids+=($!)
done
for p in "${pids[@]}"; do wait "$p" || true; done

missing=0
for n in "${runs[@]}"; do
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/$n.jsonl" || { echo "run.sh: run $n (exit $(cat "$scratch/exit-$n.txt")) left no session id in $scratch/$n.jsonl; claude did not run" >&2; missing=1; }
done
[ "$missing" -eq 0 ] || exit 1

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/<name>.jsonl (name = ${runs[*]});"
echo "git state in $scratch/state-<name>.txt; then: bash $here/check.sh $scratch"

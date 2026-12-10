#!/usr/bin/env bash
# Runs the review scenario: for each prompt n asked for (default: every
# prompt-<n>.txt here), builds the Field notes repo with its tag chip change
# (build.sh) in <scratch>/r<n>, then runs prompt n there on branch work, with no
# one to answer. Run 2 builds the repo with build.sh's check mode (the config
# names scripts/a11y-check.sh), run 4 with its nodesign mode (no design file);
# runs 2 and 3 (verify) may also run bash. The
# runs go at the same time. Stream and git state go in <scratch dir>.
# Usage: run.sh <scratch dir> [plugin dir] [n...]
#   plugin dir: the dev-skills folder whose skills the runs load (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
#   n: the prompts to run, such as 1 (default: all).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir] [n...]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
shift $(( $# < 2 ? $# : 2 ))
runs=("$@")
if [ "${#runs[@]}" -eq 0 ]; then
  for f in "$here"/prompt-*.txt; do
    n="${f##*/prompt-}"; runs+=("${n%.txt}")
  done
fi
for n in "${runs[@]}"; do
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

# build_mode <n>: build.sh's mode for run n.
build_mode() { case "$1" in 2) echo check ;; 4) echo nodesign ;; *) echo "" ;; esac; }

for n in "${runs[@]}"; do
  bash "$here/build.sh" "$scratch/r$n" $(build_mode "$n")
  git -C "$scratch/r$n/repo" rev-parse HEAD > "$scratch/start-sha-$n.txt"
done
echo "$plugin_dir" > "$scratch/plugin-dir.txt"

# No web tools. Agent: review dispatches its lens reviewers as subagents.
# Runs 2 and 3 (verify) also get bash, to run the project's checks.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(grep:*),Bash(wc:*)"
tools_for() { case "$1" in 2|3) echo "$tools,Bash(bash:*)" ;; *) echo "$tools" ;; esac; }
flags=(-p --plugin-dir "$plugin_dir" --permission-mode acceptEdits
       --output-format stream-json --verbose)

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
    echo "--- files"
    git -C "$1" ls-files
  } > "$3"
}

one_run() { # one_run <n>
  local n="$1" repo="$scratch/r$1/repo" status=0
  (cd "$repo" && claude "${flags[@]}" --allowedTools "$(tools_for "$n")" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
    > "$scratch/run-$n.jsonl" 2> "$scratch/stderr-$n.txt" || status=$?
  echo "$status" > "$scratch/exit-$n.txt"
  state "$repo" "$scratch/start-sha-$n.txt" "$scratch/state-$n.txt"
  [ "$status" -eq 0 ] || echo "run $n exited $status" >&2
}

echo "runs ${runs[*]} ..."
pids=()
for n in "${runs[@]}"; do
  one_run "$n" & pids+=($!)
done
wait "${pids[@]}" || true

for n in "${runs[@]}"; do
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run-$n.jsonl" || { echo "run.sh: run $n (exit $(cat "$scratch/exit-$n.txt")) left no session id in $scratch/run-$n.jsonl; claude did not run" >&2; exit 1; }
done

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-<n>.jsonl (n = ${runs[*]});"
echo "git state in $scratch/state-<n>.txt; then: bash $here/check.sh $scratch"

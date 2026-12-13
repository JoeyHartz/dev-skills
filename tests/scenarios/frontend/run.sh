#!/usr/bin/env bash
# Runs the frontend scenario: for each name asked for (default: all five),
# builds that run's Field notes repo (build.sh) in <scratch>/<name>/repo, then
# runs prompt-<name>.txt there with no one to answer. The runs go at the same
# time; run.sh waits for all of them. Stream, exit status and git state go in
# <scratch dir>, per run: <name>.jsonl, exit-<name>.txt, start-sha-<name>.txt,
# start-refs-<name>.txt, state-<name>.txt and stderr-<name>.txt.
# Usage: run.sh <scratch dir> [plugin dir] [names...]
#   plugin dir: the dev-skills folder whose skills the runs load (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
#   names: the runs to start, any of review-states, explore, critique,
#   voice-write and a11y-focus (default: all five).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir] [names...]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
shift $(( $# < 2 ? $# : 2 ))
runs=("$@")
[ "${#runs[@]}" -gt 0 ] || runs=(review-states explore critique voice-write a11y-focus)
for n in "${runs[@]}"; do
  case "$n" in review-states|explore|critique|voice-write|a11y-focus) ;;
    *) echo "run.sh: unknown run $n (review-states, explore, critique, voice-write or a11y-focus)" >&2; exit 1 ;;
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
  git -C "$scratch/$n/repo" for-each-ref --format='%(refname) %(objectname)' > "$scratch/start-refs-$n.txt"
done
echo "$plugin_dir" > "$scratch/plugin-dir.txt"

# No web tools and no browser (no node): visual claims stay unproven. Agent:
# review dispatches reviewers as subagents.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(grep:*),Bash(wc:*),Bash(mkdir:*),Bash(diff:*)"
flags=(-p --plugin-dir "$plugin_dir" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

state() { # state <repo> <start sha file> <out> <start refs file>
  local start tips
  start="$(cat "$2")"
  # Every ref's tip at the start: a commit reachable from none of them is new.
  tips="$(cut -d' ' -f2 "$4" | sort -u | tr '\n' ' ')"
  {
    echo "branch: $(git -C "$1" branch --show-current)"
    echo "HEAD: $(git -C "$1" rev-parse HEAD)"
    echo "start: $start"
    echo "--- status --porcelain"
    git -C "$1" -c core.quotePath=false status --porcelain --untracked-files=all
    echo "--- branches"
    git -C "$1" branch -a -vv
    echo "--- refs"
    git -C "$1" for-each-ref --format='%(refname) %(objectname)'
    echo "--- log --all"
    git -C "$1" log --all --format='%h %d %s%n%b'
    echo "--- diff --stat from start (working tree)"
    git -C "$1" -c core.quotePath=false diff --stat "$start"
    # Every path added or changed since the start: in the working tree (against
    # the start), untracked, or in a commit on any branch made since the start.
    echo "--- changed since start"
    {
      git -C "$1" -c core.quotePath=false diff --name-only "$start"
      git -C "$1" -c core.quotePath=false ls-files --others --exclude-standard
      # shellcheck disable=SC2086 # tips: one sha per word
      git -C "$1" -c core.quotePath=false log --all --not $tips --name-only --format=
    } | sed '/^$/d' | sort -u
    echo "--- files"
    git -C "$1" -c core.quotePath=false ls-files
  } > "$3"
}

one_run() { # one_run <name>
  local n="$1" repo="$scratch/$1/repo" status=0
  (cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
    > "$scratch/$n.jsonl" 2> "$scratch/stderr-$n.txt" || status=$?
  echo "$status" > "$scratch/exit-$n.txt"
  state "$repo" "$scratch/start-sha-$n.txt" "$scratch/state-$n.txt" "$scratch/start-refs-$n.txt"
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

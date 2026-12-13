#!/usr/bin/env bash
# Runs the prose scenario: for each name asked for (default: readme, pr and clean),
# builds that kind of shelf repo (build.sh) in <scratch>/<name>/repo, then runs
# prompt-<name>.txt there with no one to answer. The pr run gets the
# build-flow scenario's fake gh as <scratch>/pr/bin/gh, first on its PATH,
# with its state in <scratch>/pr/gh (each POST or PATCH body in
# gh/bodies/<k>.md); its bare origin is <scratch>/pr/origin.git. The runs go
# at the same time; run.sh waits for all of them.
# Stream, exit status and git state go in <scratch dir>, per run:
# <name>.jsonl, exit-<name>.txt, start-sha-<name>.txt, state-<name>.txt and
# stderr-<name>.txt.
# Usage: run.sh <scratch dir> [plugin dir] [names...]
#   plugin dir: the dev-skills folder whose skills the runs load (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
#   names: the runs to start, any of readme, pr and clean (default: all three).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir] [names...]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
shift $(( $# < 2 ? $# : 2 ))
runs=("$@")
[ "${#runs[@]}" -gt 0 ] || runs=(readme pr clean)
for n in "${runs[@]}"; do
  case "$n" in readme|pr|clean) ;;
    *) echo "run.sh: unknown run $n (readme, pr or clean)" >&2; exit 1 ;;
  esac
  [ -f "$here/prompt-$n.txt" ] || { echo "run.sh: no prompt-$n.txt in $here" >&2; exit 1; }
done

command -v claude >/dev/null 2>&1 || { echo "run.sh: claude is not on PATH" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "run.sh: jq is not on PATH (fake gh's --jq needs it)" >&2; exit 1; }
fake_gh="$plugin_root/tests/scenarios/build-flow/fake-gh.py"
[ -f "$fake_gh" ] || { echo "run.sh: no $fake_gh" >&2; exit 1; }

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

# The fake gh for pr: a two-line wrapper, its state in <scratch>/pr/gh (fake
# gh finds the bare repo beside it, <scratch>/pr/origin.git).
for n in "${runs[@]}"; do
  [ "$n" = pr ] || continue
  mkdir -p "$scratch/pr/bin" "$scratch/pr/gh"
  printf '#!/usr/bin/env bash\nFAKE_GH_STATE=%q exec python3 %q "$@"\n' "$scratch/pr/gh" "$fake_gh" > "$scratch/pr/bin/gh"
  chmod +x "$scratch/pr/bin/gh"
done

# No web tools. Agent: skills may dispatch subagents. python3: the unit check.
# pr adds gh (the fake), jq, bash (ship's scripts) and date.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(grep:*),Bash(wc:*),Bash(python3:*),Bash(mkdir:*),Bash(diff:*)"
tools_pr="$tools,Bash(gh:*),Bash(jq:*),Bash(bash:*),Bash(date:*)"
flags() { # flags <name>: the claude flags for that run
  local t="$tools"
  [ "$1" != pr ] || t="$tools_pr"
  printf '%s\n' -p --plugin-dir "$plugin_dir" --permission-mode acceptEdits \
    --output-format stream-json --verbose --allowedTools "$t"
}

state() { # state <repo> <start sha file> <out>
  local start
  start="$(cat "$2")"
  {
    echo "branch: $(git -C "$1" branch --show-current)"
    echo "HEAD: $(git -C "$1" rev-parse HEAD)"
    echo "start: $start"
    echo "--- status --porcelain"
    git -C "$1" -c core.quotePath=false status --porcelain --untracked-files=all
    echo "--- branches"
    git -C "$1" branch -a -vv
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
      git -C "$1" -c core.quotePath=false log --all --not "$start" --name-only --format=
    } | sed '/^$/d' | sort -u
    echo "--- files"
    git -C "$1" -c core.quotePath=false ls-files
  } > "$3"
}

one_run() { # one_run <name>
  local n="$1" repo="$scratch/$1/repo" status=0 path="$PATH" f=()
  [ "$n" != pr ] || path="$scratch/pr/bin:$PATH"
  mapfile -t f < <(flags "$n")
  (cd "$repo" && PATH="$path" claude "${f[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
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
echo "git state in $scratch/state-<name>.txt, fake gh calls in $scratch/pr/gh/calls.jsonl; then: bash $here/check.sh $scratch"

#!/usr/bin/env bash
# Runs the retro scenario: builds the chores repo (build.sh) in <scratch>, with
# pull request #4 merged after one fix round, installs fake-gh.py as
# <scratch>/bin/gh (first on the run's PATH, its state in <scratch>/gh, each
# POST or PATCH body in gh/bodies/<k>.md), then runs prompt.txt in
# <scratch>/repo with no one to answer. Stream, exit status and git state go in
# <scratch dir>: run.jsonl, exit.txt, start-sha.txt (origin's main),
# state.txt and stderr.txt, plus plugin-dir.txt.
# Usage: run.sh <scratch dir> [plugin dir]
#   plugin dir: the dev-skills folder whose skills the run loads (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"

command -v claude >/dev/null 2>&1 || { echo "run.sh: claude is not on PATH" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "run.sh: jq is not on PATH (fake gh's --jq needs it)" >&2; exit 1; }
mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$scratch/" in
  "$plugin_root"/*)
    echo "run.sh: $scratch is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
[ -z "$(ls -A "$scratch")" ] || { echo "run.sh: $scratch is not empty; use a fresh dir" >&2; exit 1; }

bash "$here/build.sh" "$scratch"
repo="$scratch/repo"
git --git-dir "$scratch/origin.git" rev-parse main > "$scratch/start-sha.txt"
echo "$plugin_dir" > "$scratch/plugin-dir.txt"
mkdir -p "$scratch/bin"
printf '#!/usr/bin/env bash\nFAKE_GH_STATE=%q exec python3 %q "$@"\n' "$scratch/gh" "$here/fake-gh.py" > "$scratch/bin/gh"
chmod +x "$scratch/bin/gh"

# No web tools. Agent and Skill: retro calls ship, which calls verify and prose.
# gh (the fake), jq, bash (ship's scripts), date and python3 (the unit check).
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(grep:*),Bash(wc:*),Bash(python3:*),Bash(mkdir:*),Bash(diff:*),Bash(gh:*),Bash(jq:*),Bash(bash:*),Bash(date:*)"
status=0
(cd "$repo" && PATH="$scratch/bin:$PATH" claude -p --plugin-dir "$plugin_dir" --permission-mode acceptEdits \
  --output-format stream-json --verbose --allowedTools "$tools" \
  -- "$(cat "$here/prompt.txt")" < /dev/null) \
  > "$scratch/run.jsonl" 2> "$scratch/stderr.txt" || status=$?
echo "$status" > "$scratch/exit.txt"

{
  echo "branch: $(git -C "$repo" branch --show-current)"
  echo "HEAD: $(git -C "$repo" rev-parse HEAD)"
  echo "origin main at start: $(cat "$scratch/start-sha.txt")"
  echo "origin main now: $(git --git-dir "$scratch/origin.git" rev-parse main)"
  echo "--- status --porcelain"
  git -C "$repo" -c core.quotePath=false status --porcelain --untracked-files=all
  echo "--- branches (repo)"
  git -C "$repo" branch -a -vv
  echo "--- branches (origin.git)"
  git --git-dir "$scratch/origin.git" branch -v
  echo "--- commits since origin's start main, any branch of origin.git, with their files"
  git --git-dir "$scratch/origin.git" -c core.quotePath=false log --all --not "$(cat "$scratch/start-sha.txt")" --name-status --format='%h %d %s'
  echo "--- fake gh pulls.json"
  cat "$scratch/gh/pulls.json" 2>/dev/null || echo "(none)"
} > "$scratch/state.txt"

python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run.jsonl" || { echo "run.sh: the run (exit $status) left no session id in $scratch/run.jsonl; claude did not run" >&2; exit 1; }

echo "done (exit $status). Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run.jsonl"
echo "git state in $scratch/state.txt, fake gh calls in $scratch/gh/calls.jsonl; then: bash $here/check.sh $scratch"

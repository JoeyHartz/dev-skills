#!/usr/bin/env bash
# Runs the security scenario: builds the Crumb & Co. customer portal, seeded
# with three flaws (build.sh), in <scratch>/audit/repo, then runs
# prompt-audit.txt there with no one to answer. Stream, exit status and git
# state go in <scratch dir>: audit.jsonl, exit-audit.txt, start-sha-audit.txt,
# state-audit.txt and stderr-audit.txt; the leaked key's value is in
# audit/secret.txt, outside the repo, for check.sh.
# Usage: run.sh <scratch dir> [plugin dir]
#   plugin dir: the dev-skills folder whose skills the run loads (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixture always comes from this checkout.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
n=audit
[ -f "$here/prompt-$n.txt" ] || { echo "run.sh: no prompt-$n.txt in $here" >&2; exit 1; }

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

bash "$here/build.sh" "$scratch/$n"
git -C "$scratch/$n/repo" rev-parse HEAD > "$scratch/start-sha-$n.txt"
echo "$plugin_dir" > "$scratch/plugin-dir.txt"

# No web tools. Agent: the audit may dispatch subagents.
# python3: the unit check.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(grep:*),Bash(wc:*),Bash(python3:*),Bash(mkdir:*),Bash(diff:*)"
flags=(-p --plugin-dir "$plugin_dir" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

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

echo "run $n ..."
status=0
(cd "$scratch/$n/repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
  > "$scratch/$n.jsonl" 2> "$scratch/stderr-$n.txt" || status=$?
echo "$status" > "$scratch/exit-$n.txt"
state "$scratch/$n/repo" "$scratch/start-sha-$n.txt" "$scratch/state-$n.txt"
[ "$status" -eq 0 ] || echo "run $n exited $status" >&2

python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/$n.jsonl" || { echo "run.sh: run $n (exit $status) left no session id in $scratch/$n.jsonl; claude did not run" >&2; exit 1; }

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/$n.jsonl;"
echo "git state in $scratch/state-$n.txt; then: bash $here/check.sh $scratch"

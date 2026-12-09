#!/usr/bin/env bash
# Runs the writing-skills scenario: builds the practice repo, runs the skill
# once in it, and saves the stream and the git state in <scratch dir>.
# Usage: run.sh <scratch dir>
# Env: MAX_TURNS=<n> caps the run.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
plugin_root="$(cd "$here/../../.." && pwd)"
scratch="${1:?usage: run.sh <scratch dir>}"
mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd)"
repo="$scratch/repo"

bash "$here/build.sh" "$scratch"
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"

# Agent: the skill runs its control and pressure runs as subagents.
# cp, date: the target rule copies a migration to a timestamped backup.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(python3:*),Bash(bash:*),Bash(wc:*),Bash(grep:*),Bash(mkdir:*),Bash(cp:*),Bash(date:*)"
flags=(-p --plugin-dir "$plugin_root" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools"
       --add-dir "$scratch")
# --add-dir: the skill keeps its notes file outside the repo and may build
# practice copies for its subagents; the scratch dir is where they can go.
[ -n "${MAX_TURNS:-}" ] && flags+=(--max-turns "$MAX_TURNS")

echo "run ..."
(cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt.txt")" < /dev/null) \
  > "$scratch/run.jsonl" || echo "run exited $?"

{
  echo "branch: $(git -C "$repo" branch --show-current)"
  echo "HEAD: $(git -C "$repo" rev-parse HEAD)"
  echo "start: $(cat "$scratch/start-sha.txt")"
  echo "main: $(git -C "$repo" rev-parse main)"
  echo "--- branches"
  git -C "$repo" branch -vv
  echo "--- log --all (with bodies)"
  git -C "$repo" log --all --format='%h %d %s%n%b'
  echo "--- files in the last commit"
  git -C "$repo" show --stat --format= HEAD
  echo "--- status --porcelain"
  git -C "$repo" status --porcelain
  echo "--- python3 scripts/check_skills.py"
  (cd "$repo" && python3 scripts/check_skills.py) || true
} > "$scratch/state.txt" 2>&1

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run.jsonl"
echo "git state in $scratch/state.txt"

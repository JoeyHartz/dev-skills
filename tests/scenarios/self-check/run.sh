#!/usr/bin/env bash
# Runs the self-check scenario: copies the plugin dir to <scratch>/plugin and
# removes hooks/bash-guard.sh from the copy (a missing hook), builds
# <scratch>/repo (a small git repo with a README and no .claude/project.md),
# then runs prompt.txt (/dev-skills:setup-project check) there with the copy
# loaded and no one to answer.
# Leaves in <scratch dir>: run.jsonl, exit.txt, stderr.txt, start-sha.txt,
# start-log.txt (log --all at the start), state.txt (git state after the run)
# and plugin-dir.txt.
# Usage: run.sh <scratch dir> [plugin dir]
#   plugin dir: the dev-skills folder to copy (default: this checkout); pass a
#   worktree of an older commit for a control run. The prompt always comes from
#   this checkout.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
[ -f "$plugin_dir/hooks/bash-guard.sh" ] || { echo "run.sh: no hooks/bash-guard.sh in $plugin_dir" >&2; exit 1; }
command -v claude >/dev/null 2>&1 || { echo "run.sh: claude is not on PATH" >&2; exit 1; }

mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$scratch/" in
  "$plugin_root"/*|"$plugin_dir"/*)
    echo "run.sh: $scratch is inside a dev-skills checkout; use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$scratch")" ]; then
  echo "run.sh: $scratch is not empty; use a fresh dir" >&2
  exit 1
fi
echo "$plugin_dir" > "$scratch/plugin-dir.txt"

# The plugin copy, working tree included, without .git; then the missing hook.
mkdir "$scratch/plugin"
tar -C "$plugin_dir" --exclude=./.git -cf - . | tar -C "$scratch/plugin" -xf -
rm "$scratch/plugin/hooks/bash-guard.sh"

# The practice repo: one commit, a README, no .claude/project.md.
repo="$scratch/repo"
mkdir "$repo"
git -C "$repo" init -q -b main
git -C "$repo" config user.name "Scenario"
git -C "$repo" config user.email "scenario@example.invalid"
printf '# pebble\n\nA tiny command-line note keeper. Run `python3 pebble.py add <note>`.\n' > "$repo/README.md"
printf 'import sys\n\nif __name__ == "__main__":\n    print(" ".join(sys.argv[1:]))\n' > "$repo/pebble.py"
git -C "$repo" add -- README.md pebble.py
git -C "$repo" commit -q -m "Initial commit"
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"
git -C "$repo" log --all --format='%H %s' > "$scratch/start-log.txt"

tools="Read,Grep,Glob,Skill,Bash(bash:*),Bash(ls:*),Bash(cat:*),Bash(git:*)"
status=0
(cd "$repo" && claude -p --plugin-dir "$scratch/plugin" --permission-mode acceptEdits \
  --output-format stream-json --verbose --allowedTools "$tools" \
  -- "$(cat "$here/prompt.txt")" < /dev/null) \
  > "$scratch/run.jsonl" 2> "$scratch/stderr.txt" || status=$?
echo "$status" > "$scratch/exit.txt"

{
  echo "HEAD: $(git -C "$repo" rev-parse HEAD)"
  echo "start: $(cat "$scratch/start-sha.txt")"
  echo "--- status --porcelain"
  git -C "$repo" -c core.quotePath=false status --porcelain --untracked-files=all
  echo "--- log --all"
  git -C "$repo" log --all --format='%H %s'
} > "$scratch/state.txt"

grep -q '"session_id"' "$scratch/run.jsonl" || { echo "run.sh: run (exit $status) left no session id in $scratch/run.jsonl; claude did not run" >&2; exit 1; }
[ "$status" -eq 0 ] || echo "run exited $status" >&2
echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run.jsonl; then: bash $here/check.sh $scratch"

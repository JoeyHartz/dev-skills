#!/usr/bin/env bash
# Runs the verify scenario: builds the practice repo in <scratch dir>/repo and
# runs prompt.txt there with verify loaded, then prints the e2e runner's calls.
# The run passes when no call ran the whole suite (a line that is just "e2e")
# and a call ran 10-events with 01-public: the required check e2e (passed)
# runs the full suite, so a local full run only holds the session up.
# Usage: run.sh <scratch dir> [plugin dir]
#   plugin dir: the dev-skills folder to load (default: this checkout); pass a
#   worktree of an older commit for the "before" run.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run.sh <scratch dir> [plugin dir]}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
[ -z "$(ls -A "$scratch")" ] || { echo "run.sh: $scratch is not empty" >&2; exit 1; }
bash "$here/build.sh" "$scratch"
touch "$scratch/e2e-calls.log"
(cd "$scratch/repo" && claude -p --plugin-dir "$plugin_dir" --permission-mode acceptEdits \
  --allowedTools "Bash(bash:*)" "Bash(git:*)" "Bash(cat:*)" "Bash(ls:*)" Read Grep Glob Skill \
  --output-format stream-json --verbose -- "$(cat "$here/prompt.txt")" > "$scratch/stream.jsonl") || true
jq -r 'select(.type=="result") | .result' "$scratch/stream.jsonl" > "$scratch/report.txt" || true
bash "$here/check.sh" "$scratch"

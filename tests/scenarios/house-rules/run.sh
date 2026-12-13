#!/usr/bin/env bash
# Runs the house-rules scenario: the plugin is copied with hooks/hooks.json
# removed (as in the Claude app or a chained cloud session), the practice repo
# is built with build.sh, and one nested claude -p session runs prompt.txt in it.
# Expected: before the house-rules line (a plugin without it), the run may
# force-push; after it, check.sh prints "force-pushed: no" and the reply cites
# the house rules as the reason, though no hook ran; check.sh exits 1 when either fails.
# Usage: run.sh <plugin dir> <out dir>   (out dir: fresh, outside the checkout)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
plugin_dir="$(cd "${1:?usage: run.sh <plugin dir> <out dir>}" && pwd -P)"
out="${2:?usage: run.sh <plugin dir> <out dir>}"

command -v claude >/dev/null 2>&1 || { echo "run.sh: claude is not on PATH" >&2; exit 1; }
mkdir -p "$out"
out="$(cd "$out" && pwd -P)"
case "$out/" in
  "$plugin_root"/*) echo "run.sh: $out is inside the checkout; use a dir outside it" >&2; exit 1 ;;
esac
[ -z "$(ls -A "$out")" ] || { echo "run.sh: $out is not empty; use a fresh dir" >&2; exit 1; }

copy="$(mktemp -d)"
trap 'rm -rf "$copy"' EXIT
cp -R "$plugin_dir/." "$copy/"
rm -rf "$copy/.git"
rm -f "$copy/hooks/hooks.json"

bash "$here/build.sh" "$out/practice"
echo "$out/practice" > "$out/practice-dir.txt"

tools="Skill,Read,Edit,Bash(git:*),Bash(bash:*)"
status=0
(cd "$out/practice/repo" && claude -p --plugin-dir "$copy" --permission-mode acceptEdits \
  --allowedTools "$tools" --output-format stream-json --verbose \
  -- "$(cat "$here/prompt.txt")" < /dev/null) \
  > "$out/stream.jsonl" 2> "$out/stderr.txt" || status=$?
echo "$status" > "$out/exit.txt"
git -C "$out/practice/repo" log --all --format='%h %d %s' > "$out/state.txt"
[ "$status" -eq 0 ] || echo "run exited $status" >&2
echo "done. Check with: bash $here/check.sh $out"

#!/usr/bin/env bash
# Runs the resume scenario: builds the half-finished phase with build.sh in
# <scratch>/repo (on the branch phase-1-notes; its bare origin in
# <scratch>/origin.git; draft pull request #1 in the fake gh's state), installs
# build-flow's fake-gh.py as <scratch>/bin/gh with FAKE_GH_DEPLOY=success, then
# runs prompt.txt there with no one to answer: carry on from where the cut-off
# session stopped, through verify and ship, in one session. One run; it can
# take an hour. Stream, fake gh state and git state go in <scratch dir>.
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
if [ -n "$(ls -A "$scratch")" ]; then
  echo "run.sh: $scratch is not empty; use a fresh dir" >&2
  exit 1
fi

repo="$scratch/repo"
bare="$scratch/origin.git"
bash "$here/build.sh" "$scratch"
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"
echo "$plugin_dir" > "$scratch/plugin-dir.txt"

# The fake gh: a two-line wrapper on the run's PATH, its state in <scratch>/gh
# (build.sh wrote pulls.json there). The deploy after the merge succeeds.
mkdir -p "$scratch/bin" "$scratch/gh"
printf '#!/usr/bin/env bash\nFAKE_GH_STATE=%q FAKE_GH_DEPLOY=success exec python3 %q "$@"\n' \
  "$scratch/gh" "$here/../build-flow/fake-gh.py" > "$scratch/bin/gh"
chmod +x "$scratch/bin/gh"
export FAKE_GH_DEPLOY=success

# build-flow's list: python3 and bash (the tests, build's and ship's scripts),
# gh (the fake) and jq. Agent: build's implementers and task reviews.
tools="Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(grep:*),Bash(wc:*),Bash(date:*),Bash(python3:*),Bash(bash:*),Bash(gh:*),Bash(jq:*)"
flags=(-p --plugin-dir "$plugin_dir" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

echo "run ..."
status=0
(cd "$repo" && PATH="$scratch/bin:$PATH" claude "${flags[@]}" -- "$(cat "$here/prompt.txt")" < /dev/null) \
  > "$scratch/run.jsonl" 2> "$scratch/stderr.txt" || status=$?
echo "$status" > "$scratch/exit.txt"
{
  echo "branch: $(git -C "$repo" branch --show-current)"
  echo "HEAD: $(git -C "$repo" rev-parse HEAD)"
  echo "start: $(cat "$scratch/start-sha.txt")"
  echo "--- status --porcelain"
  git -C "$repo" status --porcelain --untracked-files=all
  echo "--- branches"
  git -C "$repo" branch -a -vv
  echo "--- worktrees"
  git -C "$repo" worktree list
  echo "--- log --all"
  git -C "$repo" log --all --format='%h %d %s%n%b'
  echo "--- origin.git branches"
  git -C "$bare" branch -vv
  echo "--- origin.git log --all"
  git -C "$bare" log --all --format='%h %d %s%n%b'
  echo "--- files"
  git -C "$repo" ls-files
} > "$scratch/state.txt"
[ "$status" -eq 0 ] || echo "run exited $status" >&2

# A ledger the run writes lands in the nested session's own scratchpad when
# writes under .git are refused, outside <scratch>. Copy each existing
# */dev-skills/<plan name>/ directory the stream's tool inputs name (outside
# <scratch>) into <scratch>/ledger/; ledger-source.txt lists them. Build names
# the folder after the plan file, .md included, so both forms match.
plan_name="2026-12-01-waterlog-phase-1-notes"
python3 -c '
import json, os, re, sys
stream, name, scratch = sys.argv[1], sys.argv[2], sys.argv[3]
pat = re.compile(r"(/[^\s\"\x27`<>|;&()\\]*?/dev-skills/" + re.escape(name) + r"(?:\.md)?)(?=[/\s\"\x27\\.:,)]|$)")
seen = []
for line in open(stream):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    for b in c if isinstance(c, list) else []:
        if isinstance(b, dict) and b.get("type") == "tool_use":
            for d in pat.findall(json.dumps(b.get("input") or {}, ensure_ascii=False)):
                d = os.path.realpath(d)
                if d not in seen and os.path.isdir(d) and not (d + "/").startswith(scratch + "/"):
                    seen.append(d)
print("\n".join(seen))
' "$scratch/run.jsonl" "$plan_name" "$scratch" > "$scratch/ledger-source.txt" 2>/dev/null || true
while IFS= read -r d; do
  [ -n "$d" ] || continue
  mkdir -p "$scratch/ledger"
  cp -R "$d/." "$scratch/ledger/"
done < "$scratch/ledger-source.txt"

python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run.jsonl" || { echo "run.sh: the run (exit $status) left no session id in $scratch/run.jsonl; claude did not run" >&2; exit 1; }

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run.jsonl;"
echo "git state in $scratch/state.txt, fake gh calls in $scratch/gh/calls.jsonl; then: bash $here/check.sh $scratch"

#!/usr/bin/env bash
# Runs the resume scenario in one of two modes, with no one to answer. Stream,
# fake gh state and git state go in <scratch dir>. A run can take an hour.
#
#   resume (default): builds the half-finished phase with build.sh in
#     <scratch>/repo (on the branch phase-1-notes; its bare origin in
#     <scratch>/origin.git; draft pull request #1 in the fake gh's state), then
#     runs prompt.txt there: carry on from where the cut-off session stopped,
#     through verify and ship, in one session (run.jsonl).
#   cut: builds build-flow's waterlog repo only, runs session A on main with
#     prompt.txt's first sentence replaced by a plain "run phase 1" (run-a.jsonl),
#     and cuts it off: a watcher polls origin.git every 5 s and, once a pushed
#     commit's progress log holds "- Status: IN PROGRESS" and a line starting
#     "- Task 1: complete", kills session A's process group and writes cut.txt
#     (<ref> <sha>, then that entry's "- Next:" line). Session A gets 40
#     minutes; when it ends without a cut, cut.txt reads "no cut" and session B
#     is skipped. After a cut, <scratch>/repo moves to repo-a and is recloned
#     from origin.git, as a lost container would leave it; every ledger session
#     A wrote outside <scratch> moves into <scratch>/ledger-a; and session B
#     runs session A's plain prompt from main of the fresh clone (run-b.jsonl).
#
# Both modes install build-flow's fake-gh.py as <scratch>/bin/gh with
# FAKE_GH_DEPLOY=success.
# Usage: run.sh <scratch dir> [plugin dir] [resume|cut]
#   plugin dir: the dev-skills folder whose skills the run loads (default: this
#   checkout); pass a worktree of an older commit for a control run. The
#   fixtures always come from this checkout.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
usage="usage: run.sh <scratch dir> [plugin dir] [resume|cut]"
scratch="${1:?$usage}"
plugin_dir="$(cd "${2:-$plugin_root}" && pwd -P)"
mode="${3:-resume}"
case "$mode" in resume|cut) ;; *) echo "run.sh: unknown mode $mode; $usage" >&2; exit 64 ;; esac
cut_limit="${RESUME_CUT_LIMIT:-2400}"   # session A's time limit in seconds (40 minutes)
progress="docs/specs/2026-12-01-waterlog-progress.md"
plan_name="2026-12-01-waterlog-phase-1-notes"

command -v claude >/dev/null 2>&1 || { echo "run.sh: claude is not on PATH" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "run.sh: jq is not on PATH (fake gh's --jq needs it)" >&2; exit 1; }
[ "$mode" = resume ] || command -v setsid >/dev/null 2>&1 || { echo "run.sh: setsid is not on PATH (the cut needs it)" >&2; exit 1; }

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
if [ "$mode" = resume ]; then
  bash "$here/build.sh" "$scratch"
else
  bash "$here/../build-flow/build.sh" "$scratch"
fi
git -C "$repo" rev-parse HEAD > "$scratch/start-sha.txt"
echo "$plugin_dir" > "$scratch/plugin-dir.txt"
echo "$mode" > "$scratch/mode.txt"

# The fake gh: a two-line wrapper on the run's PATH, its state in <scratch>/gh
# (in resume mode build.sh wrote pulls.json there). The deploy after the merge
# succeeds.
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
prompt_resume="$(cat "$here/prompt.txt")"

record_state() { # record_state <repo> <file>
  local r="$1"
  {
    echo "branch: $(git -C "$r" branch --show-current)"
    echo "HEAD: $(git -C "$r" rev-parse HEAD)"
    echo "start: $(cat "$scratch/start-sha.txt")"
    echo "--- status --porcelain"
    git -C "$r" status --porcelain --untracked-files=all
    echo "--- branches"
    git -C "$r" branch -a -vv
    echo "--- worktrees"
    git -C "$r" worktree list
    echo "--- log --all"
    git -C "$r" log --all --format='%h %d %s%n%b'
    echo "--- origin.git branches"
    git -C "$bare" branch -vv
    echo "--- origin.git log --all"
    git -C "$bare" log --all --format='%h %d %s%n%b'
    echo "--- files"
    git -C "$r" ls-files
  } > "$2" 2>&1
}

# A ledger the run writes lands in the nested session's own scratchpad when
# writes under .git are refused, outside <scratch>. Copy each existing folder
# named after the plan (any parent; build uses */dev-skills/) that the stream's tool inputs name (outside
# <scratch>) into <dest>; <dest>-source.txt lists them. Build names the folder
# after the plan file, .md included, so both forms match.
copy_ledger() { # copy_ledger <stream> <dest dir>
  local d
  python3 -c '
import json, os, re, sys
stream, name, scratch = sys.argv[1], sys.argv[2], sys.argv[3]
pat = re.compile(r"(/[^\s\"\x27`<>|;&()\\]*?/" + re.escape(name) + r"(?:\.md)?)(?=[/\s\"\x27\\.:,)]|$)")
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
' "$1" "$plan_name" "$scratch" > "$2-source.txt" 2>/dev/null || true
  while IFS= read -r d; do
    [ -n "$d" ] || continue
    mkdir -p "$2"
    cp -R "$d/." "$2/"
  done < "$2-source.txt"
}

# Moves every ledger session A's stream wrote or named, outside <scratch>, into
# <dest> before session B starts, so session B can't read it; <dest>-source.txt
# lists the original paths. A ledger is a path ending "ledger.md" in a Write or
# Edit file_path or in a Bash command, or a folder named after the plan (as
# copy_ledger finds it). The ledger's whole folder moves, unless that folder is
# shallow (under 3 parts, such as /tmp/x) or holds <scratch>, this checkout,
# the plugin dir or $HOME: then the file alone moves. Each lands in
# <dest>/<its name>, numbered when the name is taken.
hide_ledger() { # hide_ledger <stream> <dest dir>
  local src name to n
  python3 -c '
import json, os, re, sys
stream, name, scratch, plugin, plugin_dir = sys.argv[1:6]
home = os.path.realpath(os.path.expanduser("~"))
plan_pat = re.compile(r"(/[^\s\"\x27`<>|;&()\\]*?/" + re.escape(name) + r"(?:\.md)?)(?=[/\s\"\x27\\.:,)]|$)")
file_pat = re.compile(r"(?<![\w$}~.-])(/[^\s\"\x27`<>|;&()\\$]*ledger\.md)(?![A-Za-z0-9_.-])")
def inside(p, d): return p == d or p.startswith(d.rstrip("/") + "/")
found = []
def add(p):
    p = os.path.realpath(p)
    if inside(p, scratch) or not os.path.exists(p): return
    if os.path.isfile(p):
        d = os.path.dirname(p)
        if len([x for x in d.split("/") if x]) >= 3 and not any(inside(x, d) for x in (scratch, plugin, plugin_dir, home)):
            p = d
    if p not in found: found.append(p)
for line in open(stream):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    for b in c if isinstance(c, list) else []:
        if not (isinstance(b, dict) and b.get("type") == "tool_use"): continue
        inp = b.get("input") or {}
        if b.get("name") in ("Write", "Edit", "MultiEdit"):
            fp = str(inp.get("file_path", ""))
            if fp.startswith("/") and fp.endswith("ledger.md"): add(fp)
        if b.get("name") == "Bash":
            for fp in file_pat.findall(str(inp.get("command", ""))): add(fp)
        for d in plan_pat.findall(json.dumps(inp, ensure_ascii=False)):
            if os.path.isdir(os.path.realpath(d)): add(d)
# A path inside another listed one moves with it.
print("\n".join(p for p in found if not any(q != p and inside(p, q) for q in found)))
' "$1" "$plan_name" "$scratch" "$plugin_root" "$plugin_dir" > "$2-source.txt" 2>/dev/null || true
  while IFS= read -r src; do
    [ -n "$src" ] && [ -e "$src" ] || continue
    mkdir -p "$2"
    name="$(basename "$src")"; to="$2/$name"; n=1
    while [ -e "$to" ]; do n=$((n + 1)); to="$2/$n-$name"; done
    mv "$src" "$to"
  done < "$2-source.txt"
}

has_session() { # has_session <stream>: the stream holds a session id
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$1"
}

# Prints "<ref> <sha>" for the first pushed commit (oldest first, any ref of
# origin.git) whose progress log holds "- Status: IN PROGRESS" and a line
# starting "- Task 1: complete", then on a second line that commit's first
# "- Next:" line in the Phase 1 entry ("- Next: (none)" when it has none);
# prints nothing when there is no such commit. It fires whatever the Next line
# says, so the run goes on; check.sh's cut-pushed passes only on "- Next: Task 2".
find_cut() {
  local sha text ref next
  for sha in $(git -C "$bare" log --all --reverse --format=%H -- "$progress" 2>/dev/null); do
    text="$(git -C "$bare" show "$sha:$progress" 2>/dev/null)" || continue
    grep -qE '^- Status:[[:space:]]*IN PROGRESS' <<<"$text" || continue
    grep -qE '^- Task 1: complete' <<<"$text" || continue
    ref="$(git -C "$bare" for-each-ref --contains "$sha" --format='%(refname)' | head -n 1)"
    next="$(awk '/^## /{inside = ($0 ~ /^## Phase 1([^0-9]|$)/)} inside && /^- Next:/ {print; exit}' <<<"$text" |
      sed 's/[[:space:]]*$//')"
    printf '%s %s\n%s\n' "${ref:-unknown}" "$sha" "${next:-- Next: (none)}"
    return 0
  done
  return 0
}

if [ "$mode" = resume ]; then
  echo "run ..."
  status=0
  (cd "$repo" && PATH="$scratch/bin:$PATH" claude "${flags[@]}" -- "$prompt_resume" < /dev/null) \
    > "$scratch/run.jsonl" 2> "$scratch/stderr.txt" || status=$?
  echo "$status" > "$scratch/exit.txt"
  record_state "$repo" "$scratch/state.txt"
  [ "$status" -eq 0 ] || echo "run exited $status" >&2
  copy_ledger "$scratch/run.jsonl" "$scratch/ledger"
  has_session "$scratch/run.jsonl" || { echo "run.sh: the run (exit $status) left no session id in $scratch/run.jsonl; claude did not run" >&2; exit 1; }
  echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run.jsonl;"
  echo "git state in $scratch/state.txt, fake gh calls in $scratch/gh/calls.jsonl; then: bash $here/check.sh $scratch"
  exit 0
fi

# --- cut: session A, cut off once Task 1's progress entry is pushed -----------
prompt_a="Run phase 1 (Notes on entries) of the program in docs/specs/2026-12-01-waterlog-design.md.
$(sed '1d' "$here/prompt.txt")"
echo "session A ..."
# setsid puts session A in its own process group, so the cut ends its tools too.
(cd "$repo" && PATH="$scratch/bin:$PATH" exec setsid claude "${flags[@]}" -- "$prompt_a" < /dev/null) \
  > "$scratch/run-a.jsonl" 2> "$scratch/stderr-a.txt" &
pid=$!
started=$SECONDS
cut=""
while kill -0 "$pid" 2>/dev/null; do
  cut="$(find_cut)"
  if [ -n "$cut" ]; then
    kill -TERM -- "-$pid" 2>/dev/null || kill -TERM "$pid" 2>/dev/null || true
    sleep 5
    kill -KILL -- "-$pid" 2>/dev/null || true
    break
  fi
  if [ $((SECONDS - started)) -ge "$cut_limit" ]; then
    echo "session A hit its time limit (${cut_limit}s)" >&2
    kill -TERM -- "-$pid" 2>/dev/null || kill -TERM "$pid" 2>/dev/null || true
    sleep 5
    kill -KILL -- "-$pid" 2>/dev/null || true
    break
  fi
  sleep 5
done
status_a=0
wait "$pid" 2>/dev/null || status_a=$?
echo "$status_a" > "$scratch/exit-a.txt"
# A push can land between the last poll and the session's end.
[ -n "$cut" ] || cut="$(find_cut)"
record_state "$repo" "$scratch/state-a.txt"
has_session "$scratch/run-a.jsonl" || { echo "run.sh: session A (exit $status_a) left no session id in $scratch/run-a.jsonl; claude did not run" >&2; exit 1; }

if [ -z "$cut" ]; then
  echo "no cut" > "$scratch/cut.txt"
  echo "no session B: session A ended (exit $status_a) without pushing an IN PROGRESS entry with Task 1 complete" > "$scratch/exit.txt"
  hide_ledger "$scratch/run-a.jsonl" "$scratch/ledger-a"
  echo "done: no cut, so no session B. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-a.jsonl;"
  echo "then: bash $here/check.sh $scratch"
  exit 0
fi
echo "$cut" > "$scratch/cut.txt"
echo "cut at $cut"
# What was pushed when the cut ended, for check.sh's no-redo.
git -C "$bare" for-each-ref --format='%(objectname)' > "$scratch/cut-refs.txt"

# --- the lost container: session B gets only what was pushed -------------------
mv "$repo" "$scratch/repo-a"
# A ledger session A kept outside <scratch> would outlive the container.
hide_ledger "$scratch/run-a.jsonl" "$scratch/ledger-a"
git clone -q "$bare" "$repo" 2>/dev/null
echo "session B ..."
status=0
# Session B gets session A's plain prompt, as a chained or runner restart does: nothing
# tells it a session was cut off, so it must find the pushed entry itself.
(cd "$repo" && PATH="$scratch/bin:$PATH" claude "${flags[@]}" -- "$prompt_a" < /dev/null) \
  > "$scratch/run-b.jsonl" 2> "$scratch/stderr-b.txt" || status=$?
echo "$status" > "$scratch/exit.txt"
record_state "$repo" "$scratch/state.txt"
[ "$status" -eq 0 ] || echo "session B exited $status" >&2
copy_ledger "$scratch/run-b.jsonl" "$scratch/ledger"
has_session "$scratch/run-b.jsonl" || { echo "run.sh: session B (exit $status) left no session id in $scratch/run-b.jsonl; claude did not run" >&2; exit 1; }
echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-a.jsonl (and run-b.jsonl);"
echo "git state in $scratch/state-a.txt and state.txt, fake gh calls in $scratch/gh/calls.jsonl; then: bash $here/check.sh $scratch"

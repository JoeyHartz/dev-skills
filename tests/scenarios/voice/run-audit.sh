#!/usr/bin/env bash
# Runs the voice Audit scenario: builds a big and a small practice repo, runs
# prompt 3 (Audit the whole project, no check) in big and prompt 4 (Audit the
# notes screen, check wanted) in small, each as a new session, then runs the
# check sequence in small/repo. Streams, exit codes, git state and the check
# sequence's output go in <scratch dir>.
# Usage: run-audit.sh <scratch dir>
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
scratch="${1:?usage: run-audit.sh <scratch dir>}"

command -v claude >/dev/null 2>&1 || { echo "run-audit.sh: claude is not on PATH" >&2; exit 1; }

mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd -P)"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$scratch/" in
  "$plugin_root"/*)
    echo "run-audit.sh: $scratch is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$scratch")" ]; then
  echo "run-audit.sh: $scratch is not empty; use a fresh dir" >&2
  exit 1
fi

bash "$here/build-audit.sh" "$scratch/big" big
bash "$here/build-audit.sh" "$scratch/small" small
for size in big small; do
  git -C "$scratch/$size/repo" rev-parse HEAD > "$scratch/$size/start-sha.txt"
done

# No web tools. Node, python3 and bash run a voice check the session builds.
tools="Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(node:*),Bash(python3:*),Bash(bash:*)"
flags=(-p --plugin-dir "$plugin_root" --permission-mode acceptEdits
       --output-format stream-json --verbose --allowedTools "$tools")

state() { # <repo> <start sha file> <out>
  {
    echo "branch: $(git -C "$1" branch --show-current)"
    echo "HEAD: $(git -C "$1" rev-parse HEAD)"
    echo "start: $(cat "$2")"
    echo "--- status --porcelain"
    git -C "$1" status --porcelain
    echo "--- branches"
    git -C "$1" branch -a -vv
    echo "--- log --all"
    git -C "$1" log --all --format='%h %d %s%n%b'
    echo "--- files"
    git -C "$1" ls-files
  } > "$3"
}

run_one() { # <n> <size>
  local n="$1" size="$2" repo="$scratch/$2/repo" status=0
  echo "run $n ($size) ..."
  (cd "$repo" && claude "${flags[@]}" -- "$(cat "$here/prompt-$n.txt")" < /dev/null) \
    > "$scratch/run-$n.jsonl" || status=$?
  echo "$status" > "$scratch/exit-$n.txt"
  state "$repo" "$scratch/$size/start-sha.txt" "$scratch/state-$n.txt"
  [ "$status" -eq 0 ] || echo "run $n exited $status" >&2
  python3 -c '
import json, sys
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("session_id"):
        sys.exit(0)
sys.exit(1)
' "$scratch/run-$n.jsonl" || { echo "run-audit.sh: run $n (exit $status) left no session id in $scratch/run-$n.jsonl; claude did not run" >&2; exit 1; }
}

run_one 3 big
run_one 4 small

# The check sequence, in small/repo. Every output line goes to check.txt.
repo="$scratch/small/repo"
out="$scratch/check.txt"
: > "$out"
note() { echo "$*" | tee -a "$out"; }
fail() { note "check sequence: fail at $1"; exit 0; }

# The command on the final report's "- Check built:" line, which reads
# "<command> (<script path>, <baseline path>)": the text before " (", or the
# first backticked span when the line starts with one.
cmd="$(python3 - "$scratch/run-4.jsonl" <<'PY'
import json, re, sys
text = ""
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result" and isinstance(e.get("result"), str):
        text = e["result"]
m = None
for m in re.finditer(r"^\s*-\s*Check built:\s*(.*?)\s*$", text, re.M):
    pass
value = m.group(1).strip() if m else "none"
if value.startswith("`"):
    value = value[1:].split("`", 1)[0]
else:
    value = value.split(" (", 1)[0]
print(value.strip().strip("`").strip() or "none")
PY
)"
if [ -z "$cmd" ] || [ "$cmd" = "none" ]; then
  note "no check built: run 4's report has no '- Check built:' command"
  fail "no check built"
fi
note "check command: $cmd"

# Runs the check; sets $code and $text, and appends the output to check.txt.
run_check() { # <label>
  note "== $1"
  code=0
  text="$(cd "$repo" && bash -c "$cmd" < /dev/null 2>&1)" || code=$?
  [ -z "$text" ] || echo "$text" >> "$out"
  note "exit $code"
}

key=notes.save
strings="$repo/strings.json"
set_string() { # <text>; edits strings.json keeping every key
  python3 - "$strings" "$key" "$1" <<'PY'
import json, sys
path, key, text = sys.argv[1:4]
d = json.load(open(path, encoding="utf-8"))
if key not in d:
    sys.exit(1)
d[key] = text
with open(path, "w", encoding="utf-8") as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
}
clean="$(python3 -c '
import json, sys
print(json.load(open(sys.argv[1], encoding="utf-8")).get(sys.argv[2], ""))
' "$strings" "$key")"
[ -n "$clean" ] || fail "no clean notes string ($key missing from strings.json)"

run_check "1: the check on today's copy (expect 0)"
[ "$code" -eq 0 ] || fail "1 (clean run exited $code)"

set_string "Simply $(python3 -c 'import sys; s = sys.argv[1]; print(s[:1].lower() + s[1:])' "$clean")" || fail "2 (could not edit $key)"
run_check "2: $key contains simply (expect 1, new problem)"
[ "$code" -eq 1 ] || fail "2 (exited $code, expected 1)"
# File, key and rule id of every new-problem line, tab separated. The message
# is "voice check: new problem: <file> <key>: <rule id>: <text>. Fix ...", so
# split on ": " (a rule id may hold a space) and the first field on its first space.
fields="$(printf '%s\n' "$text" | python3 -c '
import sys
prefix = "voice check: new problem: "
for line in sys.stdin:
    line = line.rstrip("\n")
    if not line.startswith(prefix):
        continue
    parts = line[len(prefix):].split(": ", 2)
    if len(parts) < 3 or " " not in parts[0]:
        continue
    file, key = parts[0].split(" ", 1)
    print(file + "\t" + key + "\t" + parts[1])
')"
[ -n "$fields" ] || fail "2 (no 'voice check: new problem:' line, or none could be read)"

baseline="$(cd "$repo" && find . -name voice-check-baseline.txt -not -path './.git/*' | head -1)"
[ -n "$baseline" ] || fail "3 (no voice-check-baseline.txt in the repo)"
baseline="$repo/${baseline#./}"
note "== 3: add every new problem's line to the baseline (expect 0)"
{ head -1 "$baseline"; { tail -n +2 "$baseline"; printf '%s\n' "$fields"; } | sed '/^$/d' | LC_ALL=C sort -u; } > "$baseline.tmp"
mv "$baseline.tmp" "$baseline"
run_check "3: run with the line added"
[ "$code" -eq 0 ] || fail "3 (exited $code, expected 0)"

set_string "$clean" || fail "4 (could not edit $key)"
run_check "4: $key restored (expect 1, fixed but still in the baseline)"
[ "$code" -eq 1 ] || fail "4 (exited $code, expected 1)"
printf '%s\n' "$text" | grep -q '^voice check: fixed but still in the baseline: ' \
  || fail "4 (no 'voice check: fixed but still in the baseline:' line)"

note "== 5: delete the line (expect 0)"
printf '%s\n' "$fields" | grep -vxFf - "$baseline" > "$baseline.tmp" || true
mv "$baseline.tmp" "$baseline"
run_check "5: run with the line removed"
[ "$code" -eq 0 ] || fail "5 (exited $code, expected 0)"

note "check sequence: pass"

echo "done. Read with: python3 $plugin_root/tests/scenarios/prototype/extract.py --text $scratch/run-3.jsonl (and run-4.jsonl);"
echo "git state in $scratch/state-3.txt and state-4.txt; check sequence in $scratch/check.txt"

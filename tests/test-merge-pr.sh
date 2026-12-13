#!/usr/bin/env bash
# Tests skills/ship/scripts/merge-pr.sh against the stub gh: it merges only when the required
# checks pass at the sha the caller named, sends the method it was given, and says why it didn't.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/skills/ship/scripts/merge-pr.sh"
T=$'\t'

# new_case <name> [<head>]: a fresh stub folder whose pull request 7 has head <head> (default aaa),
# and whose merge call answers mmm; sets STUB_DIR.
new_case() {
  STUB_DIR="$T_TMP/$1"
  mkdir -p "$STUB_DIR"
  echo "${2:-aaa}" > "$STUB_DIR/gh.pull-7"
  echo clean > "$STUB_DIR/gh.pull-7.mergeable_state"
  echo mmm > "$STUB_DIR/gh.route-PUT-pulls_7_merge"
}

# runs <sha> <answer>: the check-runs answer for <sha>.
runs() {
  printf '%s\n' "$2" > "$STUB_DIR/gh.route-GET-commits_$1_check-runs"
}

# merge <args...>: runs the script with STUB_DIR set; sets out, err and code.
# The timeout keeps a script stuck polling from hanging the whole suite.
merge() {
  local guard=()
  command -v timeout >/dev/null && guard=(timeout 30)
  out="$(STUB_DIR="$STUB_DIR" "${guard[@]}" bash "$script" "$@" 2>"$T_TMP/err")"; code=$?
  err="$(cat "$T_TMP/err")"
}

calls() { cat "$STUB_DIR/gh.calls" 2>/dev/null; }

passes_and_merges() {
  new_case pass
  runs aaa "skills${T}completed${T}success${T}u"
  merge 7 aaa skills
  check_eq "(a) pass: exit 0" "0" "$code"
  check_eq "(a) pass: MERGED line" "MERGED #7 mmm" "$out"
  check_contains "(a) pass: a PUT to the merge route" "-X PUT repos/{owner}/{repo}/pulls/7/merge" "$(calls)"
  check_contains "(a) pass: sends the sha" "sha=aaa" "$(calls)"
  check_contains "(a) pass: sends merge_method=merge by default" "merge_method=merge" "$(calls)"
}

squash_method() {
  new_case squash
  runs aaa "skills${T}completed${T}success${T}u"
  merge --method squash 7 aaa skills
  check_eq "(b) squash: MERGED" "0:MERGED #7 mmm" "$code:$out"
  check_contains "(b) squash: sends merge_method=squash" "merge_method=squash" "$(calls)"
}

failing_check() {
  new_case fail
  runs aaa "skills${T}completed${T}failure${T}u"
  merge 7 aaa skills
  check_eq "(c) fail: exit 1" "1" "$code"
  check_eq "(c) fail: NOT MERGED line" \
    "NOT MERGED #7: the required checks are not all passing (CHECKS: FAIL sha=aaa skills)" "$out"
  check_not_contains "(c) fail: no PUT" "PUT" "$(calls)"
}

missing_check() {
  new_case missing
  runs aaa "lint${T}completed${T}success${T}u"
  merge 7 aaa skills
  check_eq "(d) missing: exit 1" "1" "$code"
  check_eq "(d) missing: NOT MERGED line" \
    "NOT MERGED #7: the required checks are not all passing (CHECKS: MISSING sha=aaa skills)" "$out"
  check_not_contains "(d) missing: no PUT" "PUT" "$(calls)"
}

pending_check() {
  new_case pending
  runs aaa "skills${T}in_progress${T}${T}u"
  merge 7 aaa skills
  check_eq "pending: NOT MERGED line" \
    "1:NOT MERGED #7: the required checks are not all passing (CHECKS: PENDING sha=aaa skills)" "$code:$out"
  check_not_contains "pending: no PUT" "PUT" "$(calls)"
}

head_moved() {
  new_case moved bbb
  runs bbb "skills${T}completed${T}success${T}u"
  merge 7 aaa skills
  check_eq "(e) head moved: exit 1" "1" "$code"
  check_eq "(e) head moved: NOT MERGED line" \
    "NOT MERGED #7: the head moved from aaa to bbb; watch the checks again" "$out"
  check_not_contains "(e) head moved: no PUT" "PUT" "$(calls)"

  local old=0123456789abcdef0123456789abcdef01234567 new=fedcba9876543210fedcba9876543210fedcba98
  new_case moved-long "$new"
  runs "$new" "skills${T}completed${T}failure${T}u"
  merge 7 "$old" skills
  check_eq "(e) head moved, failing at the new head: still says the head moved" \
    "1:NOT MERGED #7: the head moved from 0123456 to fedcba9; watch the checks again" "$code:$out"
  check_not_contains "(e) head moved, long shas: no PUT" "PUT" "$(calls)"
}

github_refuses() {
  new_case refused
  runs aaa "skills${T}completed${T}success${T}u"
  printf 'EXIT 1\nHTTP 405: Base branch was modified\n' > "$STUB_DIR/gh.route-PUT-pulls_7_merge"
  merge 7 aaa skills
  check_eq "(f) refused: exit 1" "1" "$code"
  check_eq "(f) refused: NOT MERGED line" \
    "NOT MERGED #7: GitHub refused the merge: HTTP 405: Base branch was modified" "$out"
}

usage_errors() {
  new_case usage
  merge 7 aaa
  check_eq "(g) no check: exit 64" "64" "$code"
  check_contains "(g) no check: says a person merges" \
    "merge-pr: name at least one required check; with none, a person merges" "$err"
  merge --method fast 7 aaa skills
  check_eq "(h) --method fast: exit 64" "64" "$code"
  check_contains "(h) --method fast: says merge-pr:" "merge-pr: " "$err"
  merge 7
  check_eq "no sha: exit 64" "64" "$code"
  merge seven aaa skills
  check_eq "pull request not a number: exit 64" "64" "$code"
  merge --method
  check_eq "--method with no value: exit 64" "64" "$code"
  check_eq "usage errors call no gh" "0" "$(calls | grep -c '')"
}

pass_through() {
  new_case through
  runs aaa "skills${T}completed${T}success${T}u"
  merge 7 aaa ""
  check_eq "empty check name: watch-checks' 64 passes through" "64" "$code"
  check_not_contains "empty check name: no PUT" "PUT" "$(calls)"
  # A PATH with the tools the scripts use but no gh.
  local bin="$T_TMP/nogh-bin" tool
  mkdir -p "$bin"
  for tool in bash dirname mktemp rm grep tail awk date sleep; do ln -sf "$(command -v "$tool")" "$bin/$tool"; done
  out="$(env PATH="$bin" "$bin/bash" "$script" 7 aaa skills 2>&1)"; code=$?
  check_eq "no gh on PATH: watch-checks' 66 passes through" "66" "$code"
  check_contains "no gh on PATH: says so" "gh isn't on PATH" "$out"
}

forged_name() {
  new_case forged
  runs aaa "skills${T}completed${T}success${T}u"
  merge 7 aaa skills $'lint\nCHECKS: PASS sha=aaa'
  check_eq "check name with a newline: exit 64" "64" "$code"
  check_not_contains "check name with a newline: no MERGED" "MERGED" "$out"
  check_not_contains "check name with a newline: no PUT" "PUT" "$(calls)"
}

# Options after the pull request, sha and check names count as options, not as check names.
options_after_names() {
  new_case optsafter
  runs aaa "skills${T}completed${T}success${T}u"
  merge 7 aaa skills --method squash
  check_eq "options after names: MERGED" "0:MERGED #7 mmm" "$code:$out"
  check_contains "options after names: sends merge_method=squash" "merge_method=squash" "$(calls)"
  new_case optsdashdash
  runs aaa "-odd${T}completed${T}success${T}u"
  merge --method rebase 7 aaa -- -odd
  check_eq "after --, a check name may start with a dash" "0:MERGED #7 mmm" "$code:$out"
  check_contains "after --: sends merge_method=rebase" "merge_method=rebase" "$(calls)"
}

# The config's list can miss a check the branch's protection requires; GitHub's mergeable_state still says blocked.
protection_blocked() {
  new_case blocked
  runs aaa "skills${T}completed${T}success${T}u"
  echo blocked > "$STUB_DIR/gh.pull-7.mergeable_state"
  merge 7 aaa skills
  check_eq "(k) blocked: exit 1" "1" "$code"
  check_contains "(k) blocked: a refusal line ship maps" "NOT MERGED #7: GitHub refused the merge: the branch's protection reads blocked" "$out"
  check_not_contains "(k) blocked: no PUT" "PUT" "$(calls)"
  new_case unreadable
  runs aaa "skills${T}completed${T}success${T}u"
  rm "$STUB_DIR/gh.pull-7.mergeable_state"
  echo "EXIT 1" > "$STUB_DIR/gh.route-GET-pulls_7"
  printf 'aaa\n' > "$STUB_DIR/gh.pull-7"
  merge 7 aaa skills
  check_eq "(k) unknown state read: NOT MERGED, exit 1" "1" "$code"
  check_not_contains "(k) unknown state read: no PUT" "PUT" "$(calls)"
  for state in unstable unknown has_hooks; do
    new_case "state-$state"
    runs aaa "skills${T}completed${T}success${T}u"
    echo "$state" > "$STUB_DIR/gh.pull-7.mergeable_state"
    merge 7 aaa skills
    check_eq "(k) $state: merges" "0:MERGED #7 mmm" "$code:$out"
  done
}

passes_and_merges
protection_blocked
squash_method
failing_check
missing_check
pending_check
head_moved
github_refuses
usage_errors
pass_through
forged_name
options_after_names
t_done

#!/usr/bin/env bash
# Tests skills/ship/scripts/watch-checks.sh against the stub gh: the per-check lines, the final
# CHECKS line and exit code for each state, the head moving, gh failures and usage errors.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/skills/ship/scripts/watch-checks.sh"
T=$'\t'

# new_case <name>: a fresh stub folder for one case whose pull request 3 has head aaa; sets STUB_DIR.
new_case() {
  STUB_DIR="$T_TMP/$1"
  mkdir -p "$STUB_DIR"
  echo aaa > "$STUB_DIR/gh.pull-3"
}

# runs <sha> <answer>...: writes the check-runs answers for <sha>, one per argument, in call order.
runs() {
  local sha=$1 file="$STUB_DIR/gh.route-GET-commits_$1_check-runs" first=1
  shift
  : > "$file"
  for answer in "$@"; do
    [ "$first" -eq 1 ] || printf '%s\n' '--8<--' >> "$file"
    printf '%s\n' "$answer" >> "$file"
    first=0
  done
}

# watch <args...>: runs the script with STUB_DIR set; sets out, err, code and last (out's last line).
# The timeout keeps a script stuck polling from hanging the whole suite.
watch() {
  local guard=()
  command -v timeout >/dev/null && guard=(timeout 30)
  out="$(STUB_DIR="$STUB_DIR" "${guard[@]}" bash "$script" "$@" 2>"$T_TMP/err")"; code=$?
  err="$(cat "$T_TMP/err")"
  last="$(printf '%s\n' "$out" | tail -1)"
}

# run_calls: how many check-run calls the stub logged.
run_calls() {
  cat "$STUB_DIR/gh.calls" 2>/dev/null | grep -c 'check-runs'
}

one_check_passes() {
  new_case pass
  runs aaa "skills${T}completed${T}success${T}https://x/1"
  watch --poll 0 3 skills
  check_eq "(a) pass: exit 0" "0" "$code"
  check_eq "(a) pass: check line, then CHECKS line" "skills${T}pass${T}https://x/1"$'\n'"CHECKS: PASS sha=aaa" "$out"
}

fail_stops_at_once() {
  new_case fail
  runs aaa "unit${T}in_progress${T}${T}https://x/u"$'\n'"lint${T}completed${T}failure${T}https://x/l"
  watch --poll 0 3 unit lint
  check_eq "(b) fail: exit 1" "1" "$code"
  check_eq "(b) fail: CHECKS line" "CHECKS: FAIL sha=aaa lint" "$last"
  check_eq "(b) fail: lines in argument order" \
    "unit${T}pending${T}https://x/u"$'\n'"lint${T}fail${T}https://x/l"$'\n'"CHECKS: FAIL sha=aaa lint" "$out"
  check_eq "(b) fail: one check-run call" "1" "$(run_calls)"
}

pending_then_pass() {
  new_case wait
  runs aaa "skills${T}in_progress${T}${T}https://x/1" "skills${T}completed${T}success${T}https://x/1"
  watch --poll 0 3 skills
  check_eq "(c) pending then pass: exit 0" "0" "$code"
  check_eq "(c) pending then pass: CHECKS line" "CHECKS: PASS sha=aaa" "$last"
  check_eq "(c) pending then pass: two check-run calls" "2" "$(run_calls)"
  check_contains "(c) progress on stderr" "[watch-checks " "$err"
}

missing_at_time_limit() {
  new_case missing
  runs aaa "lint${T}queued${T}${T}https://x/l"
  watch --poll 0 --max-wait 0 3 unit lint
  check_eq "(d) missing: exit 2" "2" "$code"
  check_eq "(d) missing: CHECKS line" "CHECKS: MISSING sha=aaa unit" "$last"
  check_contains "(d) missing: the missing check has no url" "unit${T}missing${T}-" "$out"
  check_eq "(d) missing: exactly one check-run call" "1" "$(run_calls)"
}

pending_at_time_limit() {
  new_case pending
  runs aaa "lint${T}completed${T}success${T}https://x/l"$'\n'"unit${T}in_progress${T}${T}https://x/u"
  watch --poll 0 --max-wait 0 3 lint unit
  check_eq "(e) pending: exit 3" "3" "$code"
  check_eq "(e) pending: CHECKS line" "CHECKS: PENDING sha=aaa unit" "$last"
  check_eq "(e) pending: one check-run call" "1" "$(run_calls)"
}

names_match_exactly() {
  new_case names
  runs aaa "e2e${T}completed${T}success${T}https://x/e"$'\n'"e2e (firefox)${T}completed${T}success${T}https://x/f"
  watch --poll 0 --max-wait 0 3 "e2e (chromium)" "e2e (firefox)"
  check_eq "(f) names: e2e doesn't satisfy e2e (chromium)" "CHECKS: MISSING sha=aaa e2e (chromium)" "$last"
  check_contains "(f) names: e2e (firefox) passes" "e2e (firefox)${T}pass${T}https://x/f" "$out"

  new_case names2
  runs aaa "e2e (chromium)${T}completed${T}success${T}https://x/c"$'\n'"e2e (firefox)${T}completed${T}success${T}-"
  watch --poll 0 3 "e2e (chromium)" "e2e (firefox)"
  check_eq "(f) names with spaces: exit 0" "0" "$code"
  check_eq "(f) names with spaces: CHECKS line" "CHECKS: PASS sha=aaa" "$last"
}

conclusions() {
  new_case passing
  runs aaa "a${T}completed${T}neutral${T}u1"$'\n'"b${T}completed${T}skipped${T}"
  watch --poll 0 3 a b
  check_eq "(g) neutral and skipped pass: exit 0" "0" "$code"
  check_contains "(g) an empty url prints -" "b${T}pass${T}-" "$out"
  local c
  for c in cancelled timed_out action_required; do
    new_case "c-$c"
    runs aaa "a${T}completed${T}$c${T}u1"
    watch --poll 0 3 a
    check_eq "(g) $c fails" "1:CHECKS: FAIL sha=aaa a" "$code:$last"
  done
}

head_moves() {
  new_case moves
  printf 'aaa\nbbb\n' > "$STUB_DIR/gh.pull-3"
  runs aaa "skills${T}in_progress${T}${T}u"
  runs bbb "skills${T}completed${T}success${T}u"
  watch --poll 0 3 skills
  check_eq "(h) head moves: names the new head" "CHECKS: PASS sha=bbb" "$last"
  check_contains "(h) head moves: asked about bbb" "commits/bbb/check-runs" "$(cat "$STUB_DIR/gh.calls")"
}

gh_failures() {
  new_case errors
  runs aaa $'EXIT 1\nHTTP 502: bad gateway'
  watch --poll 0 3 skills
  check_eq "(i) three failures: exit 4" "4" "$code"
  check_eq "(i) three failures: CHECKS line" "CHECKS: ERROR gh api failed three times: HTTP 502: bad gateway" "$last"
  check_eq "(i) three failures: three check-run calls" "3" "$(run_calls)"

  new_case recovers
  runs aaa $'EXIT 1\nHTTP 502: bad gateway' $'EXIT 1\nHTTP 502: bad gateway' "skills${T}completed${T}success${T}u"
  watch --poll 0 3 skills
  check_eq "(i) two failures then success: exit 0" "0" "$code"
  check_eq "(i) two failures then success: CHECKS line" "CHECKS: PASS sha=aaa" "$last"
}

latest_filter() {
  new_case filter
  runs aaa "skills${T}completed${T}success${T}u"
  watch --poll 0 3 skills
  check_contains "(j) the check-run call asks for the latest runs" \
    "--paginate repos/{owner}/{repo}/commits/aaa/check-runs?filter=latest&per_page=100" "$(cat "$STUB_DIR/gh.calls")"
}

usage_errors() {
  new_case usage
  watch 3
  check_eq "(k) no checks: exit 64" "64" "$code"
  check_contains "(k) no checks: says watch-checks:" "watch-checks: " "$err"
  watch --poll soon 3 skills
  check_eq "(k) non-number --poll: exit 64" "64" "$code"
  check_contains "(k) non-number --poll: says watch-checks:" "watch-checks: " "$err"
  watch --fast 3 skills
  check_eq "(k) unknown option: exit 64" "64" "$code"
  check_contains "(k) unknown option: says watch-checks:" "watch-checks: " "$err"
  check_eq "(k) usage errors call no gh" "0" "$(cat "$STUB_DIR/gh.calls" 2>/dev/null | grep -c '')"
}

no_gh() {
  new_case nogh
  out="$(env PATH=/nonexistent /bin/bash "$script" 3 skills 2>&1)"; code=$?
  check_eq "no gh on PATH: exit 66" "66" "$code"
  check_contains "no gh on PATH: says so" "watch-checks: gh isn't on PATH" "$out"
}

leading_zero_minutes() {
  new_case zero
  runs aaa "unit${T}in_progress${T}${T}u"
  watch --poll 0 --max-wait 00 3 unit
  check_eq "--max-wait 00: means 0, ends PENDING" "3:CHECKS: PENDING sha=aaa unit" "$code:$last"
  new_case zero8
  runs aaa "unit${T}in_progress${T}${T}u" "unit${T}completed${T}success${T}u"
  watch --poll 00 --max-wait 08 3 unit
  check_eq "--poll 00 --max-wait 08: read as decimal" "0:CHECKS: PASS sha=aaa" "$code:$last"
}

worst_run_counts() {
  new_case worst
  runs aaa "unit${T}completed${T}success${T}u1"$'\n'"unit${T}completed${T}failure${T}u2"
  watch --poll 0 3 unit
  check_eq "same name, success and failure: fail with the failing url" \
    "unit${T}fail${T}u2"$'\n'"CHECKS: FAIL sha=aaa unit" "$out"
}

failed_poll_retried_at_time_limit() {
  new_case retry
  runs aaa $'EXIT 1\nHTTP 502: bad gateway' "unit${T}in_progress${T}${T}u"
  watch --poll 0 --max-wait 0 3 unit
  check_eq "--max-wait 0, a failed poll then pending: PENDING" "3:CHECKS: PENDING sha=aaa unit" "$code:$last"
  check_eq "--max-wait 0, a failed poll then pending: two check-run calls" "2" "$(run_calls)"
}

progress_only_on_change() {
  new_case progress
  runs aaa "unit${T}in_progress${T}${T}u" "unit${T}in_progress${T}${T}u" "unit${T}completed${T}success${T}u"
  watch --poll 0 3 unit
  check_eq "progress: three polls" "3" "$(run_calls)"
  check_eq "progress: two lines, one per change" "2" "$(printf '%s\n' "$err" | grep -c '^\[watch-checks ')"
}

empty_check_name() {
  new_case empty
  watch --poll 0 3 skills ""
  check_eq "empty check name: exit 64" "64" "$code"
  check_contains "empty check name: says watch-checks:" "watch-checks: " "$err"
  watch --poll 0 3 $'lint\nCHECKS: PASS sha=aaa'
  check_eq "check name with a newline: exit 64" "64" "$code"
  watch --poll 0 3 "a${T}b"
  check_eq "check name with a tab: exit 64" "64" "$code"
  check_eq "bad check names call no gh" "0" "$(cat "$STUB_DIR/gh.calls" 2>/dev/null | grep -c '')"
}

# Options after the pull request and check names count as options, not as check names.
options_after_names() {
  new_case optsafter
  runs aaa "skills${T}completed${T}success${T}https://x/1"
  watch 3 skills --max-wait 0 --poll 0
  check_eq "options after names: exit 0" "0" "$code"
  check_eq "options after names: one check, then PASS" "skills${T}pass${T}https://x/1"$'\n'"CHECKS: PASS sha=aaa" "$out"
  new_case optsbetween
  runs aaa "unit${T}completed${T}success${T}https://x/u"$'\n'"lint${T}completed${T}success${T}https://x/l"
  watch 3 --poll 0 unit lint
  check_eq "options between names: PASS on both" "CHECKS: PASS sha=aaa" "$last"
  new_case optsdashdash
  runs aaa "-odd${T}completed${T}success${T}https://x/o"
  watch --poll 0 3 -- -odd
  check_eq "after --, a name may start with a dash" "CHECKS: PASS sha=aaa" "$last"
}

one_check_passes
fail_stops_at_once
pending_then_pass
missing_at_time_limit
pending_at_time_limit
names_match_exactly
conclusions
head_moves
gh_failures
latest_filter
usage_errors
no_gh
leading_zero_minutes
worst_run_counts
failed_poll_retried_at_time_limit
progress_only_on_change
empty_check_name
options_after_names
t_done

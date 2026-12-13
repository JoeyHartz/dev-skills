#!/usr/bin/env bash
# Tests skills/ship/scripts/watch-runs.sh against the stub gh: the per-run lines, the final RUNS
# line and exit code for each state, gh failures and usage errors.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/skills/ship/scripts/watch-runs.sh"
T=$'\t'
# Full 40-character shas: GitHub's head_sha filter matches only the full sha.
S=abc1230000000000000000000000000000000000
S2=def4560000000000000000000000000000000000

# new_case <name>: a fresh stub folder for one case; sets STUB_DIR.
new_case() {
  STUB_DIR="$T_TMP/$1"
  mkdir -p "$STUB_DIR"
}

# runs <answer>...: writes the workflow-runs answers, one per argument, in call order. An empty
# argument is a poll that finds no runs.
runs() {
  local file="$STUB_DIR/gh.route-GET-actions_runs" first=1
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

# run_calls: how many workflow-run calls the stub logged.
run_calls() {
  cat "$STUB_DIR/gh.calls" 2>/dev/null | grep -c 'actions/runs'
}

all_pass() {
  new_case pass
  runs "CI${T}completed${T}success${T}https://x/1"$'\n'"Deploy${T}completed${T}success${T}https://x/2"
  watch --poll 0 ${S}
  check_eq "(a) all success: exit 0" "0" "$code"
  check_eq "(a) all success: run lines, then RUNS line" \
    "CI${T}pass${T}https://x/1"$'\n'"Deploy${T}pass${T}https://x/2"$'\n'"RUNS: PASS sha=${S}" "$out"
  check_eq "(a) all success: one settling poll, two calls" "2" "$(run_calls)"
  check_contains "(a) asks for the runs at that exact sha" \
    "--paginate repos/{owner}/{repo}/actions/runs?head_sha=${S}&per_page=100" "$(cat "$STUB_DIR/gh.calls")"
}

one_fails() {
  new_case fail
  runs "CI${T}completed${T}success${T}https://x/1"$'\n'"Deploy${T}completed${T}failure${T}https://x/2"$'\n'"Lint${T}completed${T}success${T}https://x/3"
  watch --poll 0 ${S}
  check_eq "(b) one failure: exit 1" "1" "$code"
  check_eq "(b) one failure: RUNS line names it" "RUNS: FAIL sha=${S} Deploy" "$last"
  check_contains "(b) one failure: its line" "Deploy${T}fail${T}https://x/2" "$out"
}

fail_waits_for_the_rest() {
  new_case failwait
  runs "A${T}completed${T}failure${T}u1"$'\n'"B${T}in_progress${T}${T}u2" \
    "A${T}completed${T}failure${T}u1"$'\n'"B${T}completed${T}cancelled${T}u2"
  watch --poll 0 ${S}
  check_eq "(b) a failure waits for the other runs: FAIL names both, a cancelled one by name" \
    "1:RUNS: FAIL sha=${S} A, B (cancelled)" "$code:$last"
  check_eq "(b) a failure waits for the other runs, then one settling poll: three calls" "3" "$(run_calls)"
}

cancelled_run_named() {
  new_case cancelled
  runs "CI${T}completed${T}success${T}u1"$'\n'"Deploy${T}completed${T}cancelled${T}u2"
  watch --poll 0 ${S}
  check_eq "(i) a cancelled run: FAIL names it as cancelled" "1:RUNS: FAIL sha=${S} Deploy (cancelled)" "$code:$last"
  check_contains "(i) a cancelled run: its line still reads fail" "Deploy${T}fail${T}u2" "$out"
}

chained_run_counts() {
  new_case chained
  runs "CI${T}completed${T}success${T}u1" \
    "CI${T}completed${T}success${T}u1"$'\n'"Deploy${T}in_progress${T}${T}u2" \
    "CI${T}completed${T}success${T}u1"$'\n'"Deploy${T}completed${T}failure${T}u2"
  watch --poll 0 ${S}
  check_eq "(h) a run chained after CI finishes still counts: FAIL" "1:RUNS: FAIL sha=${S} Deploy" "$code:$last"
  check_contains "(h) chained: its line" "Deploy${T}fail${T}u2" "$out"
}

skipped_and_neutral_pass() {
  new_case skipped
  runs "A${T}completed${T}skipped${T}u1"$'\n'"B${T}completed${T}neutral${T}"
  watch --poll 0 ${S}
  check_eq "(c) skipped and neutral pass: exit 0" "0" "$code"
  check_eq "(c) skipped and neutral pass: RUNS line" "RUNS: PASS sha=${S}" "$last"
  check_contains "(c) an empty url prints -" "B${T}pass${T}-" "$out"
}

no_runs() {
  new_case none
  runs ""
  watch --poll 0 --appear-wait 0 ${S}
  check_eq "(d) no runs: exit 0" "0" "$code"
  check_eq "(d) no runs: only the RUNS line" "RUNS: NONE sha=${S}" "$out"
  check_eq "(d) --appear-wait 0 polls exactly once" "1" "$(run_calls)"

  new_case appears
  runs "" "CI${T}completed${T}success${T}u"
  watch --poll 0 ${S}
  check_eq "(d) a run that appears on the second poll counts" "0:RUNS: PASS sha=${S}" "$code:$last"
}

pending_at_time_limit() {
  new_case pending
  runs "CI${T}completed${T}success${T}u1"$'\n'"Deploy${T}in_progress${T}${T}u2"
  watch --poll 0 --max-wait 0 ${S}
  check_eq "(e) pending: exit 3" "3" "$code"
  check_eq "(e) pending: RUNS line" "RUNS: PENDING sha=${S} Deploy" "$last"
  check_contains "(e) pending: its line" "Deploy${T}pending${T}u2" "$out"
  check_eq "(e) --max-wait 0 polls exactly once" "1" "$(run_calls)"

  new_case failpending
  runs "A${T}completed${T}failure${T}u1"$'\n'"B${T}in_progress${T}${T}u2"
  watch --poll 0 --max-wait 0 ${S}
  check_eq "(e) time runs out with a failure among pending runs: FAIL" "1:RUNS: FAIL sha=${S} A" "$code:$last"

  new_case waits
  runs "CI${T}queued${T}${T}u" "CI${T}completed${T}success${T}u"
  watch --poll 0 ${S}
  check_eq "(e) pending then pass: PASS after a settling poll, three calls" "0:RUNS: PASS sha=${S}:3" "$code:$last:$(run_calls)"
  check_contains "(e) progress on stderr" "[watch-runs " "$err"
}

gh_failures() {
  new_case errors
  runs $'EXIT 1\nHTTP 502: bad gateway'
  watch --poll 0 ${S}
  check_eq "(f) three failures: exit 4" "4" "$code"
  check_eq "(f) three failures: RUNS line" "RUNS: ERROR gh api failed three times: HTTP 502: bad gateway" "$last"
  check_eq "(f) three failures: three calls" "3" "$(run_calls)"

  new_case recovers
  runs $'EXIT 1\nHTTP 502: bad gateway' $'EXIT 1\nHTTP 502: bad gateway' "CI${T}completed${T}success${T}u"
  watch --poll 0 ${S}
  check_eq "(f) two failures then success: PASS" "0:RUNS: PASS sha=${S}" "$code:$last"
}

usage_errors() {
  new_case usage
  watch --poll 0
  check_eq "(g) no sha: exit 64" "64" "$code"
  check_contains "(g) no sha: says watch-runs:" "watch-runs: " "$err"
  watch --fast ${S}
  check_eq "(g) unknown option: exit 64" "64" "$code"
  check_contains "(g) unknown option: says watch-runs:" "watch-runs: " "$err"
  watch --poll soon ${S}
  check_eq "(g) non-number --poll: exit 64" "64" "$code"
  watch --poll 0 'abc&per_page=1'
  check_eq "(g) a sha that isn't hex: exit 64" "64" "$code"
  watch --poll 0 ${S} ${S2}
  check_eq "(g) two shas: exit 64" "64" "$code"
  watch --poll 0 abc123
  check_eq "(g) a short sha: exit 64" "64" "$code"
  check_contains "(g) a short sha: says why" "full 40 characters" "$err"
  check_eq "(g) usage errors call no gh" "64:0" "$code:$(cat "$STUB_DIR/gh.calls" 2>/dev/null | grep -c '')"
}

no_gh() {
  new_case nogh
  out="$(env PATH=/nonexistent /bin/bash "$script" ${S} 2>&1)"; code=$?
  check_eq "no gh on PATH: exit 66" "66" "$code"
  check_contains "no gh on PATH: says so" "watch-runs: gh isn't on PATH" "$out"
}

options_after_sha() {
  new_case optsafter
  runs "CI${T}in_progress${T}${T}u"
  watch ${S} --poll 0 --max-wait 0
  check_eq "options after the sha count as options" "3:RUNS: PENDING sha=${S} CI" "$code:$last"
}

all_pass
one_fails
fail_waits_for_the_rest
cancelled_run_named
chained_run_counts
skipped_and_neutral_pass
no_runs
pending_at_time_limit
gh_failures
usage_errors
no_gh
options_after_sha
t_done

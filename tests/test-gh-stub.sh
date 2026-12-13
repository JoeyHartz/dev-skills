#!/usr/bin/env bash
# Tests the stub gh in tests/stubs: the gh.pull-<N> answers, the gh.route-<METHOD>-<slug> answers
# that later tests write, and its refusals, so a test that leans on the stub reads what it meant to.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

# new_case <name>: a fresh, empty stub folder for one case; sets STUB_DIR.
new_case() {
  STUB_DIR="$T_TMP/$1"
  mkdir -p "$STUB_DIR"
}

# run_gh <args...>: runs the stub gh with STUB_DIR set; sets out, err and code.
run_gh() {
  out="$(STUB_DIR="$STUB_DIR" gh "$@" 2>"$T_TMP/err")"; code=$?
  err="$(cat "$T_TMP/err")"
}

pull_answers_one_line_per_call() {
  new_case pull
  printf 'OPEN\nMERGED\n' > "$STUB_DIR/gh.pull-5"
  run_gh api "repos/{owner}/{repo}/pulls/5" --jq .state
  check_eq "pull: call 1 prints line 1" "OPEN" "$out"
  run_gh api "repos/{owner}/{repo}/pulls/5" --jq .state
  check_eq "pull: call 2 prints line 2" "MERGED" "$out"
  run_gh api "repos/{owner}/{repo}/pulls/5" --jq .state
  check_eq "pull: call 3 repeats the last line" "MERGED" "$out"
  check_eq "pull: exit 0" "0" "$code"
}

# check_runs_answers: two answers of two lines each, in the file the check-runs call reads.
check_runs_answers() {
  printf 'build\tcompleted\tsuccess\turl1\nlint\tin_progress\t\turl2\n--8<--\nbuild\tcompleted\tsuccess\turl1\nlint\tcompleted\tfailure\turl2\n' \
    > "$STUB_DIR/gh.route-GET-commits_abc_check-runs"
}

route_answers_in_order() {
  new_case route
  check_runs_answers
  local first=$'build\tcompleted\tsuccess\turl1\nlint\tin_progress\t\turl2'
  local second=$'build\tcompleted\tsuccess\turl1\nlint\tcompleted\tfailure\turl2'
  run_gh api "repos/{owner}/{repo}/commits/abc/check-runs"
  check_eq "route: call 1 prints answer 1" "$first" "$out"
  run_gh api "repos/{owner}/{repo}/commits/abc/check-runs"
  check_eq "route: call 2 prints answer 2" "$second" "$out"
  run_gh api "repos/{owner}/{repo}/commits/abc/check-runs"
  check_eq "route: call 3 repeats the last answer" "$second" "$out"
  check_eq "route: exit 0" "0" "$code"
}

route_drops_query_and_jq() {
  new_case query
  check_runs_answers
  run_gh api "repos/{owner}/{repo}/commits/abc/check-runs?filter=latest&per_page=100" --jq x
  check_eq "query: exit 0" "0" "$code"
  check_contains "query: reads the check-runs route" $'lint\tin_progress' "$out"
}

route_method_from_option() {
  new_case put
  echo mergesha1 > "$STUB_DIR/gh.route-PUT-pulls_7_merge"
  run_gh api -X PUT "repos/{owner}/{repo}/pulls/7/merge" -f sha=s
  check_eq "-X PUT: exit 0" "0" "$code"
  check_eq "-X PUT: reads gh.route-PUT-pulls_7_merge" "mergesha1" "$out"
  run_gh api --method put "repos/{owner}/{repo}/pulls/7/merge" -f sha=s
  check_eq "--method put: exit 0" "0" "$code"
  check_eq "--method put: reads the same file" "mergesha1" "$out"
}

route_post_from_fields() {
  new_case post
  echo 12 > "$STUB_DIR/gh.route-POST-pulls"
  run_gh api repos/o/r/pulls -f title=t
  check_eq "fields: exit 0" "0" "$code"
  check_eq "fields: reads gh.route-POST-pulls" "12" "$out"
}

route_exit_answer() {
  new_case exit
  printf 'EXIT 22\nHTTP 405: not mergeable\n' > "$STUB_DIR/gh.route-PUT-pulls_7_merge"
  run_gh api -X PUT "repos/{owner}/{repo}/pulls/7/merge" -f sha=s
  check_eq "EXIT answer: exit 22" "22" "$code"
  check_eq "EXIT answer: text on stderr" "HTTP 405: not mergeable" "$err"
  check_eq "EXIT answer: nothing on stdout" "" "$out"
}

pull_falls_through_to_route() {
  new_case fallthrough
  echo OPEN > "$STUB_DIR/gh.route-GET-pulls_9"
  run_gh api "repos/{owner}/{repo}/pulls/9" --jq .state
  check_eq "pull without gh.pull-9: exit 0" "0" "$code"
  check_eq "pull without gh.pull-9: reads gh.route-GET-pulls_9" "OPEN" "$out"
}

pull_mergeable_state() {
  new_case mergeable
  echo aaa > "$STUB_DIR/gh.pull-9"
  echo blocked > "$STUB_DIR/gh.pull-9.mergeable_state"
  run_gh api "repos/{owner}/{repo}/pulls/9" --jq .mergeable_state
  check_eq "pull with --jq .mergeable_state: reads gh.pull-9.mergeable_state" "blocked" "$out"
  run_gh api "repos/{owner}/{repo}/pulls/9" --jq .head.sha
  check_eq "pull with another --jq: reads gh.pull-9" "aaa" "$out"
}

no_answer_refused() {
  new_case refuse
  run_gh api "repos/{owner}/{repo}/issues/3"
  check_eq "no answer file: exit 1" "1" "$code"
  check_contains "no answer file: says so" "stub gh: no answer for:" "$err"
  run_gh pr view 1
  check_eq "gh pr view: exit 1" "1" "$code"
  check_contains "gh pr view: says so" "stub gh: no answer for:" "$err"
}

no_stub_dir() {
  out="$(env -u STUB_DIR gh api "repos/{owner}/{repo}/pulls/5" 2>&1)"; code=$?
  check_eq "no STUB_DIR: exit 97" "97" "$code"
}

every_call_logged() {
  new_case log
  echo OPEN > "$STUB_DIR/gh.pull-5"
  echo 12 > "$STUB_DIR/gh.route-POST-pulls"
  run_gh api "repos/{owner}/{repo}/pulls/5"
  run_gh api repos/o/r/pulls -f title=t
  run_gh pr view 1
  check_eq "log: one line per call" "3" "$(wc -l < "$STUB_DIR/gh.calls" | tr -d ' ')"
  check_contains "log: records the arguments" "api repos/o/r/pulls -f title=t" "$(cat "$STUB_DIR/gh.calls")"
}

pull_answers_one_line_per_call
route_answers_in_order
route_drops_query_and_jq
route_method_from_option
route_post_from_fields
route_exit_answer
pull_falls_through_to_route
pull_mergeable_state
no_answer_refused
no_stub_dir
every_call_logged
t_done

#!/usr/bin/env bash
# Watch the workflow runs a merge started, through GitHub's REST API.
#
# Each poll lists the workflow runs whose head is the merge commit. The script waits until every
# run has completed, or until no run has appeared within the appear limit, or until the time limit
# runs out. Once every run has completed it polls once more, so a workflow chained on another's
# completion still counts. It then prints one line per run and a RUNS line that says how it ended.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: watch-runs.sh [options] <sha>

Run from inside the repository; gh reads the owner and name from its remote.
<sha> is the merge commit's full 40-character sha, as merge-pr.sh's MERGED line gives it.

Options:
  --poll <seconds>        How long to wait between polls (default: 30)
  --max-wait <minutes>    Stop after this long; 0 polls exactly once (default: 30)
  --appear-wait <minutes> Stop when no run has appeared after this long; 0 polls exactly once
                          (default: 2)
  -h, --help              Show this help

Output, on stdout: one line per run,
  <name> TAB <pass|fail|pending> TAB <url, or - when there is none>
then one last line:
  RUNS: PASS sha=<sha>                 exit 0, every run concluded success, skipped or neutral
  RUNS: FAIL sha=<sha> <names>         exit 1, a run concluded otherwise; a cancelled one is
                                       named <name> (cancelled)
  RUNS: NONE sha=<sha>                 exit 0, no run appeared within --appear-wait
  RUNS: PENDING sha=<sha> <names>      exit 3, time ran out and some still run
  RUNS: ERROR <reason>                 exit 4, gh api failed three polls in a row
Progress goes to stderr when the runs change. Exit 64 is a usage error; exit 66, gh isn't on PATH.
EOF
}

fail_usage() { echo "watch-runs: $1" >&2; usage >&2; exit 64; }

poll=30 max_wait=30 appear_wait=2
# Options may come before or after the sha; after --, the next word is the sha.
args=()
while [ $# -gt 0 ]; do
  case $1 in
    --poll) [ $# -ge 2 ] || fail_usage "--poll needs a value"
      poll=$2; shift 2 ;;
    --max-wait) [ $# -ge 2 ] || fail_usage "--max-wait needs a value"
      max_wait=$2; shift 2 ;;
    --appear-wait) [ $# -ge 2 ] || fail_usage "--appear-wait needs a value"
      appear_wait=$2; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; args+=("$@"); break ;;
    -*) fail_usage "unknown option $1" ;;
    *) args+=("$1"); shift ;;
  esac
done
for v in "$poll" "$max_wait" "$appear_wait"; do
  case $v in ''|*[!0-9]*) fail_usage "--poll, --max-wait and --appear-wait take whole numbers" ;; esac
done
# Read them as decimal: shell arithmetic takes a leading 0 as octal, so 08 would crash.
poll=$(( 10#$poll )) max_wait=$(( 10#$max_wait )) appear_wait=$(( 10#$appear_wait ))
[ "${#args[@]}" -eq 1 ] || fail_usage "name exactly one sha, the merge commit"
sha=${args[0]}
# The sha goes into the query string, so only hex gets through; GitHub's head_sha filter matches
# only the full sha, so a short one would find no runs and end NONE.
case $sha in
  '') fail_usage "name the merge commit's sha" ;;
  *[!0-9a-f]*) fail_usage "the sha is lowercase hex, not $sha" ;;
esac
[ "${#sha}" -eq 40 ] || fail_usage "the sha is the full 40 characters, not $sha"
command -v gh >/dev/null || { echo "watch-runs: gh isn't on PATH" >&2; exit 66; }

say() { printf '[watch-runs %s] %s\n' "$(date '+%H:%M:%S')" "$*" >&2; }

err_file="$(mktemp)"
trap 'rm -f "$err_file"' EXIT

# gh_api <var> <args...>: runs gh api and puts its output in <var>; on failure sets gh_error to
# its last stderr line and returns 1. set +e keeps a failure from ending the script, so it counts
# toward the three. It assigns rather than prints, so gh_error survives into the caller.
gh_error=""
gh_api() {
  local var=$1 output status
  shift
  set +e
  output="$(gh api "$@" 2>"$err_file")"
  status=$?
  set -e
  if [ "$status" -ne 0 ]; then
    gh_error="$(grep -v '^[[:space:]]*$' "$err_file" | tail -1 || true)"
    [ -n "$gh_error" ] || gh_error="gh exited $status"
    return 1
  fi
  printf -v "$var" '%s' "$output"
}

# classify: reads $runs and prints "<name>\t<state>\t<url>\t<conclusion>" per run, in the order
# GitHub lists them. The fourth field is only for names_in; print_lines leaves it out.
classify() {
  printf '%s\n' "$runs" | awk -F'\t' '
    NF == 0 || $1 == "" { next }
    {
      if ($2 != "completed") s = "pending"
      else if ($3 == "success" || $3 == "neutral" || $3 == "skipped") s = "pass"
      else s = "fail"
      url = ($4 == "") ? "-" : $4
      print $1 "\t" s "\t" url "\t" $3
    }'
}

# print_lines: the per-run lines, "<name>\t<state>\t<url>".
print_lines() { printf '%s' "$lines" | cut -f1-3; }

# names_in <state>: the distinct names of the runs in that state, joined by ", ". A cancelled run
# (often a newer push cancelling it) is named "<name> (cancelled)", since it didn't fail on its own.
names_in() {
  printf '%s' "$lines" | awk -F'\t' -v want="$1" '
    $2 == want {
      n = ($4 == "cancelled") ? $1 " (cancelled)" : $1
      if (!seen[n]++) out = out (out == "" ? "" : ", ") n
    }
    END { printf "%s", out }'
}

start=$(date +%s)
failures=0
last_seen=""
# The names and urls of the runs on the last poll where every run had completed.
settled=""
while :; do
  gh_error="" runs=""
  # shortcut: one extra poll after every run completes catches a chained workflow GitHub creates within --poll seconds; one created later is missed; raise --poll when a project's chained workflows start slowly.
  # --paginate: a commit can start more than one page of workflow runs.
  if gh_api runs --paginate "repos/{owner}/{repo}/actions/runs?head_sha=$sha&per_page=100" \
    --jq '.workflow_runs[] | [.name, .status, (.conclusion // ""), .html_url] | @tsv'; then
    failures=0
  else
    failures=$(( failures + 1 ))
    if [ "$failures" -ge 3 ]; then
      echo "RUNS: ERROR gh api failed three times: $gh_error"
      exit 4
    fi
    say "gh api failed ($failures of 3): $gh_error"
    sleep "$poll"
    continue
  fi

  elapsed=$(( $(date +%s) - start ))
  lines="$(classify)"
  if [ -z "$lines" ]; then
    if [ "$appear_wait" -eq 0 ] || [ "$max_wait" -eq 0 ] ||
      [ "$elapsed" -ge $(( appear_wait * 60 )) ] || [ "$elapsed" -ge $(( max_wait * 60 )) ]; then
      echo "RUNS: NONE sha=$sha"; exit 0
    fi
    [ "$last_seen" = "none" ] || { say "${sha:0:7}: no runs yet"; last_seen="none"; }
    sleep "$poll"
    continue
  fi
  lines+=$'\n'

  summary="$(printf '%s' "$lines" | awk -F'\t' '{ printf "%s%s %s", (NR > 1 ? ", " : ""), $1, $2 }')"
  if [ "$summary" != "$last_seen" ]; then
    say "${sha:0:7}: $summary"
    last_seen="$summary"
  fi

  failed="$(names_in fail)" pending="$(names_in pending)"
  timed_out=0
  if [ "$max_wait" -eq 0 ] || [ "$elapsed" -ge $(( max_wait * 60 )) ]; then timed_out=1; fi
  # A workflow chained on another's completion appears only after that one ends, so the first poll
  # with every run completed is followed by one more; the result stands once no new run appears.
  if [ -z "$pending" ] && [ "$timed_out" -eq 0 ]; then
    seen="$(printf '%s' "$lines" | cut -f1,3)"
    if [ "$seen" != "$settled" ]; then
      settled="$seen"
      sleep "$poll"
      continue
    fi
  fi
  # A failure is final, but the other runs still finish, so the report names every one that failed.
  if [ -z "$pending" ]; then
    print_lines
    if [ -n "$failed" ]; then echo "RUNS: FAIL sha=$sha $failed"; exit 1; fi
    echo "RUNS: PASS sha=$sha"; exit 0
  fi
  if [ "$timed_out" -eq 1 ]; then
    print_lines
    if [ -n "$failed" ]; then echo "RUNS: FAIL sha=$sha $failed"; exit 1; fi
    echo "RUNS: PENDING sha=$sha $pending"; exit 3
  fi
  sleep "$poll"
done

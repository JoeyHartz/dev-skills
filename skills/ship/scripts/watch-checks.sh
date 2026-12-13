#!/usr/bin/env bash
# Watch a pull request's required checks until they settle, through GitHub's REST API.
#
# Each poll reads the pull request's head commit, then the latest check runs on it. The
# script stops as soon as a required check fails, when all of them pass, or when the time
# limit runs out. It then prints one line per check and a CHECKS line that says how it ended.
# It follows the head: when a new commit is pushed, the next poll reads that commit's checks.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: watch-checks.sh [options] <pr> <check> [<check>...]

Options may also come after the names; after --, every word is a name.

Run from inside the repository; gh reads the owner and name from its remote.
Name each required check exactly as GitHub shows it, for example "e2e (chromium)".

Options:
  --poll <seconds>     How long to wait between polls (default: 30)
  --max-wait <minutes> Stop after this long; 0 polls exactly once (default: 60)
  -h, --help           Show this help

Output, on stdout: one line per check, in the order given,
  <name> TAB <pass|fail|pending|missing> TAB <url, or - when there is none>
then one last line:
  CHECKS: PASS sha=<sha>                     exit 0, every check passed
  CHECKS: FAIL sha=<sha> <names>             exit 1, stopped at the first failure
  CHECKS: MISSING sha=<sha> <names>          exit 2, time ran out and some never reported
  CHECKS: PENDING sha=<sha> <names>          exit 3, time ran out and some still run
  CHECKS: ERROR <reason>                     exit 4, gh api failed three polls in a row
Progress goes to stderr when the checks change. Exit codes 64 and 66 are usage errors.
EOF
}

poll=30 max_wait=60 pr=""
checks=()
# Options may come before, between or after the pull request and check names; after --, every
# word is a name. Stopping at the first name would turn a later "--max-wait 0" into two check
# names that never report, and the script would wait out its full time.
args=()
while [ $# -gt 0 ]; do
  case $1 in
    --poll) [ $# -ge 2 ] || { echo "watch-checks: --poll needs a value" >&2; usage >&2; exit 64; }
      poll=$2; shift 2 ;;
    --max-wait) [ $# -ge 2 ] || { echo "watch-checks: --max-wait needs a value" >&2; usage >&2; exit 64; }
      max_wait=$2; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; args+=("$@"); break ;;
    -*) echo "watch-checks: unknown option $1" >&2; usage >&2; exit 64 ;;
    *) args+=("$1"); shift ;;
  esac
done
set -- ${args[@]+"${args[@]}"}
[ $# -ge 1 ] && { pr=$1; shift; }
checks=(${@+"$@"})
for v in "$poll" "$max_wait"; do
  case $v in ''|*[!0-9]*) echo "watch-checks: --poll and --max-wait take whole numbers" >&2; usage >&2; exit 64 ;; esac
done
# Read them as decimal: shell arithmetic takes a leading 0 as octal, so 08 would crash.
poll=$(( 10#$poll )) max_wait=$(( 10#$max_wait ))
case $pr in
  '') echo "watch-checks: name the pull request" >&2; usage >&2; exit 64 ;;
  *[!0-9]*) echo "watch-checks: the pull request is a number, not $pr" >&2; usage >&2; exit 64 ;;
esac
[ "${#checks[@]}" -gt 0 ] || { echo "watch-checks: name at least one required check" >&2; usage >&2; exit 64; }
for name in "${checks[@]}"; do
  [ -n "$name" ] || { echo "watch-checks: a check name is empty" >&2; usage >&2; exit 64; }
  # A newline or tab would let a name forge an output line or field.
  case $name in *$'\n'*|*$'\t'*) echo "watch-checks: a check name has a newline or tab" >&2; usage >&2; exit 64 ;; esac
done
command -v gh >/dev/null || { echo "watch-checks: gh isn't on PATH" >&2; exit 66; }

say() { printf '[watch-checks %s] %s\n' "$(date '+%H:%M:%S')" "$*" >&2; }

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

# state_of <name>: prints "<state>\t<url>" for one required check, from $runs.
# When several runs share the name, the worst counts: fail, then pending, then pass.
state_of() {
  printf '%s\n' "$runs" | awk -F'\t' -v want="$1" '
    $1 != want { next }
    {
      if ($2 != "completed") s = "pending"
      else if ($3 == "success" || $3 == "neutral" || $3 == "skipped") s = "pass"
      else s = "fail"
      rank = (s == "fail") ? 3 : (s == "pending") ? 2 : 1
      if (rank > best) { best = rank; state = s; url = $4 }
    }
    END {
      if (!best) { state = "missing"; url = "" }
      if (url == "") url = "-"
      print state "\t" url
    }'
}

# join <names...>: the names, joined by ", ".
join() { local IFS=$'\x1f'; local s="$*"; printf '%s' "${s//$'\x1f'/, }"; }

start=$(date +%s)
failures=0
last_seen=""
while :; do
  gh_error=""
  # shortcut: reads check runs only, not commit statuses; read /commits/<sha>/status too when a project's required check reports as a status.
  sha="" runs=""
  if gh_api sha "repos/{owner}/{repo}/pulls/$pr" --jq .head.sha && [ -n "$sha" ] &&
    # --paginate: a commit can carry more than one page of check runs, and a required one may be on page 2.
    gh_api runs --paginate "repos/{owner}/{repo}/commits/$sha/check-runs?filter=latest&per_page=100" \
      --jq '.check_runs[] | [.name, .status, (.conclusion // ""), (.details_url // "")] | @tsv'; then
    failures=0
  else
    [ -n "$gh_error" ] || gh_error="no head commit for pull request #$pr"
    failures=$(( failures + 1 ))
    if [ "$failures" -ge 3 ]; then
      echo "CHECKS: ERROR gh api failed three times: $gh_error"
      exit 4
    fi
    say "gh api failed ($failures of 3): $gh_error"
    sleep "$poll"
    continue
  fi

  lines="" failed=() pending=() missing=() summary=""
  for name in "${checks[@]}"; do
    result="$(state_of "$name")"
    state="${result%%$'\t'*}"
    lines+="$name"$'\t'"$result"$'\n'
    summary+="$name $state, "
    case $state in
      fail) failed+=("$name") ;;
      pending) pending+=("$name") ;;
      missing) missing+=("$name") ;;
    esac
  done
  if [ "$sha $summary" != "$last_seen" ]; then
    say "${sha:0:7}: ${summary%, }"
    last_seen="$sha $summary"
  fi

  if [ "${#failed[@]}" -gt 0 ]; then
    printf '%s' "$lines"; echo "CHECKS: FAIL sha=$sha $(join "${failed[@]}")"; exit 1
  fi
  if [ "${#pending[@]}" -eq 0 ] && [ "${#missing[@]}" -eq 0 ]; then
    printf '%s' "$lines"; echo "CHECKS: PASS sha=$sha"; exit 0
  fi
  if [ "$max_wait" -eq 0 ] || [ $(( $(date +%s) - start )) -ge $(( max_wait * 60 )) ]; then
    printf '%s' "$lines"
    if [ "${#missing[@]}" -gt 0 ]; then
      echo "CHECKS: MISSING sha=$sha $(join "${missing[@]}")"; exit 2
    fi
    echo "CHECKS: PENDING sha=$sha $(join "${pending[@]}")"; exit 3
  fi
  sleep "$poll"
done

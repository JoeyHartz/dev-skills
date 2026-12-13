#!/usr/bin/env bash
# Merge a pull request through GitHub's REST API, only when its required checks pass at the sha
# the caller names.
#
# This is the only path ship merges by. It checks once more, at the exact sha, right before the
# merge, and tells GitHub to merge only that sha: a commit pushed after the checks passed can't
# slip in untested. It never turns on GitHub's auto-merge.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: merge-pr.sh [--method merge|squash|rebase] <pr> <sha> <check> [<check>...]

Options may also come after the names; after --, every word is a name.

Run from inside the repository; gh reads the owner and name from its remote.
<sha> is the head commit the checks were watched on. Name each required check exactly as
GitHub shows it. With no required check, nothing proves the merge safe: a person merges.

Options:
  --method <merge|squash|rebase>  How GitHub merges (default: merge)
  -h, --help                      Show this help

Output, on stdout, one line:
  MERGED #<pr> <merge commit sha>                                  exit 0
  NOT MERGED #<pr>: the head moved from <sha7> to <sha7>; watch the checks again      exit 1
  NOT MERGED #<pr>: the required checks are not all passing (<the CHECKS line>)       exit 1
  NOT MERGED #<pr>: GitHub refused the merge: <reason>                                exit 1
Exit code 64 is a usage error.
USAGE
}

fail_usage() { echo "merge-pr: $1" >&2; usage >&2; exit 64; }

method=merge
# Options may come before, between or after the pull request, sha and check names; after --,
# every word is a name. Stopping at the first name would turn a later "--method squash" into two
# check names, and the merge would be refused or made with the default method.
args=()
while [ $# -gt 0 ]; do
  case $1 in
    --method) [ $# -ge 2 ] || fail_usage "--method needs a value"
      method=$2; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; args+=("$@"); break ;;
    -*) fail_usage "unknown option $1" ;;
    *) args+=("$1"); shift ;;
  esac
done
set -- ${args[@]+"${args[@]}"}
case $method in
  merge|squash|rebase) ;;
  *) fail_usage "--method is merge, squash or rebase, not $method" ;;
esac
pr=${1:-} sha=${2:-}
case $pr in
  '') fail_usage "name the pull request" ;;
  *[!0-9]*) fail_usage "the pull request is a number, not $pr" ;;
esac
case $sha in
  '') fail_usage "name the head sha the checks were watched on" ;;
  *[!0-9a-f]*) fail_usage "the sha is lowercase hex, not $sha" ;;
esac
shift 2
[ $# -gt 0 ] || { echo "merge-pr: name at least one required check; with none, a person merges" >&2; exit 64; }

# One poll, no waiting: the caller already watched the checks settle.
set +e
watch_out="$(bash "$(dirname "$0")/watch-checks.sh" --max-wait 0 -- "$pr" "$@")"
watch_code=$?
set -e
# watch-checks' own usage errors (64) and a missing gh (66) already printed why on stderr.
case $watch_code in 64|66) exit "$watch_code" ;; esac
checks_line="$(printf '%s\n' "$watch_out" | tail -1)"

# Read the sha before the state, so a moved head says so even when its checks fail.
if [[ "$checks_line" =~ ^CHECKS:\ [A-Z]+\ sha=([^ ]+) ]] && [ "${BASH_REMATCH[1]}" != "$sha" ]; then
  echo "NOT MERGED #$pr: the head moved from ${sha:0:7} to ${BASH_REMATCH[1]:0:7}; watch the checks again"
  exit 1
fi
# Both the exit code and the line must say PASS, so no output can stand in for a pass.
if [ "$watch_code" -ne 0 ] || [ "$checks_line" != "CHECKS: PASS sha=$sha" ]; then
  echo "NOT MERGED #$pr: the required checks are not all passing ($checks_line)"
  exit 1
fi

err_file="$(mktemp)"
trap 'rm -f "$err_file"' EXIT
# The config's list can miss a check the branch's protection requires, and an admin's token can merge past it.
# GitHub's mergeable_state reads blocked while any protection rule is unmet, whoever asks; unknown and the
# rest go on, and GitHub's own answer to the merge decides.
set +e
state="$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .mergeable_state 2>"$err_file")"
status=$?
set -e
if [ "$status" -ne 0 ]; then
  reason="$(grep -v '^[[:space:]]*$' "$err_file" | tail -1 || true)"
  echo "NOT MERGED #$pr: GitHub refused the merge: couldn't read its merge state: ${reason:-gh exited $status}"
  exit 1
fi
if [ "$state" = "blocked" ]; then
  echo "NOT MERGED #$pr: GitHub refused the merge: the branch's protection reads blocked (a required check or review is missing; the config may not list every required check)"
  exit 1
fi
set +e
merged="$(gh api -X PUT "repos/{owner}/{repo}/pulls/$pr/merge" -f sha="$sha" -f merge_method="$method" --jq .sha 2>"$err_file")"
status=$?
set -e
if [ "$status" -ne 0 ]; then
  reason="$(grep -v '^[[:space:]]*$' "$err_file" | tail -1 || true)"
  echo "NOT MERGED #$pr: GitHub refused the merge: ${reason:-gh exited $status}"
  exit 1
fi
echo "MERGED #$pr $merged"

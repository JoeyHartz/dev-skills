#!/usr/bin/env bash
# Run a brief's phases one after another, one fresh Claude Code session per phase.
#
# Each phase session plans and builds the phase, opens a pull request and prints a
# status line. On "STATUS: DONE pr=<n>" this script waits for that pull request to
# merge, then runs a retro session on the default branch (unless --no-retro). The
# retro either proposes nothing ("STATUS: DONE pr=none") or opens a pull request,
# which this script waits for too. Then it pulls the default branch and starts the
# next phase. Any other status, a missing status, or a closed pull request stops the run.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: run-phases.sh <brief.md> [options] [-- <extra claude options>]

Run from the repository root, on the default branch, with a clean working tree.

Options:
  --from <n>             First phase to run (default: the one after the last DONE
                         entry in the progress log)
  --to <n>               Last phase to run (default: the brief's last phase)
  --model <name>         Model for each phase session (default: Claude Code's default)
  --permission-mode <m>  Permission mode for each session (default: auto)
  --poll <seconds>       How often to check whether a pull request merged (default: 60)
  --max-wait <hours>     Stop if a pull request hasn't merged after this long (default: 72)
  --no-retro             Skip the retro session after each merged phase
  --dry-run              Print what would run, without starting any session
  -h, --help             Show this help

Anything after "--" is passed to every claude session as is, for example
  run-phases.sh docs/specs/x-design.md -- --max-budget-usd 20

Exit codes: 0 all phases done; 2 a phase stopped (BLOCKED, NEEDS_OWNER or no
status); 3 a pull request was closed or didn't merge in time; 64-66 usage errors.
EOF
}

brief="" from="" to="" model="" mode="auto" poll=60 max_wait=72 dry=0 retro=1
extra=()
while [ $# -gt 0 ]; do
  case $1 in
    --from) from=$2; shift 2 ;;
    --to) to=$2; shift 2 ;;
    --model) model=$2; shift 2 ;;
    --permission-mode) mode=$2; shift 2 ;;
    --poll) poll=$2; shift 2 ;;
    --max-wait) max_wait=$2; shift 2 ;;
    --no-retro) retro=0; shift ;;
    --dry-run) dry=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; extra=("$@"); break ;;
    -*) echo "run-phases: unknown option $1" >&2; usage >&2; exit 64 ;;
    *) [ -z "$brief" ] || { echo "run-phases: one brief at a time" >&2; exit 64; }; brief=$1; shift ;;
  esac
done
[ -n "$brief" ] || { usage >&2; exit 64; }
[ -f "$brief" ] || { echo "run-phases: no brief at $brief" >&2; exit 66; }
for v in "$poll" "$max_wait" ${from:+"$from"} ${to:+"$to"}; do
  case $v in ''|*[!0-9]*) echo "run-phases: --from, --to, --poll and --max-wait take whole numbers" >&2; exit 64;; esac
done

say() { printf '[run-phases %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }

# The progress log: the brief's "Progress log:" line, else <brief>-progress.md beside it.
log_path=$(sed -n 's/^Progress log:[[:space:]]*//p' "$brief" | head -1 | sed 's/[`[:space:]]*$//; s/^`//')
if [ -z "$log_path" ] || [ "${log_path#<}" != "$log_path" ]; then
  log_path="${brief%-design.md}-progress.md"
fi

# Phase names: numbered bold items under "## Phases".
phase_names=$(awk '
  /^## Phases[[:space:]]*$/ { on = 1; next }
  on && /^## / { exit }
  on && /^[0-9]+\. \*\*/ {
    n = $0; sub(/\..*/, "", n)
    name = $0; sub(/^[0-9]+\. \*\*/, "", name); sub(/\*\*.*/, "", name); sub(/\.$/, "", name)
    print n "\t" name
  }
' "$brief")
[ -n "$phase_names" ] || { echo "run-phases: no numbered phases under \"## Phases\" in $brief" >&2; exit 65; }
last_phase=$(printf '%s\n' "$phase_names" | tail -1 | cut -f1)
phase_name() { printf '%s\n' "$phase_names" | awk -F'\t' -v n="$1" '$1 == n { print $2 }'; }

# The next phase: one after the highest "## Phase <n>" entry whose Status is DONE.
last_done() {
  [ -f "$log_path" ] || { echo 0; return; }
  awk '
    /^## Phase [0-9]+/ { p = $3; sub(/[^0-9].*/, "", p); next }
    /^## / { p = "" }
    p != "" && /^[-*][[:space:]]*Status:[[:space:]]*DONE/ { if (p + 0 > best) best = p + 0 }
    END { print best + 0 }
  ' "$log_path"
}
[ -n "$from" ] || from=$(( $(last_done) + 1 ))
[ -n "$to" ] || to=$last_phase
if [ "$from" -gt "$to" ]; then
  say "Nothing to run: the first phase to run is $from and the last is $to (progress log: $log_path)."
  exit 0
fi

default_branch=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||' || true)
[ -n "$default_branch" ] || default_branch=main
run_dir="$(cd "$(git rev-parse --git-common-dir)" && pwd)/dev-skills/runs/$(date '+%Y%m%d-%H%M%S')"

prompt_for() {
  local n=$1 name=$2
  cat <<EOF
Run phase $n ($name) of the program in $brief.

Read .claude/project.md, then the brief's How to work section, then the whole progress log at $log_path.
Call the Skill tool with \`plan\` for phase $n. Then call the Skill tool with \`build\` with that plan.

run-phases.sh started this session; it runs the retro after each merge itself.
You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only for one of build's four stop conditions.

End your final message with build's status line, alone on the last line.
EOF
}

retro_prompt_for() {
  local n=$1 name=$2 pr=$3
  cat <<EOF
/dev-skills:retro $pr — the merged pull request of phase $n ($name) of the program in $brief. Progress log: $log_path.

run-phases.sh started this session; it runs the retro after each merge itself.
You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only where the retro skill says to.

End your final message with the retro's status line, alone on the last line.
EOF
}

# status_of <file>: the session's last status line, or nothing.
status_of() {
  grep -E '^STATUS: ' "$1" | tail -1 || true
}

# wait_merged <pr>: polls until the pull request merges; exits 3 if it's closed or doesn't merge in time.
wait_merged() {
  local pr=$1 waited=0 state
  while :; do
    # REST, not "gh pr view": some environments allow only GitHub's REST API.
    state=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq 'if .merged then "MERGED" elif .state == "closed" then "CLOSED" else "OPEN" end' 2>/dev/null || echo UNKNOWN)
    case $state in
      MERGED) say "Pull request #$pr merged."; return 0 ;;
      CLOSED) say "Pull request #$pr was closed without merging. Stopping."; exit 3 ;;
    esac
    if [ "$waited" -ge $((max_wait * 3600)) ]; then
      say "Pull request #$pr hasn't merged after $max_wait hours (state: $state). Stopping."
      exit 3
    fi
    [ "$waited" -gt 0 ] || say "Waiting for pull request #$pr to merge (state: $state)."
    sleep "$poll"
    waited=$((waited + poll))
  done
}

# pr_number <status line>: the value after "pr=" without a leading #; the caller checks it's digits.
pr_number() {
  local pr=${1#*pr=}
  pr=${pr%% *}
  printf '%s\n' "${pr#\#}"
}

# run_retro <n> <name> <pr>: one retro session for phase n's merged pull request, then the
# retro's own pull request, if it opened one. A retro's own merge gets no retro.
run_retro() {
  local n=$1 name=$2 pr=$3 out code status retro_pr
  local rargs=(-p "$(retro_prompt_for "$n" "$name" "$pr")" --permission-mode "$mode" -n "Retro after phase $n: $name")
  [ -z "$model" ] || rargs+=(--model "$model")
  [ ${#extra[@]} -eq 0 ] || rargs+=("${extra[@]}")
  # After the last phase there is no phase to carry on from.
  local next=", then run this script again to carry on from phase $((n + 1))."
  [ "$n" -lt "$to" ] || next=". Phase $n was the last; nothing is left to run."
  local stop="Stopping. Finish the retro by hand (/dev-skills:retro $pr)$next"

  if [ -n "$(git status --porcelain)" ]; then
    say "The working tree has uncommitted changes before the retro after phase $n. Commit or stash them, then run this script again."
    exit 2
  fi
  git checkout --quiet "$default_branch"
  git pull --quiet --ff-only

  out="$run_dir/retro-$n.log"
  say "Retro after phase $n. Session output: $out"
  set +e
  claude "${rargs[@]}" >"$out" 2>&1
  code=$?
  set -e

  status=$(status_of "$out")
  if [ -z "$status" ]; then
    say "The retro after phase $n stopped without a status line (claude exit code $code). Read $out."
    say "$stop"
    exit 2
  fi
  # Trailing whitespace would otherwise turn "pr=none " into a stop.
  status=${status%"${status##*[![:space:]]}"}
  say "Retro after phase $n: $status"
  case $status in
    "STATUS: DONE pr=none") say "The retro after phase $n proposed no changes."; return 0 ;;
    "STATUS: DONE pr="*)
      retro_pr=$(pr_number "$status")
      case $retro_pr in
        ''|*[!0-9]*) ;;
        *) wait_merged "$retro_pr"; return 0 ;;
      esac
      ;;
    # Every proposal waits for the owner: running the retro again would only stop again.
    "STATUS: NEEDS_OWNER retro of pull request #"*)
      say "Stopping. The retro after phase $n left proposals for you; read them in $out, act on them$next"
      exit 2
      ;;
  esac
  # A pull request other than the phase's is the retro's own, still open: running the retro
  # again would open a second one.
  local re='pull request #([0-9]+)'
  if [[ $status =~ $re ]] && [ "${BASH_REMATCH[1]}" != "$pr" ]; then
    say "Stopping. The retro's pull request #${BASH_REMATCH[1]} needs you. Merge or close it$next"
    exit 2
  fi
  say "$stop"
  exit 2
}

if [ "$dry" -eq 0 ]; then
  if [ -n "$(git status --porcelain)" ]; then
    echo "run-phases: the working tree has uncommitted changes; commit or stash them first" >&2
    exit 64
  fi
  command -v claude >/dev/null || { echo "run-phases: claude isn't on PATH" >&2; exit 66; }
  command -v gh >/dev/null || { echo "run-phases: gh isn't on PATH" >&2; exit 66; }
  mkdir -p "$run_dir"
fi

say "Brief: $brief. Progress log: $log_path. Phases $from to $to. Default branch: $default_branch."

n=$from
while [ "$n" -le "$to" ]; do
  name=$(phase_name "$n")
  [ -n "$name" ] || { echo "run-phases: the brief has no phase $n" >&2; exit 65; }
  args=(-p "$(prompt_for "$n" "$name")" --permission-mode "$mode" -n "Phase $n: $name")
  [ -z "$model" ] || args+=(--model "$model")
  [ ${#extra[@]} -eq 0 ] || args+=("${extra[@]}")

  if [ "$dry" -eq 1 ]; then
    say "Would run phase $n: $name"
    printf '  claude -p <prompt> --permission-mode %s -n "Phase %s: %s"%s %s\n' "$mode" "$n" "$name" "${model:+ --model $model}" "${extra[*]:-}"
    prompt_for "$n" "$name" | sed 's/^/  | /'
    [ "$retro" -eq 0 ] || say "Would run the retro after phase $n"
    n=$((n + 1))
    continue
  fi

  if [ -n "$(git status --porcelain)" ]; then
    say "The working tree has uncommitted changes before phase $n. Commit or stash them, then run this script again."
    exit 2
  fi
  git checkout --quiet "$default_branch"
  git pull --quiet --ff-only

  out="$run_dir/phase-$n.log"
  say "Phase $n: $name. Session output: $out"
  set +e
  claude "${args[@]}" >"$out" 2>&1
  code=$?
  set -e

  status=$(status_of "$out")
  if [ -z "$status" ]; then
    say "Phase $n stopped without a status line (claude exit code $code). Read $out."
    exit 2
  fi
  say "Phase $n: $status"
  case $status in
    "STATUS: DONE pr="*) ;;
    *) say "Stopping. Answer or unblock it, then run this script again to carry on."; exit 2 ;;
  esac

  pr=$(pr_number "$status")
  case $pr in
    ''|*[!0-9]*) say "Phase $n's status line names no pull request number. Read $out."; exit 2 ;;
  esac
  wait_merged "$pr"
  [ "$retro" -eq 0 ] || run_retro "$n" "$name" "$pr"
  n=$((n + 1))
done

if [ "$dry" -eq 0 ]; then
  git checkout --quiet "$default_branch"
  git pull --quiet --ff-only
fi
say "Done: phases $from to $to."

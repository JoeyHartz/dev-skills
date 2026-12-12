#!/usr/bin/env bash
# Print a chained run's next step: what follows the session that just ended, the scheduled
# task's name and time, and the next session's kickoff prompt.
#
# The build and retro skills run this at the end of a chained session (a cloud session whose
# prompt has "Chain: on", running a program's phase or retro; see skills/build/references/chaining.md),
# then schedule the step it prints. It only reads the brief and the progress log; it schedules nothing itself.
#
# Usage: next-step.sh <brief> --after <phase|retro> --status "<status line>"
#                     [--phase <n>] [--now <epoch seconds>] [--delay <minutes>] [--retro]
#
# A retro after each merged phase is opt-in: only with --retro does a phase lead to its retro.
# The prompts it prints carry the line "Retro: on" forward, so later sessions pass --retro too.
#
# Output, in this order, leaving out lines that don't apply:
#   NEXT: <phase <n> | retro <n> pr=<pr> | done | stop>
#   TASK: <scheduled task name>
#   AT: <YYYY-MM-DDTHH:MM:00Z>
#   REASON: <why done or stop>
#   PROMPT:
#   <the kickoff prompt>
#
# Exit codes: 0 phase, retro or done; 2 stop; 64 usage error; 65 the brief has no phases, or
# not the phase needed; 66 no brief at that path; 1 the plugin's repository can't be read.
set -euo pipefail

# shellcheck source=program.sh
source "$(dirname "${BASH_SOURCE[0]}")/program.sh"

fail() { echo "next-step: $2" >&2; exit "$1"; }

brief="" after="" status="" have_status=0 phase="" now="" delay=5 retro=0
while [ $# -gt 0 ]; do
  case $1 in
    --after|--status|--phase|--now|--delay)
      [ $# -ge 2 ] || fail 64 "$1 needs a value"
      case $1 in
        --after) after=$2 ;;
        --status) status=$2; have_status=1 ;;
        --phase) phase=$2 ;;
        --now) now=$2 ;;
        --delay) delay=$2 ;;
      esac
      shift 2 ;;
    --retro) retro=1; shift ;;
    --) shift
      for word in "$@"; do
        [ -z "$brief" ] || fail 64 "one brief at a time"; brief=$word
      done
      break ;;
    -*) fail 64 "unknown option $1" ;;
    *) [ -z "$brief" ] || fail 64 "one brief at a time"; brief=$1; shift ;;
  esac
done
[ -n "$brief" ] || fail 64 "usage: next-step.sh <brief> --after <phase|retro> --status \"<status line>\" [--phase <n>] [--now <epoch seconds>] [--delay <minutes>] [--retro]"
case $after in phase|retro) ;; *) fail 64 "--after takes phase or retro" ;; esac
[ "$have_status" -eq 1 ] || fail 64 "--status is required; pass --status \"\" when the session printed none"
for v in ${phase:+"$phase"} ${now:+"$now"} "$delay"; do
  case $v in ''|*[!0-9]*) fail 64 "--phase, --now and --delay take whole numbers" ;; esac
done
[ -f "$brief" ] || fail 66 "no brief at $brief"
last=$(program_last_phase "$brief") || fail 65 "no numbered phases under \"## Phases\" in $brief"

log=$(program_log_path "$brief")
[ -n "$phase" ] || phase=$(program_last_done "$log")
program=$(program_name "$brief")

stop() {
  printf 'NEXT: stop\nREASON: %s\n' "${status:-no status line}"
  exit 2
}

# at: now plus the delay, rounded up to the next whole minute, in UTC.
at() {
  local t
  t=$(( (${now:-$(date +%s)} + delay * 60 + 59) / 60 * 60 ))
  date -u -d "@$t" '+%Y-%m-%dT%H:%M:00Z' 2>/dev/null || date -u -r "$t" '+%Y-%m-%dT%H:%M:00Z'
}

no_source="no \"repository\" in the plugin's .claude-plugin/plugin.json, so the prompt can't name it"

pr=$(program_status_pr "$status") || stop

if [ "$after" = phase ]; then
  # A phase's DONE names its pull request; pr=none is a retro's.
  [ "$pr" != none ] || stop
  if [ "$retro" -eq 1 ]; then
    name=$(program_phase_name "$brief" "$phase") || fail 65 "no phase $phase under \"## Phases\" in $brief"
    prompt=$(program_retro_prompt chain "$brief" "$log" "$phase" "$name" "$pr") || fail 1 "$no_source"
    printf 'NEXT: retro %s pr=%s\nTASK: %s\nAT: %s\nPROMPT:\n%s\n' "$phase" "$pr" "$program: retro after phase $phase" "$(at)" "$prompt"
    exit 0
  fi
fi

if [ "$phase" -ge "$last" ]; then
  printf 'NEXT: done\nREASON: phase %s was the last phase of %s\n' "$phase" "$brief"
  exit 0
fi
next=$((phase + 1))
name=$(program_phase_name "$brief" "$next") || fail 65 "no phase $next under \"## Phases\" in $brief"
prompt=$(program_phase_prompt chain "$brief" "$log" "$next" "$name" "$retro") || fail 1 "$no_source"
printf 'NEXT: phase %s\nTASK: %s\nAT: %s\nPROMPT:\n%s\n' "$next" "$program: phase $next" "$(at)" "$prompt"

#!/usr/bin/env bash
# Stop hook: refuses to end a build session whose ledger shows a task dispatched but not complete,
# or no Verify: line, unless the session ends on a STATUS: BLOCKED or STATUS: NEEDS_OWNER line, ship has written its status,
# or a subagent dispatched in the background hasn't returned yet.
# Allow = exit 0 with no output. Refuse = exit 0 and {"decision":"block","reason":"..."} on stdout.
# Pure bash 3.2 (stock macOS): no jq, python, ${var,,}, mapfile or associative arrays.
# It fails open: anything it can't read or parse means no output.

case "$0" in
  */*) hooks_dir="${0%/*}" ;;
  *) hooks_dir="." ;;
esac
. "$hooks_dir/lib.sh" 2>/dev/null || exit 0

hook_input

# 1. Never refuse twice in a row: this stop already follows a refusal.
json_true stop_hook_active && exit 0

# 2. The project folder must be in a git repo.
dir="${CLAUDE_PROJECT_DIR:-}"
[ -n "$dir" ] || dir="$(json_string cwd)" || dir=""
[ -n "$dir" ] || dir="$PWD"
common="$(git -C "$dir" rev-parse --git-common-dir 2>/dev/null)" || exit 0
[ -n "$common" ] || exit 0
case "$common" in
  /*) ;;
  # From a subfolder git answers with a relative path such as ../../.git; cd tidies it for the message.
  *) common="$(cd "$dir/$common" 2>/dev/null && pwd)" || exit 0 ;;
esac
[ -n "$common" ] || exit 0

# 3. The newest ledger is the build in progress.
ledger="$(ls -t "$common"/dev-skills/*/ledger.md 2>/dev/null | head -n 1)"
[ -n "$ledger" ] && [ -r "$ledger" ] || exit 0
folder="${ledger%/ledger.md}"
folder="${folder##*/}"

# 4. Only the session that runs this build is held to its ledger. grep reads the file, so a transcript of
# many MB never passes through bash.
transcript="$(json_string transcript_path)" || exit 0
[ -n "$transcript" ] && [ -r "$transcript" ] || exit 0
grep -qF -- "dev-skills/$folder" "$transcript" 2>/dev/null || exit 0

# 5. A session that says why it stopped may end.
nl=$'\n'
last="$(json_string last_assistant_message)" || last=""
case "$nl$last" in
  *"${nl}STATUS: BLOCKED"* | *"${nl}STATUS: NEEDS_OWNER"*) exit 0 ;;
esac
# The last ship status counts only while no Task line follows it: a build resumed after ship stopped
# is held to its ledger again. A DONE status means the phase shipped, even from a ledger with no Verify: line.
ship="$(awk '{ sub(/\r$/, "") } /^Ship: STATUS:/ { last = $0 } /^Task / { last = "" } END { print last }' "$ledger" 2>/dev/null)"
case "$ship" in
  "Ship: STATUS: DONE"* | "Ship: STATUS: BLOCKED"* | "Ship: STATUS: NEEDS_OWNER"*) exit 0 ;;
esac

# 6. A subagent running in the background wakes the session when it returns, so ending the turn to wait
# for it is fine. Each label counts from its last line: dispatched holds the turn open, returned closes it.
# shortcut: a background line never marked returned lets every turn end; build writes the return first
# thing, and a transcript-based check would replace this if forgotten returns are seen.
waiting="$(awk '
  { sub(/\r$/, "") }
  /^Background .+: dispatched/ { l = $0; sub(/^Background /, "", l); sub(/: dispatched.*$/, "", l); bg[l] = 1 }
  /^Background .+: returned/ { l = $0; sub(/^Background /, "", l); sub(/: returned.*$/, "", l); bg[l] = 0 }
  END { for (l in bg) if (bg[l]) { print "yes"; exit } }
' "$ledger" 2>/dev/null)"
[ -n "$waiting" ] && exit 0

# 7. Every dispatched task needs a later completion, and the ledger needs a Verify: line.
open="$(awk '
  { sub(/\r$/, "") }
  /^Task [0-9]+: dispatched/ { n = $2; sub(/:$/, "", n); state[n] = 1 }
  /^Task [0-9]+: complete/ { n = $2; sub(/:$/, "", n); state[n] = 0 }
  END { for (n in state) if (state[n]) print n + 0 }
' "$ledger" 2>/dev/null | sort -n | paste -sd , - | sed 's/,/, /g')"

reason=""
if [ -n "$open" ]; then
  case "$open" in
    *,*) tasks="Tasks $open" ;;
    *) tasks="Task $open" ;;
  esac
  reason="dev-skills: the build ledger $ledger shows $tasks dispatched but not complete. Finish and review it, or end with a STATUS: BLOCKED or STATUS: NEEDS_OWNER line that says why."
fi
if ! grep -q '^Verify: ' "$ledger" 2>/dev/null; then
  verify="dev-skills: the build ledger $ledger has no Verify: line. Call the Skill tool with \`verify\` and write its result to the ledger, or end with a STATUS: BLOCKED or STATUS: NEEDS_OWNER line that says why."
  reason="${reason:+$reason }$verify"
fi
[ -n "$reason" ] || exit 0
printf '{"decision":"block","reason":"%s"}\n' "$(json_escape "$reason")"
exit 0

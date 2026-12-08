#!/usr/bin/env bash
# Tests skills/debugging/scripts/hitl-loop.sh, the human-in-the-loop reproduction script,
# with a person's answers fed on stdin.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$T_TMP/hitl-loop.sh"

# run_loop <stdin text>: copies the script to T_TMP as the skill says to, runs it there,
# and sets out (stdout and stderr) and code.
run_loop() {
  cp "$DEV_SKILLS_ROOT/skills/debugging/scripts/hitl-loop.sh" "$script" 2>/dev/null
  out="$(printf '%b' "$1" | bash "$script" 2>&1)"; code=$?
}

case_answers_captured() {
  run_loop '\ny\nboom\n'
  check_eq "answered: exit code" 0 "$code"
  check_contains "answered: prints the captured block" "--- Captured ---" "$out"
  check_contains "answered: captures ERRORED" "ERRORED=y" "$out"
  check_contains "answered: captures ERROR_MSG" "ERROR_MSG=boom" "$out"
}

case_stdin_closed_early() {
  run_loop '\n'
  if [ "$code" -ne 0 ]; then
    ok "closed early: exits non-zero"
  else
    not_ok "closed early: exits non-zero" "exit code was 0; output: $out"
  fi
  check_not_contains "closed early: no captured block" "--- Captured ---" "$out"
}

case_answers_captured
case_stdin_closed_early
t_done

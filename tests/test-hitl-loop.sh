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

# captured_block: the lines from "--- Captured ---" to the end of out.
captured_block() {
  printf '%s\n' "$out" | sed -n '/^--- Captured ---$/,$p'
}

case_answers_captured() {
  run_loop '\ny\nboom\n.\ny\n'
  check_eq "answered: exit code" 0 "$code"
  check_contains "answered: prints the captured block" "--- Captured ---" "$out"
  check_contains "answered: captures ERRORED" "ERRORED=y" "$out"
  check_contains "answered: captures ERROR_MSG" "$(printf 'ERROR_MSG<<EOF\nboom\nEOF')" "$out"
  check_contains "answered: captures AGAIN" "AGAIN=y" "$out"
}

# A pasted stack trace spans lines: all of it is the answer, and none of it answers the next question.
case_multiline_paste() {
  run_loop '\ny\nTraceback (most recent call last):\n  File "app", line 3\nValueError: boom\n.\ny\n'
  check_eq "multi-line: exit code" 0 "$code"
  check_eq "multi-line: captured block holds the whole paste and the later answer" \
    "$(printf '%s\n' '--- Captured ---' 'ERRORED=y' 'ERROR_MSG<<EOF' \
      'Traceback (most recent call last):' '  File "app", line 3' 'ValueError: boom' 'EOF' 'AGAIN=y')" \
    "$(captured_block)"
}

case_stdin_closed_in_paste() {
  run_loop '\ny\nTraceback (most recent call last):\n'
  if [ "$code" -ne 0 ]; then
    ok "closed in paste: exits non-zero"
  else
    not_ok "closed in paste: exits non-zero" "exit code was 0; output: $out"
  fi
  check_not_contains "closed in paste: no captured block" "--- Captured ---" "$out"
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
case_multiline_paste
case_stdin_closed_in_paste
case_stdin_closed_early
t_done

#!/usr/bin/env bash
# Human-in-the-loop reproduction script, for a symptom only a person can trigger.
#
# Copy this file to a scratch folder and edit the steps between the markers. The person
# runs it, not the agent: it reads their answers from a terminal, and an agent's shell has
# none, so there it stops at the first prompt. Ask the person to run it in their own
# terminal (in Claude Code, `!` before the command runs it there) and paste back the
# "--- Captured ---" block. Each step waits for them; each answer is read from their input.
#
#   step "<instruction>"        shows the instruction and waits for Enter
#   capture VAR "<question>"    shows the question and reads one line into VAR
#
# At the end it prints "--- Captured ---" and one KEY=VALUE line per answer.
#
# Captured values are printed where the agent reads them. Capture what the person
# observes; leave signing in, passwords and keys to them as a `step`.
#
# If input ends before the last question, it exits non-zero and prints nothing captured.

set -euo pipefail

step() {
  printf '\n>>> %s\n' "$1"
  read -r -p "    [Enter when done] " _
}

capture() {
  local var="$1" question="$2" answer
  printf '\n>>> %s\n' "$question"
  read -r -p "    > " answer
  printf -v "$var" '%s' "$answer"
}

# --- edit below ---------------------------------------------------------

step "Open the screen where the problem shows, signed in as yourself."

capture ERRORED "Do the action that fails. Did it show an error? (y/n)"

capture ERROR_MSG "Paste the error message, or type none:"

# --- edit above ---------------------------------------------------------

printf '\n--- Captured ---\n'
printf 'ERRORED=%s\n' "$ERRORED"
printf 'ERROR_MSG=%s\n' "$ERROR_MSG"

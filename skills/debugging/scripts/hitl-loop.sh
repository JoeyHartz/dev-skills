#!/usr/bin/env bash
# Human-in-the-loop reproduction script, for a symptom only a person can trigger.
#
# Copy this file to a scratch folder and edit the steps between the markers. The person
# runs it, not the agent: it reads their answers from a terminal, and an agent's shell has
# none, so there it stops at the first prompt. Ask the person to run it in a terminal of
# their own and paste back the "--- Captured ---" block. Each step waits for them; each
# answer is read from their input.
#
#   step "<instruction>"            shows the instruction and waits for Enter
#   capture VAR "<question>"        shows the question and reads one line into VAR
#   capture_lines VAR "<question>"  reads lines into VAR until a line holding only "."
#
# Use capture_lines for anything that can span lines, such as an error or a stack trace:
# capture takes one line, and the rest of a paste would answer the next questions.
#
# At the end it prints "--- Captured ---", then VAR=value for each capture and, for each
# capture_lines, VAR<<EOF, the lines, and EOF.
#
# Captured values are printed where the agent reads them. Capture what the person
# observes; leave signing in, passwords and keys to them as a `step`.
#
# If input ends before the last question, it exits non-zero and prints nothing captured.

set -euo pipefail

captured=''

step() {
  printf '\n>>> %s\n' "$1"
  read -r -p "    [Enter when done] " _
}

capture() {
  local var="$1" question="$2" answer
  printf '\n>>> %s\n' "$question"
  read -r -p "    > " answer
  printf -v "$var" '%s' "$answer"
  captured+="$var=$answer"$'\n'
}

# shortcut: a pasted line that is exactly "EOF" ends the value early for whoever parses the
# block; pick a rarer marker if that ever happens.
capture_lines() {
  local var="$1" question="$2" line answer=''
  printf '\n>>> %s\n' "$question"
  while :; do
    # IFS= keeps the leading spaces a stack trace uses for indentation.
    IFS= read -r line
    [ "$line" = "." ] && break
    answer+="$line"$'\n'
  done
  printf -v "$var" '%s' "${answer%$'\n'}"
  captured+="$var<<EOF"$'\n'"${answer}EOF"$'\n'
}

# --- edit below ---------------------------------------------------------

step "Open the screen where the problem shows, signed in as yourself."

capture ERRORED "Do the action that fails. Did it show an error? (y/n)"

capture_lines ERROR_MSG "Paste the error message, then a line with only a dot. If there is none, type only the dot:"

capture AGAIN "Do the action once more. Did the same error show? (y/n)"

# --- edit above ---------------------------------------------------------

printf '\n--- Captured ---\n%s' "$captured"

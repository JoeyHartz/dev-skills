#!/usr/bin/env bash
# Extract one task from a plan, with the plan's Global Constraints, into a brief file.
# Usage: task-brief.sh <plan.md> <task number> <output dir>
# Prints the path of the brief it wrote.
set -euo pipefail

if [ $# -ne 3 ]; then
  echo "usage: task-brief.sh <plan.md> <task number> <output dir>" >&2
  exit 64
fi
plan=$1 n=$2 out=$3
[ -f "$plan" ] || { echo "task-brief: no plan at $plan" >&2; exit 66; }
case $n in ''|*[!0-9]*) echo "task-brief: task number must be a number" >&2; exit 64;; esac

mkdir -p "$out"
brief="$out/task-$n-brief.md"

# Global Constraints: from its heading to the next level-2 heading.
constraints=$(awk '
  /^## Global Constraints[[:space:]]*$/ { on = 1; print; next }
  on && /^## / { exit }
  on { print }
' "$plan")

# The task: from "### Task N:" to the next "### Task", a level-2 heading, or a "---" rule.
task=$(awk -v n="$n" '
  $0 ~ "^### Task " n ":" { on = 1; print; next }
  on && (/^### Task [0-9]+:/ || /^## / || /^---[[:space:]]*$/) { exit }
  on { print }
' "$plan")

if [ -z "$task" ]; then
  echo "task-brief: no \"### Task $n:\" heading in $plan" >&2
  exit 65
fi

{
  echo "# Brief: Task $n"
  echo
  echo "From the plan: $plan"
  echo
  if [ -n "$constraints" ]; then
    echo "$constraints"
  else
    echo "## Global Constraints"
    echo
    echo "none in the plan"
  fi
  echo
  echo "$task"
} > "$brief"

echo "$brief"

#!/usr/bin/env bash
# Tests skills/build/scripts/task-brief.sh against a fixture plan.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/skills/build/scripts/task-brief.sh"
plan="$T_TMP/plan.md"

cat > "$plan" <<'PLAN'
# Plan

## Global Constraints

- Rule: CONSTRAINT-MARK

## Rulings

RULING-MARK

---

### Task 1: One

TASK-ONE-MARK

### Task 2: Two

TASK-TWO-MARK

### Task 10: Ten

TASK-TEN-MARK

---

## Appendix

APPENDIX-MARK
PLAN

# run_brief <args...>: sets out (stdout and stderr) and code.
run_brief() {
  out="$(bash "$script" "$@" 2>&1)"; code=$?
}

case_task_one() {
  run_brief "$plan" 1 "$T_TMP/out1"
  local file
  file="$(cat "$T_TMP/out1/task-1-brief.md" 2>/dev/null)"
  check_eq "task 1: exit code" 0 "$code"
  check_eq "task 1: prints the brief path" "$T_TMP/out1/task-1-brief.md" "$out"
  check_eq "task 1: file starts with the title" "# Brief: Task 1" "$(printf '%s\n' "$file" | head -n 1)"
  check_contains "task 1: has the constraints" "CONSTRAINT-MARK" "$file"
  check_contains "task 1: has its own text" "TASK-ONE-MARK" "$file"
  check_not_contains "task 1: lacks task 2" "TASK-TWO-MARK" "$file"
  check_not_contains "task 1: lacks task 10" "TASK-TEN-MARK" "$file"
  check_not_contains "task 1: lacks the rulings" "RULING-MARK" "$file"
}

case_task_two() {
  run_brief "$plan" 2 "$T_TMP/out2"
  local file
  file="$(cat "$T_TMP/out2/task-2-brief.md" 2>/dev/null)"
  check_contains "task 2: has its own text" "TASK-TWO-MARK" "$file"
  check_not_contains "task 2: lacks the appendix" "APPENDIX-MARK" "$file"
  check_not_contains "task 2: lacks task 10" "TASK-TEN-MARK" "$file"
}

case_task_ten() {
  run_brief "$plan" 10 "$T_TMP/out10"
  local file
  file="$(cat "$T_TMP/out10/task-10-brief.md" 2>/dev/null)"
  check_contains "task 10: has its own text" "TASK-TEN-MARK" "$file"
  check_not_contains "task 10: lacks task 1" "TASK-ONE-MARK" "$file"
  check_not_contains "task 10: lacks the appendix" "APPENDIX-MARK" "$file"
}

case_missing_task() {
  run_brief "$plan" 12 "$T_TMP/out12"
  check_eq "task 12: exit code" 65 "$code"
  check_contains "task 12: says which heading is missing" 'no "### Task 12:" heading' "$out"
}

case_no_constraints() {
  printf '# Plan\n\n### Task 1: One\n\nTASK-ONE-MARK\n' > "$T_TMP/bare.md"
  run_brief "$T_TMP/bare.md" 1 "$T_TMP/outbare"
  check_eq "no constraints: exit code" 0 "$code"
  check_contains "no constraints: says none" "none in the plan" "$(cat "$T_TMP/outbare/task-1-brief.md")"
}

case_errors() {
  run_brief "$plan" 1
  check_eq "two arguments: exit code" 64 "$code"
  run_brief "$plan" x "$T_TMP/outx"
  check_eq "non-number: exit code" 64 "$code"
  run_brief "$T_TMP/nope.md" 1 "$T_TMP/outnope"
  check_eq "missing plan: exit code" 66 "$code"
}

case_creates_output_folder() {
  run_brief "$plan" 1 "$T_TMP/deep/er/out"
  check_eq "output folder is created: exit code" 0 "$code"
  [ -f "$T_TMP/deep/er/out/task-1-brief.md" ] && ok "output folder is created: brief exists" ||
    not_ok "output folder is created: brief exists" "no file in $T_TMP/deep/er/out"
}

case_task_one
case_task_two
case_task_ten
case_missing_task
case_no_constraints
case_errors
case_creates_output_folder
t_done

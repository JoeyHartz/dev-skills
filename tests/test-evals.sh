#!/usr/bin/env bash
# The trigger evals stay in step with the skills: every skill the model can call has a
# loads-<skill> case, every case is complete, and the fixture scaffold builds. No model runs.
source "$(dirname "$0")/lib.sh"

evals="$DEV_SKILLS_ROOT/evals"

for skill_md in "$DEV_SKILLS_ROOT"/skills/*/SKILL.md; do
  skill="$(basename "$(dirname "$skill_md")")"
  if grep -q '^disable-model-invocation: true' "$skill_md"; then
    continue
  fi
  if [ -f "$evals/loads-$skill/prompt.md" ]; then
    ok "$skill has a trigger case"
  else
    not_ok "$skill has a trigger case" "missing evals/loads-$skill/"
  fi
done

for case_dir in "$evals"/*/; do
  case_name="$(basename "$case_dir")"
  case "$case_name" in _* | results) continue ;; esac
  missing=""
  for need in prompt.md case.yaml scaffold.sh; do
    [ -f "$case_dir$need" ] || missing="$missing $need"
  done
  ls "$case_dir"graders/*.md >/dev/null 2>&1 || missing="$missing graders/"
  check_eq "$case_name is complete" "" "$missing"
  check_eq "$case_name names itself" "name: $case_name" "$(grep -m1 '^name:' "$case_dir/prompt.md")"
done

# A grader that says no dev-skills skill loads names every skill, so a new skill can't slip past it; a
# "must not load" grader, like a "must load" one, also counts a call by the bare skill name.
skills_list="$(cd "$DEV_SKILLS_ROOT/skills" && ls -d */ | tr -d / | paste -sd'|' -)"
for grader in "$evals"/*/graders/no-dev-skills.md; do
  [ -f "$grader" ] || continue
  named="$(sed -n 's/.*(?:dev-skills:)?(?:\([a-z|-]*\))".*/\1/p' "$grader")"
  check_eq "${grader#"$evals"/} names every skill" "$skills_list" "$named"
done
for grader in "$evals"/*/graders/not-*.md; do
  check_contains "${grader#"$evals"/} also counts the bare name" '"(?:dev-skills:)?(?:' "$(grep '^input_match:' "$grader")"
done

# evals/README.md's run count stays in step with the cases (3 runs each), so adding a case
# can't leave the documented suite size stale.
cases=0
for case_dir in "$evals"/*/; do
  case "$(basename "$case_dir")" in _* | results) continue ;; esac
  cases=$((cases + 1))
done
documented="$(sed -n 's/.*The full suite is \([0-9][0-9]*\) runs.*/\1/p' "$evals/README.md")"
check_eq "evals/README.md states the suite's run count ($cases cases x 3)" "$((cases * 3))" "$documented"

workspace="$T_TMP/workspace"
mkdir -p "$workspace"
if (cd "$workspace" && bash "$evals/loads-review/scaffold.sh") >"$T_TMP/scaffold.log" 2>&1; then
  ok "fixture scaffold builds"
else
  not_ok "fixture scaffold builds" "$(cat "$T_TMP/scaffold.log")"
fi
check_eq "fixture has the referrals branch" "referrals" "$(git -C "$workspace" branch --show-current 2>/dev/null)"
check_eq "fixture has a config" "yes" "$([ -f "$workspace/.claude/project.md" ] && echo yes || echo no)"

t_done

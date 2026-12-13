#!/usr/bin/env bash
# Tests skills/build/scripts/next-step.sh and the functions in program.sh against a practice
# brief and progress log. Nothing here schedules a task, starts a session or calls GitHub.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

scripts="$DEV_SKILLS_ROOT/skills/build/scripts"
script="$scripts/next-step.sh"
brief="docs/specs/2026-01-01-practice-design.md"
progress="docs/specs/2026-01-01-practice-progress.md"
work="$T_TMP/work"

mkdir -p "$work/docs/specs"
cat > "$work/$brief" <<EOF
# Practice

Progress log: $progress

## Phases

1. **debugging, and a test runner.** First.
2. **ship.** Second.
EOF
cat > "$work/$progress" <<'EOF'
# Practice progress

## Phase 1: debugging, and a test runner

- Status: DONE
EOF

# next_step <args...>: runs the script from the practice folder; sets out, err and code.
next_step() {
  out="$(cd "$work" && bash "$script" "$@" 2>"$T_TMP/err")"; code=$?
  err="$(cat "$T_TMP/err")"
}

# prompt_of: the lines after "PROMPT:" in out.
prompt_of() { printf '%s\n' "$out" | sed -n '/^PROMPT:$/,$p' | sed 1d; }
line_of() { printf '%s\n' "$out" | grep "^$1" || true; }

after_phase_with_pr() {
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=11" --retro
  check_eq "after phase pr=11: exit 0" "0" "$code"
  check_eq "after phase pr=11: next is the retro" "NEXT: retro 1 pr=11" "$(line_of NEXT:)"
  check_eq "after phase pr=11: task name" "TASK: practice: retro after phase 1" "$(line_of TASK:)"
  check_eq "after phase pr=11: lines in order" "NEXT: TASK: AT: PROMPT:" \
    "$(printf '%s\n' "$out" | sed -n '1,4p' | cut -d' ' -f1 | tr '\n' ' ' | sed 's/ $//')"
  local prompt
  prompt="$(prompt_of)"
  check_eq "after phase pr=11: prompt starts with the retro and the phase" \
    "Run the retro skill for pull request #11, the merged pull request of phase 1 (debugging, and a test runner) of the program in $brief. Progress log: $progress." \
    "$(printf '%s\n' "$prompt" | head -1)"
  check_eq "after phase pr=11: prompt has the chain marker" "Chain: on" \
    "$(printf '%s\n' "$prompt" | grep -x 'Chain: on')"
}

after_phase_hash_and_spaces() {
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=#11   " --retro
  check_eq "after phase pr=#11 with spaces: exit 0" "0" "$code"
  check_eq "after phase pr=#11 with spaces: next is the retro" "NEXT: retro 1 pr=11" "$(line_of NEXT:)"
}

# A retro is opt-in: without --retro a merged phase leads straight to the next phase.
after_phase_without_retro() {
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=11"
  check_eq "no --retro: exit 0" "0" "$code"
  check_eq "no --retro: next phase" "NEXT: phase 2" "$(line_of NEXT:)"
  check_eq "no --retro: task name" "TASK: practice: phase 2" "$(line_of TASK:)"
  check_eq "no --retro: prompt has no retro line" "" "$(prompt_of | grep -x 'Retro: on' || true)"
  next_step "$brief" --after phase --phase 2 --status "STATUS: DONE pr=12"
  check_eq "no --retro, last phase: done" "NEXT: done" "$(line_of NEXT:)"
  next_step "$brief" --after retro --phase 1 --status "STATUS: DONE pr=none" --retro
  check_eq "--retro: the next phase prompt keeps the retro" "Retro: on" "$(prompt_of | grep -x 'Retro: on')"
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=11" --retro
  check_eq "--retro: the retro prompt keeps the retro" "Retro: on" "$(prompt_of | grep -x 'Retro: on')"
}

after_phase_pr_none() {
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=none"
  check_eq "after phase pr=none: exit 2" "2" "$code"
  check_eq "after phase pr=none: stop" "NEXT: stop" "$(line_of NEXT:)"
  check_eq "after phase pr=none: reason is the status" "REASON: STATUS: DONE pr=none" "$(line_of REASON:)"
}

after_phase_blocked() {
  next_step "$brief" --after phase --phase 1 --status "STATUS: BLOCKED tests won't run"
  check_eq "after phase blocked: exit 2" "2" "$code"
  check_eq "after phase blocked: output" "NEXT: stop
REASON: STATUS: BLOCKED tests won't run" "$out"
  check_eq "after phase blocked: no TASK line" "" "$(line_of TASK:)"
}

after_phase_no_status() {
  next_step "$brief" --after phase --phase 1 --status ""
  check_eq "no status: exit 2" "2" "$code"
  check_eq "no status: stop" "NEXT: stop" "$(line_of NEXT:)"
  check_eq "no status: reason" "REASON: no status line" "$(line_of REASON:)"
}

after_retro_none() {
  next_step "$brief" --after retro --phase 1 --status "STATUS: DONE pr=none"
  check_eq "after retro pr=none: exit 0" "0" "$code"
  check_eq "after retro pr=none: next phase" "NEXT: phase 2" "$(line_of NEXT:)"
  check_eq "after retro pr=none: task name" "TASK: practice: phase 2" "$(line_of TASK:)"
  local prompt
  prompt="$(prompt_of)"
  check_eq "after retro pr=none: prompt names the phase and brief" \
    "Run phase 2 (ship) of the program in $brief." "$(printf '%s\n' "$prompt" | head -1)"
  check_eq "after retro pr=none: prompt has the chain marker" "Chain: on" \
    "$(printf '%s\n' "$prompt" | grep -x 'Chain: on')"
  check_eq "after retro pr=none: prompt ends with the status-line instruction" \
    "End your final message with build's status line, alone on the last line." \
    "$(printf '%s\n' "$prompt" | tail -1)"
}

after_retro_pr() {
  next_step "$brief" --after retro --phase 1 --status "STATUS: DONE pr=21"
  check_eq "after retro pr=21: exit 0" "0" "$code"
  check_eq "after retro pr=21: next phase" "NEXT: phase 2" "$(line_of NEXT:)"
}

after_retro_of_last_phase() {
  next_step "$brief" --after retro --phase 2 --status "STATUS: DONE pr=none"
  check_eq "after the last retro: exit 0" "0" "$code"
  check_eq "after the last retro: output" "NEXT: done
REASON: phase 2 was the last phase of $brief" "$out"
}

after_retro_needs_owner() {
  next_step "$brief" --after retro --phase 1 \
    --status "STATUS: NEEDS_OWNER retro of pull request #11: 2 proposals wait for the owner, listed above"
  check_eq "after retro needs owner: exit 2" "2" "$code"
  check_eq "after retro needs owner: stop" "NEXT: stop" "$(line_of NEXT:)"
}

# The DONE rule is program_status_pr's; next-step.sh and run-phases.sh both use it.
done_rule() {
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=12 (merged)"
  check_eq "after phase pr=12 (merged): exit 2" "2" "$code"
  check_eq "after phase pr=12 (merged): stop" "NEXT: stop" "$(line_of NEXT:)"
  next_step "$brief" --after retro --phase 1 --status "STATUS: DONE pr=12 (merged)"
  check_eq "after retro pr=12 (merged): exit 2" "2" "$code"
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=#12" --retro
  check_eq "after phase pr=#12: retro of pr 12" "NEXT: retro 1 pr=12" "$(line_of NEXT:)"
  next_step "$brief" --after retro --phase 1 --status "STATUS: DONE pr=#12"
  check_eq "after retro pr=#12: next phase" "NEXT: phase 2" "$(line_of NEXT:)"
  next_step "$brief" --after phase --phase 1 --status "  STATUS: DONE pr=12" --retro
  check_eq "after phase, leading spaces: retro of pr 12" "NEXT: retro 1 pr=12" "$(line_of NEXT:)"

  # shellcheck source=/dev/null
  source "$scripts/program.sh"
  local line got
  for line in "STATUS: DONE pr=12:12" "STATUS: DONE pr=#12:12" " STATUS: DONE pr=12 :12" \
    "STATUS: DONE pr=none:none" "STATUS: DONE pr=none  :none"; do
    got=$(program_status_pr "${line%:*}") || got="(code $?)"
    check_eq "program_status_pr '${line%:*}'" "${line##*:}" "$got"
  done
  for line in "STATUS: DONE pr=12 (merged)" "STATUS: DONE pr=" "STATUS: DONE pr=#none" \
    "STATUS: DONE" "STATUS: DONE pr=12a" "STATUS: BLOCKED pr=12" "x STATUS: DONE pr=12" ""; do
    got=$(program_status_pr "$line") && got="(code 0: $got)" || got="(code $?)"
    check_eq "program_status_pr '$line': not DONE" "(code 1)" "$got"
  done
}

after_retro_other_done() {
  next_step "$brief" --after retro --phase 1 --status "STATUS: DONE"
  check_eq "after retro, DONE with no pr: exit 2" "2" "$code"
}

double_dash() {
  next_step --after phase --phase 1 --status "STATUS: DONE pr=11" --retro -- "$brief"
  check_eq "--: the brief after it" "0" "$code"
  check_eq "--: the brief after it, retro 1" "NEXT: retro 1 pr=11" "$(line_of NEXT:)"
  # After --, every word is positional, so an option there is a second brief.
  next_step -- "$brief" --after phase --phase 1 --status "STATUS: DONE pr=11"
  check_eq "--: options after it are positional, exit 64" "64" "$code"
  check_contains "--: says one brief at a time" "next-step: one brief at a time" "$err"
}

phase_from_the_log() {
  next_step "$brief" --after phase --status "STATUS: DONE pr=11" --retro
  check_eq "phase from the log: exit 0" "0" "$code"
  check_eq "phase from the log: retro 1" "NEXT: retro 1 pr=11" "$(line_of NEXT:)"
}

at_time() {
  local now=1797000000 t expected
  t=$(( (now + 300 + 59) / 60 * 60 ))
  expected=$(date -u -d "@$t" '+%Y-%m-%dT%H:%M:00Z' 2>/dev/null || date -u -r "$t" '+%Y-%m-%dT%H:%M:00Z')
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=11" --now "$now" --delay 5
  check_eq "at: now plus 5 minutes" "AT: $expected" "$(line_of AT:)"
  # 1797000001 plus 5 minutes is one second past a minute, so it rounds up to the next one.
  t=$(( (now + 1 + 300 + 59) / 60 * 60 ))
  expected=$(date -u -d "@$t" '+%Y-%m-%dT%H:%M:00Z' 2>/dev/null || date -u -r "$t" '+%Y-%m-%dT%H:%M:00Z')
  next_step "$brief" --after phase --phase 1 --status "STATUS: DONE pr=11" --now $((now + 1)) --delay 5
  check_eq "at: rounds up to the next whole minute" "AT: $expected" "$(line_of AT:)"
}

# Build writes "Status: IN PROGRESS" and a "### Resume" section after each task; only DONE
# counts as finished, so an unfinished phase is the one run next.
in_progress_phase() {
  local b="docs/specs/2026-01-01-resume-design.md" p="docs/specs/2026-01-01-resume-progress.md"
  sed "s|^Progress log: .*|Progress log: $p|" "$work/$brief" > "$work/$b"
  cat > "$work/$p" <<'EOF'
# Resume progress

## Phase 1: debugging, and a test runner

- Status: DONE

## Phase 2: ship

- Pull request: pending
- Status: IN PROGRESS

### Resume

- Branch: phase-2
- Task 1: complete (aaaaaaa..bbbbbbb, review clean)
- Next: Task 2
EOF
  next_step "$b" --after retro --status "STATUS: DONE pr=none"
  check_eq "IN PROGRESS phase 2: exit 0" "0" "$code"
  check_eq "IN PROGRESS phase 2: next is phase 2" "NEXT: phase 2" "$(line_of NEXT:)"
  # shellcheck source=/dev/null
  source "$scripts/program.sh"
  check_eq "IN PROGRESS phase 2: last done is 1" "1" "$(program_last_done "$work/$p")"
}

bad_arguments() {
  next_step
  check_eq "no brief: exit 64" "64" "$code"
  check_contains "no brief: one next-step line on stderr" "next-step: " "$err"
  next_step "$brief" --after phase --status "STATUS: DONE pr=11" --colour
  check_eq "unknown option: exit 64" "64" "$code"
  next_step "$brief" --after other --status "STATUS: DONE pr=11"
  check_eq "--after other: exit 64" "64" "$code"
  next_step "$brief" --after phase --phase one --status "STATUS: DONE pr=11"
  check_eq "non-numeric --phase: exit 64" "64" "$code"
  check_eq "non-numeric --phase: stderr is one line" "1" "$(printf '%s\n' "$err" | wc -l | tr -d ' ')"
  next_step docs/specs/missing-design.md --after phase --status "STATUS: DONE pr=11"
  check_eq "missing brief: exit 66" "66" "$code"
  check_contains "missing brief: says so" "next-step: " "$err"
  cat > "$work/gap.md" <<'EOF'
## Phases

1. **one.** First.
3. **three.** Third.
EOF
  next_step gap.md --after retro --phase 1 --status "STATUS: DONE pr=none"
  check_eq "no phase n+1: exit 65" "65" "$code"
  printf '# Nothing\n' > "$work/empty.md"
  next_step empty.md --after phase --phase 1 --status "STATUS: DONE pr=11"
  check_eq "no phases: exit 65" "65" "$code"
}

program_functions() {
  # shellcheck source=/dev/null
  source "$scripts/program.sh"
  check_eq "program_name: design brief" "dev-skills-rest" "$(program_name docs/specs/2026-12-08-dev-skills-rest-design.md)"
  check_eq "program_name: plain file" "plan" "$(program_name notes/plan.md)"
  check_eq "program_log_path: from the brief" "$progress" "$(cd "$work" && program_log_path "$brief")"
  check_eq "program_log_path: beside the brief" "docs/specs/2026-01-01-other-progress.md" \
    "$(printf '# Other\n' > "$work/docs/specs/2026-01-01-other-design.md" && cd "$work" && program_log_path docs/specs/2026-01-01-other-design.md)"
  check_eq "program_log_path: a name relative to the brief" "$progress" \
    "$(printf 'Progress log: %s\n' "$(basename "$progress")" > "$work/docs/specs/rel-design.md" && cd "$work" && program_log_path docs/specs/rel-design.md)"
  check_eq "program_log_path: a Markdown link" "$progress" \
    "$(printf 'Progress log: [log](%s)\n' "$progress" > "$work/docs/specs/link-design.md" && cd "$work" && program_log_path docs/specs/link-design.md)"
  check_eq "program_phases" "1	debugging, and a test runner
2	ship" "$(program_phases "$work/$brief")"
  check_eq "program_phase_name" "ship" "$(program_phase_name "$work/$brief" 2)"
  check_eq "program_last_phase" "2" "$(program_last_phase "$work/$brief")"
  check_eq "program_last_done" "1" "$(program_last_done "$work/$progress")"
  check_eq "program_last_done: no log" "0" "$(program_last_done "$work/none.md")"
}

runner_prompts() {
  # shellcheck source=/dev/null
  source "$scripts/program.sh"
  local expected
  expected="Run phase 2 (ship) of the program in $brief.

Read .claude/project.md, then the brief's How to work section, then the whole progress log at $progress.
Call the Skill tool with \`plan\` for phase 2. Then call the Skill tool with \`build\` with that plan.

run-phases.sh started this session; it starts the next session itself.
Chain: off
You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only for one of build's four stop conditions.

End your final message with build's status line, alone on the last line."
  check_eq "runner phase prompt matches run-phases.sh" "$expected" \
    "$(program_phase_prompt runner "$brief" "$progress" 2 ship)"
  expected="/dev-skills:retro 11 — the merged pull request of phase 1 (debugging, and a test runner) of the program in $brief. Progress log: $progress.

run-phases.sh started this session; it starts the next session itself.
Chain: off
You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only where the retro skill says to.

End your final message with the retro's status line, alone on the last line."
  check_eq "runner retro prompt matches run-phases.sh" "$expected" \
    "$(program_retro_prompt runner "$brief" "$progress" 1 "debugging, and a test runner" 11)"
}

# plugin_copy <dir>: the plugin's manifest and build scripts copied to <dir>.
plugin_copy() {
  mkdir -p "$1/skills/build" &&
    cp -R "$DEV_SKILLS_ROOT/.claude-plugin" "$1/" &&
    cp -R "$scripts" "$1/skills/build/"
}

plugin_source() {
  local plugin="$T_TMP/plugin" url="https://github.com/JoeyHartz/dev-skills" got
  plugin_copy "$plugin"
  got="$(source "$plugin/skills/build/scripts/program.sh" && program_plugin_source)"
  check_eq "plugin source: no git, empty branch" "$url " "$got"
  got="$(source "$plugin/skills/build/scripts/program.sh" &&
    program_phase_prompt chain "$brief" "$progress" 2 ship)"
  check_contains "plugin source: chain prompt clones without --branch" \
    "run \`git clone --depth 1 $url /tmp/dev-skills\` and call" "$got"

  t_git_repo "$plugin" >/dev/null
  git -C "$plugin" checkout -q -b feature-x
  got="$(source "$plugin/skills/build/scripts/program.sh" && program_plugin_source)"
  check_eq "plugin source: branch feature-x" "$url feature-x" "$got"
  got="$(source "$plugin/skills/build/scripts/program.sh" &&
    program_phase_prompt chain "$brief" "$progress" 2 ship)"
  check_contains "plugin source: chain prompt clones the branch, else the default branch" \
    "\`git clone --depth 1 $url --branch feature-x /tmp/dev-skills || git clone --depth 1 $url /tmp/dev-skills\`" "$got"
  check_contains "plugin source: chain prompt names the repo" "only if that clone fails, attach its repo ($url) for reading" "$got"

  # git allows & ; $ in branch names; the clone line is run by a shell, so it's quoted.
  git -C "$plugin" checkout -q -b 'fix&x'
  got="$(source "$plugin/skills/build/scripts/program.sh" &&
    program_phase_prompt chain "$brief" "$progress" 2 ship)"
  check_contains "plugin source: a branch with & is quoted" \
    "\`git clone --depth 1 $url --branch fix\\&x /tmp/dev-skills || git clone --depth 1 $url /tmp/dev-skills\`" "$got"
  local clone
  clone=$(printf '%s\n' "$got" | sed -n 's/.* run `\([^`]*\)`.*/\1/p')
  check_eq "plugin source: the quoted branch reads back as one word" "fix&x" \
    "$(eval "set -- ${clone%% || *}"; printf '%s' "$7")"

  git -C "$plugin" checkout -q main
  got="$(source "$plugin/skills/build/scripts/program.sh" && program_plugin_source)"
  check_eq "plugin source: main, empty branch" "$url " "$got"

  # Reached through a symlink (as /var is on macOS), the branch must still be found.
  git -C "$plugin" checkout -q feature-x
  ln -s "$T_TMP" "$T_TMP/link"
  got="$(source "$T_TMP/link/plugin/skills/build/scripts/program.sh" && program_plugin_source)"
  check_eq "plugin source: through a symlink, branch feature-x" "$url feature-x" "$got"
}

chain_prompts() {
  # shellcheck source=/dev/null
  source "$scripts/program.sh"
  local phase retro
  phase="$(program_phase_prompt chain "$brief" "$progress" 2 ship)"
  retro="$(program_retro_prompt chain "$brief" "$progress" 1 "debugging, and a test runner" 11)"
  check_eq "chain retro prompt: first line" \
    "Run the retro skill for pull request #11, the merged pull request of phase 1 (debugging, and a test runner) of the program in $brief. Progress log: $progress." \
    "$(printf '%s\n' "$retro" | head -1)"
  check_contains "chain retro prompt: reads the retro skill's file" "skills/retro/SKILL.md" "$retro"
  check_contains "chain retro prompt: names retro's chaining step" "(the chaining step at the top of retro)" "$retro"
  check_eq "chain retro prompt: last line" "End your final message with the retro's status line, alone on the last line." \
    "$(printf '%s\n' "$retro" | tail -1)"
  check_contains "chain phase prompt: names build's step 5" "(build's step 5)" "$phase"
  check_not_contains "chain phase prompt: no run-phases.sh" "run-phases.sh" "$phase"
  check_not_contains "chain retro prompt: no run-phases.sh" "run-phases.sh" "$retro"
  check_eq "chain phase prompt: line 3 is the marker" "Chain: on" "$(printf '%s\n' "$phase" | sed -n 3p)"
  local url="https://github.com/JoeyHartz/dev-skills"
  check_eq "chain prompt: the no-plugin line tries the repo's own copy, then the clone, then add_repo" \
    "When your skill list has no dev-skills skills, this session started without the dev-skills plugin. If this repo has a copy of dev-skills at \`.dev-skills/\`, call that folder DS. Otherwise run \`$(cd "$DEV_SKILLS_ROOT" && source "$scripts/program.sh" && _program_chain_lines x | sed -n 's/.* run `\([^`]*\)`.*/\1/p')\` and call /tmp/dev-skills DS; only if that clone fails, attach its repo ($url) for reading with the add_repo tool and run it again. Wherever a step says \"Call the Skill tool with \`<name>\`\", read DS/skills/<name>/SKILL.md and follow it; that skill's folder is DS/skills/<name>." \
    "$(printf '%s\n' "$phase" | sed -n 5p)"
  check_contains "chain retro prompt: reads the retro skill from DS" "(the plugin's folder, or DS)" "$retro"
}

after_phase_with_pr
after_phase_hash_and_spaces
after_phase_without_retro
after_phase_pr_none
after_phase_blocked
after_phase_no_status
after_retro_none
after_retro_pr
after_retro_of_last_phase
after_retro_needs_owner
after_retro_other_done
done_rule
phase_from_the_log
double_dash
at_time
in_progress_phase
bad_arguments
program_functions
runner_prompts
plugin_source
chain_prompts
t_done

#!/usr/bin/env bash
# Tests skills/build/scripts/run-phases.sh against a practice project with a local origin,
# using the stub claude and gh, so no case starts a real session or calls GitHub.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/skills/build/scripts/run-phases.sh"
brief="docs/specs/2026-01-01-practice-design.md"
progress="docs/specs/2026-01-01-practice-progress.md"

# make_project <dir>: a bare <dir>/origin.git and a work repo <dir>/work tracking it, holding a
# two-phase brief. The script pulls with --ff-only, so main's upstream must be set.
make_project() {
  local dir=$1 work="$1/work"
  git init -q --bare "$dir/origin.git" &&
    t_git_repo "$work" &&
    mkdir -p "$work/docs/specs" &&
    cat > "$work/$brief" <<EOF &&
# Practice

Progress log: $progress

## Phases

1. **debugging, and a test runner.** First.
2. **ship.** Second.
EOF
    git -C "$work" add "$brief" &&
    git -C "$work" -c commit.gpgsign=false commit -q -m "Add the brief" &&
    git -C "$work" remote add origin "$dir/origin.git" &&
    git -C "$work" push -q -u origin main 2>/dev/null
}

# commit_progress <work> <text>: writes the progress log and commits and pushes it.
commit_progress() {
  printf '%s\n' "$2" > "$1/$progress" &&
    git -C "$1" add "$progress" &&
    git -C "$1" -c commit.gpgsign=false commit -q -m "Progress" &&
    git -C "$1" push -q 2>/dev/null
}

# run_phases <work> <args...>: runs the script from <work> with STUB_DIR set; sets out and code.
# The timeout keeps a script stuck polling from hanging the whole suite.
run_phases() {
  local work=$1; shift
  local guard=()
  command -v timeout >/dev/null && guard=(timeout 60)
  out="$(cd "$work" && STUB_DIR="$STUB_DIR" "${guard[@]}" bash "$script" "$@" 2>&1)"; code=$?
}

# new_case <name>: a fresh project and stub folder for one case; sets work and STUB_DIR.
new_case() {
  work="$T_TMP/$1/work"
  STUB_DIR="$T_TMP/$1/stub"
  mkdir -p "$STUB_DIR"
  make_project "$T_TMP/$1" || not_ok "$1: make the practice project" "make_project failed"
}

claude_calls() {
  local files=("$STUB_DIR"/claude.*.args)
  [ -e "${files[0]}" ] || { echo 0; return; }
  echo "${#files[@]}"
}

two_phases_in_a_row() {
  new_case two
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=12' > "$STUB_DIR/claude.2.out"
  printf 'OPEN\nMERGED\n' > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --poll 0
  check_eq "two phases: exit 0" "0" "$code"
  check_eq "two phases: two claude calls" "2" "$(claude_calls)"
  local first second
  first="$(cat "$STUB_DIR/claude.1.args" 2>/dev/null)"
  second="$(cat "$STUB_DIR/claude.2.args" 2>/dev/null)"
  check_contains "two phases: first session named for phase 1" "Phase 1: debugging, and a test runner" "$first"
  check_contains "two phases: first prompt names the phase and brief" \
    "Run phase 1 (debugging, and a test runner) of the program in $brief." "$first"
  # The prompt is multi-line; a script that sent only its first line would lose the plan, build and status-line instructions.
  check_contains "two phases: prompt tells claude to plan then build" \
    'Call the Skill tool with `plan` for phase 1. Then call the Skill tool with `build` with that plan.' "$first"
  check_contains "two phases: prompt ends with the status-line instruction" \
    "End your final message with build's status line, alone on the last line." "$first"
  check_contains "two phases: second session named for phase 2" "Phase 2: ship" "$second"
  check_contains "two phases: says the first pull request merged" "Pull request #11 merged." "$out"
  check_contains "two phases: says it's done" "Done: phases 1 to 2." "$out"
  local logs=("$work"/.git/dev-skills/runs/*/phase-1.log "$work"/.git/dev-skills/runs/*/phase-2.log)
  if [ -f "${logs[0]}" ] && [ -f "${logs[1]}" ]; then
    ok "two phases: session logs under .git/dev-skills/runs/"
  else
    not_ok "two phases: session logs under .git/dev-skills/runs/" "found: $(find "$work/.git/dev-skills" -type f 2>/dev/null)"
  fi
}

blocked() {
  new_case blocked
  echo "STATUS: BLOCKED tests won't run" > "$STUB_DIR/claude.1.out"
  run_phases "$work" "$brief" --poll 0
  check_eq "blocked: exit 2" "2" "$code"
  check_eq "blocked: one claude call" "1" "$(claude_calls)"
  check_eq "blocked: gh never called" "no" "$([ -e "$STUB_DIR/gh.calls" ] && echo yes || echo no)"
  check_contains "blocked: reports the status" "Phase 1: STATUS: BLOCKED tests won't run" "$out"
}

no_status_line() {
  new_case nostatus
  echo 'I ran out of ideas' > "$STUB_DIR/claude.1.out"
  echo 1 > "$STUB_DIR/claude.1.exit"
  run_phases "$work" "$brief" --poll 0
  check_eq "no status line: exit 2" "2" "$code"
  check_contains "no status line: says so with the exit code" "stopped without a status line (claude exit code 1)" "$out"
}

closed_pull_request() {
  new_case closed
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo CLOSED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --poll 0
  check_eq "closed pull request: exit 3" "3" "$code"
  check_contains "closed pull request: says so" "was closed without merging" "$out"
  check_eq "closed pull request: one claude call" "1" "$(claude_calls)"
}

not_merged_in_time() {
  new_case late
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo OPEN > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --poll 0 --max-wait 0
  check_eq "not merged in time: exit 3" "3" "$code"
  check_contains "not merged in time: says so" "hasn't merged after 0 hours" "$out"
}

dirty_tree_at_start() {
  new_case dirtystart
  touch "$work/untracked.txt"
  run_phases "$work" "$brief" --poll 0
  check_eq "dirty tree at start: exit 64" "64" "$code"
  check_contains "dirty tree at start: says so" "uncommitted changes" "$out"
  check_eq "dirty tree at start: no claude call" "0" "$(claude_calls)"
}

tree_dirtied_by_a_phase() {
  new_case dirtied
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'touch stray.txt' > "$STUB_DIR/claude.1.run"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --poll 0
  check_eq "tree dirtied by a phase: exit 2" "2" "$code"
  check_eq "tree dirtied by a phase: one claude call" "1" "$(claude_calls)"
  check_contains "tree dirtied by a phase: says so" "uncommitted changes before phase 2" "$out"
}

nothing_to_run() {
  new_case nothing
  commit_progress "$work" $'## Phase 1: x\n\n- Status: DONE\n\n## Phase 2: y\n\n- Status: DONE' ||
    not_ok "nothing to run: commit the progress log" "commit_progress failed"
  run_phases "$work" "$brief" --poll 0
  check_eq "nothing to run: exit 0" "0" "$code"
  check_contains "nothing to run: says so" "Nothing to run" "$out"
  check_eq "nothing to run: no claude call" "0" "$(claude_calls)"

  new_case resume
  commit_progress "$work" $'## Phase 1: x\n\n- Status: DONE' ||
    not_ok "resume: commit the progress log" "commit_progress failed"
  run_phases "$work" "$brief" --dry-run
  check_eq "resume dry run: exit 0" "0" "$code"
  check_contains "resume dry run: would run phase 2" "Would run phase 2: ship" "$out"
  check_not_contains "resume dry run: skips the done phase 1" "Would run phase 1" "$out"
}

bad_arguments() {
  new_case args
  run_phases "$work"
  check_eq "no arguments: exit 64" "64" "$code"
  run_phases "$work" "$brief" --bogus
  check_eq "unknown option: exit 64" "64" "$code"
  check_contains "unknown option: names it" "unknown option --bogus" "$out"
  run_phases "$work" "$brief" "$brief"
  check_eq "two briefs: exit 64" "64" "$code"
  check_contains "two briefs: says so" "one brief at a time" "$out"
  run_phases "$work" "$brief" --poll abc
  check_eq "poll not a number: exit 64" "64" "$code"
  check_contains "poll not a number: says so" "take whole numbers" "$out"
  run_phases "$work" docs/specs/missing-design.md
  check_eq "missing brief: exit 66" "66" "$code"
  check_contains "missing brief: says so" "no brief at" "$out"
  printf '# No phases\n\nJust prose.\n' > "$T_TMP/no-phases-design.md"
  run_phases "$work" "$T_TMP/no-phases-design.md"
  check_eq "brief without phases: exit 65" "65" "$code"
  check_eq "bad arguments: no claude call" "0" "$(claude_calls)"
}

extra_options_reach_claude() {
  new_case extra
  echo "STATUS: BLOCKED tests won't run" > "$STUB_DIR/claude.1.out"
  run_phases "$work" "$brief" --poll 0 -- --max-budget-usd 5
  local args
  args="$(cat "$STUB_DIR/claude.1.args" 2>/dev/null)"
  check_contains "extra options: claude gets --max-budget-usd" $'\n--max-budget-usd\n' $'\n'"$args"$'\n'
  check_contains "extra options: claude gets its value" $'\n--max-budget-usd\n5\n' $'\n'"$args"$'\n'
}

two_phases_in_a_row
blocked
no_status_line
closed_pull_request
not_merged_in_time
dirty_tree_at_start
tree_dirtied_by_a_phase
nothing_to_run
bad_arguments
extra_options_reach_claude
t_done

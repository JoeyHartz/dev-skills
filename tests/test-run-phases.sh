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
  run_phases "$work" "$brief" --poll 0 --no-retro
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
  run_phases "$work" "$brief" --poll 0 --no-retro
  check_eq "closed pull request: exit 3" "3" "$code"
  check_contains "closed pull request: says so" "was closed without merging" "$out"
  check_eq "closed pull request: one claude call" "1" "$(claude_calls)"
}

not_merged_in_time() {
  new_case late
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo OPEN > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --poll 0 --max-wait 0 --no-retro
  check_eq "not merged in time: exit 3" "3" "$code"
  check_contains "not merged in time: says so" "hasn't merged after 0 hours" "$out"
}

# Ship's "is ready" for a person to merge (Merge: wait) is a pull request to wait for, not a stop.
owner_merges() {
  new_case ownermerges
  echo 'STATUS: NEEDS_OWNER pull request #11 is ready; the config says a person merges (Merge: wait)' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=12' > "$STUB_DIR/claude.2.out"
  printf 'OPEN\nMERGED\n' > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --poll 0 --no-retro
  check_eq "owner merges: exit 0" "0" "$code"
  check_eq "owner merges: two claude calls" "2" "$(claude_calls)"
  check_contains "owner merges: waited for #11" "Pull request #11 merged." "$out"
}

owner_merges_retro_hint() {
  new_case ownerlate
  echo 'STATUS: NEEDS_OWNER pull request #11 is ready; it changes CI configuration' > "$STUB_DIR/claude.1.out"
  echo OPEN > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --poll 0 --max-wait 0 --retro
  check_eq "owner merges late: exit 3" "3" "$code"
  check_contains "owner merges late: names the retro to run by hand" "/dev-skills:retro 11" "$out"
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
  run_phases "$work" "$brief" --poll 0 --no-retro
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
  check_not_contains "resume dry run on the default branch: no branch note" "a real run checks out" "$out"
  git -C "$work" checkout -q -b leftover-phase
  run_phases "$work" "$brief" --dry-run
  check_contains "dry run on another branch: says a real run reads the default branch" "a real run checks out and pulls" "$out"
  git -C "$work" checkout -q -
}

# from_default_branch: the first phase comes from the default branch's log, pulled, not the
# checked-out branch's. A leftover phase branch's DONE entry isn't merged yet, and a local
# default branch can be behind its remote.
from_default_branch() {
  new_case leftover
  git -C "$work" checkout -q -b phase-1 &&
    printf '## Phase 1: x\n\n- Status: DONE\n' > "$work/$progress" &&
    git -C "$work" add "$progress" &&
    git -C "$work" -c commit.gpgsign=false commit -q -m "Progress" ||
    not_ok "leftover phase branch: commit the progress log" "commit_progress failed"
  echo 'STATUS: BLOCKED x' > "$STUB_DIR/claude.1.out"
  run_phases "$work" "$brief" --poll 0 --no-retro
  check_contains "leftover phase branch: phase 1 still runs" "Phase 1: debugging, and a test runner" \
    "$(cat "$STUB_DIR/claude.1.args" 2>/dev/null)"

  new_case behind
  commit_progress "$work" $'## Phase 1: x\n\n- Status: DONE' &&
    git -C "$work" reset -q --hard HEAD~1 ||
    not_ok "local default branch behind: set up" "commit or reset failed"
  echo 'STATUS: BLOCKED x' > "$STUB_DIR/claude.1.out"
  run_phases "$work" "$brief" --poll 0 --no-retro
  check_contains "local default branch behind: starts at phase 2" "Phase 2: ship" \
    "$(cat "$STUB_DIR/claude.1.args" 2>/dev/null)"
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

# retro_after_each_phase: a retro session runs after each merged phase, the last one included.
retro_after_each_phase() {
  new_case retro
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=21' > "$STUB_DIR/claude.2.out"
  echo 'STATUS: DONE pr=12' > "$STUB_DIR/claude.3.out"
  echo 'STATUS: DONE pr=none' > "$STUB_DIR/claude.4.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-21"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro after each phase: exit 0" "0" "$code"
  check_eq "retro after each phase: four claude calls" "4" "$(claude_calls)"
  local first second third
  first="$(cat "$STUB_DIR/claude.1.args" 2>/dev/null)"
  second="$(cat "$STUB_DIR/claude.2.args" 2>/dev/null)"
  third="$(cat "$STUB_DIR/claude.3.args" 2>/dev/null)"
  check_contains "retro after each phase: retro session named for phase 1" \
    "Retro after phase 1: debugging, and a test runner" "$second"
  check_contains "retro after each phase: retro prompt starts with the slash command" \
    $'\n'"/dev-skills:retro 11 — the merged pull request of phase 1 (debugging, and a test runner) of the program in $brief." \
    $'\n'"$second"
  check_contains "retro after each phase: retro prompt says the runner started it" \
    "run-phases.sh started this session; it starts the next session itself." "$second"
  check_contains "retro after each phase: retro prompt asks for the status line" \
    "End your final message with the retro's status line, alone on the last line." "$second"
  check_contains "retro after each phase: phase prompt says the runner started it" \
    "run-phases.sh started this session; it starts the next session itself." "$first"
  check_contains "retro after each phase: phase prompt turns chaining off" \
    $'run-phases.sh started this session; it starts the next session itself.\nChain: off\n' "$first"
  check_contains "retro after each phase: retro prompt turns chaining off" \
    $'run-phases.sh started this session; it starts the next session itself.\nChain: off\n' "$second"
  check_contains "retro after each phase: third call is phase 2" "Phase 2: ship" "$third"
  check_contains "retro after each phase: waits for the retro's pull request" "Pull request #21 merged." "$out"
  check_contains "retro after each phase: last retro proposed nothing" \
    "The retro after phase 2 proposed no changes." "$out"
  check_contains "retro after each phase: says it's done" "Done: phases 1 to 2." "$out"
  local logs=("$work"/.git/dev-skills/runs/*/retro-1.log)
  if [ -f "${logs[0]}" ]; then
    ok "retro after each phase: retro output in retro-1.log"
  else
    not_ok "retro after each phase: retro output in retro-1.log" "found: $(find "$work/.git/dev-skills" -type f 2>/dev/null)"
  fi
}

retro_waits_for_its_merge() {
  new_case retrowait
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=21' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  printf 'OPEN\nMERGED\n' > "$STUB_DIR/gh.pull-21"
  run_phases "$work" "$brief" --retro --to 1 --poll 0
  check_eq "retro waits for its merge: exit 0" "0" "$code"
  check_contains "retro waits for its merge: says it merged" "Pull request #21 merged." "$out"
  check_eq "retro waits for its merge: two claude calls" "2" "$(claude_calls)"
}

retro_blocked_stops() {
  new_case retroblocked
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: BLOCKED retro: something' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro blocked: exit 2" "2" "$code"
  check_eq "retro blocked: two claude calls" "2" "$(claude_calls)"
  check_contains "retro blocked: reports the status" "Retro after phase 1: STATUS: BLOCKED retro: something" "$out"
  check_contains "retro blocked: says how to carry on" \
    "Finish the retro by hand (/dev-skills:retro 11), then run this script again to carry on from phase 2." "$out"
}

retro_owner_proposals_stop() {
  new_case retroowner
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: NEEDS_OWNER retro of pull request #11: 2 proposals wait for the owner, listed above' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro owner proposals: exit 2" "2" "$code"
  check_eq "retro owner proposals: two claude calls" "2" "$(claude_calls)"
  check_contains "retro owner proposals: says where to read them" \
    "Stopping. The retro after phase 1 left proposals for you; read them in $work/" "$out"
  check_contains "retro owner proposals: names the retro log and the next phase" \
    "retro-1.log, act on them, then run this script again to carry on from phase 2." "$out"
  check_not_contains "retro owner proposals: doesn't ask to rerun the retro" "Finish the retro by hand" "$out"
}

retro_pr_needs_owner() {
  new_case retroprowner
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: NEEDS_OWNER pull request #21 is ready; the config says a person merges (Merge: wait)' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro pull request needs owner: exit 2" "2" "$code"
  check_eq "retro pull request needs owner: two claude calls" "2" "$(claude_calls)"
  check_contains "retro pull request needs owner: names it" \
    "Stopping. The retro's pull request #21 needs you. Merge or close it, then run this script again to carry on from phase 2." "$out"
  check_not_contains "retro pull request needs owner: doesn't ask to rerun the retro" "Finish the retro by hand" "$out"
}

retro_blocked_by_hand() {
  new_case retrobyhand
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo "STATUS: BLOCKED retro: pull request #11 isn't merged" > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro blocked on the phase's own pull request: exit 2" "2" "$code"
  check_contains "retro blocked on the phase's own pull request: finish by hand" \
    "Stopping. Finish the retro by hand (/dev-skills:retro 11), then run this script again to carry on from phase 2." "$out"
  check_not_contains "retro blocked on the phase's own pull request: not the retro's pull request" "The retro's pull request" "$out"
}

# The DONE rule is program.sh's program_status_pr, the same one next-step.sh uses.
phase_done_with_extra_text_stops() {
  new_case phasemerged
  echo 'STATUS: DONE pr=12 (merged)' > "$STUB_DIR/claude.1.out"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --poll 0
  check_eq "phase pr=12 (merged): exit 2" "2" "$code"
  check_eq "phase pr=12 (merged): one claude call" "1" "$(claude_calls)"
  check_eq "phase pr=12 (merged): gh never called" "no" "$([ -e "$STUB_DIR/gh.calls" ] && echo yes || echo no)"
}

phase_done_hash_pr() {
  new_case phasehash
  echo 'STATUS: DONE pr=#12' > "$STUB_DIR/claude.1.out"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --to 1 --poll 0 --no-retro
  check_eq "phase pr=#12: exit 0" "0" "$code"
  check_contains "phase pr=#12: waits for pull request 12" "Pull request #12 merged." "$out"
}

retro_done_with_extra_text_stops() {
  new_case retromerged
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=21 (merged)' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-21"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro pr=21 (merged): exit 2" "2" "$code"
  check_eq "retro pr=21 (merged): two claude calls" "2" "$(claude_calls)"
  check_not_contains "retro pr=21 (merged): doesn't wait for it" "Pull request #21 merged." "$out"
  check_contains "retro pr=21 (merged): finish by hand" "Finish the retro by hand (/dev-skills:retro 11)" "$out"
}

retro_done_hash_pr() {
  new_case retrohash
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=#21' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-21"
  run_phases "$work" "$brief" --retro --to 1 --poll 0
  check_eq "retro pr=#21: exit 0" "0" "$code"
  check_contains "retro pr=#21: waits for pull request 21" "Pull request #21 merged." "$out"
}

retro_none_trailing_space() {
  new_case retrononespace
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=none ' > "$STUB_DIR/claude.2.out"
  echo 'STATUS: DONE pr=12' > "$STUB_DIR/claude.3.out"
  echo 'STATUS: DONE pr=none' > "$STUB_DIR/claude.4.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro pr=none with trailing space: exit 0" "0" "$code"
  check_eq "retro pr=none with trailing space: four claude calls" "4" "$(claude_calls)"
  check_contains "retro pr=none with trailing space: no changes" "The retro after phase 1 proposed no changes." "$out"
}

retro_no_status_stops() {
  new_case retronostatus
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'nothing here' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro without status: exit 2" "2" "$code"
  check_contains "retro without status: says so" "The retro after phase 1 stopped without a status line" "$out"
  check_eq "retro without status: two claude calls" "2" "$(claude_calls)"
}

retro_pr_closed() {
  new_case retroclosed
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=21' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  echo CLOSED > "$STUB_DIR/gh.pull-21"
  run_phases "$work" "$brief" --retro --poll 0
  check_eq "retro pull request closed: exit 3" "3" "$code"
  check_contains "retro pull request closed: says so" "Pull request #21 was closed without merging" "$out"
  check_eq "retro pull request closed: two claude calls" "2" "$(claude_calls)"
  check_contains "retro pull request closed: second call is the retro" "Retro after phase 1:" "$(cat "$STUB_DIR/claude.2.args" 2>/dev/null)"
}

no_retro_option() {
  new_case noretro
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=12' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --poll 0 --no-retro
  check_eq "--no-retro: exit 0" "0" "$code"
  check_eq "--no-retro: two claude calls" "2" "$(claude_calls)"
  check_not_contains "--no-retro: no retro session" "/dev-skills:retro" "$(cat "$STUB_DIR"/claude.*.args 2>/dev/null)"
}

# A retro is opt-in: with no retro option, no retro session runs.
no_retro_by_default() {
  new_case noretrodefault
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: DONE pr=12' > "$STUB_DIR/claude.2.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  echo MERGED > "$STUB_DIR/gh.pull-12"
  run_phases "$work" "$brief" --poll 0
  check_eq "no retro option: exit 0" "0" "$code"
  check_eq "no retro option: two claude calls" "2" "$(claude_calls)"
  check_not_contains "no retro option: no retro session" "/dev-skills:retro" "$(cat "$STUB_DIR"/claude.*.args 2>/dev/null)"
}

phase_pr_not_a_number() {
  new_case prnone
  echo 'STATUS: DONE pr=none' > "$STUB_DIR/claude.1.out"
  run_phases "$work" "$brief" --poll 0
  check_eq "phase pull request not a number: exit 2" "2" "$code"
  check_contains "phase pull request not a number: says so" \
    "Phase 1's status line names no pull request number." "$out"
  check_not_contains "phase pull request not a number: gh not asked for pulls/none" \
    "pulls/none" "$(cat "$STUB_DIR/gh.calls" 2>/dev/null)"
  check_eq "phase pull request not a number: one claude call" "1" "$(claude_calls)"
}

dry_run_names_retro() {
  new_case dryretro
  run_phases "$work" "$brief" --dry-run --retro
  check_eq "dry run: exit 0" "0" "$code"
  check_contains "dry run: names the retro" "Would run the retro after phase 1" "$out"
  run_phases "$work" "$brief" --dry-run --no-retro
  check_not_contains "dry run --no-retro: no retro" "Would run the retro" "$out"
  check_eq "dry run: no claude call" "0" "$(claude_calls)"
}

to_option() {
  new_case to
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --to 1 --poll 0 --no-retro
  check_eq "--to 1: exit 0" "0" "$code"
  check_eq "--to 1: one claude call" "1" "$(claude_calls)"
  check_contains "--to 1: says it's done" "Done: phases 1 to 1." "$out"
}

retro_stops_after_last_phase() {
  new_case retrolast
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.1.out"
  echo 'STATUS: BLOCKED retro: something' > "$STUB_DIR/claude.2.out"
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.3.out"
  echo 'STATUS: NEEDS_OWNER retro of pull request #11: 1 proposals wait for the owner, listed above' > "$STUB_DIR/claude.4.out"
  echo 'STATUS: DONE pr=11' > "$STUB_DIR/claude.5.out"
  echo 'STATUS: NEEDS_OWNER pull request #21 is ready' > "$STUB_DIR/claude.6.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  local all=""
  run_phases "$work" "$brief" --retro --to 1 --poll 0; all="$all$out"
  check_contains "retro stopped after the last phase: finish by hand, nothing after" \
    "Finish the retro by hand (/dev-skills:retro 11). Phase 1 was the last; nothing is left to run." "$out"
  run_phases "$work" "$brief" --retro --to 1 --poll 0; all="$all$out"
  check_contains "retro proposals after the last phase: nothing after" \
    "act on them. Phase 1 was the last; nothing is left to run." "$out"
  run_phases "$work" "$brief" --retro --to 1 --poll 0; all="$all$out"
  check_contains "retro pull request after the last phase: nothing after" \
    "Merge or close it. Phase 1 was the last; nothing is left to run." "$out"
  check_not_contains "retro stopped after the last phase: no phase past the last" "carry on from phase 2" "$all"
}

# gh_missing: a PATH with every command but gh, so the check can't find a real gh either.
gh_missing() {
  new_case nogh
  local bin="$T_TMP/nogh/bin" dir f
  mkdir -p "$bin"
  ln -s "$DEV_SKILLS_ROOT/tests/stubs/claude" "$bin/claude"
  local IFS=:
  for dir in $PATH; do
    for f in "$dir"/*; do
      [ -x "$f" ] && [ ! -d "$f" ] || continue
      [ "${f##*/}" != gh ] && [ ! -e "$bin/${f##*/}" ] || continue
      ln -s "$f" "$bin/${f##*/}"
    done
  done
  unset IFS
  out="$(cd "$work" && PATH="$bin" STUB_DIR="$STUB_DIR" bash "$script" "$brief" --poll 0 2>&1)"; code=$?
  check_eq "gh missing: exit 66" "66" "$code"
  check_contains "gh missing: says so" "gh isn't on PATH" "$out"
  check_eq "gh missing: no claude call" "0" "$(claude_calls)"
}

last_status_wins() {
  new_case laststatus
  printf 'STATUS: BLOCKED x\nSTATUS: DONE pr=11\n' > "$STUB_DIR/claude.1.out"
  echo MERGED > "$STUB_DIR/gh.pull-11"
  run_phases "$work" "$brief" --to 1 --poll 0 --no-retro
  check_eq "last status wins: exit 0" "0" "$code"
  check_contains "last status wins: treated as DONE" "Pull request #11 merged." "$out"
}

two_phases_in_a_row
blocked
no_status_line
closed_pull_request
not_merged_in_time
owner_merges
owner_merges_retro_hint
dirty_tree_at_start
tree_dirtied_by_a_phase
nothing_to_run
from_default_branch
bad_arguments
extra_options_reach_claude
retro_after_each_phase
retro_waits_for_its_merge
retro_blocked_stops
retro_no_status_stops
retro_owner_proposals_stop
retro_pr_needs_owner
retro_blocked_by_hand
retro_none_trailing_space
phase_done_with_extra_text_stops
phase_done_hash_pr
retro_done_with_extra_text_stops
retro_done_hash_pr
retro_pr_closed
no_retro_option
no_retro_by_default
phase_pr_not_a_number
dry_run_names_retro
to_option
gh_missing
last_status_wins
retro_stops_after_last_phase
t_done

#!/usr/bin/env bash
# Tests hooks/stop-check.sh by feeding it Stop JSON in practice repos whose ledgers sit in T_TMP.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

hook="$DEV_SKILLS_ROOT/hooks/stop-check.sh"
. "$DEV_SKILLS_ROOT/hooks/lib.sh" || exit 1

repo="$T_TMP/repo"
t_git_repo "$repo" || exit 1
ledger_dir="$repo/.git/dev-skills/plan.md"
ledger="$ledger_dir/ledger.md"
transcript="$T_TMP/transcript.jsonl"
printf '{"type":"user","text":"wrote %s"}\n' ".git/dev-skills/plan.md/task-1-brief.md" > "$transcript"
other_transcript="$T_TMP/other.jsonl"
printf '{"type":"user","text":"no build here"}\n' > "$other_transcript"

open_msg() {
  printf 'dev-skills: the build ledger %s shows %s dispatched but not complete. Finish and review it, or end with a STATUS: BLOCKED or STATUS: NEEDS_OWNER line that says why.' "$1" "$2"
}
verify_msg() {
  printf 'dev-skills: the build ledger %s has no Verify: line. Call the Skill tool with `verify` and write its result to the ledger, or end with a STATUS: BLOCKED or STATUS: NEEDS_OWNER line that says why.' "$1"
}

# Writes the ledger at $1 from the remaining arguments, one line each.
write_ledger() {
  local file="$1"
  shift
  mkdir -p "${file%/*}"
  printf '%s\n' "$@" > "$file"
}

# Runs the hook on the JSON $1 from the project folder $2; prints "<exit code>|<reason>",
# or "<exit code>|BAD: <stdout>" when stdout isn't a block decision python3 can parse.
stop_raw() {
  local out code reason=""
  out="$(cd "$T_TMP" && printf '%s' "$1" | CLAUDE_PROJECT_DIR="$2" GIT_CEILING_DIRECTORIES="$T_TMP" bash "$hook" 2>/dev/null)"; code=$?
  if [ -n "$out" ]; then
    reason="$(printf '%s' "$out" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d["decision"]=="block"; print(d["reason"], end="")' 2>&1)" || reason="BAD: $out"
  fi
  printf '%s|%s' "$code" "$reason"
}

# A Stop event for this session's transcript; $1 is the last assistant message, $2 extra JSON fields.
stop() {
  stop_raw "$(printf '{"session_id":"s1","transcript_path":"%s","cwd":"%s","hook_event_name":"Stop","stop_hook_active":false,"last_assistant_message":"%s"%s}' \
    "$(json_escape "$transcript")" "$(json_escape "$repo")" "$(json_escape "$1")" "$2")" "$repo"
}

refuses() {
  check_eq "refuses: $1" "0|$2" "$3"
}
allows() {
  check_eq "allows: $1" "0|" "$2"
}

open_work() {
  write_ledger "$ledger" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Task 2: dispatched (mid-tier, base def5678)" \
    "Verify: Verified: static, unit"
  refuses "Task 2 open, Verify present" "$(open_msg "$ledger" "Task 2")" "$(stop "done")"

  write_ledger "$ledger" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Task 3: dispatched (mid-tier, base def5678)" \
    "Task 2: dispatched (mid-tier, base def5678)" "Verify: Verified: static, unit"
  refuses "Tasks 2 and 3 open" "$(open_msg "$ledger" "Tasks 2, 3")" "$(stop "done")"

  write_ledger "$ledger" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Task 1: dispatched (strongest, base def5678)"
  refuses "a task dispatched again after its completion" "$(open_msg "$ledger" "Task 1") $(verify_msg "$ledger")" "$(stop "done")"

  write_ledger "$ledger" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)"
  refuses "all complete, no Verify" "$(verify_msg "$ledger")" "$(stop "done")"

  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)"
  refuses "Task 2 open and no Verify" "$(open_msg "$ledger" "Task 2") $(verify_msg "$ledger")" "$(stop "done")"

  write_ledger "$ledger" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Verify: Verified: static, unit"
  allows "all complete and verified" "$(stop "done")"

  write_ledger "$ledger" "BASE abc1234" "Task 1: complete (abc1234..def5678, review clean)" \
    "Task 1: dispatched (strongest, base abc1234)" "Verify: Verified: static, unit"
  refuses "a completion before the dispatch doesn't close it" "$(open_msg "$ledger" "Task 1")" "$(stop "done")"
}

stop_reasons() {
  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)"
  allows "stop_hook_active with open work" \
    "$(stop_raw "$(printf '{"transcript_path":"%s","stop_hook_active": true}' "$(json_escape "$transcript")")" "$repo")"
  allows "a STATUS: NEEDS_OWNER line" "$(stop "$(printf 'Stopped here.\nSTATUS: NEEDS_OWNER pull request #9 waits')")"
  allows "a STATUS: BLOCKED line" "$(stop "STATUS: BLOCKED x")"
  refuses "STATUS: DONE with open work" "$(open_msg "$ledger" "Task 2") $(verify_msg "$ledger")" "$(stop "STATUS: DONE pr=3")"
  refuses "STATUS: BLOCKED mid-line doesn't count" "$(open_msg "$ledger" "Task 2") $(verify_msg "$ledger")" \
    "$(stop "I could write STATUS: BLOCKED but won't")"

  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Ship: STATUS: BLOCKED checks fail after 3 rounds"
  allows "a last Ship: STATUS: BLOCKED ledger line" "$(stop "done")"
  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Ship: STATUS: NEEDS_OWNER the workflow change waits"
  allows "a last Ship: STATUS: NEEDS_OWNER ledger line" "$(stop "done")"
  write_ledger "$ledger" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Ship: STATUS: DONE pr=4"
  allows "a shipped build with no Verify line" "$(stop "done")"
  write_ledger "$ledger" "BASE abc1234" "Ship: STATUS: BLOCKED checks fail" "Ship: STATUS: DONE pr=4"
  allows "a last Ship: STATUS: DONE after an earlier BLOCKED" "$(stop "done")"
  write_ledger "$ledger" "BASE abc1234" "Task 4: dispatched (strongest, base abc1234)" \
    "Task 4: complete (abc1234..def5678, review clean)" "Verify: Verified: static, unit" \
    "Ship: STATUS: BLOCKED x" "Task 5: dispatched (strongest, base def5678)"
  refuses "a Ship: STATUS: BLOCKED line that a later task superseded" "$(open_msg "$ledger" "Task 5")" "$(stop "done")"
  write_ledger "$ledger" "BASE abc1234" "Task 4: dispatched (strongest, base abc1234)" \
    "Task 4: complete (abc1234..def5678, review clean)" "Ship: STATUS: DONE pr=4" \
    "Task 5: dispatched (strongest, base def5678)"
  refuses "a Ship: STATUS: DONE line that a later task superseded" "$(open_msg "$ledger" "Task 5") $(verify_msg "$ledger")" "$(stop "done")"
}

background() {
  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Background task 2 implementer: dispatched"
  allows "a background subagent still running, task open" "$(stop "waiting")"

  write_ledger "$ledger" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Background whole-branch review: dispatched"
  allows "a background subagent still running, no Verify line" "$(stop "waiting")"

  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Background task 2 implementer: dispatched" "Background task 2 implementer: returned"
  refuses "every background subagent returned" "$(open_msg "$ledger" "Task 2") $(verify_msg "$ledger")" "$(stop "done")"

  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Background cluster A: dispatched" "Background cluster B: dispatched" "Background cluster A: returned"
  allows "one of two background subagents still running" "$(stop "waiting")"

  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Background cluster A: returned" "Background cluster A: dispatched" "Verify: Verified: static, unit"
  allows "a background subagent dispatched again after it returned" "$(stop "waiting")"

  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Background cluster A: dispatched" "Background cluster B: returned" "Verify: Verified: static, unit"
  allows "a return for another label doesn't close it" "$(stop "waiting")"

  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "  Background cluster A: dispatched" "Verify: Verified: static, unit"
  refuses "an indented Background line doesn't count" "$(open_msg "$ledger" "Task 2")" "$(stop "done")"
}

not_this_build() {
  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)"
  allows "a transcript that doesn't mention the ledger folder" \
    "$(stop_raw "$(printf '{"transcript_path":"%s","stop_hook_active":false}' "$(json_escape "$other_transcript")")" "$repo")"
  allows "no transcript_path" "$(stop_raw '{"stop_hook_active":false}' "$repo")"
  allows "an unreadable transcript_path" \
    "$(stop_raw "$(printf '{"transcript_path":"%s"}' "$(json_escape "$T_TMP/missing.jsonl")")" "$repo")"
  allows "invalid JSON" "$(stop_raw 'not json {{' "$repo")"
  allows "empty input" "$(stop_raw '' "$repo")"

  rm -rf "$repo/.git/dev-skills"
  allows "no ledger" "$(stop "done")"

  mkdir -p "$T_TMP/plain"
  allows "not a git repo" \
    "$(stop_raw "$(printf '{"transcript_path":"%s"}' "$(json_escape "$transcript")")" "$T_TMP/plain")"
}

project_folder() {
  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)"
  local input
  input="$(printf '{"transcript_path":"%s","cwd":"%s"}' "$(json_escape "$transcript")" "$(json_escape "$repo")")"
  check_eq "refuses: the project folder comes from cwd without CLAUDE_PROJECT_DIR" \
    "0|$(open_msg "$ledger" "Task 2") $(verify_msg "$ledger")" "$(stop_raw "$input" "")"
  check_eq "allows: CLAUDE_PROJECT_DIR wins over cwd" "0|" "$(stop_raw "$input" "$T_TMP/plain")"
  mkdir -p "$repo/sub/deep"
  input="$(printf '{"transcript_path":"%s","cwd":"%s"}' "$(json_escape "$transcript")" "$(json_escape "$repo/sub/deep")")"
  check_eq "refuses: from a subfolder the message names the tidy ledger path" \
    "0|$(open_msg "$ledger" "Task 2") $(verify_msg "$ledger")" "$(stop_raw "$input" "")"
}

newest_ledger() {
  rm -rf "$repo/.git/dev-skills"
  local older="$repo/.git/dev-skills/a-plan.md/ledger.md" newer="$repo/.git/dev-skills/z-plan.md/ledger.md"
  printf '{"text":"%s and %s"}\n' ".git/dev-skills/a-plan.md/ledger.md" ".git/dev-skills/z-plan.md/ledger.md" > "$transcript"

  write_ledger "$older" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)"
  write_ledger "$newer" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Verify: Verified: static, unit"
  touch -t 202601010000 "$older"
  allows "the older ledger unfinished, the newer clean" "$(stop "done")"

  write_ledger "$older" "BASE abc1234" "Task 1: dispatched (strongest, base abc1234)" \
    "Task 1: complete (abc1234..def5678, review clean)" "Verify: Verified: static, unit"
  write_ledger "$newer" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" \
    "Verify: Verified: static, unit"
  touch -t 202601010000 "$older"
  refuses "the newer ledger unfinished" "$(open_msg "$newer" "Task 2")" "$(stop "done")"
}

big_transcript() {
  rm -rf "$repo/.git/dev-skills"
  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)" "Verify: Verified: static, unit"
  local i
  : > "$transcript"
  for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
    head -c 500000 /dev/zero | tr '\0' 'x' >> "$transcript"
    printf '\n' >> "$transcript"
  done
  printf '{"text":"%s"}\n' ".git/dev-skills/plan.md/ledger.md" >> "$transcript"
  local start end
  start=$SECONDS
  refuses "a 10 MB transcript that mentions the ledger at its end" "$(open_msg "$ledger" "Task 2")" "$(stop "done")"
  end=$SECONDS
  if [ $((end - start)) -le 5 ]; then ok "a 10 MB transcript is read within 5 seconds"; else not_ok "a 10 MB transcript is read within 5 seconds" "took $((end - start))s"; fi
}

lib_missing() {
  write_ledger "$ledger" "BASE abc1234" "Task 2: dispatched (strongest, base abc1234)"
  mkdir -p "$T_TMP/nolib"
  cp "$hook" "$T_TMP/nolib/stop-check.sh"
  local out code
  out="$(printf '{"transcript_path":"%s"}' "$(json_escape "$transcript")" | CLAUDE_PROJECT_DIR="$repo" bash "$T_TMP/nolib/stop-check.sh" 2>/dev/null)"; code=$?
  check_eq "allows: a copy of the hook without lib.sh" "0|" "$code|$out"
}

hooks_json_registers_the_hook() {
  if python3 -c 'import json,sys; e=json.load(open(sys.argv[1]))["hooks"]["Stop"]; assert any("matcher" not in x and any(h["command"]=="bash \"${CLAUDE_PLUGIN_ROOT}/hooks/stop-check.sh\"" and h["timeout"]==15 for h in x["hooks"]) for x in e)' \
    "$DEV_SKILLS_ROOT/hooks/hooks.json" 2>"$T_TMP/py.err"; then
    ok "hooks.json runs stop-check.sh when the session stops, with a 15 second timeout"
  else
    not_ok "hooks.json runs stop-check.sh when the session stops, with a 15 second timeout" "$(cat "$T_TMP/py.err")"
  fi
}

open_work
stop_reasons
background
not_this_build
project_folder
newest_ledger
big_transcript
lib_missing
hooks_json_registers_the_hook
t_done

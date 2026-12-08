#!/usr/bin/env bash
# Tests hooks/context.sh, and that the stub claude and gh answer and refuse as tests/lib.sh's users expect.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

hook="$DEV_SKILLS_ROOT/hooks/context.sh"

session_start_without_config() {
  local dir="$T_TMP/empty" out
  mkdir -p "$dir"
  out="$(CLAUDE_PROJECT_DIR="$dir" bash "$hook" SessionStart)"
  if printf '%s' "$out" | python3 -c 'import json,sys; c=json.load(sys.stdin)["hookSpecificOutput"]["additionalContext"]; assert "House rules" in c and "setup-project" in c' 2>"$T_TMP/py.err"; then
    ok "SessionStart without a config: JSON with the house rules and setup-project"
  else
    not_ok "SessionStart without a config: JSON with the house rules and setup-project" "$(cat "$T_TMP/py.err") output: $out"
  fi
  check_eq "SessionStart hookEventName" "SessionStart" \
    "$(printf '%s' "$out" | python3 -c 'import json,sys; print(json.load(sys.stdin)["hookSpecificOutput"]["hookEventName"])')"
}

subagent_start_with_config() {
  local dir="$T_TMP/configured" out
  mkdir -p "$dir/.claude" && touch "$dir/.claude/project.md"
  out="$(CLAUDE_PROJECT_DIR="$dir" bash "$hook" SubagentStart)"
  if printf '%s' "$out" | python3 -c 'import json,sys; d=json.load(sys.stdin)["hookSpecificOutput"]; assert d["hookEventName"]=="SubagentStart" and "Project config" in d["additionalContext"]' 2>"$T_TMP/py.err"; then
    ok "SubagentStart with a config: JSON naming SubagentStart and the project config"
  else
    not_ok "SubagentStart with a config: JSON naming SubagentStart and the project config" "$(cat "$T_TMP/py.err") output: $out"
  fi
}

stubs_refuse_without_stub_dir() {
  local out code
  out="$(env -u STUB_DIR gh api x 2>&1)"; code=$?
  check_eq "gh without STUB_DIR exits 97" "97" "$code"
  check_contains "gh without STUB_DIR says so" "stub gh: STUB_DIR is not set" "$out"
  out="$(env -u STUB_DIR claude -p hi 2>&1)"; code=$?
  check_eq "claude without STUB_DIR exits 97" "97" "$code"
  check_contains "claude without STUB_DIR says so" "stub claude: STUB_DIR is not set" "$out"
}

gh_stub_refuses_without_answer() {
  local out code
  export STUB_DIR="$T_TMP/gh-none"
  mkdir -p "$STUB_DIR"
  out="$(gh api repos/o/r/pulls/5 2>&1)"; code=$?
  check_eq "gh with no answer file exits 1" "1" "$code"
  check_contains "gh with no answer file says so" "stub gh: no answer for: api repos/o/r/pulls/5" "$out"
  unset STUB_DIR
}

gh_stub_replays_pull_answers() {
  local first second third
  export STUB_DIR="$T_TMP/gh-pull"
  mkdir -p "$STUB_DIR"
  printf 'OPEN\nMERGED\n' > "$STUB_DIR/gh.pull-5"
  first="$(gh api repos/o/r/pulls/5 --jq .state)"
  second="$(gh api repos/o/r/pulls/5 --jq .state)"
  third="$(gh api repos/o/r/pulls/5 --jq .state)"
  check_eq "gh pull answer 1" "OPEN" "$first"
  check_eq "gh pull answer 2" "MERGED" "$second"
  check_eq "gh pull answer 3 repeats the last line" "MERGED" "$third"
  check_eq "gh logs each call" "3" "$(wc -l < "$STUB_DIR/gh.calls" | tr -d ' ')"
  unset STUB_DIR
}

claude_stub_replays_answer() {
  local out code
  export STUB_DIR="$T_TMP/claude"
  mkdir -p "$STUB_DIR"
  printf 'STATUS: DONE pr=1\n' > "$STUB_DIR/claude.1.out"
  printf '3\n' > "$STUB_DIR/claude.1.exit"
  out="$(claude -p hi)"; code=$?
  check_eq "claude prints its .out file" "STATUS: DONE pr=1" "$out"
  check_eq "claude exits with its .exit file" "3" "$code"
  check_eq "claude writes its arguments one per line" $'-p\nhi' "$(cat "$STUB_DIR/claude.1.args" 2>/dev/null)"
  out="$(claude -p again)"; code=$?
  check_eq "claude's second call exits 0 with no .exit file" "0" "$code"
  check_eq "claude's second call has its own args file" $'-p\nagain' "$(cat "$STUB_DIR/claude.2.args" 2>/dev/null)"
  unset STUB_DIR
}

session_start_without_config
subagent_start_with_config
stubs_refuse_without_stub_dir
gh_stub_refuses_without_answer
gh_stub_replays_pull_answers
claude_stub_replays_answer
t_done

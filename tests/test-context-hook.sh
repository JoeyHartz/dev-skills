#!/usr/bin/env bash
# Tests hooks/context.sh, and that the stub claude and gh answer and refuse as tests/lib.sh's users expect.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

hook="$DEV_SKILLS_ROOT/hooks/context.sh"

session_start_without_config() {
  local dir="$T_TMP/empty" out code
  mkdir -p "$dir"
  out="$(CLAUDE_PROJECT_DIR="$dir" bash "$hook" SessionStart)"; code=$?
  check_eq "SessionStart hook exits 0" "0" "$code"
  if printf '%s' "$out" | python3 -c 'import json,sys; c=json.load(sys.stdin)["hookSpecificOutput"]["additionalContext"]; assert "House rules" in c and "setup-project" in c' 2>"$T_TMP/py.err"; then
    ok "SessionStart without a config: JSON with the house rules and setup-project"
  else
    not_ok "SessionStart without a config: JSON with the house rules and setup-project" "$(cat "$T_TMP/py.err") output: $out"
  fi
  check_eq "SessionStart hookEventName" "SessionStart" \
    "$(printf '%s' "$out" | python3 -c 'import json,sys; print(json.load(sys.stdin)["hookSpecificOutput"]["hookEventName"])')"
}

subagent_start_with_config() {
  local dir="$T_TMP/configured" out code
  mkdir -p "$dir/.claude" && touch "$dir/.claude/project.md"
  out="$(CLAUDE_PROJECT_DIR="$dir" bash "$hook" SubagentStart)"; code=$?
  check_eq "SubagentStart hook exits 0" "0" "$code"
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

t_done_fails_on_a_failure_or_no_checks() {
  local code
  printf 'source "%s/tests/lib.sh" || exit 1\nok one\nnot_ok two "detail"\nt_done\n' "$DEV_SKILLS_ROOT" > "$T_TMP/one-failure.sh"
  bash "$T_TMP/one-failure.sh" > "$T_TMP/one-failure.out" 2>&1; code=$?
  check_eq "t_done exits 1 after one not_ok" "1" "$code"
  check_contains "t_done counts the failure" "1 passed, 1 failed" "$(cat "$T_TMP/one-failure.out")"
  printf 'source "%s/tests/lib.sh" || exit 1\nt_done\n' "$DEV_SKILLS_ROOT" > "$T_TMP/no-checks.sh"
  bash "$T_TMP/no-checks.sh" > /dev/null 2>&1; code=$?
  check_eq "t_done exits 1 when no check ran" "1" "$code"
}

run_sh_fails_when_one_file_fails() {
  local suite="$T_TMP/suite/tests" out code
  mkdir -p "$suite"
  cp "$DEV_SKILLS_ROOT/tests/run.sh" "$suite/"
  printf 'source "%s/tests/lib.sh" || exit 1\nok fine\nt_done\n' "$DEV_SKILLS_ROOT" > "$suite/test-a-pass.sh"
  printf 'source "%s/tests/lib.sh" || exit 1\nnot_ok broken "the detail"\nt_done\n' "$DEV_SKILLS_ROOT" > "$suite/test-b-fail.sh"
  printf 'echo "not ok - hidden"\nexit 0\n' > "$suite/test-c-exits-0.sh"
  out="$(bash "$suite/run.sh" 2>&1)"; code=$?
  check_eq "run.sh exits 1 when one file fails" "1" "$code"
  check_contains "run.sh names the failing file" "FAIL tests/test-b-fail.sh" "$out"
  check_contains "run.sh indents the failing file's output" "  not ok - broken" "$out"
  check_contains "run.sh fails a file that prints not ok but exits 0" "FAIL tests/test-c-exits-0.sh" "$out"
  check_contains "run.sh counts files" "3 test files: 1 passed, 2 failed" "$out"
}

t_git_repo_commits_when_signing_is_on() {
  local repo="$T_TMP/signed" code
  printf '[commit]\n\tgpgsign = true\n[gpg]\n\tprogram = false\n' > "$T_TMP/signing.gitconfig"
  GIT_CONFIG_GLOBAL="$T_TMP/signing.gitconfig" t_git_repo "$repo" > /dev/null 2>&1; code=$?
  check_eq "t_git_repo succeeds with commit signing on" "0" "$code"
  check_eq "t_git_repo makes one commit" "1" "$(git -C "$repo" rev-list --count HEAD 2>/dev/null)"
}

t_git_repo_reports_failure() {
  local code
  printf 'not a folder\n' > "$T_TMP/a-file"
  t_git_repo "$T_TMP/a-file" > /dev/null 2>&1; code=$?
  check_not_contains "t_git_repo returns non-zero when a step fails" "|0|" "|$code|"
}

# Prints the additionalContext of context.sh's output for the project folder $1.
context_for() {
  CLAUDE_PROJECT_DIR="$1" bash "$hook" SessionStart |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["hookSpecificOutput"]["additionalContext"])' 2>&1
}

progress_line_names_the_latest_entry() {
  local dir="$T_TMP/progress" context
  mkdir -p "$dir/.claude" "$dir/docs/specs"
  printf '# Project config\n\n## Workflow\n\n- Progress log: docs/specs/<date>-<program>-progress.md\n' > "$dir/.claude/project.md"
  printf '# Older\n\n## Phase 9: old\n\n- Status: DONE\n' > "$dir/docs/specs/2026-01-01-a-progress.md"
  printf '# Progress\n\n## Phase 1: one\n\n- Status: DONE\n\n## Phase 2: two\n\n- Status: BLOCKED the check fails\n- Next: fix it\n' \
    > "$dir/docs/specs/2026-02-01-b-progress.md"
  context="$(context_for "$dir")"
  check_contains "the progress line names the newest log, its last phase and that phase's status" \
    $'Read it before running any dev-skills skill.\nProgress log: docs/specs/2026-02-01-b-progress.md. Latest entry: Phase 2: two, Status: BLOCKED the check fails.\n</dev-skills>' \
    "$context"
}

progress_line_skips_a_value_that_is_not_a_path() {
  local dir="$T_TMP/no-progress" context
  mkdir -p "$dir/.claude"
  printf '# Project config\n\n- Progress log: open question for the owner\n' > "$dir/.claude/project.md"
  context="$(context_for "$dir")"
  check_not_contains "no progress line when the Progress log value matches no file" "Progress log:" "$context"
  check_contains "the context still ends with the config status line" \
    $'Project config: .claude/project.md. Read it before running any dev-skills skill.\n</dev-skills>' "$context"
}

progress_line_skips_a_log_with_no_phase() {
  local dir="$T_TMP/no-phase" context
  mkdir -p "$dir/.claude" "$dir/docs"
  printf -- '- Progress log: docs/<date>-progress.md\n' > "$dir/.claude/project.md"
  printf '# Progress\n\nNothing yet.\n' > "$dir/docs/2026-03-01-progress.md"
  context="$(context_for "$dir")"
  check_not_contains "no progress line when the log has no ## Phase heading" "Progress log:" "$context"
}

# Checks the short context: at most 5 lines, line 2 points at the plugin's house rules by absolute path and
# carries the firm summary from HOUSE_RULES_LINE word for word, and SubagentStart adds the report contract.
short_context_points_at_the_house_rules() {
  local dir="$T_TMP/short" session subagent
  mkdir -p "$dir/.claude" && touch "$dir/.claude/project.md"
  session="$(CLAUDE_PROJECT_DIR="$dir" bash "$hook" SessionStart)"
  subagent="$(CLAUDE_PROJECT_DIR="$dir" bash "$hook" SubagentStart)"
  if SESSION="$session" SUBAGENT="$subagent" python3 - "$DEV_SKILLS_ROOT/scripts/check_skills.py" 2>"$T_TMP/py.err" <<'PY'
import ast, json, os, sys
tree = ast.parse(open(sys.argv[1]).read())
line = next(ast.literal_eval(n.value) for n in tree.body
            if isinstance(n, ast.Assign) and getattr(n.targets[0], "id", "") == "HOUSE_RULES_LINE")
start = line.index("**safety**")
end = line.index("stay exact.") + len("stay exact.")
summary = line[start:end]
s = json.loads(os.environ["SESSION"])["hookSpecificOutput"]["additionalContext"].split("\n")
a = json.loads(os.environ["SUBAGENT"])["hookSpecificOutput"]["additionalContext"].split("\n")
assert len(s) <= 5, "SessionStart has %d lines" % len(s)
assert s[0] == "<dev-skills>" and s[-1] == "</dev-skills>", s
assert s[1].startswith("House rules: "), s[1]
path = s[1][len("House rules: "):].split(". Read it before", 1)[0]
assert path.startswith("/") and path.endswith("/rules/house-rules.md") and os.path.isfile(path), path
assert "/../" not in path and "/./" not in path, path
expected = ("House rules: " + path + ". Read it before your first change in this session; it holds in every"
            " skill and subagent. When a dev-skills skill's description fits the task, load it before you act:"
            " its steps are in the body. These stay firm: " + summary)
assert s[1] == expected, "line 2 is:\n%s\nexpected:\n%s" % (s[1], expected)
assert "## Match the process to the change" not in "\n".join(s), "the full rules are still pasted"
report = ["Report: lead with the result (done, blocked, or the answer), then the evidence.",
          "Cite each claim with its file and line, or the command you ran and its output."]
assert a == s[:-1] + report + ["</dev-skills>"], "SubagentStart is:\n%s" % "\n".join(a)
PY
  then
    ok "SessionStart is five lines or fewer with the house-rules path and firm summary; SubagentStart adds the report contract"
  else
    not_ok "SessionStart is five lines or fewer with the house-rules path and firm summary; SubagentStart adds the report contract" \
      "$(cat "$T_TMP/py.err") session: $session subagent: $subagent"
  fi
}

context_without_lib_prints_nothing() {
  local copy="$T_TMP/no-lib/hooks" out code
  mkdir -p "$copy"
  cp "$hook" "$copy/"
  out="$(CLAUDE_PROJECT_DIR="$T_TMP" bash "$copy/context.sh" SessionStart 2>&1)"; code=$?
  check_eq "context.sh without lib.sh exits 0" "0" "$code"
  check_eq "context.sh without lib.sh prints nothing" "" "$out"
}

session_start_without_config
subagent_start_with_config
short_context_points_at_the_house_rules
progress_line_names_the_latest_entry
progress_line_skips_a_value_that_is_not_a_path
progress_line_skips_a_log_with_no_phase
context_without_lib_prints_nothing
stubs_refuse_without_stub_dir
gh_stub_refuses_without_answer
gh_stub_replays_pull_answers
claude_stub_replays_answer
t_done_fails_on_a_failure_or_no_checks
run_sh_fails_when_one_file_fails
t_git_repo_commits_when_signing_is_on
t_git_repo_reports_failure
t_done

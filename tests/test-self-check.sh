#!/usr/bin/env bash
# Tests skills/setup-project/scripts/self-check.sh on a copy of the plugin, so a case can break the copy.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

mkdir -p "$T_TMP/home"

# A fresh plugin copy per case: hooks/, rules/ and the setup-project scripts at their real relative paths.
make_plugin() {
  local dir="$T_TMP/$1"
  mkdir -p "$dir/skills/setup-project" &&
    cp -R "$DEV_SKILLS_ROOT/hooks" "$DEV_SKILLS_ROOT/rules" "$dir/" &&
    cp -R "$DEV_SKILLS_ROOT/skills/setup-project/scripts" "$dir/skills/setup-project/"
  printf '%s' "$dir"
}

# A practice repo with a config and the agent-file block.
make_project() {
  t_git_repo "$1" &&
    mkdir -p "$1/.claude" &&
    printf '# Project config\n' > "$1/.claude/project.md" &&
    printf '# Notes\n\n## dev-skills\n\nThis repo uses the dev-skills plugin.\n' > "$1/CLAUDE.md"
}

# run_check <plugin dir> [args...]: sets out and code.
run_check() {
  local plugin="$1"
  shift
  out="$(HOME="$T_TMP/home" bash "$plugin/skills/setup-project/scripts/self-check.sh" "$@" 2>&1)"
  code=$?
}

case_a_ok() {
  local plugin project="$T_TMP/a-repo"
  plugin="$(make_plugin a-plugin)"
  make_project "$project"
  run_check "$plugin" "$project"
  check_eq "(a) a set-up repo: Self-check: ok" "Self-check: ok" "$out"
  check_eq "(a) a set-up repo exits 0" "0" "$code"
}

case_a_default_dir() {
  local plugin project="$T_TMP/a2-repo"
  plugin="$(make_plugin a2-plugin)"
  make_project "$project"
  out="$(cd "$project" && HOME="$T_TMP/home" bash "$plugin/skills/setup-project/scripts/self-check.sh" 2>&1)"
  code=$?
  check_eq "(a) no argument checks the current folder" "Self-check: ok" "$out"
  check_eq "(a) no argument exits 0" "0" "$code"
}

case_b_no_config() {
  local plugin project="$T_TMP/b-repo"
  plugin="$(make_plugin b-plugin)"
  t_git_repo "$project"
  run_check "$plugin" "$project"
  check_contains "(b) no config: the check-1 line" \
    "WARN: no .claude/project.md in $project — fix: run /dev-skills:setup-project" "$out"
  check_not_contains "(b) no config: no check-2 line" "dev-skills block" "$out"
  check_contains "(b) no config: the count" "Self-check: 1 warning(s)" "$out"
  check_eq "(b) no config exits 1" "1" "$code"
}

case_c_missing_guard() {
  local plugin project="$T_TMP/c-repo"
  plugin="$(make_plugin c-plugin)"
  make_project "$project"
  rm "$plugin/hooks/bash-guard.sh"
  run_check "$plugin" "$project"
  check_contains "(c) bash-guard.sh removed: its missing-file line" \
    "WARN: hooks/bash-guard.sh is missing from the plugin — fix: reinstall the dev-skills plugin" "$out"
  check_eq "(c) bash-guard.sh removed exits 1" "1" "$code"
}

case_d_unregistered_event() {
  local plugin project="$T_TMP/d-repo" json
  plugin="$(make_plugin d-plugin)"
  make_project "$project"
  json="$(cat "$plugin/hooks/hooks.json")"
  printf '%s\n' "${json//\"SubagentStart\"/\"Other\"}" > "$plugin/hooks/hooks.json"
  run_check "$plugin" "$project"
  check_contains "(d) SubagentStart unregistered: the registers-no line" \
    "WARN: hooks.json registers no SubagentStart hook — fix: reinstall the dev-skills plugin" "$out"
  check_not_contains "(d) SessionStart still registered" "registers no SessionStart" "$out"
  check_eq "(d) exits 1" "1" "$code"
}

case_d_no_hooks_json() {
  local plugin project="$T_TMP/d2-repo"
  plugin="$(make_plugin d2-plugin)"
  make_project "$project"
  rm "$plugin/hooks/hooks.json"
  run_check "$plugin" "$project"
  check_contains "(d) hooks.json removed: its line" \
    "WARN: hooks/hooks.json is missing from the plugin — fix: reinstall the dev-skills plugin" "$out"
  check_not_contains "(d) hooks.json removed: checks 5 and 6 skipped" "registers no" "$out"
  check_contains "(d) hooks.json removed: one warning" "Self-check: 1 warning(s)" "$out"
}

case_e_no_rules() {
  local plugin project="$T_TMP/e-repo"
  plugin="$(make_plugin e-plugin)"
  make_project "$project"
  rm "$plugin/rules/house-rules.md"
  run_check "$plugin" "$project"
  check_contains "(e) rules removed: the check-3 line" \
    "WARN: rules/house-rules.md is missing from the plugin — fix: reinstall the dev-skills plugin" "$out"
  check_contains "(e) rules removed: the check-6 line" \
    "WARN: the SessionStart hook printed no house rules — fix: reinstall the dev-skills plugin" "$out"
  check_contains "(e) rules removed: two warnings" "Self-check: 2 warning(s)" "$out"
}

case_f_disable_all_hooks() {
  local plugin project="$T_TMP/f-repo"
  plugin="$(make_plugin f-plugin)"
  make_project "$project"
  printf '{\n  "disableAllHooks" :  true\n}\n' > "$project/.claude/settings.local.json"
  run_check "$plugin" "$project"
  check_contains "(f) disableAllHooks true: its line" \
    "WARN: $project/.claude/settings.local.json turns off all hooks (disableAllHooks) — fix: remove that line, or set it to false" "$out"
  check_eq "(f) disableAllHooks true exits 1" "1" "$code"
  printf '{ "disableAllHooks": false }\n' > "$project/.claude/settings.local.json"
  run_check "$plugin" "$project"
  check_eq "(f) disableAllHooks false: ok" "Self-check: ok" "$out"
}

case_f_home_settings() {
  local plugin project="$T_TMP/f2-repo" home="$T_TMP/f2-home"
  plugin="$(make_plugin f2-plugin)"
  make_project "$project"
  mkdir -p "$home/.claude"
  printf '{"disableAllHooks":true}\n' > "$home/.claude/settings.json"
  out="$(HOME="$home" bash "$plugin/skills/setup-project/scripts/self-check.sh" "$project" 2>&1)"
  check_contains "(f) user settings disableAllHooks: its line" \
    "WARN: $home/.claude/settings.json turns off all hooks (disableAllHooks)" "$out"
}

case_g_space_in_path() {
  local plugin project="$T_TMP/g dir/my repo"
  plugin="$(make_plugin g-plugin)"
  make_project "$project"
  out="$(HOME="$T_TMP/g-home-none" bash "$plugin/skills/setup-project/scripts/self-check.sh" "$project" 2>&1)"
  code=$?
  check_eq "(g) a path with a space and no \$HOME/.claude: ok" "Self-check: ok" "$out"
  check_eq "(g) exits 0" "0" "$code"
}

case_h_not_a_directory() {
  local plugin
  plugin="$(make_plugin h-plugin)"
  printf 'x\n' > "$T_TMP/h-file"
  run_check "$plugin" "$T_TMP/h-file"
  check_eq "(h) not a directory exits 64" "64" "$code"
  check_contains "(h) the usage line" "usage: self-check.sh [project dir]" "$out"
  local err
  err="$(HOME="$T_TMP/home" bash "$plugin/skills/setup-project/scripts/self-check.sh" "$T_TMP/nowhere" 2>/dev/null)"
  check_eq "(h) the usage line goes to stderr, not stdout" "" "$err"
}

case_h_empty_argument() {
  local plugin err
  plugin="$(make_plugin h2-plugin)"
  out="$(cd / && HOME="$T_TMP/home" bash "$plugin/skills/setup-project/scripts/self-check.sh" "" 2>&1)"
  code=$?
  check_eq "(h) an empty argument exits 64" "64" "$code"
  check_eq "(h) an empty argument: only the usage line" "usage: self-check.sh [project dir]" "$out"
}

case_f_project_is_home() {
  local plugin project="$T_TMP/f3-home"
  plugin="$(make_plugin f3-plugin)"
  make_project "$project"
  printf '{"disableAllHooks": true}\n' > "$project/.claude/settings.json"
  out="$(HOME="$project" bash "$plugin/skills/setup-project/scripts/self-check.sh" "$project" 2>&1)"
  check_eq "(f) project is \$HOME: the settings file is warned once" "1" "$(printf '%s\n' "$out" | grep -c 'turns off all hooks')"
  check_contains "(f) project is \$HOME: one warning" "Self-check: 1 warning(s)" "$out"
}

case_i_no_block() {
  local plugin project="$T_TMP/i-repo"
  plugin="$(make_plugin i-plugin)"
  make_project "$project"
  printf '# Notes\n\nNo block here; ## dev-skills mid-line does not count.\n' > "$project/CLAUDE.md"
  run_check "$plugin" "$project"
  check_contains "(i) config without the block: the check-2 line" \
    "WARN: neither CLAUDE.md nor AGENTS.md has the dev-skills block — fix: run /dev-skills:setup-project, or add the block from its step 4" "$out"
  check_eq "(i) exits 1" "1" "$code"
  rm "$project/CLAUDE.md"
  printf '## dev-skills\r\n' > "$project/AGENTS.md"
  run_check "$plugin" "$project"
  check_eq "(i) the block in AGENTS.md, CRLF: ok" "Self-check: ok" "$out"
}

case_j_count() {
  local plugin project="$T_TMP/j-repo" last
  plugin="$(make_plugin j-plugin)"
  t_git_repo "$project"
  rm "$plugin/hooks/bash-guard.sh"
  run_check "$plugin" "$project"
  last="$(printf '%s\n' "$out" | tail -n 1)"
  check_eq "(j) no config and no bash-guard.sh: the last line counts both" "Self-check: 2 warning(s)" "$last"
  check_eq "(j) one WARN line per problem" "2" "$(printf '%s\n' "$out" | grep -c '^WARN: ')"
}

case_a_ok
case_a_default_dir
case_b_no_config
case_c_missing_guard
case_d_unregistered_event
case_d_no_hooks_json
case_e_no_rules
case_f_disable_all_hooks
case_f_home_settings
case_g_space_in_path
case_h_not_a_directory
case_h_empty_argument
case_f_project_is_home
case_i_no_block
case_j_count
t_done

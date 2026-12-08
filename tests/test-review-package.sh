#!/usr/bin/env bash
# Tests skills/build/scripts/review-package.sh in a practice repo with two extra commits.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/skills/build/scripts/review-package.sh"
repo="$T_TMP/repo"
t_git_repo "$repo"
base="$(git -C "$repo" rev-parse HEAD)"
printf 'one\ntwo\nthree\n' > "$repo/a.txt"
git -C "$repo" add a.txt
git -C "$repo" -c commit.gpgsign=false commit -q -m "Add a.txt"
printf 'changed\n' > "$repo/README.md"
git -C "$repo" -c commit.gpgsign=false commit -q -am "Change the readme"

# run_pkg <args...>: runs the script from the repo; sets out (stdout and stderr) and code.
run_pkg() {
  out="$(cd "$repo" && bash "$script" "$@" 2>&1)"; code=$?
}

case_range() {
  run_pkg "$base" HEAD "$T_TMP/pkg.md"
  local file
  file="$(cat "$T_TMP/pkg.md" 2>/dev/null)"
  check_eq "range: exit code" 0 "$code"
  check_contains "range: summary line" "(2 commits, 4+/1- lines)" "$out"
  check_contains "range: names the output path" "$T_TMP/pkg.md" "$out"
  check_contains "range: commits section" "## Commits" "$file"
  check_contains "range: first subject" "Add a.txt" "$file"
  check_contains "range: second subject" "Change the readme" "$file"
  check_contains "range: files section" "## Files" "$file"
  check_contains "range: names a.txt" "a.txt" "$file"
  check_contains "range: names README.md" "README.md" "$file"
  check_contains "range: diff section" "## Diff" "$file"
  local commits files
  commits="$(printf '%s\n' "$file" | awk '/^## Commits/{on=1;next} /^## Files/{on=0} on')"
  files="$(printf '%s\n' "$file" | awk '/^## Files/{on=1;next} /^## Diff/{on=0} on')"
  check_not_contains "range: base commit is not listed" "practice" "$commits"
  check_contains "range: files section names a.txt" "a.txt" "$files"
  check_contains "range: files section names README.md" "README.md" "$files"
  check_contains "range: files section has the stat" "| 3 +++" "$files"
  check_contains "range: diff has added lines" "+three" "$file"
}

case_creates_output_folder() {
  run_pkg "$base" HEAD "$T_TMP/deep/er/pkg.md"
  check_eq "output folder is created: exit code" 0 "$code"
  [ -f "$T_TMP/deep/er/pkg.md" ] && ok "output folder is created: file exists" ||
    not_ok "output folder is created: file exists" "no file at $T_TMP/deep/er/pkg.md"
}

case_errors() {
  run_pkg no-such-commit HEAD "$T_TMP/bad.md"
  check_eq "unknown base: exit code" 65 "$code"
  check_contains "unknown base: message" "unknown commit" "$out"
  run_pkg "$base" HEAD
  check_eq "two arguments: exit code" 64 "$code"
}

case_range
case_creates_output_folder
case_errors
t_done

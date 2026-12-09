#!/usr/bin/env bash
# Tests scripts/check_skills.py on a copy of the plugin's layout: a clean tree passes, and a
# skill command that puts a filled-in placeholder inside a double-quoted -m "..." fails.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

# tree <name>: a minimal plugin tree at $T_TMP/<name> with the real check script; sets R.
tree() {
  R="$T_TMP/$1"
  mkdir -p "$R/scripts" "$R/skills/demo/references" "$R/.claude-plugin" "$R/hooks"
  cp "$DEV_SKILLS_ROOT/scripts/check_skills.py" "$R/scripts/"
  printf '{"version": "1.0.0"}\n' > "$R/.claude-plugin/plugin.json"
  printf '{"plugins": [{"name": "dev-skills", "version": "1.0.0"}]}\n' > "$R/.claude-plugin/marketplace.json"
  printf '{}\n' > "$R/hooks/hooks.json"
  printf -- '---\nname: demo\ndescription: "Use when testing."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
}

# run_check: runs the copied script; sets out and code.
run_check() {
  out="$(python3 "$R/scripts/check_skills.py" 2>&1)"; code=$?
}

clean_tree_passes() {
  tree clean
  printf 'Run `git commit -F <message file> -- <paths>`.\n' >> "$R/skills/demo/SKILL.md"
  printf "Run \`git commit -m 'docs: report <YYYY-MM-DD>' -- <path>\`.\n" > "$R/skills/demo/references/steps.md"
  printf 'Run `git commit -m "docs: fixed text" -- <path>`.\n' >> "$R/skills/demo/references/steps.md"
  run_check
  check_eq "clean tree: exit 0" "0" "$code"
  check_contains "clean tree: 0 problems" "0 problem(s)" "$out"
}

placeholder_in_double_quotes_fails() {
  tree quoted
  printf 'Commit: `git commit -m "fix: <the finding'"'"'s title> (finding <n>)" -- <paths>`.\n' > "$R/skills/demo/references/fix.md"
  printf 'Stash: `git stash push --message "run <sha7>" -- <path>`.\n' >> "$R/skills/demo/SKILL.md"
  run_check
  check_eq "placeholder in -m \"...\": exit 1" "1" "$code"
  check_contains "names the reference file" "skills/demo/references/fix.md:1: " "$out"
  check_contains "names SKILL.md and the long option" "skills/demo/SKILL.md:" "$out"
  check_contains "says what to do instead" "-F <message file>" "$out"
  check_contains "counts both" "2 problem(s)" "$out"
}

clean_tree_passes
placeholder_in_double_quotes_fails
t_done

#!/usr/bin/env bash
# Tests scripts/check_skills.py on a copy of the plugin's layout: a clean tree passes; a skill
# command that puts a filled-in placeholder inside a double-quoted -m "..." fails, as does a git
# command with a branch placeholder in double quotes; every numbered
# step needs a 'Done when' outside fenced blocks; and descriptions take the form the skill's kind needs.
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
  printf "Read \`git show '<branch>:<path>'\` in \`\"<path>\"\`.\n" >> "$R/skills/demo/references/steps.md"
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

branch_in_double_quotes_fails() {
  tree branch
  printf 'Serve it: `git worktree add --detach "<scratch>/tree" "<branch>"`.\n' > "$R/skills/demo/references/look.md"
  printf 'Read `git show "<prototype branch>:<path>"`.\n' >> "$R/skills/demo/SKILL.md"
  run_check
  check_eq "branch placeholder in double quotes: exit 1" "1" "$code"
  check_contains "names the reference line" "skills/demo/references/look.md:1: branch placeholder" "$out"
  check_contains "names SKILL.md" "skills/demo/SKILL.md:" "$out"
  check_contains "says to single-quote it" "write '<branch>' in single quotes" "$out"
  check_contains "counts both" "2 problem(s)" "$out"
}

# skill <body>: replaces the demo skill's body, keeping its frontmatter.
skill() {
  printf -- '---\nname: demo\ndescription: "Use when testing."\n---\n\n%s' "$1" > "$R/skills/demo/SKILL.md"
}

step_without_done_when_fails() {
  tree nodone
  skill $'## 1. Read\n\nRead it.\n\nDone when it is read.\n\n## 2. Write\n\nWrite it.\n'
  run_check
  check_eq "step without done-when: exit 1" "1" "$code"
  check_contains "names the step" "skills/demo/SKILL.md: step '2. Write' has no 'Done when'" "$out"
  check_contains "only the bare step" "1 problem(s)" "$out"
}

fenced_heading_is_not_a_step() {
  tree fencedheading
  skill $'## 1. Real\n\nAn example:\n\n```\n## 1. Example\nno ending here\n```\n\n~~~\n## 2. Another\n~~~\n\nDone when it is real.\n'
  run_check
  check_eq "heading inside a fence is not a step: exit 0" "0" "$code"
}

done_when_only_in_fence_fails() {
  tree fenceddone
  skill $'## 1. Step\n\nDo it.\n\n```\nDone when it is done.\n```\n'
  run_check
  check_eq "done-when only inside a fence: exit 1" "1" "$code"
  check_contains "names the step" "step '1. Step' has no 'Done when'" "$out"
}

nested_fence_done_when_fails() {
  tree nestedfence
  skill $'## 1. Step\n\nDo it.\n\n````markdown\n```text\nDone when it is done.\n```\n````\n'
  run_check
  check_eq "done-when inside a fence nested in a longer fence: exit 1" "1" "$code"
  check_contains "names the step" "step '1. Step' has no 'Done when'" "$out"

  tree infoclose
  skill $'## 1. Step\n\nDo it.\n\n```\n```bash\nDone when it is done.\n```\n'
  run_check
  check_eq "a fence line with an info string does not close: exit 1" "1" "$code"
}

# An unclosed fence would hide every later step from the check, so it is a problem of its own.
unclosed_fence_fails() {
  tree unclosed
  skill $'## 1. Step\n\nDone when it is done.\n\n```text\nexample\n\n## 2. Later\n\nNo ending here.\n'
  run_check
  check_eq "unclosed fence: exit 1" "1" "$code"
  check_contains "names the fence's line" "skills/demo/SKILL.md:10: a fence opened here never closes" "$out"
}

subheading_done_when_passes() {
  tree subheading
  skill $'## 1. Step\n\nDo it.\n\n### Detail\n\nMore.\n\nDone when it is done.\n'
  run_check
  check_eq "done-when under a ### subheading: exit 0" "0" "$code"
}

unnumbered_sections_skipped() {
  tree unnumbered
  skill $'## Hard limits\n\n- Never do that; do this instead.\n'
  run_check
  check_eq "unnumbered section needs no done-when: exit 0" "0" "$code"
}

description_form() {
  tree modelform
  printf -- '---\nname: demo\ndescription: "Run this."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
  run_check
  check_eq "model-invoked description not 'Use ': exit 1" "1" "$code"
  check_contains "says how it starts" "skills/demo/SKILL.md: a model-invoked skill's description starts with 'Use ', saying when to use it" "$out"

  tree usethis
  printf -- '---\nname: demo\ndescription: "Use this skill to review."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
  run_check
  check_eq "'Use this skill' is not when to use it: exit 1" "1" "$code"
  check_contains "same message" "a model-invoked skill's description starts with 'Use ', saying when to use it" "$out"

  tree usebefore
  printf -- '---\nname: demo\ndescription: "Use before committing."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
  run_check
  check_eq "'Use before' passes: exit 0" "0" "$code"

  tree hand200
  printf -- '---\nname: demo\ndescription: "%s"\ndisable-model-invocation: true\n---\n\n# Demo\n' "$(printf 'x%.0s' $(seq 200))" > "$R/skills/demo/SKILL.md"
  run_check
  check_eq "hand-started, 200 characters: exit 0" "0" "$code"

  tree hand201
  printf -- '---\nname: demo\ndescription: "%s"\ndisable-model-invocation: true\n---\n\n# Demo\n' "$(printf 'x%.0s' $(seq 201))" > "$R/skills/demo/SKILL.md"
  run_check
  check_eq "hand-started, 201 characters: exit 1" "1" "$code"
  check_contains "gives the length" "skills/demo/SKILL.md: a hand-started skill's description is one line of at most 200 characters (201 now)" "$out"
}

clean_tree_passes
placeholder_in_double_quotes_fails
branch_in_double_quotes_fails
step_without_done_when_fails
fenced_heading_is_not_a_step
done_when_only_in_fence_fails
nested_fence_done_when_fails
unclosed_fence_fails
subheading_done_when_passes
unnumbered_sections_skipped
description_form
t_done

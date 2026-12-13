#!/usr/bin/env bash
# Tests scripts/check_skills.py on a copy of the plugin's layout: a clean tree passes; a skill
# command that puts a filled-in placeholder inside a double-quoted -m "..." fails, as does a git
# command with a branch placeholder in double quotes; a numbered step needs no 'Done when';
# and descriptions take the form the skill's kind needs.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

# The house-rules line, read from the script under test; with_line puts it under the demo title.
HRL="$(python3 -c 'import sys; sys.path.insert(0, sys.argv[1]); import check_skills; print(check_skills.HOUSE_RULES_LINE)' "$DEV_SKILLS_ROOT/scripts")"
with_line() {
  python3 - "$R/skills/demo/SKILL.md" "$HRL" <<'PY'
import sys
path, line = sys.argv[1:]
text = open(path).read().replace("# Demo\n", "# Demo\n\n" + line + "\n", 1)
open(path, "w").write(text)
PY
}

# tree <name>: a minimal plugin tree at $T_TMP/<name> with the real check script; sets R.
tree() {
  R="$T_TMP/$1"
  mkdir -p "$R/scripts" "$R/skills/demo/references" "$R/.claude-plugin" "$R/hooks"
  cp "$DEV_SKILLS_ROOT/scripts/check_skills.py" "$R/scripts/"
  printf '{"version": "1.0.0"}\n' > "$R/.claude-plugin/plugin.json"
  printf '{"plugins": [{"name": "dev-skills", "version": "1.0.0"}]}\n' > "$R/.claude-plugin/marketplace.json"
  printf '{}\n' > "$R/hooks/hooks.json"
  printf -- '---\nname: demo\ndescription: "Use when testing."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
  with_line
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
  printf -- '---\nname: demo\ndescription: "Use when testing."\n---\n\n# Demo\n\n%s\n\n%s' "$HRL" "$1" > "$R/skills/demo/SKILL.md"
}

step_without_done_when_passes() {
  tree nodone
  skill $'## 1. Read\n\nRead it.\n\n## 2. Write\n\nWrite it.\n\n```text\nan unclosed example\n'
  run_check
  check_eq "steps without done-when, and an unclosed fence: exit 0" "0" "$code"
}

description_form() {
  tree modelform
  printf -- '---\nname: demo\ndescription: "Run this."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
  with_line
  run_check
  check_eq "model-invoked description not 'Use ': exit 1" "1" "$code"
  check_contains "says how it starts" "skills/demo/SKILL.md: a model-invoked skill's description starts with 'Use ', saying when to use it" "$out"

  tree usethis
  printf -- '---\nname: demo\ndescription: "Use this skill to review."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
  with_line
  run_check
  check_eq "'Use this skill' is not when to use it: exit 1" "1" "$code"
  check_contains "same message" "a model-invoked skill's description starts with 'Use ', saying when to use it" "$out"

  tree usebefore
  printf -- '---\nname: demo\ndescription: "Use before committing."\n---\n\n# Demo\n' > "$R/skills/demo/SKILL.md"
  with_line
  run_check
  check_eq "'Use before' passes: exit 0" "0" "$code"

  tree hand200
  printf -- '---\nname: demo\ndescription: "%s"\ndisable-model-invocation: true\n---\n\n# Demo\n' "$(printf 'x%.0s' $(seq 200))" > "$R/skills/demo/SKILL.md"
  with_line
  run_check
  check_eq "hand-started, 200 characters: exit 0" "0" "$code"

  tree hand201
  printf -- '---\nname: demo\ndescription: "%s"\ndisable-model-invocation: true\n---\n\n# Demo\n' "$(printf 'x%.0s' $(seq 201))" > "$R/skills/demo/SKILL.md"
  with_line
  run_check
  check_eq "hand-started, 201 characters: exit 1" "1" "$code"
  check_contains "gives the length" "skills/demo/SKILL.md: a hand-started skill's description is one line of at most 200 characters (201 now)" "$out"
}

# set_body <text>: the demo skill's body after its title, with no line unless the text holds it.
set_body() {
  printf -- '---\nname: demo\ndescription: "Use when testing."\n---\n\n# Demo\n%s' "$1" > "$R/skills/demo/SKILL.md"
}

house_rules_line() {
  local missing="skills/demo/SKILL.md: missing the house-rules line under the title"

  tree noline; set_body $'\nText.\n'
  run_check
  check_eq "no line: exit 1" "1" "$code"
  check_contains "no line: names the file" "$missing" "$out"

  tree twice; set_body $'\n'"$HRL"$'\n\nText.\n\n'"$HRL"$'\n'
  run_check
  check_eq "line twice: exit 1" "1" "$code"
  check_contains "line twice: same message" "$missing" "$out"

  tree oneword; set_body $'\n'"${HRL/default/rule}"$'\n'
  run_check
  check_eq "line differs by one word: exit 1" "1" "$code"
  check_contains "one word: reads as missing" "$missing" "$out"

  tree afterh2; set_body $'\n## Steps\n\n'"$HRL"$'\n'
  run_check
  check_eq "line after a ## heading: exit 1" "1" "$code"
  check_contains "after ##: same message" "$missing" "$out"

  tree rightafter; set_body $'\n'"$HRL"$'\n\n## Steps\n\nText.\n'
  run_check
  check_eq "line right after the title: exit 0" "0" "$code"
  check_contains "right after: 0 problems" "0 problem(s)" "$out"

  tree fmcomment
  printf -- '---\nname: demo\n# note\ndescription: "Use when testing."\n---\n\n# Demo\n\n%s\n\nText.\n' "$HRL" > "$R/skills/demo/SKILL.md"
  run_check
  check_eq "a # note in the frontmatter: exit 0" "0" "$code"
  check_contains "frontmatter comment: 0 problems" "0 problem(s)" "$out"
}

# fails_with <case> <expected line>: runs the check on the tree and expects exit 1 with that FAIL line.
fails_with() {
  run_check
  check_eq "$1: exit 1" "1" "$code"
  check_contains "$1: names the problem" "FAIL $2" "$out"
}

# One broken tree per check, so a check that stops working fails here, not silently in CI.
each_check_catches_its_case() {
  tree badname
  sed -i.bak 's/^name: demo$/name: other/' "$R/skills/demo/SKILL.md"
  fails_with "name not the folder" "skills/demo/SKILL.md: name 'other' does not match folder 'demo'"

  tree longdesc
  skill ''
  sed -i.bak "s/^description: .*/description: \"Use when $(printf 'x%.0s' $(seq 1030))\"/" "$R/skills/demo/SKILL.md"
  fails_with "description over 1,024" "skills/demo/SKILL.md: description is 1039 characters (max 1024)"

  tree big
  skill "$(printf 'word %.0s' $(seq 4100))"
  fails_with "SKILL.md over 20,000 bytes" "skills/demo/SKILL.md: "

  tree missingskill
  printf 'Then call the Skill tool with `nosuch`.\n' >> "$R/skills/demo/SKILL.md"
  fails_with "a call to a missing skill" "skills/demo/SKILL.md: calls missing skill 'nosuch'"

  tree slashcommand
  printf 'Run `/dev-skills:setup-projekt` once.\n' >> "$R/skills/demo/SKILL.md"
  fails_with "a /dev-skills: command naming a missing skill" "skills/demo/SKILL.md: calls missing skill 'setup-projekt'"

  tree prefixedcall
  printf 'Call the Skill tool with `dev-skills:planz`.\n' >> "$R/skills/demo/SKILL.md"
  fails_with "a prefixed call to a missing skill" "skills/demo/SKILL.md: calls missing skill 'planz'"

  tree slashexisting
  printf 'Run `/dev-skills:demo` and call the Skill tool with `dev-skills:demo`.\n' >> "$R/skills/demo/SKILL.md"
  run_check
  check_eq "a /dev-skills: command naming a real skill: exit 0" "0" "$code"

  tree brokenlink
  printf 'See [the steps](references/nosuch.md).\n' >> "$R/skills/demo/SKILL.md"
  fails_with "a broken relative link" "skills/demo/SKILL.md: broken link 'references/nosuch.md'"

  tree versions
  printf '{"version": "1.0.1"}\n' > "$R/.claude-plugin/plugin.json"
  fails_with "manifest versions differ" "plugin versions differ"

  tree badjson
  printf '{\n' > "$R/hooks/hooks.json"
  fails_with "a manifest that doesn't parse" "hooks/hooks.json: "

  tree badhook
  printf 'if true; then\n' > "$R/hooks/broken.sh"
  fails_with "a hook script with a syntax error" "hooks/broken.sh: "

  tree badscript
  mkdir -p "$R/skills/demo/scripts"
  printf 'echo "unclosed\n' > "$R/skills/demo/scripts/run.sh"
  fails_with "a skill script with a syntax error" "skills/demo/scripts/run.sh: "
}

clean_tree_passes
each_check_catches_its_case
placeholder_in_double_quotes_fails
branch_in_double_quotes_fails
step_without_done_when_passes
description_form
house_rules_line
t_done

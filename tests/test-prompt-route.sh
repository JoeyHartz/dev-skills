#!/usr/bin/env bash
# Tests hooks/prompt-route.sh by feeding it UserPromptSubmit JSON.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

hook="$DEV_SKILLS_ROOT/hooks/prompt-route.sh"
. "$DEV_SKILLS_ROOT/hooks/lib.sh" || exit 1

# Feeds the raw text $1 to the hook ($2 overrides the hook path); prints "<exit code>|<context line>".
route_raw() {
  local out code line
  out="$(printf '%s' "$1" | bash "${2:-$hook}" 2>/dev/null)"; code=$?
  line=""
  if [ -n "$out" ]; then
    line="$(printf '%s' "$out" | python3 -c 'import json,sys; d=json.load(sys.stdin)["hookSpecificOutput"]; assert d["hookEventName"]=="UserPromptSubmit"; print(d["additionalContext"], end="")' 2>&1)" || line="BAD JSON: $out"
  fi
  printf '%s|%s' "$code" "$line"
}

route() {
  route_raw "$(printf '{"prompt":"%s"}' "$(json_escape "$1")")" "$2"
}

line_for() {
  printf '0|dev-skills: this reads like %s. Call the Skill tool with `%s` first, unless the user named another skill.' "$1" "$2"
}

matches() {
  check_eq "routes: $1" "$(line_for "$2" "$3")" "$(route "$1")"
}

silent() {
  local prompt
  for prompt in "$@"; do
    check_eq "silent: $prompt" "0|" "$(route "$prompt")"
  done
}

routes() {
  matches "The login page is broken" "a bug" debugging
  matches "This is BROKEN" "a bug" debugging
  matches "Add cohort to the glossary" "a domain docs change" domain-docs
  matches "Write a decision record for the queue" "a domain docs change" domain-docs
  matches "Record an invariant for the cache" "a domain docs change" domain-docs
  matches "Write ADRs for these" "a domain docs change" domain-docs
  matches "Add this to the tried-already log" "a domain docs change" domain-docs
  matches "The glossary page is broken" "a bug" debugging
  matches "I have an idea for the glossary" "a domain docs change" domain-docs
  matches "Fix the stale entries in the coverage report" "a living docs update" living-docs
  matches "Write a code note for this" "a living docs update" living-docs
  matches "Regenerate the agent reference" "a living docs update" living-docs
  # Test-coverage and agent-file talk is not a living docs update.
  silent "Add the coverage report to CI" "Update the agent docs"
  matches "Add cohort to the glossary" "a domain docs change" domain-docs
  matches "Let's ship it" "a release" ship
  matches "I have an idea for exports" "a new idea" shape
  matches "Please write a plan for phase 2" "a plan" plan
  matches "Release the fix for the broken page" "a release" ship
  matches "Can you do a security audit of the export" "a security audit" security-audit
  matches "There's a security hole in the broken login" "a security audit" security-audit
  matches "Threat model the new webhook" "a security audit" security-audit
  # The audit row sits above the release and bug rows, so a release or bug word later in the prompt doesn't win.
  matches "Do a security audit of the release workflow" "a security audit" security-audit
  matches "Run a threat model before we ship it" "a security audit" security-audit
  matches "Prototype the settings page" "a prototype" prototype
  matches "Can you mock up a few dashboards" "a prototype" prototype
  matches "Try a few layouts for the home page" "a prototype" prototype
  matches "Prototype a new feature for exports" "a prototype" prototype
  matches "The prototype is broken" "a bug" debugging
  matches "Can you do a mock-up of the settings page" "a prototype" prototype
  matches "Show me a few layouts for the dashboard" "a prototype" prototype
  matches "Check for prototype pollution in the merge helper" "a security audit" security-audit
  # Code talk about prototypes, mocks and layouts is not a request for a prototype.
  silent "Implement the mockups of the checkout from Figma" "Add a method to Array.prototype" "Fix the prototype chain lookup in the serializer" \
    "Mock up the API responses in the unit test" "Add layout options to the chart config" \
    "Fix the typo in skills/prototype/SKILL.md" "Add function prototypes to the header file" \
    "Render the mesh as a wireframe" "Implement the mockup from the design file" \
    "Delete the old prototype branch"
  matches "Write a skill for changelog entries" "a skill change" writing-skills
  matches "grill me on the users for this screen" "a design job" design
  # "the users for this screen" alone is code talk about a screen's data, not a design job.
  silent "Show the users for this screen in the admin table"
  matches "Set up the design file for this repo" "a design job" design
  matches "Critique the variants on the prototype branch" "a design job" design
  matches "Write a token deck for the hard-coded colours" "a design job" design
  matches "run an accessibility audit" "an accessibility audit" accessibility
  matches "Which WCAG level does this project hold?" "an accessibility audit" accessibility
  matches "Build an accessibility check with a baseline" "an accessibility audit" accessibility
  matches "the layout function crashes" "a bug" debugging
  matches "The accessibility check is broken" "a bug" debugging
  silent "Make the parser accessible from the CLI" "Raise the contrast of the image filter" "Design the database schema" "Fix the design pattern in the factory" "Update the layout engine docs"
  matches "Fix the wording on the sign-up page" "a copy change" voice
  matches "reword the error message" "a copy change" voice
  matches "Change the button label on checkout" "a copy change" voice
  matches "the error message shows a stack trace" "a bug" debugging
  matches "The save error is broken" "a bug" debugging
  matches "Write a skill for error message wording" "a skill change" writing-skills
  matches "the voice file upload fails" "a bug" debugging
  silent "Copy the file to the build folder" "Add a copy constructor"
  matches "Tighten the skill description for ship" "a skill change" writing-skills
  matches "I have an idea: write a new skill for releases" "a skill change" writing-skills
  matches "The ship skill is broken" "a bug" debugging
  # The skill-change row sits above the topic rows, so a release, bug or plan word in the prompt doesn't win.
  matches "Write a skill for the release checklist" "a skill change" writing-skills
  matches "Write a skill that catches flaky tests" "a skill change" writing-skills
  matches "Tighten the skill so it handles the error case" "a skill change" writing-skills
  matches "Edit the skill: plan the phase first" "a skill change" writing-skills
  # Skill as a domain term (skill trees, resumes, a skills API) is not a request to write a skill.
  silent "Add a new skill field to the user profile" "Add skill description to the resume model" "test the skill endpoint" \
    "Change the skill level enum"
  # "Let's add" is an idea for shape, not a skill change.
  matches "Let's add a new skill to the character class" "a new idea" shape
  silent 'Call the Skill tool with `build`' "List the skills in this repo"
}

no_match() {
  silent "the errors page" "the vulnerable-looking helper" "debug the bugfix-branch script" \
    "/dev-skills:plan phase 3" "  /review" 'Call the Skill tool with `plan`' ""
  # A background subagent's report arrives as a prompt; its words are the subagent's, not a request.
  silent "<task-notification>
<status>completed</status>
<result>Fixed the failing test; found a bug in the parser.</result>
</task-notification>"
  silent "[Subagent hand-back] Fixed the failing test; found a bug in the parser."
  check_eq "silent: missing field" "0|" "$(route_raw '{"other":"broken"}')"
  check_eq "silent: invalid JSON" "0|" "$(route_raw 'not json {{')"
  check_eq "silent: empty input" "0|" "$(route_raw '')"
}

routes_file_missing() {
  mkdir -p "$T_TMP/copy"
  cp -R "$DEV_SKILLS_ROOT/hooks" "$T_TMP/copy/hooks"
  cp -R "$DEV_SKILLS_ROOT/rules" "$T_TMP/copy/rules"
  check_eq "copy with routes file routes" "$(line_for "a bug" debugging)" "$(route "it is broken" "$T_TMP/copy/hooks/prompt-route.sh")"
  rm "$T_TMP/copy/rules/skill-routes.md"
  check_eq "silent: routes file missing" "0|" "$(route "it is broken" "$T_TMP/copy/hooks/prompt-route.sh")"
}

routes_name_real_skills() {
  local file="$DEV_SKILLS_ROOT/rules/skill-routes.md" line skill count=0 bad=""
  while IFS= read -r line; do
    case "$line" in
      "|"*'`'*'`'*)
        skill="${line#*|}"; skill="${skill#*|}"; skill="${skill%%|*}"
        skill="${skill//[ \`]/}"
        count=$((count + 1))
        [ -d "$DEV_SKILLS_ROOT/skills/$skill" ] || bad="$bad $skill"
        ;;
    esac
  done < "$file"
  if [ "$count" -gt 0 ]; then ok "routes file has rows"; else not_ok "routes file has rows" "none found"; fi
  check_eq "every routed skill has a folder" "" "$bad"
}

big_prompts() {
  local filler start end
  filler="$(python3 -c 'print("errors in log line\\n" * 16000, end="")')"
  start="$(date +%s)"
  check_eq "300 KB prompt that starts with the kind routes" "$(line_for "a bug" debugging)" \
    "$(route "The page is broken. $filler")"
  check_eq "300 KB prompt with the word past 2000 characters is silent" "0|" \
    "$(route "$filler broken")"
  # The cut at 2000 characters lands inside "errors", leaving "error", which must not match.
  check_eq "cut inside a word does not make a match" "0|" \
    "$(route "$(python3 -c 'print("a " * 997 + " errors in the log " * 200, end="")')")"
  end="$(date +%s)"
  if [ $((end - start)) -le 5 ]; then ok "300 KB prompts finish quickly"; else not_ok "300 KB prompts finish quickly" "took $((end - start)) s"; fi
}

hooks_json_registers_the_hook() {
  if python3 -c 'import json,sys; e=json.load(open(sys.argv[1]))["hooks"]["UserPromptSubmit"]; assert any("matcher" not in x and any(h["command"]=="bash \"${CLAUDE_PLUGIN_ROOT}/hooks/prompt-route.sh\"" and h["timeout"]==10 for h in x["hooks"]) for x in e)' \
    "$DEV_SKILLS_ROOT/hooks/hooks.json" 2>"$T_TMP/py.err"; then
    ok "hooks.json runs prompt-route.sh on each prompt, with a 10 second timeout"
  else
    not_ok "hooks.json runs prompt-route.sh on each prompt, with a 10 second timeout" "$(cat "$T_TMP/py.err")"
  fi
}

routes
no_match
big_prompts
hooks_json_registers_the_hook
routes_file_missing
routes_name_real_skills
t_done

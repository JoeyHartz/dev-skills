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
  matches "Let's ship it" "a release" ship
  matches "I have an idea for exports" "a new idea" shape
  matches "Please write a plan for phase 2" "a plan" plan
  matches "Release the fix for the broken page" "a release" ship
}

no_match() {
  silent "the errors page" "debug the bugfix-branch script" \
    "/dev-skills:plan phase 3" "  /review" 'Call the Skill tool with `plan`' ""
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
  check_eq "routes file has 4 rows" "4" "$count"
  check_eq "every routed skill has a folder" "" "$bad"
}

routes
no_match
routes_file_missing
routes_name_real_skills
t_done

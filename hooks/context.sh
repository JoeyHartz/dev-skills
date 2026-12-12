#!/usr/bin/env bash
# Adds the house rules and the project's config status to a new session or subagent.
# Usage: context.sh <SessionStart|SubagentStart>
# Pure bash on purpose: no jq or python, so it runs wherever Claude Code does.
# It always exits 0, so a failure here never blocks a session.

event="${1:-SessionStart}"
case "$0" in
  */*) hooks_dir="${0%/*}" ;;
  *) hooks_dir="." ;;
esac
root="$hooks_dir/.."
# Without the shared helpers it can't escape its JSON safely, so it adds no context rather than bad JSON.
. "$hooks_dir/lib.sh" 2>/dev/null || exit 0

rules="dev-skills could not read its house rules."
if [ -r "$root/rules/house-rules.md" ]; then
  IFS= read -r -d '' rules < "$root/rules/house-rules.md" || true
fi

project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"
if [ -r "$project_dir/.claude/project.md" ]; then
  status="Project config: .claude/project.md. Read it before running any dev-skills skill."
else
  status="This repo has no .claude/project.md yet. When a dev-skills skill would use it, offer to run /dev-skills:setup-project; it also works in an empty repo."
fi

# Names the latest entry of the config's progress log, so a new session knows where the program stands.
progress_line() {
  local config="$project_dir/.claude/project.md" line value pre post log match heading="" status_value="" in_entry=0
  [ -r "$config" ] || return 1
  value=""
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      "- Progress log:"*) value="${line#- Progress log:}"; break ;;
    esac
  done < "$config"
  value="${value%$'\r'}"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  [ -n "$value" ] || return 1
  # Each <placeholder> becomes a glob, so docs/specs/<date>-<program>-progress.md finds the real file.
  while [[ $value == *'<'*'>'* ]]; do
    pre="${value%%<*}"
    post="${value#*<}"
    post="${post#*>}"
    value="$pre*$post"
  done
  # The date prefix sorts newest last, so the last match is the current log.
  log=""
  local IFS=
  for match in "$project_dir"/$value; do
    [ -f "$match" ] && log="$match"
  done
  [ -n "$log" ] && [ -r "$log" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    case "$line" in
      "## Phase "*) heading="${line#\#\# }"; status_value=""; in_entry=1 ;;
      "- Status:"*)
        if [ "$in_entry" -eq 1 ]; then
          status_value="${line#- Status:}"
          status_value="${status_value#"${status_value%%[![:space:]]*}"}"
          status_value="${status_value%"${status_value##*[![:space:]]}"}"
          in_entry=0
        fi
        ;;
    esac
  done < "$log"
  [ -n "$heading" ] && [ -n "$status_value" ] || return 1
  printf 'Progress log: %s. Latest entry: %s, Status: %s.' "${log#"$project_dir"/}" "$heading" "$status_value"
  return 0
}

if progress=$(progress_line); then
  status="${status}
${progress}"
fi

text="<dev-skills>
${rules}
${status}
</dev-skills>"

printf '{"hookSpecificOutput":{"hookEventName":"%s","additionalContext":"%s"}}\n' "$event" "$(json_escape "$text")" 2>/dev/null || true
exit 0

#!/usr/bin/env bash
# Adds the house rules and the project's config status to a new session or subagent.
# Usage: context.sh <SessionStart|SubagentStart>
# Pure bash on purpose: no jq or python, so it runs wherever Claude Code does.
# It always exits 0, so a failure here never blocks a session.

event="${1:-SessionStart}"
case "$0" in
  */*) root="${0%/*}/.." ;;
  *) root=".." ;;
esac

rules="dev-skills could not read its house rules."
if [ -r "$root/rules/house-rules.md" ]; then
  IFS= read -r -d '' rules < "$root/rules/house-rules.md" || true
fi

project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"
if [ -r "$project_dir/.claude/project.md" ]; then
  status="Project config: .claude/project.md. Read it before running any dev-skills skill."
else
  status="This repo has no .claude/project.md yet. Before planning or building, ask the user to run /dev-skills:setup-project."
fi

text="<dev-skills>
${rules}
${status}
</dev-skills>"

text="${text//\\/\\\\}"
text="${text//\"/\\\"}"
text="${text//$'\n'/\\n}"
text="${text//$'\r'/}"
text="${text//$'\t'/\\t}"

printf '{"hookSpecificOutput":{"hookEventName":"%s","additionalContext":"%s"}}\n' "$event" "$text" 2>/dev/null || true
exit 0

#!/usr/bin/env bash
# Checks that dev-skills is set up in a project and that the plugin's hooks and house rules are in place.
# Usage: self-check.sh [project dir]   (default: the current folder)
#
# It only reads, makes no network call and needs only bash and grep. The plugin folder is found from this
# script's own path, so it checks the copy of the plugin it ships in.
# Output: one line per problem, "WARN: <problem> — fix: <one fix>", then "Self-check: <n> warning(s)" or
# "Self-check: ok". Exit 0 when ok, 1 with any warning, 64 when the project dir isn't a directory.
# The WARN lines and the last line are a format the setup-project skill reads: keep them exact.

usage() {
  printf 'usage: self-check.sh [project dir]\n' >&2
  exit 64
}

[ "$#" -le 1 ] || usage
# An empty argument is a mistake, not a request for the current folder.
if [ "$#" -eq 1 ] && [ -z "$1" ]; then
  usage
fi
project_arg="${1:-.}"
[ -d "$project_arg" ] || usage
# cd and pwd instead of realpath, which stock macOS lacks.
project="$(CDPATH= cd -- "$project_arg" 2>/dev/null && pwd)" || usage

case "${BASH_SOURCE[0]}" in
  */*) script_dir="${BASH_SOURCE[0]%/*}" ;;
  *) script_dir="." ;;
esac
plugin="$(CDPATH= cd -- "$script_dir/../../.." 2>/dev/null && pwd)"

warnings=0
warn() {
  printf 'WARN: %s — fix: %s\n' "$1" "$2"
  warnings=$((warnings + 1))
}
reinstall="reinstall the dev-skills plugin"

# 1 and 2: the project's config and the agent-file block that points sessions at it.
if [ ! -f "$project/.claude/project.md" ]; then
  warn "no .claude/project.md in $project" "run /dev-skills:setup-project"
else
  # [[:space:]] also matches a trailing CR, so a CRLF agent file counts.
  if ! grep -qs '^## dev-skills[[:space:]]*$' "$project/CLAUDE.md" "$project/AGENTS.md"; then
    warn "neither CLAUDE.md nor AGENTS.md has the dev-skills block" "run /dev-skills:setup-project, or add the block from its step 4"
  fi
fi

# 3: the house rules the hooks point every session at.
if [ ! -r "$plugin/rules/house-rules.md" ]; then
  warn "rules/house-rules.md is missing from the plugin" "$reinstall"
fi

# 4 to 6: the hooks, their registration, and what the session-start hook prints.
if [ ! -f "$plugin/hooks/hooks.json" ]; then
  warn "hooks/hooks.json is missing from the plugin" "$reinstall"
else
  for event in SessionStart PreToolUse SubagentStart; do
    if ! grep -q "\"$event\"" "$plugin/hooks/hooks.json"; then
      warn "hooks.json registers no $event hook" "$reinstall"
    fi
  done
  for file in context.sh bash-guard.sh lib.sh; do
    if [ ! -f "$plugin/hooks/$file" ]; then
      warn "hooks/$file is missing from the plugin" "$reinstall"
    fi
  done
  if [ -f "$plugin/hooks/context.sh" ]; then
    start="$(CLAUDE_PROJECT_DIR="$project" bash "$plugin/hooks/context.sh" SessionStart 2>/dev/null)"
    # context.sh prints a "House rules:" line even when it can't find the rules, so that wording counts as none.
    case "$start" in
      *"House rules: dev-skills could not find"*) warn "the SessionStart hook printed no house rules" "$reinstall" ;;
      *"House rules:"*) ;;
      *) warn "the SessionStart hook printed no house rules" "$reinstall" ;;
    esac
  fi
fi

# 7: a settings file that turns every hook off, the plugin's included.
settings_files=("$project/.claude/settings.json" "$project/.claude/settings.local.json")
# When the project is the home folder, its settings.json is the user's, so it is read once.
home="$(CDPATH= cd -- "${HOME:-}" 2>/dev/null && pwd)"
if [ -n "${HOME:-}" ] && [ "$home" != "$project" ]; then
  settings_files+=("$HOME/.claude/settings.json")
fi
for file in "${settings_files[@]}"; do
  if [ -f "$file" ] && grep -Eqs '"disableAllHooks"[[:space:]]*:[[:space:]]*true' "$file"; then
    warn "$file turns off all hooks (disableAllHooks)" "remove that line, or set it to false"
  fi
done

if [ "$warnings" -eq 0 ]; then
  printf 'Self-check: ok\n'
  exit 0
fi
printf 'Self-check: %s warning(s)\n' "$warnings"
exit 1

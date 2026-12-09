#!/usr/bin/env bash
# UserPromptSubmit hook: when a prompt reads like a kind of request listed in rules/skill-routes.md,
# adds one line telling the agent which skill to call first.
# No match = exit 0 with no output. Match = exit 0 and one JSON object on stdout.
# Pure bash 3.2 (stock macOS): no jq, python, ${var,,}, mapfile or associative arrays.
# It fails open: anything it can't read or parse means no output.

case "$0" in
  */*) hooks_dir="${0%/*}" ;;
  *) hooks_dir="." ;;
esac
. "$hooks_dir/lib.sh" 2>/dev/null || exit 0

routes="$hooks_dir/../rules/skill-routes.md"
[ -r "$routes" ] || exit 0

hook_input
prompt="$(json_string prompt)" || exit 0
[ -n "$prompt" ] || exit 0

# The user already chose a skill (a slash command) or named the Skill tool.
trimmed="${prompt#"${prompt%%[![:space:]]*}"}"
case "$trimmed" in /*) exit 0 ;; esac
# A subagent's report arrives as a prompt, framed as a task notification or a hand-back; routing its words
# adds a hint to every report.
case "$trimmed" in "<task-notification>"* | "[Subagent hand-back]"*) exit 0 ;; esac
case "$prompt" in *"Skill tool"*) exit 0 ;; esac

# Matching is byte-wise (lib.sh sets LC_ALL=C); the letters a-z are the only ones that join a word.
# shortcut: only the first 2000 characters decide the route, so a big pasted log can't slow the hook past its
# timeout; a request's kind shows at its start. Raise the limit if prompts are seen leading with long preambles.
head="${prompt:0:2000}"
# A cut through a word would leave a fragment ("error" from "errors") that matches; drop the partial word.
if [ "${#prompt}" -gt 2000 ]; then
  case "${prompt:2000:1}" in
    [a-zA-Z]) head="${head%"${head##*[!a-zA-Z]}"}" ;;
  esac
fi
lower="$(printf '%s' "$head" | tr '[:upper:]' '[:lower:]')"

# has_word <word>: succeeds when the word is in the prompt with a non-letter or the text edge on each side.
has_word() {
  local re
  # Escape regex metacharacters, so a word like "what if" or "doesn't work" is matched as written.
  re="$(printf '%s' "$1" | sed 's/[][\\.^$*+?(){}|]/\\&/g')"
  re="(^|[^a-z])${re}([^a-z]|$)"
  [[ $lower =~ $re ]]
}

# Only rows after the header separator whose Skill cell holds a backticked name count.
past_header=0
while IFS= read -r row || [ -n "$row" ]; do
  row="${row%$'\r'}"
  if [ "$past_header" -eq 0 ]; then
    case "$row" in "|"*"---"*) past_header=1 ;; esac
    continue
  fi
  case "$row" in "|"*) ;; *) continue ;; esac
  rest="${row#|}"
  kind="${rest%%|*}"; rest="${rest#*|}"
  skill="${rest%%|*}"; rest="${rest#*|}"
  words="${rest%%|*}"
  case "$skill" in *'`'*'`'*) ;; *) continue ;; esac
  kind="${kind#"${kind%%[![:space:]]*}"}"; kind="${kind%"${kind##*[![:space:]]}"}"
  skill="${skill#"${skill%%[![:space:]]*}"}"; skill="${skill%"${skill##*[![:space:]]}"}"
  oldifs="$IFS"
  IFS=','
  set -f
  for word in $words; do
    word="${word#"${word%%[![:space:]]*}"}"; word="${word%"${word##*[![:space:]]}"}"
    [ -n "$word" ] || continue
    if has_word "$word"; then
      IFS="$oldifs"
      set +f
      line="dev-skills: this reads like $kind. Call the Skill tool with $skill first, unless the user named another skill."
      printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}\n' "$(json_escape "$line")"
      exit 0
    fi
  done
  IFS="$oldifs"
  set +f
done < "$routes"
exit 0

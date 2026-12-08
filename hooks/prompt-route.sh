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
case "$prompt" in *"Skill tool"*) exit 0 ;; esac

# Byte-wise matching; the letters a-z are the only ones that join a word.
LC_ALL=C
export LC_ALL
lower="$(printf '%s' "$prompt" | tr '[:upper:]' '[:lower:]')"

# has_word <word>: succeeds when the word is in the prompt with a non-letter or the text edge on each side.
has_word() {
  local w="$1" rest="$lower" before="" pre after
  while [[ $rest == *"$w"* ]]; do
    pre="${rest%%"$w"*}"
    after="${rest#*"$w"}"
    before="${before}${pre}"
    # The character before the match is the last one of everything consumed so far.
    if [[ ${before: -1} != [a-z] && ${after:0:1} != [a-z] ]]; then
      return 0
    fi
    before="${before}${w}"
    rest="$after"
  done
  return 1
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

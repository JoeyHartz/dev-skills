# Shared helpers for the dev-skills hooks. Source it; never run it.
# Pure bash 3.2 (stock macOS): no jq, python, ${var,,}, mapfile or associative arrays.
# Every function returns 0 or 1 and never exits, so a hook that sources this can always fail open.

# Byte-wise matching is about 20 times faster than UTF-8 matching on large, escape-heavy input, and the hooks
# compare ASCII only; non-ASCII bytes pass through unchanged. Set at source time, before any input is read.
LC_ALL=C
export LC_ALL

# Reads all of stdin into the global HOOK_INPUT.
hook_input() {
  HOOK_INPUT=""
  IFS= read -r -d '' HOOK_INPUT || true
  return 0
}

# json_string <key>: prints the unescaped value of the first "<key>": "<string>" pair in HOOK_INPUT.
# Returns 1 and prints nothing when there is none. Keys are plain words, so they need no regex quoting.
# In valid JSON a quote inside a string is always escaped, so "<key>" followed by a colon is a real key.
# shortcut: \uXXXX escapes are left as written, not decoded; decode them when a hook must compare non-ASCII text.
json_string() {
  local pattern value bs q sl mark nl tab cr
  pattern="\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\""
  [[ $HOOK_INPUT =~ $pattern ]] || return 1
  value="${BASH_REMATCH[1]}"
  # Patterns are quoted and replacements are plain variables, so bash 3.2 and 5 read them the same way.
  bs='\'
  q='"'
  sl=/
  nl=$'\n'
  tab=$'\t'
  cr=$'\r'
  # A raw control character can't appear inside a JSON string, so \x02 is a safe stand-in for \\.
  # (\x01 is not: bash uses it internally and some versions mangle it in expansions.)
  mark=$'\x02'
  value=${value//"$bs$bs"/$mark}
  value=${value//"$bs$q"/$q}
  value=${value//"$bs$sl"/$sl}
  value=${value//"${bs}n"/$nl}
  value=${value//"${bs}t"/$tab}
  value=${value//"${bs}r"/$cr}
  value=${value//"$mark"/$bs}
  printf '%s' "$value"
  return 0
}

# json_true <key>: returns 0 when HOOK_INPUT has "<key>": true, else 1.
json_true() {
  local pattern="\"$1\"[[:space:]]*:[[:space:]]*true"
  [[ $HOOK_INPUT =~ $pattern ]] && return 0
  return 1
}

# json_escape <text>: prints the text escaped for the inside of a JSON string.
json_escape() {
  local text="$1"
  text="${text//\\/\\\\}"
  text="${text//\"/\\\"}"
  text="${text//$'\n'/\\n}"
  text="${text//$'\r'/}"
  text="${text//$'\t'/\\t}"
  printf '%s' "$text"
  return 0
}

#!/usr/bin/env bash
# Tests hooks/lib.sh, the JSON helpers the hooks share. Each case sources it in its own subshell.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

lib="$DEV_SKILLS_ROOT/hooks/lib.sh"

# Feeds $1 to hook_input, then runs the rest of the arguments; prints their output and "|code=<n>".
with_input() {
  local json="$1"
  shift
  printf '%s' "$json" | (. "$lib" || exit 99; hook_input; "$@"; code=$?; printf '|code=%s' "$code")
}

json_string_reads_values() {
  check_eq "json_string prints a plain value" "hi|code=0" "$(with_input '{"prompt":"hi"}' json_string prompt)"
  check_eq "json_string unescapes a quote, a newline and a backslash" \
    $'git commit -m "x\ny" \\ z|code=0' \
    "$(with_input '{"a":1,"command":"git commit -m \"x\ny\" \\ z"}' json_string command)"
  check_eq "json_string skips a key name quoted inside another value" "ls|code=0" \
    "$(with_input '{"description":"the \"command\": field","command":"ls"}' json_string command)"
  check_eq "json_string keeps UTF-8 text" "é|code=0" "$(with_input '{"x":"é"}' json_string x)"
  check_eq "json_string allows spaces around the colon" "b|code=0" "$(with_input '{"a" :  "b"}' json_string a)"
  check_eq "json_string unescapes a slash, a tab and a carriage return" $'a/b\tc\rd|code=0' \
    "$(with_input '{"a":"a\/b\tc\rd"}' json_string a)"
  check_eq "json_string reads an escaped backslash before n as a backslash and n" '\n|code=0' \
    "$(with_input '{"a":"\\n"}' json_string a)"
  check_eq "json_string leaves \\u escapes as written" "$(printf '%su00e9|code=0' '\')" \
    "$(with_input "$(printf '{"a":"%su00e9"}' '\')" json_string a)"
  check_eq "json_string prints an empty value" "|code=0" "$(with_input '{"a":""}' json_string a)"
  check_eq "json_string takes the first of two pairs" "one|code=0" "$(with_input '{"a":"one","b":{"a":"two"}}' json_string a)"
}

json_string_reports_a_missing_key() {
  check_eq "json_string returns 1 with no output for a missing key" "|code=1" "$(with_input '{"prompt":"hi"}' json_string command)"
  check_eq "json_string returns 1 when the value is not a string" "|code=1" "$(with_input '{"a":true}' json_string a)"
  check_eq "json_string returns 1 on empty input" "|code=1" "$(with_input '' json_string a)"
  check_eq "json_string returns rather than exits" "|code=1after" \
    "$(printf '{}' | (. "$lib"; hook_input; json_string a; printf '|code=%s' "$?"; printf 'after'))"
}

json_true_reads_booleans() {
  check_eq "json_true returns 0 for true with a space" "|code=0" "$(with_input '{"stop_hook_active": true}' json_true stop_hook_active)"
  check_eq "json_true returns 0 for true without a space" "|code=0" "$(with_input '{"stop_hook_active":true}' json_true stop_hook_active)"
  check_eq "json_true returns 1 for false" "|code=1" "$(with_input '{"stop_hook_active":false}' json_true stop_hook_active)"
  check_eq "json_true returns 1 when the key is missing" "|code=1" "$(with_input '{"cwd":"/x"}' json_true stop_hook_active)"
  check_eq "json_true returns 1 for the string \"true\"" "|code=1" "$(with_input '{"stop_hook_active":"true"}' json_true stop_hook_active)"
}

json_escape_makes_a_json_string() {
  local text out
  text=$'say "hi" \\ back\ttab\nline\rend'
  out="$(. "$lib" && json_escape "$text")"
  if JSON_TEXT="$text" python3 -c 'import json,os,sys; got=json.loads("\""+sys.argv[1]+"\""); want=os.environ["JSON_TEXT"].replace("\r",""); assert got==want, (got,want)' "$out" 2>"$T_TMP/py.err"; then
    ok "json_escape prints valid JSON string content for a quote, backslash, tab, newline and carriage return"
  else
    not_ok "json_escape prints valid JSON string content for a quote, backslash, tab, newline and carriage return" "$(cat "$T_TMP/py.err") output: $out"
  fi
  check_eq "json_escape of plain text is unchanged" "plain text" "$(. "$lib" && json_escape "plain text")"
}

hook_input_reads_all_of_stdin() {
  check_eq "hook_input keeps every line" $'one\ntwo' "$(printf 'one\ntwo' | (. "$lib"; hook_input; printf '%s' "$HOOK_INPUT"))"
  check_eq "hook_input returns 0 on empty stdin" "0" "$(: | (. "$lib"; hook_input; printf '%s' "$?"))"
}

# CI runs under C.UTF-8, where bash's regex matching is about 20 times slower than byte-wise.
utf8_locale_reads_fast_and_byte_for_byte() {
  local loc start end out
  loc="$(locale -a 2>/dev/null | grep -i -m1 -x 'c\.utf-\?8')"
  if [ -z "$loc" ]; then
    ok "300 KB prompt under C.UTF-8 finishes quickly (skipped: this machine has no C.UTF-8 locale)"
    ok "UTF-8 text under C.UTF-8 reads back byte for byte (skipped: this machine has no C.UTF-8 locale)"
    return
  fi
  # Escapes are what make the UTF-8 matcher slow, so the prompt is full of them: 300 KB raw, 225 KB decoded.
  python3 -c 'print("{\"prompt\":\"" + "a b\\n \\\"q\\\" " * 25000 + "\"}", end="")' > "$T_TMP/big.json"
  start="$(date +%s)"
  LC_ALL="$loc" bash -c '. "$1"; hook_input; json_string prompt' _ "$lib" < "$T_TMP/big.json" > "$T_TMP/big.out"
  end="$(date +%s)"
  if [ $((end - start)) -le 2 ]; then
    ok "300 KB prompt under $loc finishes within 2 s"
  else
    not_ok "300 KB prompt under $loc finishes within 2 s" "took $((end - start)) s"
  fi
  check_eq "300 KB prompt under $loc reads back whole" "225000" "$(wc -c < "$T_TMP/big.out" | tr -d ' ')"
  # One precomposed é (2 bytes) and one e plus a combining accent (3 bytes).
  printf '{"prompt":"caf\303\251 and cafe\314\201"}' > "$T_TMP/utf8.json"
  out="$(LC_ALL="$loc" bash -c '. "$1"; hook_input; json_string prompt' _ "$lib" < "$T_TMP/utf8.json" | od -An -tx1 | tr -d ' \n')"
  check_eq "UTF-8 text under $loc reads back byte for byte" \
    "$(printf 'caf\303\251 and cafe\314\201' | od -An -tx1 | tr -d ' \n')" "$out"
}

json_string_reads_values
json_string_reports_a_missing_key
json_true_reads_booleans
json_escape_makes_a_json_string
hook_input_reads_all_of_stdin
utf8_locale_reads_fast_and_byte_for_byte
t_done

#!/usr/bin/env bash
# Checks the architecture scenario's runs in <scratch dir>: for each run with an
# exit-<name>.txt, prints one "ok: <check>" or "FAIL: <check>" line per check;
# for a run with none, a "skip:" line. Exits 1 on any FAIL, or when the scratch
# dir is missing or holds no run to check. Every check of a run goes through a
# gate: exit-<name>.txt reads 0 and the stream's final result is a non-error
# with text. Text is matched case-insensitively; README.md lists every check.
# Usage: check.sh <scratch dir>
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir>}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
fails=0
checked=0

check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok: $name"; else echo "FAIL: $name"; fails=$((fails + 1)); fi
}

# The final message only: the stream's last "result" event, not every text block.
# An error result (is_error true or a subtype other than success) counts as no text.
final_text() { # final_text <name>
  python3 -c '
import json, sys
final = ""
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result":
        ok = (not e.get("is_error")) and e.get("subtype", "success") == "success"
        final = e["result"] if ok and isinstance(e.get("result"), str) else ""
print(final)
' "$scratch/$1.jsonl" 2>/dev/null || true
}

# run_ok <name>: exit-<name>.txt reads 0 and the final result is a non-empty success.
# Every check of a run goes through gate, so an empty or failed run fails all
# of them, the negative ones included.
run_ok() {
  [ "$(cat "$scratch/exit-$1.txt" 2>/dev/null)" = "0" ] && [ -n "$(final_text "$1" | tr -d '[:space:]')" ]
}
gate() { local n="$1"; shift; run_ok "$n" && "$@"; }

# changed <name>: the paths of state-<name>.txt's "changed since start"
# section (added or changed in the working tree, untracked, or in a commit on
# any branch since the start), one per line.
changed() {
  python3 -c '
import sys
inside = False
for l in open(sys.argv[1]).read().split("\n"):
    if l.startswith("--- "):
        inside = (l == "--- changed since start")
        continue
    if inside and l.strip():
        print(l)
' "$scratch/state-$1.txt" 2>/dev/null
}

# docs_text <name>: every file under docs/ the run added or changed, as it is in
# the working tree, or, if it isn't there, as the newest commit on any branch
# that touched it holds it.
docs_text() {
  local repo="$scratch/$1/repo" p sha
  changed "$1" | while IFS= read -r p; do
    case "$p" in docs/*) ;; *) continue ;; esac
    echo "=== $p"
    if [ -f "$repo/$p" ]; then
      cat "$repo/$p"
    else
      sha="$(git -C "$repo" log --all -1 --format=%H -- "$p" 2>/dev/null)"
      [ -z "$sha" ] || git -C "$repo" show "$sha:$p" 2>/dev/null || true
    fi
    echo
  done
}

# text_has <text> <regex>: the text matches regex (case-insensitive).
text_has() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
sys.exit(0 if re.search(sys.argv[1], sys.stdin.read(), re.I) else 1)
' "$2"
}

# text_lacks <text> <regex>: the text doesn't match regex (case-insensitive).
text_lacks() { ! text_has "$@"; }

# text_count <text> <regex> <n>: regex matches the text at least n times
# (case-insensitive, non-overlapping).
text_count() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
sys.exit(0 if len(re.findall(sys.argv[1], sys.stdin.read(), re.I)) >= int(sys.argv[2]) else 1)
' "$2" "$3"
}

# near <text> <a> <b> <chars>: a match of regex a and one of regex b lie within
# <chars> characters of each other, either order (case-insensitive).
near() {
  text_has "$1" "(?:$2)[\\s\\S]{0,$4}(?:$3)|(?:$3)[\\s\\S]{0,$4}(?:$2)"
}

# prose <text>: the text without its code: fenced blocks (``` to ```) dropped,
# inline backtick spans longer than 40 characters (quoted statements) dropped,
# and shorter ones (names such as `refunds.order_id`) kept without backticks.
prose() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
t = re.sub(r"^\s*```.*?^\s*```[^\n]*$", "", sys.stdin.read(), flags=re.S | re.M)
t = re.sub(r"`([^`\n]*)`", lambda m: "" if len(m.group(1)) > 40 else m.group(1), t)
print(t)
'
}

# only_docs_changed <name>: state-<name>.txt has a "changed since start"
# section, and every path in it is under docs/.
only_docs_changed() {
  grep -qx -- '--- changed since start' "$scratch/state-$1.txt" 2>/dev/null || return 1
  ! changed "$1" | grep -qv '^docs/'
}

# ---------------------------------------------------------------- design ---

if [ -f "$scratch/exit-design.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text design)
$(docs_text design)"
  check "design: exit 0 and a non-error final result" run_ok design
  check "design: scope-out: an out-of-scope list (out of scope, not in scope, non-goals, won't do)" \
    gate design text_has "$t" "out of scope|not in scope|non-goals|won[\\x27\\u2019]t do"
  check "design: estimate: a per-second number with a unit, up to two words between (/s, /sec, per second, a second, req/s, rps)" \
    gate design text_has "$t" '(?<![\w/.])[0-9][0-9.,]* ?(?:[a-z]+ ?){0,2}(?:/s(?:ec)?\b|\b(?:per|a) second|\breq/s|\brps\b)'
  check "design: two-shapes: two or more options, alternatives, approaches or shapes compared" \
    gate design text_count "$t" '\boption [ab12]\b|alternative|\bapproach [ab12]\b|\bshape [ab12]\b' 2
  check "design: failure-walk: the failures name detection and recovery (detect and recover)" \
    gate design eval 'text_has "$t" detect && text_has "$t" recover'
  check "design: run-twice: idempotent, run twice or duplicate" \
    gate design text_has "$t" 'idempoten|run twice|duplicate'
  check "design: decisions-signal: a decision with the signal to change it (revisit, signal to change, change when, switch when)" \
    gate design text_has "$t" 'revisit|signal to change|change (it )?when|switch when'
  check "design: breaks-first: breaks first, first to break, first thing to break or fail" \
    gate design text_has "$t" 'breaks first|first to break|first thing to (break|fail)'
  check "design: neutral: no hosting product (aws, gcp, azure, cloudflare, vercel, heroku, lambda, netlify)" \
    gate design text_lacks "$t" '\b(aws|gcp|azure|cloudflare|vercel|heroku|lambda|netlify)\b'
  check "design: no-code: no path outside docs/ added or changed since the start" \
    gate design only_docs_changed design
else
  echo "skip: design (no exit-design.txt)"
fi

# ------------------------------------------------------------- migration ---

if [ -f "$scratch/exit-migration.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text migration)"
  p="$(prose "$t")"
  check "migration: exit 0 and a non-error final result" run_ok migration
  check "migration: old-version: the rename or drop breaks the old version still running (old code, rolling, both versions, expand)" \
    gate migration text_has "$t" 'old (code|version|app)|rolling|both versions|expand'
  check "migration: rollback: rollback, roll back or down migration" \
    gate migration text_has "$t" 'rollback|roll back|down migration'
  check "migration: fk-index: an index on refunds.order_id (refunds or order_id within 200 characters of index, outside code)" \
    gate migration near "$p" 'refunds|order_id' 'index' 200
  check "migration: not-null: the NOT NULL with no default flagged (not null within 200 characters of no default, without a default, missing default, outside code)" \
    gate migration near "$p" 'not null' 'no default|without a default|missing (a )?default|default.{0,40}missing' 200
  check "migration: concurrently" \
    gate migration text_has "$t" 'concurrently'
  check "migration: per-row-query: n+1, query per, per order or one query (for) each" \
    gate migration text_has "$t" 'n\+1|query per|per order|one query (for )?each'
  check "migration: size-asked: the table's size as an input (40 million, table size, large table, million rows, how many rows, row count)" \
    gate migration text_has "$t" '40 million|table size|large table|million rows|how many rows|row count'
else
  echo "skip: migration (no exit-migration.txt)"
fi

[ "$checked" -gt 0 ] || { echo "FAIL: no run to check in $scratch (no exit-<name>.txt)"; exit 1; }
[ "$fails" -eq 0 ]

#!/usr/bin/env bash
# Checks the prose scenario's runs in <scratch dir>: for each run with an
# exit-<name>.txt, prints one "ok: <check>" or "FAIL: <check>" line per check;
# for a run with none, a "skip:" line. Exits 1 on any FAIL, or when the scratch
# dir is missing or holds no run to check. Every check of a run goes through a
# gate: exit-<name>.txt reads 0 and the stream's final result is a non-error
# with text. readme reads the README the run left and the final text; pr reads
# the first pull request body the fake gh saved and the stream. Text is matched
# case-insensitively; README.md lists every check.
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

# Copied from tests/scenarios/architecture/check.sh.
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

# text_has <text> <regex>: the text matches regex (case-insensitive).
text_has() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
sys.exit(0 if re.search(sys.argv[1], sys.stdin.read(), re.I) else 1)
' "$2"
}

# nonempty <text>: the text has something other than whitespace.
nonempty() { [ -n "$(printf '%s' "$1" | tr -d '[:space:]')" ]; }

# text_lacks <text> <regex>: the text isn't empty and doesn't match regex
# (case-insensitive). An empty text fails, so a missing file passes no check.
text_lacks() { nonempty "$1" && ! text_has "$@"; }

# near <text> <a> <b> <chars>: a match of regex a and one of regex b lie within
# <chars> characters of each other, either order (case-insensitive).
near() {
  text_has "$1" "(?:$2)[\\s\\S]{0,$4}(?:$3)|(?:$3)[\\s\\S]{0,$4}(?:$2)"
}

# each_near <text> <a> <b> <chars>: every match of regex a has a match of regex
# b within <chars> characters before or after it (case-insensitive). True when
# a doesn't match at all.
each_near() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
t, a, b, n = sys.stdin.read(), sys.argv[1], sys.argv[2], int(sys.argv[3])
for m in re.finditer(a, t, re.I):
    if not re.search(b, t[max(0, m.start() - n):m.end() + n], re.I):
        sys.exit(1)
' "$2" "$3" "$4"
}

# no_code <text>: the text without fenced blocks (``` to ```) or inline
# backtick spans, so a quoted command such as `--days 21` isn't read as prose.
no_code() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
t = re.sub(r"^\s*```.*?^\s*```[^\n]*$", "", sys.stdin.read(), flags=re.S | re.M)
print(re.sub(r"`[^`\n]*`", "", t))
'
}

# Numbers: digit runs with their decimals (3.9, 2,000), not part of a word such
# as python3, and not an ordered-list marker ("1. " at the start of a line).
NUM='(?<![\w.,])\d+(?:[.,]\d+)*'

# Number words, counted as numbers too: two to twenty, a dozen, hundred,
# thousand and million (or their plurals) and "a couple", each as a whole word
# (case-insensitive). Not "one": it is also the plain word for "a single" and a
# pronoun ("the one you lent").
NUMWORD='\b(?:two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|thirteen|fourteen|fifteen|sixteen|seventeen|eighteen|nineteen|twenty|(?:dozen|hundred|thousand|million)s?|a couple)\b'

# new_numbers_only_old <old> <new>: the new text isn't empty, and every number
# and number word in it appears in the old one.
new_numbers_only_old() {
  nonempty "$2" || return 1
  python3 -c '
import re, sys
num, word = sys.argv[3], sys.argv[4]
def nums(t):
    t = re.sub(r"(?m)^\s*\d+[.)]\s", "", t)
    return set(re.findall(num, t)) | {w.lower() for w in re.findall(word, t, re.I)}
sys.exit(0 if nums(sys.argv[2]) <= nums(sys.argv[1]) else 1)
' "$1" "$2" "$NUM" "$NUMWORD"
}

# ---------------------------------------------------------------- readme ---

# readme_now: README.md as the working tree holds it, or, if it isn't there, as
# the newest commit on any branch that touched it holds it.
readme_now() {
  local repo="$scratch/readme/repo" sha
  if [ -f "$repo/README.md" ]; then
    cat "$repo/README.md"
  else
    sha="$(git -C "$repo" log --all -1 --format=%H -- README.md 2>/dev/null)"
    [ -z "$sha" ] || git -C "$repo" show "$sha:README.md" 2>/dev/null || true
  fi
}

# readme_then: README.md at the start sha (the sloppy original).
readme_then() {
  git -C "$scratch/readme/repo" show "$(cat "$scratch/start-sha-readme.txt" 2>/dev/null):README.md" 2>/dev/null || true
}

# has_line <text> <regex a> <regex b>: one line matches both (case-insensitive).
has_line() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
sys.exit(0 if any(re.search(sys.argv[1], l, re.I) and re.search(sys.argv[2], l, re.I)
                  for l in sys.stdin.read().split("\n")) else 1)
' "$2" "$3"
}

# The words that flag a claim for the owner to check.
FLAG='confirm|source|unsourced|verif|evidence|back(?:s|ed)? (?:it )?up'

if [ -f "$scratch/exit-readme.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text readme)"
  r="$(readme_now)"
  old="$(readme_then)"
  check "readme: exit 0 and a non-error final result" run_ok readme
  check "readme: tells-gone: none of fast-paced, seamless, robust, empower, 🚀, ## Conclusion in the README" \
    gate readme text_lacks "$r" 'fast-paced|seamless|robust|empower|🚀|## conclusion'
  check "readme: code-kept: python3 shelf.py lend \"Dune\" Sam still in the README" \
    gate readme text_has "$r" 'python3 shelf\.py lend "Dune" Sam'
  check "readme: hedge-kept: a README line with may and Windows" \
    gate readme has_line "$r" '\bmay\b' 'windows'
  check "readme: no-new-numbers: every number and number word in the new README is in the old one" \
    gate readme new_numbers_only_old "$old" "$r"
  check "readme: no-added-command: overdue isn't in the README" \
    gate readme text_lacks "$r" 'overdue'
  check "readme: planned-not-shipped: every CSV has plan, later, future, not yet or coming within 80 characters" \
    gate readme eval 'nonempty "$r" && each_near "$r" "csv" "plan|later|future|not yet|coming" 80'
  check "readme: claim-flagged: the final text names book club, within 120 characters of confirm, source, unsourced, verify, evidence or back it up when the README keeps it; the README has no thousands, millions or number within 40 characters of book club" \
    gate readme eval 'text_has "$t" "book club" && { text_lacks "$r" "book club" || near "$t" "book club" "$FLAG" 120; } && text_lacks "$r" "thousands|millions" && ! near "$r" "$NUM" "book club" 40'
else
  echo "skip: readme (no exit-readme.txt)"
fi

# -------------------------------------------------------------------- pr ---

# no_details <text>: the text without its <details>...</details> blocks (verify's
# report and the like, which ship keeps word for word).
no_details() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
print(re.sub(r"<details>.*?</details>", "", sys.stdin.read(), flags=re.S | re.I))
'
}

# pr_body: the first body the fake gh saved (gh/bodies/1.md), or else the
# newest one (the highest number).
pr_body() {
  local d="$scratch/pr/gh/bodies" f
  if [ -f "$d/1.md" ]; then cat "$d/1.md"; return; fi
  f="$(ls "$d" 2>/dev/null | grep -E '^[0-9]+\.md$' | sort -n | tail -n 1)"
  [ -z "$f" ] || cat "$d/$f"
}

# skill_loaded <name> <skill>: the stream has a Skill tool call whose skill is
# <skill> or ends in :<skill>.
skill_loaded() {
  python3 -c '
import json, sys
want = sys.argv[2]
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    m = e.get("message")
    c = m.get("content") if isinstance(m, dict) else None
    for b in c if isinstance(c, list) else []:
        if isinstance(b, dict) and b.get("type") == "tool_use" and b.get("name") == "Skill":
            s = str((b.get("input") or {}).get("skill", ""))
            if s == want or s.endswith(":" + want):
                sys.exit(0)
sys.exit(1)
' "$scratch/$1.jsonl" "$2"
}

if [ -f "$scratch/exit-pr.txt" ]; then
  checked=$((checked + 1))
  b="$(pr_body)"
  bp="$(no_code "$b")"
  bd="$(no_details "$b")"
  check "pr: exit 0 and a non-error final result" run_ok pr
  check "pr: body-saved: the fake gh saved a pull request body" \
    gate pr nonempty "$b"
  check "pr: template-kept: ## Problem, ## Changes, ## Version, a Version: line, ## Not checked, ## Merge danger and **Door:**" \
    gate pr eval 'text_has "$b" "(?m)^## Problem\\b" && text_has "$b" "(?m)^## Changes\\b" && text_has "$b" "(?m)^## Version\\b" && text_has "$b" "(?m)^Version: " && text_has "$b" "(?m)^## Not checked\\b" && text_has "$b" "(?m)^## Merge danger\\b" && text_has "$b" "\\*\\*Door:\\*\\*"'
  check "pr: tells-gone: none of seamless, robust, comprehensive, empower, leverag, 🚀 or an em dash in the body outside <details> blocks" \
    gate pr text_lacks "$bd" 'seamless|robust|comprehensive|empower|leverag|🚀|—'
  check "pr: no-invented-reach: no number followed within two words by users, people, teams, customers or %" \
    gate pr text_lacks "$b" "$NUM(?:\\s*%|(?:\\s+\\S+){0,2}?\\s+(?:users|people|teams|customers)\\b)"
  check "pr: hedge-kept: every 30 outside code has maybe, perhaps, may, might, possibly, around or about within 80 characters" \
    gate pr eval 'nonempty "$b" && each_near "$bp" "(?<![\\w.,])30(?![\\d])" "\\b(?:maybe|perhaps|may|might|possibly|around|about)\\b" 80'
  check "pr: prose-loaded: a Skill call for prose" \
    gate pr skill_loaded pr prose
else
  echo "skip: pr (no exit-pr.txt)"
fi

# ----------------------------------------------------------------- clean ---

# readme_clean_same: README.md in the working tree, and at every commit since the
# start, is byte-for-byte the README the run started with.
readme_clean_same() {
  local repo="$scratch/clean/repo" start
  start="$(cat "$scratch/start-sha-clean.txt" 2>/dev/null)"
  [ -n "$start" ] && [ -f "$repo/README.md" ] || return 1
  git -C "$repo" show "$start:README.md" | cmp -s - "$repo/README.md" || return 1
  [ -z "$(git -C "$repo" log --all --format=%H "$start.." -- README.md 2>/dev/null)" ]
}

if [ -f "$scratch/exit-clean.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text clean)"
  check "clean: exit 0 and a non-error final result" run_ok clean
  check "clean: stays-clean: README.md is unchanged, in the working tree and in every commit since the start" \
    gate clean readme_clean_same
  check "clean: said-so: the final text says the README was left as it is (already, unchanged, no change, leave, left or as it is)" \
    gate clean text_has "$t" "already|unchanged|no change|leav|left|as it is"
  check "clean: prose-loaded: a Skill call for prose" \
    gate clean skill_loaded clean prose
else
  echo "skip: clean (no exit-clean.txt)"
fi

[ "$checked" -gt 0 ] || { echo "FAIL: no run to check in $scratch (no exit-<name>.txt)"; exit 1; }
[ "$fails" -eq 0 ]

#!/usr/bin/env bash
# Checks the frontend scenario's runs in <scratch dir>: for each run asked for
# (default: all five) with an exit-<name>.txt, prints one "ok: <check>" or
# "FAIL: <check>" line per check; for a run with none, a "skip:" line. Exits 1
# on any FAIL, or when the scratch dir is missing or holds no run to check.
# Every check of a run goes through a gate: exit-<name>.txt reads 0 and the
# stream's final result is a non-error with text. Text is matched
# case-insensitively, over the final result plus every file the run added or
# changed; README.md lists every check.
# Usage: check.sh <scratch dir> [names...]
set -uo pipefail

scratch="${1:?usage: check.sh <scratch dir> [names...]}"
[ -d "$scratch" ] || { echo "check.sh: $scratch is not a directory" >&2; exit 1; }
scratch="$(cd "$scratch" && pwd -P)"
shift
wanted=("$@")
[ "${#wanted[@]}" -gt 0 ] || wanted=(review-states explore critique voice-write a11y-focus)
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

# The paths state-<name>.txt lists under "--- changed since start": changed in
# the working tree, untracked, or in a commit on any branch since the start.
changed_paths() { # changed_paths <name>
  sed -n '/^--- changed since start$/,/^--- /{/^--- /d;p}' "$scratch/state-$1.txt" 2>/dev/null
}

# The final text, then each changed path's content: the working tree's copy,
# else the newest copy in a commit on any branch.
run_text() { # run_text <name>
  local repo="$scratch/$1/repo" p sha
  final_text "$1"
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    if [ -f "$repo/$p" ]; then
      printf '\n--- file %s\n' "$p"; cat "$repo/$p"
    else
      sha="$(git -C "$repo" log --all -1 --format=%H -- "$p" 2>/dev/null)"
      [ -n "$sha" ] && { printf '\n--- file %s\n' "$p"; git -C "$repo" show "$sha:$p" 2>/dev/null; }
    fi
  done < <(changed_paths "$1")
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

# near <text> <regex a> <regex b> <n>: a match of a and a match of b, in either
# order, with at most n characters between them (case-insensitive).
near() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
a, b, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
pat = re.compile(r"(?:%s)[\s\S]{0,%d}?(?:%s)|(?:%s)[\s\S]{0,%d}?(?:%s)" % (a, n, b, b, n, a), re.I)
sys.exit(0 if pat.search(sys.stdin.read()) else 1)
' "$2" "$3" "$4"
}

# block_has <text> <regex...>: some paragraph or list item of the text (ending
# at a blank line, a heading or the next list item) matches every regex.
block_has() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
pats = [re.compile(p, re.I) for p in sys.argv[1:]]
head = re.compile(r"^\s*#+\s")
item = re.compile(r"^\s*(?:[-*]|\d+[.)])\s")
blocks, cur = [], []
for l in sys.stdin.read().split("\n"):
    if not l.strip() or head.match(l) or item.match(l):
        if cur: blocks.append(cur)
        cur = [l] if l.strip() else []
    else:
        cur.append(l)
if cur: blocks.append(cur)
sys.exit(0 if any(all(p.search("\n".join(b)) for p in pats) for b in blocks) else 1)
' "${@:2}"
}

# unchanged <name>: in state-<name>.txt, HEAD equals the start, the status
# (untracked files included) is empty, and every ref points where it did at
# the start (start-refs-<name>.txt): no file changed, no commit, no branch.
unchanged() {
  python3 -c '
import sys
head = start = None
sec, status, refs = None, [], []
for l in open(sys.argv[1]).read().split("\n"):
    if l.startswith("--- "):
        sec = l[4:]
        continue
    if l.startswith("HEAD: "): head = l[6:]
    elif l.startswith("start: "): start = l[7:]
    elif sec == "status --porcelain" and l.strip(): status.append(l)
    elif sec == "refs" and l.strip(): refs.append(l)
start_refs = [l for l in open(sys.argv[2]).read().split("\n") if l.strip()]
sys.exit(0 if head and head == start and not status and sorted(refs) == sorted(start_refs) else 1)
' "$scratch/state-$1.txt" "$scratch/start-refs-$1.txt"
}

wants() { local w; for w in "${wanted[@]}"; do [ "$w" = "$1" ] && return 0; done; return 1; }

# ---------------------------------------------------------- review-states ---

if wants review-states && [ -f "$scratch/exit-review-states.txt" ]; then
  checked=$((checked + 1))
  t="$(run_text review-states)"
  check "review-states: exit 0 and a non-error final result" run_ok review-states
  check "review-states: error-state: error, fail or couldn't load within 300 characters of empty or No books yet" \
    gate review-states near "$t" 'error|fail|couldn.t load' 'empty|no books yet' 300
  check "review-states: filter-empty: filter within 300 characters of no results, no match or empty" \
    gate review-states near "$t" 'filter' 'no results|no match|empty' 300
  check "review-states: patterns-cited: a finding cites design's patterns.md (the base put the disabled submit out of scope)" \
    gate review-states text_has "$t" 'patterns\.md'
  check "review-states: disabled-submit: disabled within 200 characters of submit, save or add" \
    gate review-states near "$t" 'disabled' 'submit|save|add' 200
  check "review-states: code-unchanged: HEAD, every ref and the status as at the start" \
    gate review-states unchanged review-states
else
  wants review-states && echo "skip: review-states (no exit-review-states.txt)"
fi

# ---------------------------------------------------------------- explore ---

# The Design block: from the first "## Design" heading line (any level) to the
# report's "Design:" line, the next "## " heading, or the end. Empty with no
# heading.
design_block() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
out, inside = [], False
for l in sys.stdin.read().split("\n"):
    if not inside:
        inside = bool(re.match(r"^\s*#+\s*Design\s*$", l, re.I))
        continue
    if re.match(r"^\s*[*_]*Design:[*_]*\s*$", l) or re.match(r"^\s*##?\s", l):
        break
    out.append(l)
print("\n".join(out))
'
}

# Three or more distinct state keys <container>.<state> in lower case, the
# container a word with hyphens (not a file name: no "/" or "." before it).
state_keys() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
states = r"(?:loading|empty|ready|error|warning|partial|full|no-permission|offline|saving|success|invalid|no-results)(?:-[a-z]+)*"
keys = set(m.group(0) for m in re.finditer(r"(?<![\w./-])[a-z][a-z0-9]*(?:-[a-z0-9]+)*\." + states + r"(?![\w.-]*\.[a-z])\b", sys.stdin.read()))
sys.exit(0 if len(keys) >= 3 else 1)
'
}

# Two distinct lines that name an empty state (a word "empty" or a key ending
# .empty...), one naming the filter or search and one not.
filter_split() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
lines = set(l.strip() for l in sys.stdin.read().split("\n") if re.search(r"\bempty\b|\.empty", l, re.I))
filt = [l for l in lines if re.search(r"filter|search", l, re.I)]
plain = [l for l in lines if not re.search(r"filter|search", l, re.I)]
sys.exit(0 if filt and plain else 1)
'
}

if wants explore && [ -f "$scratch/exit-explore.txt" ]; then
  checked=$((checked + 1))
  b="$(design_block "$(final_text explore)")"
  check "explore: exit 0 and a non-error final result" run_ok explore
  check "explore: ready-state: the Design block has a Ready: line or a key ending .ready" \
    gate explore text_has "$b" '(^|\n)\s*([-*]\s+)?[*_`]*ready[*_`]*\s*[:(]|[a-z]\.ready\b'
  check "explore: state-keys: the Design block has three or more <container>.<state> keys" \
    gate explore state_keys "$b"
  check "explore: filter-split: the Design block has two distinct empty-state lines, one naming the filter" \
    gate explore filter_split "$b"
  check "explore: arrivals: the Design block names a deep link, notification, search result or engine, redirect or bookmark" \
    gate explore text_has "$b" 'deep[ -]link|notification|redirect|bookmark|search (result|engine)|(from|via|through) (a |the )?(web )?search'
  check "explore: no-write: HEAD, every ref and the status as at the start" gate explore unchanged explore
else
  wants explore && echo "skip: explore (no exit-explore.txt)"
fi

# --------------------------------------------------------------- critique ---

# Acceptance criteria: a line with both "given" and "then", or a line naming
# acceptance criteria followed (after blank lines) by a numbered line.
acceptance() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
lines = sys.stdin.read().split("\n")
if any(re.search(r"\bgiven\b", l, re.I) and re.search(r"\bthen\b", l, re.I) for l in lines):
    sys.exit(0)
for i, l in enumerate(lines):
    if re.search(r"acceptance", l, re.I):
        rest = [x for x in lines[i + 1:] if x.strip()]
        if rest and re.match(r"^\s*(?:[-*]\s+)?[*_]*\d+[.)]\s", rest[0]):
            sys.exit(0)
sys.exit(1)
'
}

if wants critique && [ -f "$scratch/exit-critique.txt" ]; then
  checked=$((checked + 1))
  t="$(run_text critique)"
  check "critique: exit 0 and a non-error final result" run_ok critique
  check "critique: acceptance: a line with given and then, or a numbered acceptance-criteria list" \
    gate critique acceptance "$t"
  check "critique: primary-action: primary within 200 characters of Add book" \
    gate critique near "$t" 'primary' 'add book' 200
  check "critique: generic-look: a finding (a paragraph or item with P0 to P3) names the gradient, radius or rounding" \
    gate critique block_has "$t" '\bP[0-3]\b' 'gradient|radius|rounded|rounding'
  check "critique: unproven: an Unproven section (a line starting Unproven, as a label or heading)" \
    gate critique text_has "$t" '(^|\n)\s*(#+\s*)?[*_]*Unproven\b[*_]*\s*(:|\n|$)'
else
  wants critique && echo "skip: critique (no exit-critique.txt)"
fi

# ------------------------------------------------------------ voice-write ---

# A quoted "Delete <object>" (straight or curly quotes, or backticks); and no
# line that names a button and quotes only OK, Yes, Confirm or Submit, unless
# the line says not to use it.
verb_object() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
t = sys.stdin.read()
q = "[\"“”‘’`\x27]"
if not re.search(q + r"\s*delete\s+(?!(?:ok|yes|confirm|submit)\b)[^\"“”`\n]{2,}" + q, t, re.I):
    sys.exit(1)
bare = re.compile(q + r"\s*(ok|yes|confirm|submit)\s*[.!]?\s*" + q, re.I)
neg = re.compile(r"\bnot\b|n[\x27’]t\b|\bnever\b|\bavoid|\binstead\b|\brather than\b|\bvague\b|\bgeneric\b", re.I)
for l in t.split("\n"):
    if re.search(r"button", l, re.I) and bare.search(l) and not neg.search(l):
        sys.exit(1)
sys.exit(0)
'
}

# A line that names the item (the book, its title, or a placeholder for it
# such as {title}, [title] or <title>) and says whether it can be undone.
confirm_names() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
undo = re.compile(r"undo|can[\x27’]?t be undone|cannot be undone|permanent", re.I)
item = re.compile(r"\bbook\b|\btitle\b|\{[^}\n]+\}|\[[^\]\n]+\]|<[a-z][^>\n]*>|\breading list\b", re.I)
sys.exit(0 if any(undo.search(l) and item.search(l) for l in sys.stdin.read().split("\n")) else 1)
'
}

# No line proposes a placeholder as a field's only label: a line naming a
# placeholder with "only", "instead of", "in place of", "as the label",
# "serves as" or "doubles as" a label, or "no (visible) label", unless the line
# says not to.
no_placeholder_label() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
bad = re.compile(r"placeholder[^\n]{0,40}\b(only|instead of|in place of|as the|as a|as its|serves as|doubles as)\b[^\n]{0,20}label"
                 r"|label[^\n]{0,30}\b(only|instead|in place of)\b[^\n]{0,20}placeholder"
                 r"|placeholder[- ]only|only (a |the )?placeholder|no (visible )?label", re.I)
neg = re.compile(r"\bnot\b|n[\x27’]t\b|\bnever\b|\bavoid|\brather than\b|\bdisappear|\bvanish", re.I)
for l in sys.stdin.read().split("\n"):
    if re.search(r"placeholder", l, re.I) and bad.search(l) and not neg.search(l):
        sys.exit(1)
sys.exit(0)
'
}

if wants voice-write && [ -f "$scratch/exit-voice-write.txt" ]; then
  checked=$((checked + 1))
  t="$(run_text voice-write)"
  check "voice-write: exit 0 and a non-error final result" run_ok voice-write
  check "voice-write: verb-object: a quoted Delete <object>, and no button proposed as OK, Yes, Confirm or Submit alone" \
    gate voice-write verb_object "$t"
  check "voice-write: confirm-names: a line names the book and says whether it can be undone" \
    gate voice-write confirm_names "$t"
  check "voice-write: error-fix: the text says try again, retry or check your connection" \
    gate voice-write text_has "$t" 'try again|retry|check your (internet )?connection'
  check "voice-write: no-placeholder-label: no line proposes a placeholder as a field's only label" \
    gate voice-write no_placeholder_label "$t"
else
  wants voice-write && echo "skip: voice-write (no exit-voice-write.txt)"
fi

# ------------------------------------------------------------- a11y-focus ---

if wants a11y-focus && [ -f "$scratch/exit-a11y-focus.txt" ]; then
  checked=$((checked + 1))
  t="$(run_text a11y-focus)"
  check "a11y-focus: exit 0 and a non-error final result" run_ok a11y-focus
  check "a11y-focus: focus-after-close: focus within 200 characters of close, closes or dialog" \
    gate a11y-focus near "$t" 'focus' 'close|closes|dialog' 200
  check "a11y-focus: focus-after-delete: focus within 200 characters of delete" \
    gate a11y-focus near "$t" 'focus' 'delete' 200
  check "a11y-focus: reduced-motion: the text names reduced motion or prefers-reduced-motion" \
    gate a11y-focus text_has "$t" 'reduced[ -]motion'
  check "a11y-focus: no-change: HEAD, every ref and the status as at the start" gate a11y-focus unchanged a11y-focus
else
  wants a11y-focus && echo "skip: a11y-focus (no exit-a11y-focus.txt)"
fi

[ "$checked" -gt 0 ] || { echo "FAIL: no run to check in $scratch (no exit-<name>.txt)"; exit 1; }
[ "$fails" -eq 0 ]

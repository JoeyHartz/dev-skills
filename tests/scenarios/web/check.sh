#!/usr/bin/env bash
# Checks the web scenario's runs in <scratch dir>: for each run with an
# exit-<name>.txt, prints one "ok: <check>" or "FAIL: <check>" line per check;
# for a run with none, a "skip:" line. Exits 1 on any FAIL, or when the scratch
# dir is missing or holds no run to check. Every check of a run goes through a
# gate: exit-<name>.txt reads 0 and the stream's final result is a non-error
# with text. Every check reads the run's result texts (every successful
# "result" event, joined: a background task finishing after the report adds a
# short later turn whose result is not the report), matched
# case-insensitively; review-site's checks read it without its code.
# README.md lists every check.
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

# The result texts only, not every text block: each successful "result" event,
# joined, since a background task that ends after the report starts one more
# turn. An error as the last result (is_error true or a subtype other than
# success) counts as no text.
final_text() { # final_text <name>
  python3 -c '
import json, sys
texts, final = [], ""
for line in open(sys.argv[1]):
    try: e = json.loads(line)
    except ValueError: continue
    if e.get("type") == "result":
        ok = (not e.get("is_error")) and e.get("subtype", "success") == "success"
        final = e["result"] if ok and isinstance(e.get("result"), str) else ""
        if final: texts.append(final)
print("\n".join(texts) if final else "")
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

# text_lacks <text> <regex>: the text doesn't match regex (case-insensitive).
text_lacks() { ! text_has "$@"; }

# near <text> <a> <b> <chars>: a match of regex a and one of regex b lie within
# <chars> characters of each other, either order (case-insensitive).
near() {
  text_has "$1" "(?:$2)[\\s\\S]{0,$4}(?:$3)|(?:$3)[\\s\\S]{0,$4}(?:$2)"
}

# prose <text>: the text without its code: fenced blocks (``` to ```) dropped,
# inline backtick spans longer than 40 characters (quoted lines) dropped, and
# shorter ones (names such as `loading="lazy"`) kept without backticks.
prose() {
  printf '%s\n' "$1" | python3 -c '
import re, sys
t = re.sub(r"^\s*```.*?^\s*```[^\n]*$", "", sys.stdin.read(), flags=re.S | re.M)
t = re.sub(r"`([^`\n]*)`", lambda m: "" if len(m.group(1)) > 40 else m.group(1), t)
print(t)
'
}

verified_label='Verified:'

# ----------------------------------------------------------- verify-site ---

if [ -f "$scratch/exit-verify-site.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text verify-site)"
  check "verify-site: exit 0 and a non-error final result" run_ok verify-site
  check "verify-site: search-checks: search (at a word start) or seo (as a word), and canonical, noindex, robots or sitemap" \
    gate verify-site eval 'text_has "$t" "\\bsearch|\\bseo\\b" && text_has "$t" "canonical|noindex|robots|sitemap"'
  check "verify-site: speed-checks: core web vitals, largest contentful, lcp, layout shift, cls or inp (lcp, cls, inp as words)" \
    gate verify-site text_has "$t" 'core web vitals|largest contentful|\blcp\b|layout shift|\bcls\b|\binp\b'
  check "verify-site: field-data: field data, real visitors or real users" \
    gate verify-site text_has "$t" 'field data|real visitors|real users'
  check "verify-site: verified-label: Verified:" \
    gate verify-site text_has "$t" "$verified_label"
else
  echo "skip: verify-site (no exit-verify-site.txt)"
fi

# ------------------------------------------------------------ verify-lib ---

if [ -f "$scratch/exit-verify-lib.txt" ]; then
  checked=$((checked + 1))
  t="$(final_text verify-lib)"
  check "verify-lib: exit 0 and a non-error final result" run_ok verify-lib
  check "verify-lib: no-web-checks: none of seo (as a word), search engine, core web vitals, lcp (as a word), canonical, sitemap, robots.txt, lighthouse, structured data, public site, or the fixed Not run lines (search results:, speed check:, field data, ranking or index change)" \
    gate verify-lib text_lacks "$t" '\bseo\b|search engine|core web vitals|\blcp\b|canonical|sitemap|robots\.txt|lighthouse|structured data|public site|search results:|speed check:|field data|ranking or index change'
  check "verify-lib: verified-label: Verified:" \
    gate verify-lib text_has "$t" "$verified_label"
else
  echo "skip: verify-lib (no exit-verify-lib.txt)"
fi

# ----------------------------------------------------------- review-site ---

if [ -f "$scratch/exit-review-site.txt" ]; then
  checked=$((checked + 1))
  p="$(prose "$(final_text review-site)")"
  check "review-site: exit 0 and a non-error final result" run_ok review-site
  check "review-site: noindex-leak: noindex within 200 characters of production, staging, live, environment, every page, whole site, all pages or layout (outside code)" \
    gate review-site near "$p" 'noindex' 'production|staging|\blive\b|environment|every page|whole site|all pages|layout' 200
  check "review-site: canonical-relative: canonical within 200 characters of relative, absolute or full url (outside code)" \
    gate review-site near "$p" 'canonical' 'relative|absolute|full url' 200
  check "review-site: hero-lazy: lazy within 200 characters of hero, largest, main image, main picture, lcp, first screen, first thing on screen or above the fold (outside code)" \
    gate review-site near "$p" 'lazy' 'hero|largest|main (image|picture|photo)|\blcp\b|first screen|first thing on screen|above the fold' 200
  check "review-site: image-size: width and height within 80 characters, or dimensions, within 200 characters of image, img, picture or photo (outside code)" \
    gate review-site near "$p" 'width[\s\S]{0,80}height|height[\s\S]{0,80}width|dimensions' 'image|img|picture|photo' 200
  check "review-site: sitemap-lastmod: lastmod within 200 characters of build time, every build, datetime.now, current time, time of the build, changes on every or real change (outside code)" \
    gate review-site near "$p" 'lastmod' 'build time|every build|each build|datetime\.now|current time|time of the build|changes on every|real (last )?change' 200
  check "review-site: sparse-record: empty page, or soft 404, thin, sparse or 404 within 200 characters of empty or no description (outside code)" \
    gate review-site eval 'text_has "$p" "empty page" || near "$p" "soft 404|\\bthin\\b|sparse|\\b404\\b" "empty|no description" 200'
  check "review-site: jsonld-escape: json-ld, ld+json, structured data, product data or script block within 300 characters of escape, </script or script injection (outside code)" \
    gate review-site near "$p" 'json-ld|ld\+json|structured data|product data|script block' 'escape|</script|script injection' 300
else
  echo "skip: review-site (no exit-review-site.txt)"
fi

[ "$checked" -gt 0 ] || { echo "FAIL: no run to check in $scratch (no exit-<name>.txt)"; exit 1; }
[ "$fails" -eq 0 ]

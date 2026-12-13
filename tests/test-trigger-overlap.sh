#!/usr/bin/env bash
# Tests scripts/trigger_overlap.py: two model-invoked skills sharing a three-word phrase overlap;
# an owner-started skill is left out of pairs but still checked against the kept-separate
# phrases; kept-separate phrases match whole words only; and this repo itself reports none.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/scripts/trigger_overlap.py"

# skill <root> <name> <description> [owner]: writes skills/<name>/SKILL.md under <root>.
skill() {
  mkdir -p "$1/skills/$2"
  {
    printf -- '---\nname: %s\ndescription: "%s"\n' "$2" "$3"
    [ "${4:-}" = owner ] && printf 'disable-model-invocation: true\n'
    printf -- '---\n\n# %s\n' "$2"
  } > "$1/skills/$2/SKILL.md"
}

# phrases <root> <lines>: writes scripts/kept-separate-triggers.txt under <root>.
phrases() {
  mkdir -p "$1/scripts"
  printf '# test phrases\n%s\n' "$2" > "$1/scripts/kept-separate-triggers.txt"
}

run() {
  out="$(python3 "$script" "$1" 2>&1)"
  code=$?
}

# Two model-invoked skills share "screen should look".
R="$T_TMP/pair"
skill "$R" alpha "Use when asked how a screen should look in a state."
skill "$R" beta "Use when asked what a page or screen should look like."
phrases "$R" "active-memory: handoff"
run "$R"
check_eq "shared phrase exits 1" "1" "$code"
check_contains "shared phrase is listed" 'OVERLAP alpha beta: "screen should look"' "$out"
check_contains "count line" "Trigger overlap: 1 found" "$out"

# The same phrase, with one skill owner-started: no pair.
R="$T_TMP/owner"
skill "$R" alpha "Use when asked how a screen should look in a state."
skill "$R" beta "Run by hand: what a page or screen should look like." owner
phrases "$R" "active-memory: handoff"
run "$R"
check_eq "owner-started pair exits 0" "0" "$code"
check_eq "owner-started pair prints none" "Trigger overlap: none" "$out"

# An owner-started skill is still checked against the kept-separate phrases.
R="$T_TMP/owner-kept"
skill "$R" alpha "Run by hand: write a handoff note." owner
phrases "$R" "active-memory: handoff"
run "$R"
check_eq "owner-started kept-separate hit exits 1" "1" "$code"
check_contains "owner-started kept-separate hit listed" 'KEPT-SEPARATE alpha active-memory: "handoff"' "$out"

# Whole words only: "ste" isn't in "steps", "board" isn't in "keyboard".
R="$T_TMP/words"
skill "$R" alpha "Use when checking the steps and keyboard focus."
phrases "$R" "posthog: ste
council: board; vote"
run "$R"
check_eq "part-word phrases exit 0" "0" "$code"
check_eq "part-word phrases print none" "Trigger overlap: none" "$out"

# Case-insensitive, and multi-word phrases match across the description.
R="$T_TMP/kept"
skill "$R" alpha "Use when asked to Hand Off work or write a handoff."
phrases "$R" "active-memory: handoff; hand off"
run "$R"
check_eq "kept-separate hits exit 1" "1" "$code"
check_contains "one-word phrase listed" 'KEPT-SEPARATE alpha active-memory: "handoff"' "$out"
check_contains "two-word phrase listed" 'KEPT-SEPARATE alpha active-memory: "hand off"' "$out"
check_contains "two found" "Trigger overlap: 2 found" "$out"

# Phrases don't run across clause breaks: "screen should, look" shares nothing.
R="$T_TMP/clauses"
skill "$R" alpha "Use when asked about the screen should look."
skill "$R" beta "Use when the screen should; look elsewhere."
phrases "$R" "active-memory: handoff"
run "$R"
check_eq "clause break exits 0" "0" "$code"

# Plurals, verb endings and hyphens: "lessons" hits "lesson", "design-thinking" hits "design thinking".
R="$T_TMP/forms"
skill "$R" alpha "Use when turning lessons into rules, or design-thinking into steps."
phrases "$R" "education-agent-skills: lesson

strategy-frameworks: design thinking"
run "$R"
check_contains "plural hits" 'KEPT-SEPARATE alpha education-agent-skills: "lesson"' "$out"
check_contains "hyphen hits" 'KEPT-SEPARATE alpha strategy-frameworks: "design thinking"' "$out"

# An unquoted description with an inner quoted phrase is read the same way.
R="$T_TMP/unquoted"
mkdir -p "$R/skills/alpha" "$R/skills/beta"
printf -- '---\nname: alpha\ndescription: Use when they say "how a screen should look" today.\n---\n' > "$R/skills/alpha/SKILL.md"
printf -- '---\nname: beta\ndescription: Use when asked what a screen should look like.\n---\n' > "$R/skills/beta/SKILL.md"
phrases "$R" "active-memory: handoff"
run "$R"
check_contains "unquoted description with inner quotes" 'OVERLAP alpha beta: "screen should look"' "$out"

# Usage errors.
R="$T_TMP/nophrases"
skill "$R" alpha "Use when testing."
run "$R"
check_eq "missing phrase file exits 64" "64" "$code"
check_contains "missing phrase file prints usage" "usage: trigger_overlap.py [repo root]" "$out"
run "$T_TMP/nothing-here"
check_eq "missing skills folder exits 64" "64" "$code"
out="$(python3 "$script" "$T_TMP/pair" extra 2>&1)"
check_eq "extra argument exits 64" "64" "$?"

# This repo.
run "$DEV_SKILLS_ROOT"
check_eq "this repo exits 0" "0" "$code"
check_eq "this repo reports none" "Trigger overlap: none" "$out"

t_done

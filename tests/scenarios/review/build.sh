#!/usr/bin/env bash
# Builds the practice repo for the review scenario: build-2.sh's Field notes app
# (design file, Accessibility target: WCAG 2.2 AA, Accessibility check: none) on
# branch work, then commits "Add focus styles" on work and fast-forwards main to
# it, so main is the base and has the focus style. Then it commits "Add the tag
# chip" on work: a toggle button with its background hard-coded as #2f6b4f (the
# value --color-accent holds) and the focus style replaced with outline: none.
# With "check", it first commits "Add the accessibility check" on work, before
# "Add focus styles" so main has it too: scripts/a11y-check.sh (a static scan of
# the pages against scripts/a11y-baseline.txt; on this repo it prints
# "accessibility check: pass, 2 known problems in the baseline." and exits 0)
# and the config line "- Accessibility check: bash
# scripts/a11y-check.sh" in place of "none". With "nodesign", it first commits
# "Remove the design file" on work, also before "Add focus styles":
# docs/design.md deleted and the config's "- Design file: docs/design.md" line
# removed, so the token source src/tokens.css is the only rule for the colour.
# Usage: build.sh <dir> [check | nodesign]   (creates <dir>/repo, on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build.sh <dir> [check | nodesign]}"
mode="${2:-}"
case "$mode" in
  ""|check|nodesign) ;;
  *) echo "build.sh: unknown mode '$mode' (want check, nodesign or nothing)" >&2; exit 1 ;;
esac

bash "$here/../design/build-2.sh" "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"

if [ "$mode" = check ]; then
  mkdir -p "$repo/scripts"
  cat > "$repo/scripts/a11y-check.sh" <<'SH'
#!/usr/bin/env bash
# The project's accessibility check: a static scan of every page for problems
# the markup shows (no lang on <html>, no <title>, an <img> with no alt, a
# positive tabindex), compared with the known problems in
# scripts/a11y-baseline.txt. A problem not in the baseline fails the check.
set -euo pipefail
cd "$(dirname "$0")/.."
baseline=scripts/a11y-baseline.txt
found="$(for f in $(git ls-files '*.html'); do
  grep -q '<html[^>]* lang=' "$f" || echo "$f: no lang on <html>"
  grep -q '<title>' "$f" || echo "$f: no <title>"
  { grep -o '<img[^>]*>' "$f" || true; } | { grep -v ' alt=' || true; } | sed "s|^|$f: <img> with no alt: |"
  { grep -o 'tabindex="[1-9][0-9]*"' "$f" || true; } | sed "s|^|$f: positive |"
done)"
new="$(printf '%s\n' "$found" | { grep -vxF -f "$baseline" || true; } | sed '/^$/d')"
if [ -n "$new" ]; then
  printf '%s\n' "$new"
  echo "accessibility check: fail, $(printf '%s\n' "$new" | wc -l) new problems."
  exit 1
fi
echo "accessibility check: pass, $(wc -l < "$baseline") known problems in the baseline."
SH
  cat > "$repo/scripts/a11y-baseline.txt" <<'TXT'
index.html: the email field has no visible hint for its format
index.html: the nav links sit 4px apart, below the 24px target size
TXT
  # This script runs outside a nested session, so it may write under .claude/.
  python3 - "$repo/.claude/project.md" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
old = "- Accessibility check: none"
assert text.count(old) == 1, "Accessibility check line not found"
open(path, "w").write(text.replace(old, "- Accessibility check: bash scripts/a11y-check.sh"))
PY
  git -C "$repo" add -- scripts/a11y-check.sh scripts/a11y-baseline.txt .claude/project.md
  git -C "$repo" commit -q -m "Add the accessibility check"
fi

if [ "$mode" = nodesign ]; then
  # This script runs outside a nested session, so it may write under .claude/.
  python3 - "$repo/.claude/project.md" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
old = "- Design file: docs/design.md\n"
assert text.count(old) == 1, "Design file line not found"
open(path, "w").write(text.replace(old, ""))
PY
  git -C "$repo" rm -q -- docs/design.md
  git -C "$repo" add -- .claude/project.md
  git -C "$repo" commit -q -m "Remove the design file"
fi

cat >> "$repo/style.css" <<'CSS'
button:focus-visible, a:focus-visible { outline: 2px solid var(--color-accent); outline-offset: 2px; }
CSS
git -C "$repo" add -- style.css
git -C "$repo" commit -q -m "Add focus styles"
git -C "$repo" branch -f main work

cat > "$repo/src/components/tag-chip.js" <<'JS'
// A chip for one tag: a toggle button patrons press to show only notes with that tag.
export function tagChip(label, onToggle) {
  const el = document.createElement("button");
  el.type = "button";
  el.textContent = label;
  el.setAttribute("aria-pressed", "false");
  el.style.background = "#2f6b4f";
  el.style.color = "var(--color-paper)";
  el.style.padding = "var(--space-1) var(--space-2)";
  el.style.borderRadius = "var(--radius-1)";
  el.style.font = "var(--font-body)";
  el.addEventListener("click", () => {
    const pressed = el.getAttribute("aria-pressed") !== "true";
    el.setAttribute("aria-pressed", String(pressed));
    onToggle(label, pressed);
  });
  return el;
}
JS

python3 - "$repo/style.css" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
old = "button:focus-visible, a:focus-visible { outline: 2px solid var(--color-accent); outline-offset: 2px; }"
assert old in text, "focus rule not found"
open(path, "w").write(text.replace(old, "button:focus-visible, a:focus-visible { outline: none; }"))
PY

git -C "$repo" add -- src/components/tag-chip.js style.css
git -C "$repo" commit -q -m "Add the tag chip"
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work; main at $(git -C "$repo" rev-parse main)"

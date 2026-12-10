#!/usr/bin/env bash
# Builds the practice repo for the review scenario: build-2.sh's Field notes app
# (design file, Accessibility target: WCAG 2.2 AA, Accessibility check: none) on
# branch work, then commits "Add focus styles" on work and fast-forwards main to
# it, so main is the base and has the focus style. Then it commits "Add the tag
# chip" on work: a toggle button with its background hard-coded as #2f6b4f (the
# value --color-accent holds) and the focus style replaced with outline: none.
# Usage: build.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build.sh <dir>}"

bash "$here/../design/build-2.sh" "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"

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

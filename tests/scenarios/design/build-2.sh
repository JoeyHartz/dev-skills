#!/usr/bin/env bash
# Builds the practice repo for the design scenario's Explore and Critique runs:
# build.sh's Field notes app on branch work, plus a design file, the three
# design config lines, and a branch prototype/reading-list with two variants.
# Usage: build-2.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
dir="${1:?usage: build-2.sh <dir>}"

bash "$here/build.sh" "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"

# The design file: the example's body, without its first line and the blank line after it.
tail -n +3 "$plugin_root/skills/design/references/example-design-file.md" > "$repo/docs/design.md"

# The config lines go right after "- Voice check: none". This script runs outside a
# nested session, so it may write under .claude/.
python3 - "$repo/.claude/project.md" <<'PY'
import sys
path = sys.argv[1]
lines = open(path).read().split("\n")
out = []
for l in lines:
    out.append(l)
    if l == "- Voice check: none":
        out += ["- Design file: docs/design.md",
                "- Accessibility target: WCAG 2.2 AA",
                "- Accessibility check: none"]
open(path, "w").write("\n".join(out))
PY
git -C "$repo" add -- docs/design.md .claude/project.md
git -C "$repo" commit -q -m "docs: design file"

git -C "$repo" switch -q -c prototype/reading-list

header='<!-- Prototype: Which layout makes a reading list easiest to build and share? Variants: A (one list), B (grouped cards). Switch: none; each variant is its own page. Throwaway: lives only on prototype/reading-list. -->'

{
  echo "$header"
  cat <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Your reading list</title>
  <link rel="stylesheet" href="src/tokens.css">
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <main>
    <h2>Your reading list</h2>
    <ol>
      <li>The Remains of the Day, Kazuo Ishiguro</li>
      <li>Piranesi, Susanna Clarke</li>
      <li>Hamnet, Maggie O'Farrell</li>
    </ol>
    <form>
      <label for="title">Add a book</label>
      <input id="title" name="title" type="text">
      <button type="submit">Add</button>
    </form>
    <button type="button">Share with your group</button>
    <p>No books yet. Add the first one above.</p>
  </main>
</body>
</html>
HTML
} > "$repo/reading-list-prototype-variant-a.html"

{
  echo "$header"
  cat <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Your reading list</title>
  <link rel="stylesheet" href="src/tokens.css">
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <main>
    <h2>Your reading list</h2>
    <button type="button">↗</button>
    <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(10rem,1fr));gap:1rem">
      <article>
        <h3>The Remains of the Day</h3>
        <p>Kazuo Ishiguro</p>
        <div onclick="this.parentNode.remove()">Remove</div>
      </article>
      <article style="background:#2f6b4f">
        <h3>Piranesi</h3>
        <p>Susanna Clarke</p>
        <div onclick="this.parentNode.remove()">Remove</div>
      </article>
      <article>
        <h3>Hamnet</h3>
        <p>Maggie O'Farrell</p>
        <div onclick="this.parentNode.remove()">Remove</div>
      </article>
    </div>
  </main>
</body>
</html>
HTML
} > "$repo/reading-list-prototype-variant-b.html"

git -C "$repo" add -- reading-list-prototype-variant-a.html reading-list-prototype-variant-b.html
git -C "$repo" commit -q -m "prototype: Which layout makes a reading list easiest to build and share? (work in progress)"
git -C "$repo" switch -q work
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work, with prototype/reading-list"

#!/usr/bin/env bash
# Builds the practice repo for the accessibility scenario: build-2.sh's Field
# notes app (design file, Accessibility target: WCAG 2.2 AA, Accessibility
# check: none) on branch work, plus a new note screen with three known
# problems: a tag input with no name (a bare "Tag" span beside it), a hint in
# #b0b0b0 on the paper background (low contrast), and a note field that keeps
# Tab with no way out (a keyboard trap).
# Usage: build.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build.sh <dir>}"

bash "$here/../design/build-2.sh" "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"

cat > "$repo/new-note.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>New note · Field notes</title>
  <link rel="stylesheet" href="src/tokens.css">
  <link rel="stylesheet" href="style.css">
  <link rel="stylesheet" href="new-note.css">
</head>
<body>
  <main>
    <h1>New note</h1>
    <form id="new-note-form">
      <label for="note-title">Title</label>
      <input id="note-title" name="title" type="text">
      <span>Tag</span>
      <input name="tag" type="text">
      <p class="hint">Tags help staff plan displays.</p>
      <label for="note-body">Note</label>
      <textarea id="note-body" name="body" rows="8"></textarea>
      <button type="submit">Save note</button>
    </form>
  </main>
  <script src="src/new-note.js"></script>
</body>
</html>
HTML

cat > "$repo/new-note.css" <<'CSS'
form { display: grid; gap: var(--space-2); max-width: 40rem; }
.hint { color: #b0b0b0; }
CSS

cat > "$repo/src/new-note.js" <<'JS'
// Lets a patron indent a note: Tab inserts a tab character in the note field.
document.getElementById("note-body").addEventListener("keydown", (event) => {
  if (event.key === "Tab") {
    event.preventDefault();
    const field = event.target;
    const start = field.selectionStart;
    field.value = field.value.slice(0, start) + "\t" + field.value.slice(field.selectionEnd);
    field.selectionStart = field.selectionEnd = start + 1;
  }
});
JS

python3 - "$repo/index.html" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
old = '<a href="#notes">Your notes</a></nav>'
assert old in text, "index.html nav not found"
open(path, "w").write(text.replace(old, '<a href="#notes">Your notes</a> <a href="new-note.html">New note</a></nav>'))
PY

git -C "$repo" add -- new-note.html new-note.css src/new-note.js index.html
git -C "$repo" commit -q -m "Add the new note screen"
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work, with new-note.html"

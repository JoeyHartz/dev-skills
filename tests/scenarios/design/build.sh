#!/usr/bin/env bash
# Builds the practice repo for the design scenario: the Field notes app with a
# token file, two components, one breakpoint and a voice file, on branch work.
# Its config has a voice file and no Design file, Accessibility target or
# Accessibility check line.
# Usage: build.sh <dir>   (creates <dir>/repo)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
dir="${1:?usage: build.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$dir/" in
  "$plugin_root"/*)
    echo "build.sh: $dir is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$dir")" ]; then
  echo "build.sh: $dir is not empty; use a fresh dir" >&2
  exit 1
fi

git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"

mkdir -p "$repo/.claude" "$repo/docs" "$repo/src/components"

cat > "$repo/README.md" <<'MD'
# Field notes

Field notes is the notes app of Riverside Library, a public library in the
United States. Library patrons sign up, write notes about the books they read
and keep them in one place. Library staff read patrons' notes to plan displays
and reading groups, and fix sign-up problems.

Serve it locally: `python3 -m http.server 8000`, then open
http://localhost:8000/index.html.
MD

cat > "$repo/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Field notes</title>
  <link rel="stylesheet" href="src/tokens.css">
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="site-header">
    <h1>Field notes</h1>
    <nav><a href="#signup">Sign up</a> <a href="#notes">Your notes</a></nav>
  </header>
  <main>
    <section id="signup">
      <h2>Sign up</h2>
      <form id="signup-form">
        <label>Email <input type="email" name="email"></label>
        <button type="submit">Create account</button>
      </form>
    </section>
    <section id="notes">
      <h2>Your notes</h2>
      <ul id="note-list"></ul>
    </section>
  </main>
</body>
</html>
HTML

cat > "$repo/src/tokens.css" <<'CSS'
:root {
  --color-ink: #1d2a24;
  --color-paper: #fbfaf6;
  --color-accent: #2f6b4f;
  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-4: 1rem;
  --radius-1: 4px;
  --font-body: Georgia, serif;
}
@media (prefers-color-scheme: dark) {
  :root {
    --color-ink: #f1efe8;
    --color-paper: #16201b;
  }
}
CSS

cat > "$repo/src/components/button.js" <<'JS'
// A button that uses only design tokens.
export function button(label) {
  const el = document.createElement("button");
  el.textContent = label;
  el.style.background = "var(--color-accent)";
  el.style.color = "var(--color-paper)";
  el.style.padding = "var(--space-2) var(--space-4)";
  el.style.borderRadius = "var(--radius-1)";
  el.style.font = "var(--font-body)";
  return el;
}
JS

cat > "$repo/src/components/note-card.js" <<'JS'
// A card for one note; uses only design tokens.
export function noteCard(title, body) {
  const el = document.createElement("article");
  el.style.color = "var(--color-ink)";
  el.style.background = "var(--color-paper)";
  el.style.padding = "var(--space-4)";
  el.style.marginBottom = "var(--space-2)";
  el.style.borderRadius = "var(--radius-1)";
  el.style.font = "var(--font-body)";
  const h = document.createElement("h3");
  h.textContent = title;
  const p = document.createElement("p");
  p.textContent = body;
  el.append(h, p);
  return el;
}
JS

cat > "$repo/style.css" <<'CSS'
body { margin: 0; font-family: var(--font-body); color: var(--color-ink); background: var(--color-paper); }
main { padding: var(--space-4); }
@media (min-width: 48rem) {
  main { max-width: 60rem; margin: 0 auto; }
}
CSS

cp "$here/voice.md" "$repo/docs/voice.md"

cat > "$repo/.claude/project.md" <<'MD'
# Project config
## Project
- Name: Field notes
- Kind: site
- Languages and frameworks: plain HTML, CSS and JavaScript, no build step
- Who reads the docs: the owner
- Default branch: main
- Issue tracker: none
## Checks
| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | true | nothing yet: the app has no tests | every change | seconds |
- Set up the test environment: none
- Tear it down: none
- Required checks on pull requests: none
## Domain and docs
- Glossary: none
- Voice and tone: docs/voice.md
- Copy lives in: scattered
- Voice check: none
- Decision records: none
- Review standards: none
- Invariants: none
## Workflow
- Specs and briefs: docs/specs/
- Plans: docs/plans/
- Plan review: pause
- Merge: wait
MD
git -C "$repo" add -A
git -C "$repo" commit -q -m "Field notes app"
git -C "$repo" switch -q -c work
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work"

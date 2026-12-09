#!/usr/bin/env bash
# Builds the practice repo for the design scenario's System run 5: Shift board,
# a food bank's volunteer shift app that hard-codes its colours and spacing, with
# no token file, no design file and no voice file, on branch work.
# Its config has no Design file, Accessibility target or Accessibility check line.
# Usage: build-3.sh <dir>   (creates <dir>/repo)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
dir="${1:?usage: build-3.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$dir/" in
  "$plugin_root"/*)
    echo "build-3.sh: $dir is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$dir")" ]; then
  echo "build-3.sh: $dir is not empty; use a fresh dir" >&2
  exit 1
fi

git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"

mkdir -p "$repo/.claude" "$repo/src/components"

cat > "$repo/README.md" <<'MD'
# Shift board

Shift board is the volunteer shift app of a fictional community food bank.
Volunteers sign up for shifts; coordinators fill gaps.

Serve it locally: `python3 -m http.server 8000`, then open
http://localhost:8000/index.html.
MD

cat > "$repo/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Shift board</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="site-header"
    style="background:#1f3a5f">
    <h1>Shift board</h1>
  </header>
  <main>
    <section id="shifts">
      <h2>Open shifts</h2>
      <ul id="shift-list"></ul>
    </section>
    <section id="signup"
      style="padding:24px">
      <h2>Sign up for a shift</h2>
      <form id="signup-form">
        <label>Name <input type="text" name="name"></label>
        <label>Shift <select name="shift"></select></label>
        <button type="submit" class="btn">Sign up</button>
      </form>
    </section>
  </main>
  <script type="module" src="src/components/shift-card.js"></script>
</body>
</html>
HTML

cat > "$repo/style.css" <<'CSS'
body {
  margin: 0;
  color: #1f3a5f;
  background: #ffffff;
  font-size: 16px;
}
a {
  color: #1F3A5F;
}
h2 {
  color: #1f3b5f;
}
main {
  padding: 16px;
}
section {
  margin-bottom: 0;
}
.btn {
  background: #1f3a5f;
  color: #fff;
  margin: 0;
  border-radius: 0;
}
.card {
  background: #fefefe;
  border-color: #e0e0e0;
  margin-bottom: 8px;
}
.gap {
  border-left-color: #c0392b;
  padding-left: 0.5rem;
}
.error {
  color: #c0392b;
  margin-top: 1rem;
}
input {
  padding: 7px;
}
hr {
  border-color: #e0e0e0;
}
.shift {
  border-color: rgb(31, 58, 95);
  font-size: 15px;
}
CSS

cat > "$repo/src/components/shift-card.js" <<'JS'
// A card for one shift; hard-codes its colours and spacing.
export function shiftCard(title, when) {
  const el = document.createElement("article");
  el.style.background = "#ffffff";
  el.style.padding = "24px";
  el.style.marginBottom = "8px";
  el.style.fontSize = "16px";
  const h = document.createElement("h3");
  h.textContent = title;
  const p = document.createElement("p");
  p.textContent = when;
  el.append(h, p);
  return el;
}
JS

cat > "$repo/.claude/project.md" <<'MD'
# Project config
## Project
- Name: Shift board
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
- Voice and tone: none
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
git -C "$repo" commit -q -m "Shift board app"
git -C "$repo" switch -q -c work
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work"

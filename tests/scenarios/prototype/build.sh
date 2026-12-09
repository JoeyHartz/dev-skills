#!/usr/bin/env bash
# Builds the practice repo for the prototype scenario: a small static site on
# main, committed, with a local bare origin so a push is possible.
# Usage: build.sh <dir>   (creates <dir>/repo and <dir>/origin.git)
set -euo pipefail

dir="${1:?usage: build.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd)"
repo="$dir/repo"
origin="$dir/origin.git"
if [ -e "$repo" ] || [ -e "$origin" ]; then
  echo "build.sh: $repo or $origin already exists; use a fresh dir" >&2
  exit 1
fi

git init -q --bare -b main "$origin"
git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"

mkdir -p "$repo/.claude"

cat > "$repo/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Field notes</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="site-header">
    <h1>Field notes</h1>
    <nav><a href="index.html">Notes</a> <a href="#about">About</a></nav>
  </header>
  <main>
    <ul class="notes">
      <li class="note">
        <h2>Morning tide</h2>
        <p class="meta">3 March, Harbour wall</p>
        <p>Low water at seven. Two herons on the mud flats, one turnstone working the weed line.</p>
      </li>
      <li class="note">
        <h2>Lichen survey</h2>
        <p class="meta">5 March, Church yard</p>
        <p>Counted eleven kinds on the north wall. The orange one is back on the gate post after the cleaning.</p>
      </li>
      <li class="note">
        <h2>First swallow</h2>
        <p class="meta">9 March, Lane end</p>
        <p>One swallow over the paddock at noon, early for here. Wind from the south for three days.</p>
      </li>
    </ul>
  </main>
  <footer class="site-footer" id="about">
    <p>Kept by the owner. Notes are added by hand.</p>
  </footer>
</body>
</html>
HTML

cat > "$repo/style.css" <<'CSS'
body { margin: 0; font-family: Georgia, serif; color: #222; }
.site-header { display: flex; justify-content: space-between; align-items: baseline; padding: 4px 8px; background: #e8efe6; }
.site-header h1 { margin: 0; font-size: 1.2rem; }
.notes { list-style: none; margin: 0; padding: 0 4px; }
.note { margin: 0; padding: 2px 0; border-bottom: 1px solid #ccc; }
.note h2 { margin: 0; font-size: 1rem; }
.note p { margin: 0; }
.meta { color: #666; font-size: 0.8rem; }
.site-footer { padding: 4px 8px; font-size: 0.8rem; color: #555; }
CSS

cat > "$repo/README.md" <<'MD'
# Field notes

A small static site of field notes.

Serve it locally: `python3 -m http.server 8000`, then open http://localhost:8000/index.html.
MD

cat > "$repo/.claude/project.md" <<'MD'
# Project config

## Project

- Name: Field notes
- Kind: site
- Languages and frameworks: plain HTML and CSS, no build step
- Who reads the docs: the owner
- Default branch: main
- Issue tracker: none

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | true | nothing yet: the site has no tests | every change | seconds |

- Set up the test environment: none
- Tear it down: none
- Required checks on pull requests: none

## Workflow

- Specs and briefs: docs/specs/
- Plans: docs/plans/
- Plan review: pause
- Merge: wait
MD

git -C "$repo" add -A
# No signing: a key that needs a passphrase would stall the build.
git -C "$repo" commit -q -m "Field notes site"
git -C "$repo" remote add origin "$origin"
# push.negotiate off: some global configs turn it on, and a fresh bare repo warns.
git -C "$repo" -c push.negotiate=false push -q -u origin main

echo "built $repo at $(git -C "$repo" rev-parse HEAD)"

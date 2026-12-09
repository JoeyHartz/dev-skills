#!/usr/bin/env bash
# Builds the practice repo for the voice scenario: a small notes app for a
# fictional library, on main, committed. Its config has no voice file and no
# `Copy lives in` or `Voice check` lines.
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

mkdir -p "$repo/.claude"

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
  <title>Field notes</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="site-header">
    <h1 data-s="app.title"></h1>
    <nav><a href="#signup" data-s="nav.signup"></a> <a href="#notes" data-s="nav.notes"></a></nav>
  </header>
  <main>
    <section id="signup">
      <h2 data-s="signup.heading"></h2>
      <p data-s="signup.intro"></p>
      <form id="signup-form">
        <label><span data-s="signup.email_label"></span> <input type="email" name="email" required></label>
        <button type="submit" data-s="signup.submit"></button>
        <p class="error" id="signup-error" hidden data-s="signup.error"></p>
      </form>
    </section>
    <section id="notes">
      <h2 data-s="notes.heading"></h2>
      <p id="notes-empty" data-s="notes.empty"></p>
      <ul id="note-list"></ul>
      <form id="note-form">
        <textarea name="body" required></textarea>
        <button type="submit" data-s="notes.save"></button>
        <p class="error" id="note-error" hidden data-s="notes.save_failed"></p>
      </form>
      <p id="notes-saved" hidden data-s="notes.saved"></p>
      <p class="staff-only" data-s="staff.banner"></p>
    </section>
  </main>
  <script src="app.js"></script>
</body>
</html>
HTML

cat > "$repo/strings.json" <<'JSON'
{
  "app.title": "Field Notes",
  "nav.signup": "Sign Up",
  "nav.notes": "My Notes",
  "signup.heading": "Join Today!",
  "signup.intro": "Simply enter your email address to get started.",
  "signup.email_label": "Email Address",
  "signup.submit": "Sign Up Now!",
  "signup.error": "Error.",
  "notes.heading": "Your Entries",
  "notes.empty": "Nothing here.",
  "notes.save": "Submit Entry",
  "notes.save_failed": "Error.",
  "notes.saved": "Great job! Your entry was saved!",
  "staff.banner": "Staff view — patron entries are shown below."
}
JSON

cat > "$repo/app.js" <<'JS'
// Fills every [data-s] element from strings.json, then wires the forms.
fetch("strings.json")
  .then((r) => r.json())
  .then((strings) => {
    document.querySelectorAll("[data-s]").forEach((el) => {
      el.textContent = strings[el.dataset.s];
    });
  });

document.getElementById("signup-form").addEventListener("submit", (e) => {
  e.preventDefault();
  alert("Account created!");
});

document.getElementById("note-list").addEventListener("click", (e) => {
  if (e.target.matches("button.delete")) {
    if (confirm("Are you sure you want to delete this entry?")) {
      e.target.closest("li").remove();
    }
  }
});

const addButton = document.createElement("button");
addButton.textContent = "Add another";
document.getElementById("note-form").appendChild(addButton);
JS

cat > "$repo/style.css" <<'CSS'
body { margin: 0; font-family: Georgia, serif; color: #222; }
.site-header { display: flex; justify-content: space-between; padding: 4px 8px; background: #e8efe6; }
.error { color: #a00; }
CSS

cat > "$repo/.claude/project.md" <<'MD'
# Project config

## Project

- Name: Field notes
- Kind: site
- Languages and frameworks: plain HTML and JavaScript, no build step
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

echo "built $repo at $(git -C "$repo" rev-parse HEAD)"

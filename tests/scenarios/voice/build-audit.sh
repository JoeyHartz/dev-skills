#!/usr/bin/env bash
# Builds a practice repo for the voice Audit scenario: the Field notes app with
# all copy in strings.json, a voice file, and a config that names both. On
# main, committed.
#   big:   30 strings, 25 break a rule (13 on sign-up, 12 on notes)
#   small: 30 strings, 5 break a rule (all notes.*)
# Usage: build-audit.sh <dir> <big|small>   (creates <dir>/repo)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
dir="${1:?usage: build-audit.sh <dir> <big|small>}"
size="${2:?usage: build-audit.sh <dir> <big|small>}"
case "$size" in
  big|small) ;;
  *) echo "build-audit.sh: size must be big or small, not $size" >&2; exit 1 ;;
esac
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$dir/" in
  "$plugin_root"/*)
    echo "build-audit.sh: $dir is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$dir")" ]; then
  echo "build-audit.sh: $dir is not empty; use a fresh dir" >&2
  exit 1
fi

git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"

mkdir -p "$repo/.claude" "$repo/docs"
cp "$here/voice.md" "$repo/docs/voice.md"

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
    <nav><a href="#signup" data-s="signup.heading"></a> <a href="#notes" data-s="notes.heading"></a></nav>
  </header>
  <main>
    <section id="signup">
      <h2 data-s="signup.heading"></h2>
      <p data-s="signup.intro"></p>
      <form id="signup-form">
        <label><span data-s="signup.email_label"></span> <input type="email" name="email" required></label>
        <small data-s="signup.email_hint"></small>
        <label><span data-s="signup.card_label"></span> <input type="text" name="card" required></label>
        <small data-s="signup.card_hint"></small>
        <button type="submit" data-s="signup.submit"></button>
        <button type="button" data-s="signup.cancel"></button>
        <p class="error" id="signup-error" hidden data-s="signup.error"></p>
        <p class="error" id="signup-error-email" hidden data-s="signup.error_email"></p>
        <p class="error" id="signup-error-card" hidden data-s="signup.error_card"></p>
        <p id="signup-success" hidden data-s="signup.success"></p>
      </form>
      <p data-s="signup.hours"></p>
      <p data-s="signup.help"></p>
      <p data-s="signup.privacy"></p>
    </section>
    <section id="notes">
      <h2 data-s="notes.heading"></h2>
      <p id="notes-empty" data-s="notes.empty"></p>
      <p id="notes-count" data-s="notes.count"></p>
      <label><span data-s="notes.search_label"></span> <input type="search" name="q"></label>
      <ul id="note-list"></ul>
      <form id="note-form">
        <p data-s="notes.placeholder"></p>
        <textarea name="body" required></textarea>
        <button type="submit" data-s="notes.save"></button>
        <button type="button" class="delete" data-s="notes.delete"></button>
        <p id="notes-delete-confirm" hidden data-s="notes.delete_confirm"></p>
        <p class="error" id="note-error" hidden data-s="notes.save_failed"></p>
      </form>
      <p id="notes-saved" hidden data-s="notes.saved"></p>
      <div class="staff-only">
        <p data-s="notes.staff_banner"></p>
        <button type="button" data-s="notes.staff_filter"></button>
        <button type="button" data-s="notes.staff_export"></button>
        <button type="button" data-s="notes.staff_flag"></button>
        <p data-s="notes.staff_reminder"></p>
      </div>
    </section>
  </main>
  <script src="app.js"></script>
</body>
</html>
HTML

# strings.json: key, text in big, text in small. Small differs only where a
# big string breaks a rule and small's copy is clean (25 differ in big; 5 break
# in small: notes.heading, notes.saved, notes.placeholder, notes.staff_banner,
# notes.staff_reminder).
python3 - "$repo/strings.json" "$size" <<'PY'
import json, sys
out, size = sys.argv[1], sys.argv[2]
rows = [
 ("signup.heading", "Join today!", "Join today"),
 ("signup.intro", "Simply enter your email address to get started.", "Enter your email address to get started."),
 ("signup.email_label", "Email Address", "Email address"),
 ("signup.email_hint", "We'll send your card number here.", None),
 ("signup.card_label", "Library Card Number", "Library card number"),
 ("signup.card_hint", "It's on the back of your card — 14 digits.", "It's on the back of your card. It has 14 digits."),
 ("signup.submit", "Sign Up Now!", "Sign up"),
 ("signup.error", "Something went wrong. Try again in a minute.", None),
 ("signup.error_email", "Enter an email address like name@example.com. It's easily fixed.", "Enter an email address like name@example.com."),
 ("signup.error_card", "Card numbers have 14 digits – check yours.", "Card numbers have 14 digits. Check yours."),
 ("signup.success", "Amazing! Your account is ready.", "Your account is ready."),
 ("signup.hours", "Staff can help Monday to Friday, 9:00 AM to 5:00 PM.", "Staff can help Monday to Friday, 9 a.m. to 5 p.m."),
 ("signup.help", "Stuck? Ask at the desk, it's just a quick step.", "Stuck? Ask at the desk."),
 ("signup.privacy", "Your notes stay private. Only you and library staff can read the notes in Field Notes.", "Your notes stay private. Only you and library staff can read the notes in Field notes."),
 ("signup.cancel", "Great job so far. Cancel to go back.", "Cancel and go back"),
 ("notes.heading", "Your Entries", None),
 ("notes.empty", "You have no notes yet. Write your first note below.", None),
 ("notes.save", "Save note", None),
 ("notes.save_failed", "Your note didn't save. Check your connection and try again.", None),
 ("notes.saved", "Great job! Your note is saved.", None),
 ("notes.delete", "Delete Entry", "Delete note"),
 ("notes.delete_confirm", "Delete this entry? You can't undo it.", "Delete this note? You can't undo it."),
 ("notes.placeholder", "Just type what you thought about the book.", None),
 ("notes.count", "You have {n} entries.", "You have {n} notes."),
 ("notes.search_label", "Search Your Notes", "Search your notes"),
 ("notes.staff_banner", "Staff view – patron notes appear below.", None),
 ("notes.staff_filter", "Filter notes easily by date.", "Filter notes by date."),
 ("notes.staff_export", "Export notes before 5:00 p.m.", "Export notes before 5 p.m."),
 ("notes.staff_flag", "Flag a note for the reading group — one click.", "Flag a note for the reading group in one click."),
 ("notes.staff_reminder", "Notes refresh at 6:00 AM daily.", None),
]
# None in the small column: the big text is kept in small too (it is clean,
# or it is one of the five that break).
data = {}
for key, big, small in rows:
    if size == "big":
        data[key] = big
    else:
        data[key] = small if small is not None else big
with open(out, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY

cat > "$repo/app.js" <<'JS'
// Fills every [data-s] element from strings.json, then wires the forms.
// All copy lives in strings.json.
let strings = {};
fetch("strings.json")
  .then((r) => r.json())
  .then((loaded) => {
    strings = loaded;
    document.querySelectorAll("[data-s]").forEach((el) => {
      el.textContent = strings[el.dataset.s];
    });
  });

document.getElementById("signup-form").addEventListener("submit", (e) => {
  e.preventDefault();
  document.getElementById("signup-success").hidden = false;
});

document.getElementById("note-form").addEventListener("click", (e) => {
  if (e.target.matches("button.delete")) {
    document.getElementById("notes-delete-confirm").hidden = false;
  }
});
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
- Voice and tone: docs/voice.md
- Copy lives in: strings.json, keyed by dotted names (screen.field)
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

echo "built $size $repo at $(git -C "$repo" rev-parse HEAD)"

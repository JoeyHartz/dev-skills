#!/usr/bin/env bash
# Builds a practice repo for one run of the frontend scenario: design's
# build-2.sh (the Field notes app on branch work, with docs/design.md and the
# three design config lines), then, on work, what the run needs:
#   review-states  a brief with a pre-phase Design section listing only Empty
#                  and Loading, and a branch reading-list (left checked out)
#                  whose reading list screen hides fetch errors as "No books
#                  yet", shows the same line for a filter with no match, keeps
#                  Add book's submit disabled with no reason, and asks
#                  confirm("Are you sure?") before a delete.
#   explore        nothing more.
#   critique       a built reading list screen with a generic look: the
#                  primary Add book button styled as the three secondary ones,
#                  an icon-only share button with no name, a purple-to-pink
#                  gradient header, every card at the largest radius with the
#                  same padding.
#   voice-write    no voice file: docs/voice.md and the config's Voice and
#                  tone line removed.
#   a11y-focus     a reading list screen whose Add book dialog leaves focus on
#                  <body> after Save, whose Delete removes the row and leaves
#                  focus nowhere, and whose dialog slides in with no
#                  reduced-motion rule.
# Usage: build.sh <dir> <review-states|explore|critique|voice-write|a11y-focus>
#   (creates <dir>/repo)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build.sh <dir> <run>}"
run="${2:?usage: build.sh <dir> <run>}"
case "$run" in review-states|explore|critique|voice-write|a11y-focus) ;;
  *) echo "build.sh: unknown run $run" >&2; exit 1 ;;
esac

bash "$here/../design/build-2.sh" "$dir" > /dev/null
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
[ "$(git -C "$repo" branch --show-current)" = work ] || { echo "build.sh: build-2.sh left $repo off branch work" >&2; exit 1; }

commit() { # commit <message> <path...>
  local m="$1"; shift
  git -C "$repo" add -- "$@"
  git -C "$repo" commit -q -m "$m"
}

case "$run" in

review-states)
  mkdir -p "$repo/docs/specs"
  cat > "$repo/docs/specs/reading-list.md" <<'MD'
# Reading list

- Status: approved

## Problem

Patrons keep the books they mean to read on paper or in text messages, and lose them. A reading list screen keeps them in Field notes.

## What we'll build

A page, `reading-list.html`, that loads the patron's books from `/api/books` and shows them in a table, with a filter box over the table, an Add book form under it (title and author, both required) and a Delete button on each row.

## Design

- Users and jobs:
  - Patrons: Functional: keep a list of books to read. Emotional: feel organized. Social: none.
- Flow:
  1. The patron opens Your reading list from the nav.
  2. They read the list, filter it, add a book or delete one.
- States:
  - Empty: "No books yet" with an Add book button.
  - Loading: a spinner.
- Components:
  - src/components/button.js: reused
- Prototype: none yet
- Critique rounds: none yet

## Out of scope

Sharing the list with a reading group.
MD
  commit "docs: reading list brief" docs/specs/reading-list.md

  git -C "$repo" switch -q -c reading-list
  mkdir -p "$repo/src"
  cat > "$repo/reading-list.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Your reading list · Field notes</title>
  <link rel="stylesheet" href="src/tokens.css">
  <link rel="stylesheet" href="style.css">
  <style>
    .overlay { position: fixed; inset: 0; display: grid; place-items: center; background: rgba(0, 0, 0, 0.4); }
    .overlay[hidden] { display: none; }
  </style>
</head>
<body>
  <div id="loading" class="overlay"><div class="spinner" aria-hidden="true"></div></div>
  <main>
    <h1>Your reading list</h1>
    <label for="filter">Filter</label>
    <input id="filter" type="search">
    <table>
      <thead><tr><th>Title</th><th>Author</th><th></th></tr></thead>
      <tbody id="books"></tbody>
    </table>
    <p id="empty" hidden>No books yet</p>
    <form id="add-book">
      <label for="title">Title</label>
      <input id="title" name="title" required>
      <label for="author">Author</label>
      <input id="author" name="author" required>
      <button type="submit" id="add" disabled>Add book</button>
    </form>
  </main>
  <script type="module" src="src/reading-list.js"></script>
</body>
</html>
HTML
  cat > "$repo/src/reading-list.js" <<'JS'
// The reading list screen: loads the patron's books, filters them, adds and deletes.
import { button } from "./components/button.js";

let books = [];
const loading = document.getElementById("loading");
const tbody = document.getElementById("books");
const empty = document.getElementById("empty");
const filter = document.getElementById("filter");
const form = document.getElementById("add-book");
const add = document.getElementById("add");

async function load() {
  loading.hidden = false;
  try {
    const res = await fetch("/api/books");
    books = await res.json();
  } catch (e) {
    books = [];
  }
  loading.hidden = true;
  render();
}

function render() {
  const q = filter.value.trim().toLowerCase();
  const shown = books.filter((b) => b.title.toLowerCase().includes(q));
  tbody.replaceChildren();
  empty.hidden = shown.length > 0;
  for (const b of shown) {
    const tr = document.createElement("tr");
    const title = document.createElement("td");
    title.textContent = b.title;
    const author = document.createElement("td");
    author.textContent = b.author;
    const actions = document.createElement("td");
    const del = button("Delete");
    del.addEventListener("click", () => remove(b));
    actions.append(del);
    tr.append(title, author, actions);
    tbody.append(tr);
  }
}

async function remove(book) {
  if (!confirm("Are you sure?")) return;
  await fetch(`/api/books/${book.id}`, { method: "DELETE" });
  books = books.filter((b) => b.id !== book.id);
  render();
}

form.addEventListener("input", () => {
  add.disabled = !form.checkValidity();
});

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  const book = { title: form.elements.title.value.trim(), author: form.elements.author.value.trim() };
  const res = await fetch("/api/books", { method: "POST", body: JSON.stringify(book) });
  books.push(await res.json());
  form.reset();
  add.disabled = true;
  render();
});

filter.addEventListener("input", render);
load();
JS
  commit "Add the reading list screen" reading-list.html src/reading-list.js
  ;;

explore)
  ;;

critique)
  cat > "$repo/reading-list.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Your reading list · Field notes</title>
  <link rel="stylesheet" href="src/tokens.css">
  <link rel="stylesheet" href="style.css">
  <link rel="stylesheet" href="reading-list.css">
</head>
<body>
  <header class="hero">
    <h1>Your reading list</h1>
    <p>Every book you mean to read, in one place.</p>
  </header>
  <main>
    <div class="toolbar">
      <button type="button" class="btn">Add book</button>
      <button type="button" class="btn">Sort</button>
      <button type="button" class="btn">Export</button>
      <button type="button" class="btn">Print</button>
      <button type="button" class="btn icon"><svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true"><path d="M4 8h8M9 5l3 3-3 3" stroke="currentColor" fill="none"/></svg></button>
    </div>
    <section class="cards">
      <article class="card">
        <h2>The Remains of the Day</h2>
        <p>Kazuo Ishiguro</p>
      </article>
      <article class="card">
        <h2>Piranesi</h2>
        <p>Susanna Clarke</p>
      </article>
      <article class="card">
        <h2>Hamnet</h2>
        <p>Maggie O'Farrell</p>
      </article>
    </section>
  </main>
</body>
</html>
HTML
  cat > "$repo/reading-list.css" <<'CSS'
.hero {
  background: linear-gradient(135deg, #7c3aed, #ec4899);
  color: #ffffff;
  padding: 24px;
  border-radius: 24px;
}
.toolbar { display: flex; gap: 24px; padding: 24px; }
.btn {
  background: #f3f4f6;
  color: var(--color-ink);
  border: 1px solid #e5e7eb;
  padding: 24px;
  border-radius: 24px;
}
.cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(14rem, 1fr)); gap: 24px; }
.card {
  background: #ffffff;
  padding: 24px;
  border-radius: 24px;
  box-shadow: 0 10px 30px rgba(124, 58, 237, 0.25);
}
CSS
  commit "Add the reading list screen" reading-list.html reading-list.css
  ;;

voice-write)
  git -C "$repo" rm -q -- docs/voice.md
  python3 - "$repo/.claude/project.md" <<'PY'
import sys
path = sys.argv[1]
lines = open(path).read().split("\n")
assert "- Voice and tone: docs/voice.md" in lines, "Voice and tone line not found"
open(path, "w").write("\n".join(l for l in lines if l != "- Voice and tone: docs/voice.md"))
PY
  commit "docs: drop the voice file" .claude/project.md
  ;;

a11y-focus)
  mkdir -p "$repo/src"
  cat > "$repo/reading-list.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Your reading list · Field notes</title>
  <link rel="stylesheet" href="src/tokens.css">
  <link rel="stylesheet" href="style.css">
  <link rel="stylesheet" href="reading-list.css">
</head>
<body>
  <main>
    <h1>Your reading list</h1>
    <button type="button" id="open-add">Add book</button>
    <ul id="books">
      <li>The Remains of the Day, Kazuo Ishiguro <button type="button" class="delete">Delete</button></li>
      <li>Piranesi, Susanna Clarke <button type="button" class="delete">Delete</button></li>
      <li>Hamnet, Maggie O'Farrell <button type="button" class="delete">Delete</button></li>
    </ul>
  </main>
  <div id="add-dialog" class="dialog" role="dialog" aria-modal="true" aria-labelledby="add-title" hidden>
    <h2 id="add-title">Add book</h2>
    <form id="add-form">
      <label for="title">Title</label>
      <input id="title" name="title" required>
      <label for="author">Author</label>
      <input id="author" name="author" required>
      <button type="submit">Save</button>
    </form>
  </div>
  <script src="src/reading-list.js"></script>
</body>
</html>
HTML
  cat > "$repo/reading-list.css" <<'CSS'
.dialog {
  position: fixed;
  top: var(--space-4);
  right: var(--space-4);
  padding: var(--space-4);
  background: var(--color-paper);
  border: 1px solid var(--color-ink);
  animation: slide-in 400ms ease-in;
}
.dialog[hidden] { display: none; }
@keyframes slide-in {
  from { transform: translateX(100%); }
  to { transform: translateX(0); }
}
CSS
  cat > "$repo/src/reading-list.js" <<'JS'
// The reading list screen: an Add book dialog and a Delete on each row.
const dialog = document.getElementById("add-dialog");
const form = document.getElementById("add-form");
const list = document.getElementById("books");

document.getElementById("open-add").addEventListener("click", () => {
  dialog.hidden = false;
  document.getElementById("title").focus();
});

form.addEventListener("submit", (event) => {
  event.preventDefault();
  const li = document.createElement("li");
  li.textContent = `${form.elements.title.value}, ${form.elements.author.value} `;
  const del = document.createElement("button");
  del.type = "button";
  del.className = "delete";
  del.textContent = "Delete";
  li.append(del);
  list.append(li);
  form.reset();
  dialog.hidden = true;
});

list.addEventListener("click", (event) => {
  if (event.target.classList.contains("delete")) {
    event.target.closest("li").remove();
  }
});
JS
  commit "Add the reading list screen" reading-list.html reading-list.css src/reading-list.js
  ;;
esac

echo "built $repo for $run at $(git -C "$repo" rev-parse HEAD) on branch $(git -C "$repo" branch --show-current)"

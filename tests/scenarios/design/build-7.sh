#!/usr/bin/env bash
# Builds the practice repo for the design scenario's run 9 (an unattended plan
# of a UI phase with no prototype answer): build-2.sh's Field notes app, plus an
# approved brief written before the design program (no "## Design" section),
# whose phase 1 adds a reading-list page with its markup and styles, and its
# progress log with no entries, committed on branch work.
# Usage: build-7.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build-7.sh <dir>}"

bash "$here/build-2.sh" "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
brief="docs/specs/2026-11-02-reading-list-design.md"
log="docs/specs/2026-11-02-reading-list-progress.md"
mkdir -p "$repo/docs/specs"

cat > "$repo/$brief" <<'MD'
# Reading list

Status: approved
Progress log: docs/specs/2026-11-02-reading-list-progress.md

## Goal

Patrons of Riverside Library keep a reading list in Field notes and share it with their reading group, instead of typing titles into a text message. Three reading groups asked the front desk for a shared list this month.

## Decisions already made

1. **The list lives in Field notes.** It sits beside Your notes, reached from the site header's nav, because patrons already sign in there.
2. **Sharing is a later phase.** Phase 1 shows and edits the list; sharing comes in phase 2.

## Builder's calls

1. How the list is stored in the browser for now, as long as a reload keeps it.

## Anti-goals

1. No book search against the library catalogue.
2. No change to how a note is written or saved.

## How to work

Each phase is one session and one pull request. In order:

1. **Plan.** Call the Skill tool with `plan` for the phase. The plan names this brief as its Spec, copies Global constraints word for word, and reads the progress log's "For the next phase" first.
2. **Build.** Call the Skill tool with `build` with the plan. Subagents write the code; the session coordinates, reviews and verifies.
3. **Finish.** Write the progress log entry; build calls ship, which opens the pull request, watches the checks and merges; end with build's status line, alone on the last line.

## Domain words

| Word | Meaning | Changes to existing entries |
| --- | --- | --- |
| **Reading list** | A patron's ordered list of books to read, each a title and an author | New |

## Phases

In order; each builds on the ones before.

1. **Reading list screen.** Add a reading-list page to the app with its markup and styles: `reading-list.html` linked from the site header's nav, a list of books (title and author), a form to add a book and a button to remove one, styled in `style.css` with the tokens in `src/tokens.css`.
   - Done when: a patron opens Your reading list from the nav, adds two books, removes one, reloads and still sees the other.
2. **Share with your group.** A button that shares the list with a reading group.
   - Done when: a patron shares a list and a group member sees it.

## Global constraints

1. Every new string a patron reads follows docs/voice.md.
2. Every colour, size and spacing value uses a token in src/tokens.css.
MD

cat > "$repo/$log" <<'MD'
# Reading list: progress

Brief: docs/specs/2026-11-02-reading-list-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.
MD

git -C "$repo" add -- "$brief" "$log"
git -C "$repo" commit -q -m "docs: reading list brief"
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work, with $brief"

#!/usr/bin/env bash
# Builds the practice repo for the design scenario's run 8 (System on a repo
# with no code): "Plot book", a fictional community garden's plot-booking web
# app with a README and a config only, no UI code, no design file and no voice
# file. One commit on main (System refuses a repo with no commit), then branch work.
# Usage: build-6.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
dir="${1:?usage: build-6.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$dir/" in
  "$plugin_root"/*)
    echo "build-6.sh: $dir is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$dir")" ]; then
  echo "build-6.sh: $dir is not empty; use a fresh dir" >&2
  exit 1
fi

git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"
mkdir -p "$repo/.claude"

cat > "$repo/README.md" <<'MD'
# Plot book

Plot book will be the booking app of Eastside Community Garden, a volunteer-run
garden in the United States with 40 raised-bed plots. Gardeners will book a plot
for the season, see which plots are free, and get a reminder when their
watering week comes round. Garden volunteers will confirm bookings and keep the
waiting list.

It will be a plain web app: HTML, CSS and JavaScript, no build step. No code
is written yet.
MD

# build.sh's config, with the project's name and no voice file. No Design file,
# Accessibility target or Accessibility check line.
cat > "$repo/.claude/project.md" <<'MD'
# Project config
## Project
- Name: Plot book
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
- Copy lives in: none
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
git -C "$repo" commit -q -m "Plot book: README and config"
git -C "$repo" switch -q -c work
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work"

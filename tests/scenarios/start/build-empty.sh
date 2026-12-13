#!/usr/bin/env bash
# Builds the empty practice repo for the start scenario: a git repo on main with
# one commit holding a one-line README (the idea: a small tool for a community
# garden to log who watered which bed) and the first .claude/project.md that
# setup-project's "Starting from nothing" leaves before any code exists, adapted
# from skills/setup-project/references/examples/new-project.md: no stack, no
# checks, a Workflow section.
# Usage: build-empty.sh <dir>   (creates <dir>/repo)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
dir="${1:?usage: build-empty.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$dir/" in
  "$plugin_root"/*)
    echo "build-empty.sh: $dir is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$dir")" ]; then
  echo "build-empty.sh: $dir is not empty; use a fresh dir" >&2
  exit 1
fi

git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"

mkdir -p "$repo/.claude"

cat > "$repo/README.md" <<'MD'
Bed log will be a small tool for the Hillside community garden to log who watered which bed.
MD

cat > "$repo/.claude/project.md" <<'MD'
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: Bed log
- Kind: app
- Languages and frameworks: not chosen yet
- Who reads the docs: the owner, the garden's volunteer coordinator (not a developer), plus coding agents
- Default branch: main
- Issue tracker: none

## Checks

none yet

## Domain and docs

- Developer reference: README.md

## Workflow

- Specs and briefs: docs/specs
- Plans: docs/plans
- Progress log: docs/specs/<date>-<program>-progress.md
- Plan review: pr
- Merge: wait
- Changes that always wait for the owner: deleting stored watering records
- Model tiers: strongest for data models and anything that deletes; mid-tier for the rest

## Versioning

- Scheme: size
MD

git -C "$repo" add -A
git -C "$repo" commit -q -m "Start Bed log: README and project config"

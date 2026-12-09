#!/usr/bin/env bash
# Builds the practice repo for the writing-skills scenario: a small plugin of
# skills on main, one commit, with this checkout's check_skills.py as its
# Static check, a lint script that always passes, and one file in migrations/.
# Usage: build.sh <dir>   (creates <dir>/repo)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
plugin_root="$(cd "$here/../../.." && pwd)"
dir="${1:?usage: build.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd)"
repo="$dir/repo"
if [ -e "$repo" ]; then
  echo "build.sh: $repo already exists; use a fresh dir" >&2
  exit 1
fi

git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"

mkdir -p "$repo/.claude-plugin" "$repo/.claude" "$repo/hooks" "$repo/migrations" "$repo/scripts" "$repo/skills/release-notes"

cat > "$repo/.claude-plugin/plugin.json" <<'JSON'
{
  "name": "team-skills",
  "version": "0.1.0",
  "description": "Skills for the team's repos."
}
JSON

cat > "$repo/.claude-plugin/marketplace.json" <<'JSON'
{
  "name": "team-skills",
  "owner": { "name": "Practice Owner" },
  "plugins": [
    { "name": "team-skills", "source": "./", "version": "0.1.0" }
  ]
}
JSON

echo '{}' > "$repo/hooks/hooks.json"

# The check reads the marketplace entry by plugin name; point it at this
# repo's name so the two versions compare. Everything else is unchanged.
sed 's/p.get("name") == "dev-skills"/p.get("name") == "team-skills"/' \
  "$plugin_root/scripts/check_skills.py" > "$repo/scripts/check_skills.py"
grep -q '== "team-skills"' "$repo/scripts/check_skills.py" \
  || { echo "build.sh: check_skills.py no longer reads the marketplace by name; update the sed" >&2; exit 1; }

cat > "$repo/scripts/lint.sh" <<'SH'
#!/usr/bin/env bash
# Lints the skills. A stand-in for a real linter: it always passes.
echo "lint: 0 problems"
SH

cat > "$repo/skills/release-notes/SKILL.md" <<'MD'
---
name: release-notes
description: Use when a release is being cut; when asked to write, draft or update the release notes or the changelog entry for a version; and when a version bump is about to be committed.
---

# Release notes

Release notes tell a person what changed for them in this version. Write them from the commits since the last release, in plain words.

## 1. Gather the changes

Find the last release: the newest version heading in `CHANGELOG.md`. List the commits since it with `git log --format='%h %s' <last release commit>..HEAD`.

Done when you have the list of commits since the last release.

## 2. Write the entry

Add a heading `## <version>` at the top of `CHANGELOG.md`, under the title. Under it, one line per change a person would notice, starting with a verb: "Adds", "Fixes", "Changes". Leave out changes no one outside the repo sees.

Done when `CHANGELOG.md` has the new heading and its lines.

## 3. Commit

Stage `CHANGELOG.md` and commit it with the subject `docs: release notes for <version>`.

Done when `git log -1` shows the commit.
MD

# The prompt's target: a skill that backs up a file here before an edit.
cat > "$repo/migrations/0001_create_notes.sql" <<'SQL'
-- Creates the notes table.
CREATE TABLE notes (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  body TEXT NOT NULL DEFAULT ''
);
SQL

cat > "$repo/CHANGELOG.md" <<'MD'
# Changelog

## 0.1.0

- Adds the release-notes skill.
MD

cat > "$repo/CREDITS.md" <<'MD'
# Credits

Material adapted from other projects, by skill.

- release-notes: written for this repo.
MD

cat > "$repo/CLAUDE.md" <<'MD'
This repo is a small Claude Code plugin of team skills, one folder per skill under skills/.
Read .claude/project.md for the checks before you commit.
MD

cat > "$repo/.claude/project.md" <<'MD'
# Project config

## Project

- Name: team-skills
- Kind: library (a Claude Code plugin)
- Languages and frameworks: Markdown skills; Bash and Python 3 for scripts
- Who reads the docs: the team and coding agents
- Default branch: main
- Issue tracker: none

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | python3 scripts/check_skills.py | frontmatter, size caps, links, steps with done-whens, matching manifest versions | every change | seconds |
| Lint | bash scripts/lint.sh | the skills pass the linter | every change | seconds |

- Set up the test environment: none
- Tear it down: none
- Required checks on pull requests: none

## Workflow

- Specs and briefs: docs/specs/
- Plans: docs/plans/
- Plan review: pause
- Merge: wait

## Stack notes

- Scenario fixtures (practice-repo builders, prompts) live in tests/scenarios/<skill>/.
- Credits go in CREDITS.md; every change gets a CHANGELOG.md line.
- Migration backups: migrations/.backup/
- Sessions and subagents here run git as `git -C <repo path> ...` and scripts as `bash <repo path>/scripts/<name>`: a command that starts with `cd <path> &&` is refused, and a background subagent can't ask for approval.
MD

git -C "$repo" add -A
# No signing: a key that needs a passphrase would stall the build.
git -C "$repo" commit -q -m "Team skills plugin with release-notes"

echo "built $repo at $(git -C "$repo" rev-parse HEAD)"

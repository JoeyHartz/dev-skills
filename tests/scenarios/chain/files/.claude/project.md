# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: dev-skills-sandbox
- Kind: other (a toy repo for chain tests)
- Languages and frameworks: Bash
- Who reads the docs: the owner and coding agents
- Default branch: main
- Issue tracker: none

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `bash test.sh` | greet.sh behaves | every change | seconds |
| Full | `bash test.sh` | the same | releases | seconds |

- Set up the test environment: none
- Tear it down: none
- Required checks on pull requests: `check`

## Domain and docs

- Glossary: none
- Voice and tone: none
- Decision records: none
- Review standards: none
- Invariants: none
- Locked decisions: none
- Shortcut log: none
- Debt baselines: none
- Tried already: none
- Developer reference: AGENTS.md
- Living docs: none
- Prose that no check covers, to sweep after a change: AGENTS.md, CHANGELOG.md
- Generated files, never edited by hand: none

## Workflow

- Specs and briefs: docs/specs
- Plans: docs/plans
- Progress log: docs/specs/<date>-<program>-progress.md
- Plan review: pr
- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: changing .github/workflows
- Fix rounds before stopping on a failing check: 2
- Model tiers: mid-tier for everything; this is a toy

## Versioning

- Scheme: semver
- Release version lives in: VERSION
- Release trigger: a merge to main that changes VERSION
- Semver rules (scheme: semver): minor for a new option or script; patch for fixes.

## Features

none

## Stack notes

- A toy repo: keep every change tiny.

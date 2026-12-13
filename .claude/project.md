# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: dev-skills
- Kind: library (a Claude Code plugin other repos install)
- Languages and frameworks: Markdown skills; Bash for hooks and scripts; Python 3.12 standard library for checks
- Who reads the docs: the owner (Joey Hartz, not a developer by trade) and coding agents
- Default branch: main
- Issue tracker: GitHub Issues in JoeyHartz/dev-skills

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | `python3 scripts/check_skills.py` | frontmatter, size caps, description form, links, skill calls, matching manifest versions, the house-rules line in every skill, script syntax | every change | seconds |
| Unit | `bash tests/run.sh` | hook output and scripts behave, using stub `claude` and `gh`; no two skill descriptions, and no description and a kept-separate plugin, share a trigger phrase (`scripts/trigger_overlap.py`) | hooks, scripts | seconds |
| Full | the two rows above, then `claude plugin validate .` | the plugin loads | releases, manifests | seconds |
| Scenario | a nested `claude -p --plugin-dir . ... -- "/dev-skills:<skill> ..."` run on the skill's practice repos (see Stack notes) | the skill's steps work end to end in a real session | a change to what a skill's steps tell a session to do, including review fixes made after an earlier scenario run; a change to a skill another skill calls also re-runs each calling skill's scenario that makes the call | minutes |

- Set up the test environment: none
- Tear it down: none
- Required checks on pull requests: `skills` (the Check workflow)

## Domain and docs

- Glossary: none; AGENTS.md and the skills' own words. The design doc (README.md links it) explains the terms.
- Voice and tone: skills/writing-skills/references/rules.md (read it before writing text in a skill)
- Decision records: none
- Review standards: docs/review-standards.md
- Invariants: none
- Locked decisions: none
- Shortcut log: none
- Debt baselines: none
- Tried already: none
- Developer reference: README.md, AGENTS.md
- Living docs: none
- Prose that no check covers, to sweep after a change: README.md, AGENTS.md, CHANGELOG.md, CREDITS.md, skills/setup-project/references/project-template.md
- Generated files, never edited by hand: none

## Workflow

- Specs and briefs: docs/specs
- Plans: docs/plans
- Progress log: docs/specs/<date>-<program>-progress.md
- Plan review: pr
- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: changing .github/workflows or branch protection; removing or renaming a skill; a change that breaks existing .claude/project.md files
- Fix rounds before stopping on a failing check: 3
- Model tiers: strongest for skill design, hooks and anything that merges, pushes or deletes; mid-tier for references, templates, docs and mechanical edits

## Versioning

- Scheme: semver
- Release version lives in: .claude-plugin/plugin.json and .claude-plugin/marketplace.json (always equal)
- Release trigger: a merge to main that changes the version
- Semver rules: major for a change that breaks existing .claude/project.md files or skill names; minor for a new skill, hook or config section; patch for fixes and wording.

## Features

none (a plugin with no end-to-end suite; every check runs on every change)

## Stack notes

- The skills must work in any language and codebase: a fact about one project belongs in that project's .claude/project.md, never in a skill.
- Scripts use `gh api` (GitHub's REST API), not GraphQL commands such as `gh pr view`: cloud sessions refuse GraphQL.
- `claude -p` runs headless sessions for tests; `--plugin-dir .` loads this checkout instead of the installed plugin.
- In a `claude -p` scenario run, put `--` before the prompt when it follows `--allowedTools`, or the prompt is read as a tool name. Add `--output-format stream-json --verbose` to see the run's tool calls, not only its final message.
- In a nested `claude -p` run against another repo, run git as `git -C <root> ...`: the session's git check refuses `cd <root> && git ...`.
- Every script and hook has a test file in `tests/`; `tests/lib.sh` has the checks; the stubs read their answers from files in `STUB_DIR`.
- Scenario fixtures (practice-repo builders, fake `gh`, prompts, extract scripts) live in `tests/scenarios/<skill>/`, committed with the phase, not in the session's scratch folder, so a later session can re-run the scenario. `tests/run.sh` runs only `tests/test-*.sh`, so they don't run in CI.
- A scenario can stand in for the owner: put the owner's answers in the prompt (as `tests/scenarios/voice/prompt-1.txt` does), so a skill that asks questions, or a skill that calls one, gets a fresh-session run, not only a reading.
- In a nested `claude -p` run, a commit message file under /tmp can be refused; commit with `git commit -F -` and the message on stdin.
- Nested `claude -p` runs: `--permission-mode acceptEdits` with a narrow `--allowedTools` list works; `bypassPermissions` is refused; edits under `.claude/` and writes under `.git/` are refused. A run that dispatches subagents needs `Agent` in `--allowedTools` (Claude Code 2.1.340 names the tool `Agent`, not `Task`).
- Cloud sessions have Chromium and Playwright installed: `require('playwright')` works from any directory and `chromium.launch()` needs no options. A scenario that tests a skill's browser path can give its nested run `Bash(node:*)` in `--allowedTools`; leave it out and the run has no browser, so that path is checked by reading only.
- Phases run in Claude Code cloud sessions. The superpowers and mattpocock plugins are still installed while this program runs; their skills may load in test sessions.

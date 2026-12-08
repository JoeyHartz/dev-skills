# Changelog

dev-skills uses semantic versioning: major for a change that breaks existing `.claude/project.md` files or skill names, minor for new skills or config sections, patch for fixes.

## 0.4.0 (2026-12-08)

- debugging skill: no fix until one fast command reproduces the symptom; shrink it; three to five ranked hypotheses tested one at a time; after three failed fixes, question the design; a human-in-the-loop script for repros only a person can do; a fixed report for a failing CI check. Flaky tests go to the testing skill's reference.
- tests/run.sh runs every test in tests/ with stub claude and gh, and CI runs it. New tests cover the session start hook, run-phases.sh, task-brief.sh, review-package.sh and the human-in-the-loop script.

## 0.3.0 (2026-12-08)

- shape skill: grill the owner with the docs open (facts are the agent's job, decisions the owner's), a builder-check from a fresh subagent, and a phased brief with its progress log.
- plan skill: one plan per phase from the brief, the progress log and the code as built; fixed names, shapes and wording; model tier per task; parallel groups only with fixed interfaces and disjoint files; Review Focus and Rulings.
- build skill: one fresh implementer per task, a task review and fix loop, a ledger of Rulings in git's own folder, four stop conditions, parallel groups in worktrees, a whole-branch review, verify, the progress log entry, the pull request and a status line.
- `run-phases.sh`: runs a brief's phases one fresh `claude -p` session at a time, waiting for each pull request to merge.
- The hygiene check also syntax-checks skill scripts.

## 0.2.0 (2026-12-08)

- testing skill: the test value gate, honest outcomes, determinism rules, and a reference for flaky and slow tests.
- verify skill: claim-to-evidence table, cheapest-sufficient checks from the config, end-to-end specs picked from the feature map.
- review skill: independent lens reviewers, a validator that keeps only findings with a concrete trigger and consequence, and rules for acting on review comments.
- The hygiene check now fails when a skill calls a skill that does not exist.

## 0.1.0 (2026-12-08)

- House rules, loaded at session start and subagent start by a hook.
- setup-project skill, with the config template and two filled examples.
- Hygiene check and CI workflow.

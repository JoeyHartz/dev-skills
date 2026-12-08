# Changelog

dev-skills uses semantic versioning: major for a change that breaks existing `.claude/project.md` files or skill names, minor for new skills or config sections, patch for fixes.

## 0.2.0 (2026-12-08)

- testing skill: the test value gate, honest outcomes, determinism rules, and a reference for flaky and slow tests.
- verify skill: claim-to-evidence table, cheapest-sufficient checks from the config, end-to-end specs picked from the feature map.
- review skill: independent lens reviewers, a validator that keeps only findings with a concrete trigger and consequence, and rules for acting on review comments.
- The hygiene check now fails when a skill calls a skill that does not exist.

## 0.1.0 (2026-12-08)

- House rules, loaded at session start and subagent start by a hook.
- setup-project skill, with the config template and two filled examples.
- Hygiene check and CI workflow.

# Working in dev-skills

This repo is a Claude Code plugin. Its skills must work in any language and codebase: a fact about one project belongs in that project's `.claude/project.md`, never in a skill.

## Writing a skill

Before you write or change a skill, read and follow `skills/writing-skills/SKILL.md`; the Skill tool may not list it in subagents. In this repo, credits go in CREDITS.md and every change gets a CHANGELOG.md line.

Prefer removing or merging guidance to adding it. A change that makes a skill longer needs a failure seen in real project work, not only in one scenario run.

## Before committing

Run `python3 scripts/check_skills.py` and `bash tests/run.sh`; both must report 0 problems or failures. After changing a skill's description, the house rules or a hook, run the trigger evals (`evals/README.md`) and compare with their baseline. Read `.claude/project.md`'s Stack notes when you add or change a script or hook. When a change alters what users see or must do, bump the version in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.

## dev-skills

This repo uses the dev-skills plugin. Its config is `.claude/project.md`: read it before running any dev-skills skill, and update it with the setup-project skill when commands, paths or policies change.

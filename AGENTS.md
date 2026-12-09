# Working in dev-skills

This repo is a Claude Code plugin. Its skills must work in any language and codebase: a fact about one project belongs in that project's `.claude/project.md`, never in a skill.

## Writing a skill

Call the Skill tool with `writing-skills` before you write or change a skill. Its rules replace the list that was here. In this repo, credits go in CREDITS.md and every change gets a CHANGELOG.md line.

## Before committing

Run `python3 scripts/check_skills.py` and `bash tests/run.sh`; both must report 0 problems or failures. Every script and hook has a test file in `tests/`; `tests/lib.sh` has the checks; the stubs read their answers from files in `STUB_DIR`. When a change alters what users see or must do, bump the version in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.

## dev-skills

This repo uses the dev-skills plugin. Its config is `.claude/project.md`: read it before running any dev-skills skill, and update it with the setup-project skill when commands, paths or policies change.

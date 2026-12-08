# Working in dev-skills

This repo is a Claude Code plugin. Its skills must work in any language and codebase: a fact about one project belongs in that project's `.claude/project.md`, never in a skill.

## Writing a skill

- One folder per skill under `skills/`, with `SKILL.md` and its frontmatter `name` matching the folder.
- The description says when to use the skill: the situations and the words a user would say. The body carries the steps.
- Skills the user always starts by hand (setup, retro, audit) set `disable-model-invocation: true` and get a one-line, human-facing description.
- Keep `SKILL.md` under 20,000 bytes. Detail that only some runs need goes in `references/`, behind a pointer that says when to read it.
- Each step ends on a checkable "done when".
- State the target behavior. Use a prohibition only for a hard limit, and pair it with what to do instead.
- One skill calls another by name: "Call the Skill tool with `testing`."
- Add the skill's sources to CREDITS.md and a line to CHANGELOG.md.

## Before committing

Run `python3 scripts/check_skills.py` and `bash tests/run.sh`; both must report 0 problems or failures. Every script and hook has a test file in `tests/`; `tests/lib.sh` has the checks; the stubs read their answers from files in `STUB_DIR`. When a change alters what users see or must do, bump the version in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.

## dev-skills

This repo uses the dev-skills plugin. Its config is `.claude/project.md`: read it before running any dev-skills skill, and update it with the setup-project skill when commands, paths or policies change.

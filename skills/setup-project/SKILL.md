---
name: setup-project
description: Write or update this repo's .claude/project.md, the config every dev-skills skill reads. Run once per repo, and again when commands, paths or policies change.
disable-model-invocation: true
---

# Set up a project for dev-skills

Every dev-skills skill is language-neutral. What varies by project (commands, paths, versioning, merge policy, the feature map) lives in one file, `.claude/project.md`. This skill writes that file by looking first and asking only what the repo cannot tell you.

The template, with every section explained, is [references/project-template.md](references/project-template.md). Two filled examples are in [references/examples/](references/examples/): read the one closest to this repo's stack before drafting.

## 1. Look before you ask

Read what exists. Settle every field you can from the repo itself:

- `git remote -v`, the default branch, and `gh repo view` if the remote is GitHub.
- `CLAUDE.md`, `AGENTS.md`, `README.md` and any developer guide they point to.
- An existing `.claude/project.md`. If one exists, this run updates it in place.
- Build and package files (`package.json`, `composer.json`, `pyproject.toml`, `Makefile`, and similar) for test, lint and build commands.
- CI workflows, for the commands CI actually runs and the job names a pull request must pass.
- Test folders and spec files, for the feature map.
- A glossary (`CONTEXT.md`, `GLOSSARY.md`), a voice or style file, decision records (`docs/adr/`), specs, plans and progress logs.
- Version files and how releases are triggered.

Done when every template field is either filled from evidence or listed as open.

## 2. Draft, then ask about the gaps

Write the full draft first, with each filled field from step 1. Then ask about the open fields, one section at a time, in template order. Lead each question with your recommended answer, worded so that "yes" accepts it. Skip any section the repo already settled.

Two sections always need the owner's confirmation, even when you could infer them:

- **Workflow:** merge policy and merge method, plan review, and the changes that always wait for the owner.
- **Versioning:** the scheme. Recommend `size` for sites and apps nobody else builds on, and `semver` for anything other code or people depend on, such as a library, a plugin others install, or a public data feed.

For the feature map, propose features from the folder structure and spec names, and show the owner which files and specs you put under "shared". Mark the map as a draft the audit skill will check.

## 3. Prove the commands run

Run each command in the Checks section, cheapest first. A check that needs something unavailable here (Docker, a secret, a running service) stays in the file with a note saying what it needs. Done when every command has either run and passed, or carries a note saying why it could not run.

## 4. Write

1. Write `.claude/project.md`.
2. Add this block to the repo's agent file. Edit whichever of `AGENTS.md` and `CLAUDE.md` holds the instructions; when `CLAUDE.md` only points to `AGENTS.md`, edit `AGENTS.md`. Replace an existing block rather than adding a second one.

   ```markdown
   ## dev-skills

   This repo uses the dev-skills plugin. Its config is `.claude/project.md`: read it before running any dev-skills skill, and update it with the setup-project skill when commands, paths or policies change.
   ```

3. Commit both files on a branch, open a pull request, and summarize: which fields came from the repo, which the owner answered, which commands ran, and what is still open.

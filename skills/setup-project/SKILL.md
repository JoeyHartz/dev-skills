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
- A glossary (`CONTEXT.md`, `GLOSSARY.md`), a voice or style file, decision records (`docs/adr/`), invariants, locked decisions, a shortcut log, a tried-already log, specs, plans and progress logs.
- Where the strings people read are defined and how each is keyed, or `scattered`, for `Copy lives in`; and a command that checks copy against the voice file, for `Voice check`.
- Where the design system lives (tokens, components, patterns) and how tokens are named, the platforms, the viewports from the code's breakpoints, the themes, an existing design file, a stated accessibility target, and any command that checks accessibility (an axe spec, an accessibility lint rule), for Design file, Accessibility target and Accessibility check.
- For living docs: a docs index, coverage or stamp command, and a writing guide for docs entries.
- Version files and how releases are triggered.

Done when every template field is either filled from evidence or listed as open.

## 2. Draft, then ask about the gaps

Write the full draft first, with each filled field from step 1. Then ask about the open fields, one section at a time, in template order. Lead each question with your recommended answer, worded so that "yes" accepts it. Skip any section the repo already settled.

Two sections always need the owner's confirmation, even when you could infer them:

- **Workflow:** merge policy and merge method, plan review, and the changes that always wait for the owner.
- **Versioning:** the scheme. Recommend `size` for sites and apps nobody else builds on, and `semver` for anything other code or people depend on, such as a library, a plugin others install, or a public data feed.

When `Voice and tone` is none and the repo has strings people read, ask this, copied exactly: `This repo has text people read but no voice file. Run the voice skill's Set up now to write one?` On yes, call the Skill tool with `voice`, saying setup-project is the caller. Write each config line under its report's `For the owner:` into the draft, and ask the owner each other item there as a question. When its report says `- Voice file: none (not written yet)`, tell the owner no voice file was written yet; its round 1 questions are among those items. When the owner answers voice's questions, call the Skill tool with `voice` again with those answers, saying setup-project is the caller, and handle its report the same way.

When `Design file` is none or missing and the repo has screens people see, ask this, copied exactly: `This repo has screens people see but no design file. Run the design skill's Set up now to write one?` On yes, call the Skill tool with `design`, saying setup-project is the caller, and hand it the draft's `Voice and tone`, `Design file`, `Accessibility target` and `Accessibility check` values as the caller's answers, since `.claude/project.md` may not exist yet. Write each config line under its report's `For the owner:` into the draft, and ask the owner each other item there as a question. When its report says `- Design file: none (not written yet)`, tell the owner no design file was written yet; its round 1 questions are among those items. When the owner answers design's questions, call the Skill tool with `design` again with those answers and the draft's values, saying setup-project is the caller, and handle its report the same way. With no offer made, or a no, the draft still carries `Design file`, `Accessibility target` and `Accessibility check` from step 1's facts. When the repo has no screens people see, all three read `none`, with no question. Otherwise, when `Accessibility target` is still open, ask a question recommending the target step 1 found stated, else `WCAG 2.2 AA`.

For the feature map, propose features from the folder structure and spec names, and show the owner which files and specs you put under "shared". Mark the map as a draft with this line, copied exactly: `Draft map, to confirm with the owner.` The audit skill checks it later.

Done when the draft holds every field from step 1 and every answer the owner gave, each field still unanswered is listed as open, Workflow and Versioning carry the owner's confirmation, and the voice offer, when its condition held, was asked, with voice's config lines in the draft or the owner's no. The design offer, when its condition held, was asked, with design's config lines in the draft or the owner's no.

## 3. Prove the commands run

Run each command in the Checks section, cheapest first. A check that needs something unavailable here (Docker, a secret, a running service) stays in the file with a note saying what it needs. Done when every command has either run and passed, or carries a note saying why it could not run.

## 4. Allow a chained run's tools

A chained cloud run (the README's "Running a chained program in the cloud") calls tools that otherwise stop it at a permission prompt. A permission rule applies only to sessions in the repo whose `.claude/settings.json` holds it.

1. List the entries:
   - always: `mcp__claude-code-remote__send_later`, `mcp__claude-code-remote__list_triggers`, `mcp__claude-code-remote__create_session`, `mcp__claude-code-remote__list_sessions`, `mcp__claude-code-remote__get_session`, `PushNotification`;
   - only when the repo has no `.dev-skills/` copy and isn't dev-skills itself: `Bash(git clone --depth 1 <url>:*)` and `Read(//tmp/dev-skills/**)`, which the chain uses first, and `mcp__claude-code-remote__add_repo`, its fallback when the clone fails, with `<url>` the `repository` in the plugin's `.claude-plugin/plugin.json`.
2. Tell the owner that `add_repo` is only the fallback when the clone fails, that it lets any session in this repo attach any repo the owner can reach, with no prompt, and that `create_trigger`, `delete_trigger`, `update_trigger` and the environment tools are left out on purpose.
3. Ask this, copied exactly, with the list filled in: "I recommend allowing these tools in .claude/settings.json so a chained run doesn't stop at a permission prompt: <entries>. Add them now?" On anything but yes, leave the file as it is.
4. After a yes, merge the entries into `permissions.allow` in `.claude/settings.json`, creating the file when it's missing. Keep every existing entry and key, add each entry once, and remove nothing.

Done when the owner doesn't chain, said no, or `.claude/settings.json` holds every listed entry beside the entries it had before.

## 5. Write

1. Write `.claude/project.md`.
2. Add this block to the repo's agent file. Edit whichever of `AGENTS.md` and `CLAUDE.md` holds the instructions; when `CLAUDE.md` only points to `AGENTS.md`, edit `AGENTS.md`. Replace an existing block rather than adding a second one.

   ```markdown
   ## dev-skills

   This repo uses the dev-skills plugin. Its config is `.claude/project.md`: read it before running any dev-skills skill, and update it with the setup-project skill when commands, paths or policies change.
   ```

3. Commit both files, `.claude/settings.json` when step 4 changed it, the voice file when voice's report says `written` or `updated` on its `Voice file:` line, the files on its `Check built:` line, and the design file when design's report says `written` or `updated` on its `Design file:` line, on a branch and open a pull request. Stage each file you commit with `git add -- <path>` first, since a new voice or design file isn't tracked yet, then run `git commit -- <those paths>`. Leave out each file on voice's or design's `Not committed:` line, and tell the owner which files those are.

Done when `.claude/project.md`, the agent file with its `## dev-skills` block, any `.claude/settings.json` step 4 changed and any voice file, voice check and design file step 2 wrote are committed on a branch, and the pull request is open.

## 6. Protect the default branch

Branch protection is the backstop for the hooks and for ship: it holds even when an agent ignores the rules. The payload, the commands, how to read GitHub's answers and the web settings are in [references/branch-protection.md](references/branch-protection.md); read it now.

1. Check the remote. When it isn't GitHub, list the settings below in words for the owner to set in the host's own settings, and go to the summary at the end of this step.
2. Read the settings from the config: `Default branch` and `Required checks on pull requests`, with the check names as the reference's section 2 says.
3. Propose, for the default branch:
   - the required checks from the config must pass, and a branch doesn't have to be up to date first;
   - auto-merge is allowed on the repo;
   - no force pushes;
   - no deletion of the branch;
   - no required reviews;
   - admins are held to the same rules.

   With no required checks in the config, propose the rest and tell the owner that ship won't merge by itself: it stops at every pull request until the config names a check.
4. Read the current protection and the repo's auto-merge setting, as the reference's section 1 says. A 404 that says `Branch not protected` means there is none.
   List the check runs and commit statuses on the branch's latest commit too, and flag each config check name that isn't there: a wrong name blocks every merge, admins included.
5. Show the owner current against proposed, one row per setting, with each current setting the change would drop marked as dropped. Show the exact commands you will run, with `{owner}/{repo}` as written.
6. Ask this, copied exactly: "Apply these settings to <branch>, and allow auto-merge on the repo, now?" Run the commands only after a yes. On anything else, leave the settings as they are.
7. After a yes, apply with `gh api -X PUT … --input -` and, only once it succeeds, `gh api -X PATCH repos/{owner}/{repo} -F allow_auto_merge=true`, then read the protection again and compare it with the proposal.
8. When GitHub refuses, quote its message and give the owner the web settings from the reference, with the check names filled in.

Then summarize: which fields came from the repo, which the owner answered, which commands ran, what is still open, and this step's outcome.

Done when the owner said yes and the read-back matches the proposal, or the owner said no, or the owner has the web settings or, on another host, the settings in words; and the summary ends the reply.

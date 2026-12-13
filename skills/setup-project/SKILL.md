---
name: setup-project
description: Write or update this repo's .claude/project.md, the config every dev-skills skill reads. Run once per repo, even an empty one, and again when commands, paths or policies change.
disable-model-invocation: true
---

# Set up a project for dev-skills

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Every dev-skills skill is language-neutral. What varies by project (commands, paths, versioning, merge policy, the feature map) lives in one file, `.claude/project.md`. This skill writes that file by looking first and asking only what the repo cannot tell you.

The template, with every field explained, is [references/project-template.md](references/project-template.md). Every field is optional: a missing field means the project has none, and the skills that read it fall back to their defaults. Two filled examples are in [references/examples/](references/examples/): an established project and a brand-new one.

**Keep it short.** The config holds facts an agent can't discover by reading the repo: commands that need flags or setup, policies, the owner's choices, traps. Aim for a few KB. Leave out what the code, the README or CI already say plainly, and leave out dated anecdotes, incident reports and bug notes: those belong in commits, issues or the project's docs, and they go stale here.

`/dev-skills:setup-project check` runs only "Check the setup" below, not steps 1 to 6: it writes nothing.

## 1. Look before you ask

Settle every field you can from the repo itself:

- `git remote -v`, the default branch, and `gh api repos/{owner}/{repo}` if the remote is GitHub (REST: some sessions refuse GraphQL, which `gh repo view` uses).
- `CLAUDE.md`, `AGENTS.md`, `README.md` and any developer guide they point to.
- An existing `.claude/project.md`. If one exists, this run updates it in place, filling fields that have appeared since.
- Build and package files and CI workflows, for the test, lint and build commands and the check names a pull request must pass.
- Test folders and spec files, for the feature map.
- Domain and docs files: a glossary (`CONTEXT.md`, `GLOSSARY.md`), a voice or style file and where the strings people read live, decision records, invariants, locked decisions, a shortcut log, a tried-already log, specs, plans and progress logs.
- For screens people see: the design system (tokens, components), breakpoints, themes, a design file, a stated accessibility target and any accessibility check.
- For living docs: a docs index, coverage or stamp command, and a writing guide.
- Version files and how releases are triggered.
- For a site or app, its public address: the README, a CNAME-style file, deploy config.
- Tool and server config (MCP servers and the like). Report each key and variable name and whether a value is set, never the value itself: a value may be a secret, and a summary travels where the file doesn't. When a literal secret sits in a tracked file, name it by key only and put "rotate <key> and move it out of <file>" on step 4's Owner checklist rather than editing the file yourself: an edit puts the value in your tool input and leaves the leaked key live. When a server fails to connect, try one re-login; if that fails, give the exact error and what the owner must do.

A repo with no code yet goes to "Starting from nothing" below.

## 2. Draft, then ask about the gaps

Write the draft from step 1. Then ask about the gaps that matter, one section at a time, leading each question with your recommended answer so that "yes" accepts it. Leave out a field the repo doesn't need yet rather than asking about it. For a `Kind` of site or app, ask whether it has a public address search engines should find, recommending the one step 1 found. Record it as `Public site:`, or write `- Public site: none` when the owner says there is none, so later runs don't ask again. With no one to answer, write the address step 1 found, or leave the line out when it found none.

Confirm two sections with the owner even when you could infer them, since they are policy:

- **Workflow:** merge policy and method, plan review, and the changes that always wait for the owner.
- **Versioning:** the scheme. Recommend `size` for sites and apps nobody else builds on, and `semver` for anything other code or people depend on (a library, a plugin, a public feed). Name the scheme only; ship's versioning reference holds the default rules, so the config needs rules only where the owner's differ.

When the repo has text people read but no voice file, ask whether to set one up now, recommending yes. On yes, call the Skill tool with `voice`, saying setup-project is the caller. When it has screens people see but no design file, ask the same about the design file and, on yes, call the Skill tool with `design` the same way, handing it the draft's `Voice and tone`, `Design file`, `Accessibility target` and `Accessibility check` (the config may not exist yet). For either: write each config line under its report's `For the owner:` into the draft, ask the owner each other item there, and pass their answers back to the same skill. When `Accessibility target` is still open for a project with screens, recommend the target the repo states, else `WCAG 2.2 AA`.

For the feature map, propose features from the folder structure and spec names, show which paths you put under "shared", and mark the map with this line, which the audit skill looks for: `Draft map, to confirm with the owner.` A project with one feature or no end-to-end specs can leave the Features section out.

## 3. Prove the commands run

Run each command in the Checks section, cheapest first, the order CI should run them in too, so a failure shows in minutes (when the repo's CI runs a slow check before a cheap one, offer the reorder in step 6). A check that needs something unavailable here (Docker, a secret, a running service) stays in the file with a note saying what it needs.

## 4. Write and commit

1. Write `.claude/project.md`.
2. Add this block to the repo's agent file: whichever of `AGENTS.md` and `CLAUDE.md` holds the instructions (when `CLAUDE.md` only points to `AGENTS.md`, edit `AGENTS.md`; with neither, create `CLAUDE.md`). Replace an existing block rather than adding a second.

   ```markdown
   ## dev-skills

   This repo uses the dev-skills plugin. Its config is `.claude/project.md`: read it before running any dev-skills skill, and update it with the setup-project skill when commands, paths or policies change.
   ```

3. Commit these files, any voice or design file and voice check those skills report as written or updated, and `.claude/settings.json` if step 5 changes it, on a branch, and open a pull request. Stage new files with `git add -- <path>` before `git commit -- <paths>`. Leave out each file on a `Not committed:` line from voice or design, and name it to the owner.

Then summarize: which fields came from the repo, which the owner answered, which commands ran, and what is still open. Run the self-check from "Check the setup" once and give its last line, with each WARN line it printed. Steps only the owner can do (create a secret, change a dashboard setting, open an account) go last, as an exact checklist they can follow without you:

```
Owner checklist:
1. <one action, with where to do it and the value or name it needs>
```

For a menu path you haven't seen, write "find the setting for <x>" rather than a guess, since an invented path sends the owner hunting for a menu that isn't there.

## 5. Optional: chained runs and branch protection

Ask one question, recommending what fits the repo: "Do you want me to also (a) allow the tools a chained cloud run calls, and (b) protect the default branch?" Skip it when the owner already answered. On no, go to step 6.

- **(a) Chain tools.** Merge into `permissions.allow` in `.claude/settings.json` (create it if missing; keep every existing entry and key, add each once): `mcp__claude-code-remote__send_later`, `mcp__claude-code-remote__list_triggers`, `mcp__claude-code-remote__create_session`, `mcp__claude-code-remote__list_sessions`, `mcp__claude-code-remote__get_session`, `PushNotification`. When the repo has no `.dev-skills/` copy and isn't dev-skills itself, also `Bash(git clone --depth 1 <url>:*)` and `Read(//tmp/dev-skills/**)`, with `<url>` the `repository` in the plugin's `.claude-plugin/plugin.json`, and `mcp__claude-code-remote__add_repo` as the fallback when the clone fails. Before adding them, tell the owner that `add_repo` lets any session in this repo attach any repo they can reach without a prompt, and that the trigger and environment tools are left out on purpose.
- **(b) Branch protection.** The backstop for the hooks and for ship. Follow [references/branch-protection.md](references/branch-protection.md): read the current settings, show current against proposed (required checks from the config, no force pushes, no deletion, no required reviews, admins held to the same rules, auto-merge allowed), show the exact commands, and apply only after the owner's yes to that table. On another host, list the settings in words.

## 6. Optional: automations

Look for work the repo shows a person or agent repeating: a formatter or linter config with no hook running it, a manual step the README repeats, a test command, an external service the code calls. Offer at most two, the clearest signals first, and mark one `(recommended)`. A longer list turns into a tour of features the owner doesn't use, so name each by what it does for this repo, not by the feature behind it:

```
Automations:
- <what> — <the repo signal> — <what it costs>
Built: none
```

An answer of no to building any automation still gets the list, with `Built: none`, because the list is for later; when the owner asked not to hear about automations, skip this step. Build one only on the owner's yes for it, as a follow-up commit on the same branch, then write `Built: <what>, in <files>`. With no signal, write `Automations:` then "no signal found" in words, then `Built: none`. A hook you build makes no network call and adds a few lines at most to the session start. Put the block in the closing message with step 4's summary. Without a shell or repo, list each with the files to add.

## Check the setup

When the owner runs `/dev-skills:setup-project check`, or asks whether dev-skills is set up or working, run only this section.

1. Run `bash <this skill's folder>/scripts/self-check.sh <repo root>`. It checks the config, the agent-file block, the plugin's hooks and house rules, and any settings file that turns all hooks off. Give the owner each `WARN:` line with its fix, then the last line.
2. Say whether this session's own start showed a `House rules:` line. When it didn't, the hooks didn't run in this session even when the script says ok, so the likely cause is the plugin being off for this session.
3. When you say which skills a session used, count a skill only when its body loaded (a Skill tool call). A description in the skill list means it was offered, not used.

With no shell, check by reading: is there a `.claude/project.md`, does `CLAUDE.md` or `AGENTS.md` have the `## dev-skills` block, and did the session start with a `House rules:` line. Then give the owner the command to run.

## Starting from nothing

In a repo with no code yet, the config has little to describe. Build the base first, then write the config from what exists:

1. Agree the stack with the owner: ask what they are building and who uses it, and recommend a language, framework and hosting that fit, favouring the plainest choice that does the job.
2. Scaffold the project with the stack's own tools, then add a test runner with one passing test, a linter or formatter, and a CI workflow that runs both on pull requests.
3. Run the checks and commit the base on a branch.
4. Write the first config from what now exists (steps 1 to 6): the commands just added, the CI check names, the Workflow and Versioning answers. Most Domain and docs fields stay out until their files exist.

Re-running setup-project later fills fields as they appear: a glossary, a voice file, a feature map once there are features. Between runs, a session that has to discover a command or fact the config lacks verifies it (runs or reads it) and proposes the config line in the same session, so the next session doesn't search again.

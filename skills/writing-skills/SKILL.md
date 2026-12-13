---
name: writing-skills
description: "Use when writing a new skill or changing an existing one: its steps, description, references or scripts; when asked to write, edit, test or tighten a skill; when a skill didn't change what agents do; and when checking a set of skills against the rules."
---

# Writing skills

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

A skill is guidance a fresh agent follows. It earns its place only by changing what agents do, so the best evidence for a change is a run that shows the failure and a run that shows the fix.

The built-in skill-creator is a fine tool for drafting a skill and running evals on it. This skill adds what a shared plugin needs on top: where the guidance belongs, staying neutral to any one project, and the size and hygiene rules in [references/rules.md](references/rules.md).

Read `.claude/project.md` first: its Checks section names the hygiene check (Static row) and how to run a fresh agent (Scenario row), and its Stack notes may say where scenario fixtures live. Without them, use rules.md's by-hand commands and a subagent for each run.

**How much testing a change needs:**

- **A change to what a session does:** one realistic before-and-after run ([references/testing.md](references/testing.md)). Micro-tests of wording only when a run fails.
- **A wording-only change** (a typo, a broken link, a trim that keeps every rule) **or a change the owner directed:** no run. Say so in the commit.
- **A change that makes a skill longer** needs a failure seen in real project work, in any project, not only in one scenario run. Prefer removing or merging guidance to adding it.

## 1. Place it

Name the failure in one line: what agents do wrong today, and what they should do instead. Read rules.md's Placement group and decide where the fix goes:

- **A fact about one project** (a command, a path, a value) belongs in that project's `.claude/project.md`, not in a skill. Say so and stop: `No skill change: <the fact> belongs in .claude/project.md; run /dev-skills:setup-project.`
- **An installed skill outside the repo already covers it:** say which and stop. When the project needs that skill's rule held more firmly, the fix is the config value it reads. When it covers only part, write only the rest.
- **Otherwise** a new skill, or a change to one of the repo's skills or its references. Read the nearest existing skill as the house style.

## 2. Run the "before"

For a change to what a session does, give a fresh agent a realistic task the skill would be used for, with the skill as it is now (or without it, for a new skill), and quote what it did. testing.md says how to set the task and its pressures.

This run is what tells you what's actually missing, so it usually comes before you write. A draft written first is fine when you already have the failure from real work; still run the "before" against the current skill, so the "after" has something to beat.

- **It failed:** go on.
- **It already does the target:** the skill needs no change. Say so and stop.
- **No run could show the behaviour** (tools refused, nowhere to run it): say so; make the change only if the failure came from real work, and note the missing run in the commit.

## 3. Write it

Write only what the run or the real failure showed is missing, in the form that answers it:

| The failure | Form |
| --- | --- |
| skips a firm rule it knows, under pressure | **a firm rule** with what to do instead (only for the house rules' firm list; see [references/discipline.md](references/discipline.md)) |
| skips a default, and its own way worked as well | **no change**, or loosen the default and give its reason |
| doesn't do a step nobody stated | **steps** in order |
| gives output of the wrong shape, or leaves out a part | **a suggested shape** that names the parts |
| should act differently depending on a condition | **a conditional**, keyed to something the session can observe |

Follow rules.md's Description, Body, Size and Neutral groups as you write. Fixtures (practice-repo builders, prompts) go where the config says scenario fixtures live.

## 4. Check it

Run the config's Static check on your change, and on the base commit when it reports problems, so you fix only the ones you added. Run a `[check]` rule's by-hand command from rules.md when there is no Static row or it doesn't cover that rule. Then read the skill against rules.md, group by group, and fix what it breaks.

## 5. Run the "after"

Give a fresh agent the same task with the new guidance, and quote what it did. When it fails, fix the guidance and run again, micro-testing the wording as testing.md says. After three rounds that still fail, stop and say in the commit what still fails.

## 6. Commit

1. On the default branch, create a branch first: `git switch -c skill/<name>` (add `-2`, `-3` when taken).
2. Credit adapted material where the repo keeps credits (rules.md, Credit). Do what the repo's own instructions require of a skill change, such as a changelog line or a version bump.
3. Write the commit message to a file outside the repository: a subject in the project's commit style, then a short note on the runs: the task, what the "before" did, what the "after" did, and anything not run.
4. `git add -- <each file you wrote>`, then `git commit -F <message file> -- <those paths>`.

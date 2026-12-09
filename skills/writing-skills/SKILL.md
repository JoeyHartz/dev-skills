---
name: writing-skills
description: "Use when writing a new skill or changing an existing one: its steps, description, references or scripts; when asked to write, edit, test or tighten a skill; when a skill didn't change what agents do; and when checking a set of skills against the rules."
---

# Writing skills

A skill is guidance a fresh agent follows. It earns its place only by changing what agents do, so you see the failure before you write the fix.

Read `.claude/project.md` first. In its Checks section, the Static row is the hygiene check and the Scenario row is how to run a fresh agent; its Stack notes may say where scenario fixtures live. A missing config, or a missing field, is no stop: use rules.md's by-hand commands for the hygiene check, a subagent for each run, and the test record for the prompts.

Keep one notes file for the whole run, in a scratch or temp folder outside the repository. Its first lines are `Target: <the file path the change goes in>`, `Guess: <the failure you expect>` and, when an installed skill outside the repo covers part of the target, `Overlap: <skill> covers <part>`; under them sits the test record from [references/testing.md](references/testing.md), filled in as the steps go.

**Hard limits**, each with what to do instead:

- No guidance is written before the control run. Run it first; a wording-only change records `- Control run: none — wording only` instead.
- No prohibition answers a shape or omission failure. Use a recipe for the wrong shape or a step nobody stated, and a template slot for a missing part.
- No run result goes in the record that the session didn't see. Quote what the run did; a run not made goes under `Not tested:`.

## 1. Place it

Name the failure you expect in one line: what agents do wrong today, and the target, what they should do instead. It is a guess until the control run shows it, so it goes on the notes file's `Guess:` line, not in the record.

Read [references/rules.md](references/rules.md), its Placement group, and decide where the fix goes: a new skill, a change to one of the repo's own skills or its references, or a fact in the project's config. A config fact is not a skill change: tell the person the fact belongs in `.claude/project.md` and that `/dev-skills:setup-project` updates it, print this line, filled in, and stop:

`No skill change: <the fact> belongs in .claude/project.md; run /dev-skills:setup-project.`

When an installed skill outside the repo (another plugin's) already covers the target, print this line, filled in, and stop:

`No skill change: <skill name> already covers <the target>.`

When the project needs that skill's rule held more firmly, the fix is the config value that installed skill reads (for example, a row in the config's Checks), never the procedure itself: print the config-fact line above with that value, and stop.

When such a skill covers only part, the target is the part it doesn't cover; add the line `Overlap: <skill> covers <part>` to the notes file.

Read the existing skill nearest the job, in full, as the house style: its opening, its hard limits, its step headings and its done-whens.

Done when the notes file holds the `Target:` and `Guess:` lines (and `Overlap:` for a partial cover) and the record's first line; or, for a config fact or a target an installed skill covers, its `No skill change:` line is printed.

## 2. Run the control

Read [references/testing.md](references/testing.md), "The control run" and "How to run them", and run it: a fresh agent, a realistic task with its pressures, no new guidance (for a change, the skill as it is now).

Write the `- Control run:` line in the notes file, quoting what the agent did. When it failed, write the `- Failure:` line from that quote.

- **It failed:** go to step 3. With several control runs that disagree, the control failed if any run that showed the behavior failed; quote that run.
- **It passed:** write nothing in the repository. Print the record with the control-passed lines from testing.md's "The test record", copied exactly, ending on the `No skill change:` line, and stop.
- **No control run could show the behavior** (its tools were refused, or there is nowhere to run it): leave no file from this run in the repository. Print the record with the control-not-made lines from testing.md's "The test record", copied exactly, ending on the `No skill change:` line, and stop.
- **The change doesn't alter what a session does** (a typo, a broken link, a size trim that keeps every rule): run no control. Write the four `none — wording only` lines from testing.md's "The test record", copied exactly, and go to step 4.

Done when the notes file holds the `- Control run:` and `- Failure:` lines, quoting the agent or reading `none — wording only`; or the control-passed or control-not-made record is printed.

## 3. Pick the form

Match the form to the failure the control run showed:

| The control run | Form |
| --- | --- |
| skips a rule it knows, under pressure | **prohibition**, with the positive target beside it and the rationalizations from the runs |
| doesn't do a step nobody stated | **recipe**: the steps in order, each with its done-when |
| gives output of the wrong shape | **recipe** that states the parts in order |
| leaves out a required part | **template slot** |
| should act differently depending on a condition | **conditional**, keyed to something the session can observe |

For a prohibition, read [references/discipline.md](references/discipline.md) before you write it. When a pressure run in step 6 still skips a recipe's step, the agent now knows the rule and skips it: read discipline.md, add a prohibition for that step, and change the `- Form:` line to `prohibition`. A prohibition already in the skill that answers a shape failure is replaced by a recipe. A real exception to a rule is its own conditional, never a nuance clause ("don't X unless it matters").

Done when the notes file holds the `- Form:` line, naming one of the four forms and the failure it answers.

## 4. Write it

Write only what the control run showed is missing. Follow rules.md's Description, Body and Size groups as you write; in short:

- The description says when to use the skill and never summarizes the steps.
- Steps are numbered `## <n>. <name>`, each ending on a `Done when` that something the session leaves behind can show.
- Hard limits sit in one section, each paired with what to do instead.
- Another skill is called by name: "Call the Skill tool with `<name>`".
- Report labels and fixed strings are written out in full, and the step says to copy them exactly.
- Detail only some runs need goes in `references/`, behind a pointer that says when to read it.

Save fixtures (practice-repo builders, prompts) where the config says scenario fixtures live. With no such place, the task goes on the `- Control run:` line and the pressures on the `- Pressure run:` line.

Done when the skill's files exist and each step in them ends on a `Done when`.

## 5. Check it

Run the config's Static check. Run a `[check]` rule's by-hand command from rules.md when there is no Static row, or when the Static check doesn't cover that rule. Fix what it reports and run it again.

Then read the skill against every rule in rules.md, group by group: Placement, Description, Body, Size, Neutral, Scripts, Credit. Fix each rule it breaks.

Write the `- Hygiene:` line: the command, then its result line.

Done when the Static check prints 0 problems and each by-hand command run shows its rule holds (with no Static row, the by-hand commands alone), the `- Hygiene:` line is in the notes file, and each rules.md group has been read against the skill.

## 6. Pressure-test, record and credit

For a wording-only change, skip the run: the record already says `none — wording only`.

Otherwise read testing.md, "The pressure run" (for a recipe of output parts or a template slot, "Application runs") and "Reading the results", and give a fresh agent the same task with the new guidance. Write the `- Pressure run:` line, quoting what it did.

When it fails, fix the guidance and run it again, micro-testing the wording as testing.md says, and add `micro-test: <n> runs per wording` to the `- Pressure run:` line, after the pressures. A prohibition is micro-tested even when it passes. Stop after three rounds of fixes; the record then says `failed` on the `- Pressure run:` line, and `- Not tested:` says what still fails and why you stopped. Commit the skill all the same, as below: the record tells review it failed.

Credit any material the skill adapts from another project, by rules.md's Credit group.

Fill in `- Not tested:` (`none`, each run not made and why, or what still fails and why you stopped), then commit:

1. When the current branch is the default branch, create a branch for the skill first: `git switch -c skill/<name>`. When that name is taken, use `skill/<name>-2`, then `-3`, and so on. The default branch is the config's `Default branch`; with no config or no such line, the branch `origin/HEAD` names; with no `origin/HEAD` either, `main`, then `master`, whichever exists first.
2. Write the commit message to a file outside the repository: a subject line in the project's commit style, a blank line, then the record from the notes file without its `Target:`, `Guess:` and `Overlap:` lines.
3. `git add -- <each file created or changed>`, including fixtures and the credits file.
4. `git commit -F <message file> -- <those paths>`.

Print the record, without its `Target:`, `Guess:` and `Overlap:` lines, as the last thing in your reply.

Done when the commit exists on a branch that isn't the default branch, with the record in its body (`git log -1 --format=%B` shows it), or a `No skill change:` line was printed in step 1 or 2.

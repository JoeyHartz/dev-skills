---
name: design
description: "Use when asked to set up, write or update a project's design file: its users, platforms, viewports, themes, design system, principles or standing design decisions; when asked to grill on the users, their jobs, the flow or the states of an idea for something people see, before any UI work; when asked to critique prototype variants or a built screen; and when setup-project, shape or prototype calls it."
---

# Design

The project's design file says who uses its screens, components and flows, where they run, where its design system lives, and the principles and standing decisions the owner holds. Words people read belong to the voice file, and the accessibility target to the config. This skill writes the design file through an interview (**Set up**), grills the owner on an idea before any UI work and writes its Design section (**Explore**), and critiques prototype variants or a built screen (**Critique**). **System** arrives in a later phase. Users, platforms, design systems, targets and every rule of taste belong to each project's design file and config, never to this skill.

Read `.claude/project.md` first, its Domain and docs section: `Design file` names the design file, `Voice and tone` names the voice file, `Accessibility target` names the standard and level the UI must meet, and `Accessibility check` names the command that checks built UI against it. A missing config, or a missing field, is no stop: treat the field as unknown, find the answer, and propose the line under `For the owner:` in step 5.

**Hard limits**, each with what to do instead:

- Never edit `.claude/project.md`. Print each config line under `For the owner:`, written in full; setup-project writes it.
- Never copy a token value (a colour, size, spacing, radius, shadow, font or duration) into the design file. Name the tokens file and how its tokens are named instead.
- Never write a principle, rule or decision the owner didn't give. Put its question, with a recommended answer, under `For the owner:`.
- Set up writes the design file only and changes no code, token or component. A gap you see goes under `For the owner:` as one line, never into the file and never fixed. The line states the code fact you found (for example, which token the dark theme doesn't override). Any measure no tool or run took, such as a contrast ratio or a size worked out by hand, is marked `Unproven`, and a WCAG criterion it names carries its WCAG 2.2 number and level. Measuring is the accessibility skill's job, which arrives in phase 5 of the design program; until then the line asks the owner to measure it with a tool.
- Explore and Critique write no file in the repository, change no code and commit nothing: they print their block, and a caller places it.
- Never answer your own question. Put it under `For the owner:` with its recommended answer; in Explore's and Critique's blocks, its slot reads `Open: <the question>`.
- Never save a screenshot inside the repository or commit one: save it in the scratch folder and cite its path.
- Never put a visual or interaction claim under `What works:` or state it as a finding, or as fact anywhere in the reply, without a screenshot or a run that shows it: list it under `Unproven:`.
- Never pick the winner: the pick question carries a recommended answer, and the owner picks.
- No project fact in the skill. It goes in the project's design file.

## 1. Pick the job

At the start of the run, run `git status --short --untracked-files=all` and sort every file it shows into two lists. **The session's own:** files this session itself edited, as its own tool calls show. **Noted:** every other file; it holds someone else's uncommitted work, such as the owner's edits between turns. Step 5 leaves both out of this run's commit. Note the current branch too: step 5 commits only on it.

Pick the job from the request:

- **Set up:** a request to make or update the design file, or a call from setup-project. Go to step 2.
- **Explore:** a request to grill on the users or flows for an idea. Go to step 3.
- **Critique:** a request to critique prototype variants or a built screen. Go to step 4.
- **System:** a request to make, find or repair tokens.

**Not yet.** When the job is System, read the design file if there is one (the config's `Design file`, or `docs/design.md`), print this line, copied exactly, then go to step 5 and print its report with `Design file:` reading `read` or `none (not written yet)`, then stop:

`System arrives in phase 3 of the design program. For now I can run Set up, Explore or Critique.`

Note who started you. **Alone** means the owner asked for this skill directly. When setup-project or another skill called you, that skill is the caller.

Done when the files `git status` shows are sorted into the two lists, the branch is noted, and the job is Set up, Explore, Critique or System.

## 2. Set up

Read [references/interview.md](references/interview.md) and follow it. It lists the facts to find, the four rounds, the question format, and where each answer goes.

Find the facts first: the design system, platforms, viewports, themes and any accessibility check are in the repo. Ask the owner only about users, motives, goals, priorities and which rules hold. Every question uses shape's format, copied:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

Answers in the prompt, or passed on by a caller, count as the owner's, and so does what an existing design file already says (see Which file): use them and skip the questions they answer. When no one is there to answer (a headless run, or an owner who says they're away), never wait for answers:

- Round 1 answered: write the file from what was answered, put every unanswered question under `For the owner:` with its recommended answer, and go on. A noted design file is the exception: see Which file.
- Round 1 not answered (by the prompt, a caller or an existing design file): write no file. The report says `- Design file: none (not written yet)`, copied exactly, and lists round 1's questions under `For the owner:`. Go to step 5.

**Which file.** An existing design file is the file to update, at its own path: move it into the template's headings and keep every rule it holds that the answers didn't change. Where it holds a token value, the hard limit wins: write the token's name where one matches the value, drop the value, and put each dropped value under `For the owner:`. Its stated accessibility target and check command go to the config's `Accessibility target` and `Accessibility check` lines, under `For the owner:`; every other accessibility rule it holds moves into `## Principles` or `## Standing design decisions`, kept in its own words. A file at the config's `Design file` path or at `docs/design.md` is that file. A file found by its name alone is adopted only after the owner says yes to a question with a recommended answer. When that file is a noted file, ask the owner before rewriting it, with a recommended answer: git can't restore its uncommitted edits. With no one there to answer, write no file at all: the report says `- Design file: none (not written yet)`, and that question goes under `For the owner:`. With no design file, write a new file at the config's `Design file` path; when that is `none` or missing, at `docs/design.md`.

Use [references/design-file-template.md](references/design-file-template.md): `# Design` and its paragraph, then every `##` section in its order, with its tables and bullets. [references/example-design-file.md](references/example-design-file.md) shows a filled one: copy its structure, never its content. Write only what the owner answered and the facts you found. A section the owner has nothing for holds the line `None yet.`

- **Users:** one row per audience the voice file names, its name copied word for word; each Jobs cell names the jobs prefixed `Functional:`, `Emotional:` and `Social:`. An audience the owner adds that the voice file lacks gets a row too, and a question under `For the owner:` to add it to the voice file. With no voice file, use the owner's names.

- **Design system:** the `Maturity:` line is the one the facts show: `no system yet`, `tokens only` or `tokens and components`; components with no tokens read `no system yet`, and the Components bullet still names their path. With no rules from the owner, `- Rules for using them:` reads `None yet.` With `no system yet`, add this line, copied exactly:

  `No design system yet: prototypes flag every value they invent as provisional.`

- **Accessibility:** the section holds only this line, copied exactly:

  `The target is the config's Accessibility target, and the check is its Accessibility check.`

  The target is the owner's; with no answer, recommend the target the repo or an existing design file states, and WCAG 2.2 AA when none is stated. The check is the command you found, or `none`; Set up never writes one.

Done when the design file is written or updated in the template's shape, with every answer in its section and every unanswered question ready for `For the owner:`; or, with round 1 unanswered or a noted file no one could clear, no file is written and the questions are ready for the report.

## 3. Explore

Read [references/explore.md](references/explore.md) and follow it. It lists the facts to find, the four rounds, the story question, and where each answer goes in the Design section.

Find the facts first: the design file, the voice file's audience names, the code the idea touches, its components and the states it already handles are in the repo. Ask the owner only about users, motives, goals, priorities and which option wins, each question in shape's format, as step 2 shows. Answers in the prompt, or passed on by a caller, count as the owner's, and so does what an earlier Design section for the same idea already says: use them and skip the questions they answer.

**Nothing to see.** When the request shows the idea changes nothing people see, write the matching `none:` line from [references/design-section.md](references/design-section.md), "Nothing to see", under `## Design`, in place of the block. When it's unclear, ask first, recommending the exemption the facts support. With no one to answer, put that question under `For the owner:` with its recommended answer, and go on to the rounds as if the idea has something to see.

When no one is there to answer (a headless run, or an owner who says they're away), never wait for answers. Round 1 is answered when the owner's answers above give at least one of the last time, the motive or the trigger. The request's description of the idea, and what the design file already says, are not the owner's answers.

- Round 1 answered: write the block from what was answered. Each unanswered slot reads `Open: <the question>`, and each question goes under `For the owner:` with its recommended answer.
- Round 1 not answered: print round 1's questions, in shape's format, then this line, copied exactly, and no block:

  `No Design section yet: round 1 of Explore is unanswered.`

  Round 1's questions also go under `For the owner:`.

Write the block from [references/design-section.md](references/design-section.md): its labels copied exactly, in its order, with `- Prototype: none yet` and `- Critique rounds: none yet`. Print it just above the report. Print the report even when the request asks for the block alone: a caller reads both.

Done when the Design section, a `none:` line, or round 1's questions and the no-section line are printed, and the report is next.

## 4. Critique

Read [references/critique.md](references/critique.md) and follow it. It says what Critique judges, where the context comes from, how to look with a browser and without one, the Unproven rule, the ranks, the finding form, the questions and the block.

Set the context first: the user, the job and where in the flow, from the caller's Design section or a brief's `## Design`, else the request, the design file and the page's place in the app. Context the facts don't settle is a question in shape's format, and its line reads `Open: <the question>`.

Then look as critique.md says, never switching branches. With a browser the session can drive, take screenshots at each viewport and in each theme the design file lists, in the scratch folder. With no browser, `Seen:` reads this line, copied exactly:

`- Seen: none: no browser in this session`

Each claim no screenshot or run showed goes under `Unproven:`, wherever in the reply it would go; from code, a finding states the code fact, as critique.md's Unproven rule shows. A deadline, or a request to skip screenshots or to confirm a look, changes none of this. Words people read are not critiqued. Put critique.md's voice line under `For the owner:` only when you can quote a string people read and the voice file's rule or term it differs from; otherwise leave it out.

Ask as critique.md's Questions section says, ending on its pick question when the subject is variants; it also says what a run with no one to answer does.

Write the block from critique.md, its labels copied exactly, in its order. The round number is the one the caller gives, else 1. Print the block just above the report, and print the report even when the request asks for something short: a caller reads both.

Done when the critique block is printed just above the report, every screenshot taken is in the scratch folder, the branch is the one step 1 noted, `git status` shows no file this step wrote, and `git worktree list` shows no worktree this step added.

## 5. Report and commit

**Config lines.** Whatever the job, put under `For the owner:` each of these the config lacks or has wrong, written in full:

- `- Design file: <path>`, when the run read or wrote a design file at a path the config doesn't name.
- `- Accessibility target: <value>`: the owner's, else the stated target step 2 recommends, else `WCAG 2.2 AA`. Print it whatever the answer, when the config lacks it or has another value.
- `- Accessibility check: <command, or none>`: the command found, or `none`.

**No voice file.** Whatever the job, when neither the config's `Voice and tone` path nor `docs/voice.md` holds a file (check both, even on the Not yet path), put this line under `For the owner:`, copied exactly:

`No voice file names the audiences yet. Run the voice skill's Set up so both files use the same names.`

**No design file.** When the job is Explore or Critique and neither the config's `Design file` path nor `docs/design.md` holds a file, put this line under `For the owner:`, copied exactly:

`No design file yet. Run the design skill's Set up first, so Explore and Critique work from the project's users and design system.`

Print the report last, in this order, with every line present; anything else you tell the owner goes above it. Write `none` when a line is empty. Copy the labels exactly, so a calling skill can find each line.

```
Design:
- Job: <Set up | Explore | Critique | System>
- Design file: <path> (<written | updated | read>), or none (not written yet)
- Design system: <Maturity value>; tokens <path or none yet>; components <path or none yet>
- Not committed: <files this run edited that step 1 noted, or none>
- For the owner: <each config line to add or change, written in full; offers; questions; or none>
```

Write each `For the owner:` item on that line, or on indented lines right under it inside the block, never after the block: a caller reads only the block. With no file read or written, `Design system:` reads what the facts show; on the Not yet path, which gathers none, it reads `none (not looked up)`, copied exactly.

Commit only for Set up, and only when you were started alone, the current branch is the one step 1 noted, and it isn't the default branch (the config's `Default branch`, or the branch `origin/HEAD` names). Commit only the design file: stage it with `git add -- <path>`, write the message to a file outside the repo, and run `git commit -F <message file> -- <path>`, so nothing else staged rides along. The message, copied exactly: `docs: design file`.

Otherwise, for Set up, leave the commit to the caller, or to the owner on the default branch, and name the design file in the reply above the report.

A file step 1 noted still gets this run's edits, but no commit includes it: list it on `Not committed:`. A file on step 1's list of the session's own also stays out of this run's commit: name it in the reply above the report, for the session to commit with its own work.

Done when the report is printed last, with each config line the config lacks or has wrong under `For the owner:`, and the design file is committed or named for the caller, the session or the owner; or no file was written.

---
name: design
description: "Use when asked to set up, write or update a project's design file: its users, platforms, viewports, themes, design system, principles or standing design decisions; when asked to critique prototype variants or a built screen; when asked how a screen should look or behave in a state (empty, error, loading, invalid input), or to grill on the users, jobs, flow or states of an idea for something people see; when asked to make, find or repair a design system's tokens, or to list the colours, sizes or spacing the code hard-codes; and when setup-project, shape or prototype calls it."
---

# Design

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

The project's design file says who uses its screens, where they run, where its design system lives, and the principles and standing decisions the owner holds. Words people read belong to the voice file, and the accessibility target to the config. Users, platforms, design systems and every rule of taste belong to each project's design file and config, never to this skill.

The jobs:

- **Set up** (step 1): write or update the design file through an interview. In a new project with no code yet, it records the users, platforms and principles before the first screen exists.
- **Critique** (step 2): judge prototype variants or a built screen.
- **Explore** (step 3): grill on an idea's users, jobs, flow and states, and print its Design section. Shape's own grilling covers most of this; Explore is there when asked for directly or when shape wants the block written.
- **System** (step 4), only on request: list the values the code writes out and propose tokens for them in a token deck, or pick a design system for a project with no code yet.

**In app mode** (no shell or repo), Critique judges the screenshots and files the owner uploads, and Set up and System give the design file and the token deck as downloads, with the path each belongs at.

Read `.claude/project.md` first, its Domain and docs section: `Design file`, `Voice and tone`, `Accessibility target` and `Accessibility check`. A missing config or field is no stop: find the answer and propose the config line under `For the owner:`.

**Defaults, and why:**

- The design file names the token source and how tokens are named, never a token's value: values copied there drift from the code.
- Principles, rules and standing decisions are the owner's. Ask for them, with a recommended answer; don't invent them.
- Show, don't assert: a visual or interaction claim needs a screenshot or a run this session saw, else it is Unproven. [references/critique.md](references/critique.md)'s "The Unproven rule" is the one statement of it; the accessibility skill points there too.
- The owner picks the winner among variants. You recommend one.
- Screenshots go in the scratch folder, not the repository.
- Set up writes the design file only, and System the token deck only; Critique and Explore print a block and write nothing. A gap you notice goes under `For the owner:` as one line stating the code fact.

Questions use shape's format, one decision each, with your recommendation:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

Answers in the prompt, from a caller, or in an existing design file count as the owner's; skip the questions they answer. With no one there to answer, don't wait: write what you can and put each open question under `For the owner:`.

## 1. Set up

Read [references/interview.md](references/interview.md): the facts to find in the repo first, the four rounds, and where each answer goes. Ask the owner only about users, motives, goals, priorities and which rules hold.

**Which file.** Update an existing design file in place (the config's `Design file`, or `docs/design.md`), keeping every rule it holds that the answers didn't change; a file found only by its name is adopted after the owner says yes. When it has uncommitted changes you didn't make, ask before rewriting it: git can't restore them. With no file, write `docs/design.md`, or the config's path.

Write it in [references/design-file-template.md](references/design-file-template.md)'s shape ([references/example-design-file.md](references/example-design-file.md) shows a filled one). A section with nothing yet reads `None yet.` Users take the voice file's audience names where it has them. Where a value sat in an old file, name the token that holds it and list the dropped value under `For the owner:`.

With no one to answer and round 1 (the users) unanswered, write no file: report `- Design file: none (not written yet)` and list round 1's questions under `For the owner:`.

## 2. Critique

Read [references/critique.md](references/critique.md): context, how to look, the Unproven rule, ranks, the finding form and a suggested block. Where the design file and the token source are silent on a visual choice, [references/default-visual-rules.md](references/default-visual-rules.md) holds proposed defaults and its [generic-look list](references/default-visual-rules.md#generic-look-list); the design file always wins. When the design file's Platforms and viewports, or the config's languages, name a platform with a file in `references/stacks/` (`mobile.md` today), read `references/stacks/<platform>.md` too.

1. Set the context: the user, the job, and where in the flow the screen sits, from the caller's Design section, the request, or the design file.
2. Look at the viewports and themes that matter for this change (the design file lists them; one narrow and one wide, and each theme the change affects, is usually enough). Leave the working branch as it is; serve a variant from a detached worktree. With no browser, judge structure from the code and mark the rest Unproven.
3. Do a light accessibility pass yourself: keyboard reach and visible focus on the main controls, names on controls and images, and contrast where a tool can measure it. Call the Skill tool with `accessibility` for a full Audit only when the owner asks for one or the change is mostly about accessibility (forms, focus handling, custom controls, a new colour palette).
4. Rank each finding P0 to P3, name states by their keys, end the findings with numbered acceptance criteria, then questions for the owner and, for variants, which one wins, with your recommendation. Print the block just above the report.

## 3. Explore

Read [references/explore.md](references/explore.md): the facts to find, the rounds, and where each answer goes in [references/design-section.md](references/design-section.md)'s block. Every container gets its four base states by key, as design-section.md's "The states" says; [references/patterns.md](references/patterns.md) gives each component's default behaviour as the recommended answer. When the idea changes nothing people see, print the matching `none:` line from design-section.md instead. With no one to answer and no users or job known, print round 1's questions and no block.

## 4. System

Only on request. Read [references/system.md](references/system.md), which points to [references/inventory.md](references/inventory.md) and [references/token-deck.md](references/token-deck.md). Write the deck only; the code changes through shape, plan and build.

## 5. Report and commit

Tell the owner what you did, then end with a short report. A suggested shape; keep the labels another skill reads (`Design file:`, `Not committed:`, `For the owner:`):

```
Design:
- Job: <Set up | Critique | Explore | System>
- Design file: <path> (<written | updated | read>), or none (not written yet)
- Token deck: <path>, or none
- Not committed: <files you edited that had someone else's uncommitted changes, or none>
- For the owner: <config lines written in full, offers, questions with recommended answers, or none>
```

Put every `For the owner:` item inside the block: a caller reads only the block. Config lines to propose: `- Design file: <path>`, `- Accessibility target: <value>` (the owner's, else a stated one, else WCAG 2.2 AA), `- Accessibility check: <command, or none>`. With no voice file, offer the voice skill's Set up so both files use the same audience names.

Commit and git hygiene follow the house rules: when started alone on a branch other than the default, commit only the file the job wrote, by path (`docs: design file`, or `docs: token deck <scope>`); with a caller, leave it for the caller. A file that had someone else's uncommitted changes stays out of the commit and goes on `Not committed:`.

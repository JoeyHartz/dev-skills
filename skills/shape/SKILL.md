---
name: shape
description: Use when the owner asks to shape, spec or brief an idea before building; when they say grill me, grill with docs, stress-test this, "let's figure this out" or "let's think through how this should work"; and before planning work that needs more than one session.
---

# Shape

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Turn an idea into a brief a builder can follow without guessing. You grill the owner with the project's docs open: facts are your job, decisions are theirs. The output is a phased brief, saved in the repo, with every decision the owner made and every term settled in the glossary.

Read `.claude/project.md` first. It names the glossary, decision records, voice file and the Workflow paths (where specs, plans and the progress log live). With no Workflow section, ask the owner to run `/dev-skills:setup-project` before step 4. With no glossary, offer to start one at `CONTEXT.md` in the first round.

**A brand-new project.** In an empty repository, or one with no stack chosen yet, the frontier starts with the stack, and the brief's first phase sets up the stack, a test runner, the first checks and CI. Once that phase merges, setup-project records them in the config.

**Other callers.** When plan calls you for a change's design part, do only what [design-part.md](references/design-part.md)'s "Plan as caller" says; for the design part of a phase of an existing brief, its "A brief's phase". When voice or design calls you with a copy deck or token deck, also read [decks.md](references/decks.md): it changes steps 2, 4 and 5.

## 1. Read before you ask

Read the glossary, the decision records the idea touches, the locked decisions and tried-already log the config names, any earlier brief or progress log for the same program, and the code the idea would change. For a wide search, an Explore subagent can bring back conclusions with file paths.

Keep four lists in your working notes:

- **Known:** facts the code and docs settle, each with its source.
- **Frontier:** questions only the owner can answer: goals, priorities, trade-offs, wording people will read, what's out of scope.
- **Conflicts:** where the idea contradicts the glossary, a decision record or the code as built.
- **Found along the way:** bugs or gaps near the idea the owner didn't mention. Each becomes a question: fix it in this program, or leave it?

## 2. Grill the frontier

Ask in rounds of up to four questions, most consequential first, one decision per question, each leading with your recommended answer and one line of why, worded so "yes" accepts it. AskUserQuestion suits answers that fit choices. A suggested shape:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and why>
```

After each round, move answered items off the frontier and add the questions the answers opened. Along the way:

- **Words and decisions.** When a term is settled or changes meaning, or the owner decides something hard to reverse, call the Skill tool with `domain-docs` with them: it updates the glossary and decision records in the project's own formats. A term the idea uses that the glossary lacks is a question.
- **What people see.** When the idea changes what people see and its layout or flow is still open, follow [design-part.md](references/design-part.md). It recommends a prototype; the owner can decline in one answer.
- **Logic.** When a frontier question is whether a state model or flow holds up, recommend a logic prototype. On yes, call the Skill tool with `prototype`, saying shape is the caller. Its Winner and Why become the owner's decision, with its `Kept on:` line beside it in the brief; `Winner: none` leaves the question for the next round.
- **Voice.** When the frontier has wording people read and the project has no voice file, or the idea adds an audience the voice file doesn't name, voice's Set up helps before you write the brief's wording (call the Skill tool with `voice`, saying shape is the caller, and again with the owner's answers to finish it).
- **Items for the owner.** Each `For the owner:` item domain-docs or voice returns becomes a question in the next round.
- **Conflicts.** When an answer conflicts with a decision record or the code, say so plainly and ask which wins.

Go on until the frontier is empty and the owner confirms nothing is left to decide. With no one to answer, print the open questions, each with its recommended answer, and write no brief.

## 3. Check it from the builder's seat

Dispatch a fresh subagent with no history from this conversation, on the config's strongest tier, with the draft brief (step 4's shape, filled so far), the glossary and config paths, and the prompt in [builder-check.md](references/builder-check.md). Answer the questions the code settles yourself, with a source; put the rest to the owner as one more round.

## 4. Write the brief

Use [brief-template.md](references/brief-template.md). Save it where the config says specs live, as `<date>-<program>-design.md`, and create the progress log beside it from [progress-log-template.md](references/progress-log-template.md).

- Number every point, so plans and reviews can cite them.
- Keep the owner's decisions apart from the builder's calls; each decision says what and why.
- `## Design` holds the design part's Design section, with the answers from its rounds, or its `none:` line. When the idea plainly changes nothing people see, write `none: no change to what people see.`
- Name anti-goals: what this program deliberately won't do.
- Each phase is one session and one pull request, ending on a "Done when" a person can check. A one- or two-session change doesn't need a phased brief at all.
- Global constraints are the rules every phase holds; plans copy them and reviews check against them.
- Words people will read are written out in full, following the voice file when there is one.

## 5. Confirm and hand off

Show the owner the phase list with each "Done when", and the anti-goals, and ask whether this is the program to build.

On yes, commit on a branch the brief, the progress log and the files the step-2 skills wrote or changed (with any config lines the owner accepted), leaving out any file a report listed under `Not committed:` (house rules: name each to the owner), and open a pull request titled `Brief: <program>`. Then tell the owner the next step is planning phase 1: call the Skill tool with `plan` when they want to go on in this session, or give them the kickoff from the brief's How to work section.

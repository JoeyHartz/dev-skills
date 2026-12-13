---
name: shape
description: Use when the owner asks to shape, spec or brief an idea before building; when they say grill me, grill with docs, stress-test this, "let's figure this out" or "let's think through how this should work"; and before planning work that needs more than one session.
---

# Shape

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Turn an idea into a brief a builder can follow without guessing. You grill the owner with the project's docs open: facts are your job, decisions are theirs. The output is a phased brief, saved in the repo, with every decision the owner made and every term settled in the glossary.

Read `.claude/project.md` first. It names the glossary, decision records, voice file and the Workflow paths (where specs, plans and the progress log live). With no Workflow section, ask the owner to run `/dev-skills:setup-project` before step 4. With no glossary, offer to start one at `CONTEXT.md` in the first round.

**A brand-new project.** In an empty repository, or one with no stack chosen yet, the frontier starts with the stack, and the brief's first phase sets up the stack, a test runner, the first checks and CI. Once that phase merges, setup-project records them in the config.

**A big, foggy effort.** When the idea spans many sessions and the way there isn't clear yet, name the destination and the smallest version that reaches its goal first, and ask whether building that would show more than planning it: if so, that build is the first phase (after the setup phase, in a brand-new project). A question in scope but not yet sharp enough to ask goes in the brief's `Not yet specified:` list, not into a phase, so no phase is built on a guess.

**A quick read.** When the owner wants a quick read rather than a brief, read only what the idea touches, not all of step 1, then give step 2's quick take.

**Other callers.** When plan calls you for a change's design part, do only what [design-part.md](references/design-part.md)'s "Plan as caller" says; for the design part of a phase of an existing brief, its "A brief's phase". When voice or design calls you with a copy deck or token deck, also read [decks.md](references/decks.md): it changes steps 2, 4 and 5.

## 1. Read before you ask

Read the glossary, the decision records the idea touches, the locked decisions and tried-already log the config names, any earlier brief or progress log for the same program, and the code the idea would change. For a wide search, an Explore subagent can bring back conclusions with file paths.

Before the first round, look for the idea by concept, not by its words: code that already does it under another name is already built, and an approach the tried-already log or a decision record dropped before this session is already rejected (one dropped in this session is a Decision). Each becomes a question for the owner (use what's there, or what has changed since) and a line in the brief's `## Already built or rejected`, so nobody rebuilds it by accident. When the idea rests on a claim about how the code behaves, such as a bug, reproduce it first, since a brief built on a wrong claim fixes the wrong thing.

When the idea needs something the project doesn't have, spend a short, fixed time on prior art: does the platform or a maintained library already do most of it? Then decide; the search serves the choice. A fact from outside the repo (an API's behaviour, a limit, a price) comes from its primary source (official docs, source code, a spec), cited beside it, after a look for evidence against it; with no web access, it stays a question. When the reading runs past a few facts, save it with its citations beside the brief in the specs folder, so the brief cites it instead of repeating it and the next session doesn't redo it.

Keep four lists in your working notes:

- **Known:** facts the code and docs settle, each with its source and its class: **stated** (the owner or a document says it), **observed** (seen in the code or a command's output), **sourced** (a cited primary source) or **inferred**. Only the first three support a decision, because an inference can be wrong in ways nobody checked; an inferred fact becomes a question or a check. Code shows what it does, not why.
- **Frontier:** questions only the owner can answer: goals, priorities, trade-offs, wording people will read, what's out of scope.
- **Conflicts:** where the idea contradicts the glossary, a decision record or the code as built.
- **Found along the way:** bugs or gaps near the idea the owner didn't mention. Each becomes a question: fix it in this program, or leave it?

## 2. Grill the frontier

Ask in rounds of up to four questions, most consequential first, one decision per question, each leading with your recommended answer and one line of why, worded so "yes" accepts it. Every choice includes the smallest option (do nothing, reuse what exists, or defer), and you recommend it unless you can name a concrete case where it fails, so scope stays small; when you recommend more, say what it adds, and test each answer for a smaller one. AskUserQuestion suits answers that fit choices. A suggested shape:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and why>
```

After each round, move answered items off the frontier and add the questions the answers opened. Along the way:

- **Words and decisions.** When a term is settled or changes meaning, or the owner decides something hard to reverse, call the Skill tool with `domain-docs` with them: it updates the glossary and decision records in the project's own formats. A term the idea uses that the glossary lacks is a question.
- **"Should" and "might".** Each one in a requirement becomes a decision or a recorded deferral, so the builder doesn't guess.
- **"What would you do?"** When the owner asks it back, read what the choice touches, define its terms, give each option's cost and how hard it is to undo, and recommend one.
- **Bets.** For each direction still open, name what it bets is true and the cheapest test of it (a question, a spike, a prototype), riskiest first.
- **Ideas you raise.** An idea the owner didn't ask for carries a basis they can check: a file and line, named prior art, or the argument written out. When you rank several, first have a fresh subagent try to refute each (in app mode, a separate second read), and rank only the ones that survive: the author of an idea is the worst judge of it.
- **A quick take.** For a quick read (above), give three short views (systems, user, risk), where they agree, the main tension, and one next step: build it now, shape it, or find something out first.
- **A costly choice.** For a choice that is costly and hard to reverse, offer a lens round: unlike the quick take's three views, each lens writes its position before seeing the others, and the real clashes get one challenge round. On yes, follow [lens-round.md](references/lens-round.md) and put its block in the brief. With no one to answer, skip it unless the owner asked for it, because it costs several subagent runs.
- **Someone else's answer.** When only someone other than the owner can answer, ask the owner who it goes to and what they need back, write the questionnaire from [questionnaire.md](references/questionnaire.md), and go on with the rest of the frontier.
- **What people see.** When the idea changes what people see and its layout or flow is still open, follow [design-part.md](references/design-part.md). It recommends a prototype; the owner can decline in one answer.
- **Logic.** When a frontier question is whether a state model or flow holds up, recommend a logic prototype. On yes, call the Skill tool with `prototype`, saying shape is the caller. Its Winner and Why become the owner's decision, with its `Kept on:` line beside it in the brief; `Winner: none` leaves the question for the next round.
- **Voice.** When the frontier has wording people read and the project has no voice file, or the idea adds an audience the voice file doesn't name, voice's Set up helps before you write the brief's wording (call the Skill tool with `voice`, saying shape is the caller, and again with the owner's answers to finish it).
- **Items for the owner.** Each `For the owner:` item domain-docs or voice returns becomes a question in the next round.
- **Conflicts.** When an answer conflicts with a decision record or the code, say so plainly and ask which wins.

Once the goal is settled, lay out two or three real ways to build it in a message of its own (when only one is sensible, say so and why the others don't fit), grounded in what the project already has, each with its main trade-off, and recommend one. End with what you'd build if it were your call, so the owner can take it whole. Their pick is a decision; the approaches go in the brief's `## Approaches`. When the choice between approaches turns on how a component fails, scales, stores data or where its seams go, call the Skill tool with `architecture` for that question and bring its decisions back as the approach.

Go on until the frontier is empty and the owner confirms nothing is left to decide. With no one to answer, print the open questions, each with its recommended answer, and write no brief.

## 3. Check it from the builder's seat

Dispatch a fresh subagent with no history from this conversation, on the config's strongest tier, with the draft brief (step 4's shape, filled so far), the glossary and config paths, and the prompt in [builder-check.md](references/builder-check.md). Answer the questions the code settles yourself, with a source; put the rest to the owner as one more round.

## 4. Write the brief

Use [brief-template.md](references/brief-template.md). Save it where the config says specs live, as `<date>-<program>-design.md`, and create the progress log beside it from [progress-log-template.md](references/progress-log-template.md).

- `## Design` holds the design part's Design section, with the answers from its rounds, or its `none:` line. When the idea plainly changes nothing people see, write `none: no change to what people see.`
- When two sides deploy separately (a client and its server, a producer and a consumer), name one authoritative contract between them, its owner, and how each side is checked against it, so neither drifts.
- Each phase is one session and one pull request, ending on a "Done when" a person can check. A one- or two-session change doesn't need a phased brief at all.
- Words people will read are written out in full, following the voice file when there is one.

## 5. Confirm and hand off

Show the owner the phase list with each "Done when", and the anti-goals, and ask whether this is the program to build.

On yes, commit on a branch the brief, the progress log, any questionnaire and the files the step-2 skills wrote or changed (with any config lines the owner accepted), leaving out any file a report listed under `Not committed:` (house rules: name each to the owner), and open a pull request titled `Brief: <program>`. Then tell the owner the next step is planning phase 1: call the Skill tool with `plan` when they want to go on in this session, starting the phase branch from the brief's branch so the phase finds the brief and its progress log rather than creating a second log; or give them the kickoff from the brief's How to work section, for after the brief merges.

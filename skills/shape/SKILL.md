---
name: shape
description: Use when the user brings a new feature, change or idea to work out before building; when they say grill me, grill with docs, stress-test this, spec, brief or "let's figure this out"; and before planning anything that needs more than one session.
---

# Shape

Turn an idea into a brief a builder can follow without guessing. You grill the owner with the project's docs open: facts are your job, decisions are theirs. The output is a phased brief, saved in the repo, with every decision the owner made and every term settled in the glossary.

Read `.claude/project.md` first. It names the glossary, decision records, voice file and the Workflow paths (where specs, plans and the progress log live). When it has no Workflow section, ask the owner to run `/dev-skills:setup-project` before step 4. When the project has no glossary, the first round of step 2 asks to create one at `CONTEXT.md`.

When plan calls you for a change's design part, do only what [design-part.md](references/design-part.md)'s "Plan as caller" says. When you're asked for the design part of a phase of an existing brief, do only what its "A brief's phase" says.

## 1. Read before you ask

Read the glossary, the decision records the idea touches, the locked decisions and tried-already log the config names, any earlier brief or progress log for the same program, and the code the idea would change. Dispatch an Explore subagent for a wide search; ask it for conclusions with file paths, not file dumps.

Write down four lists in your working notes:

- **Known:** facts the code and docs settle, each with where it came from.
- **Frontier:** questions only the owner can answer: goals, priorities, trade-offs, wording people will read, what's out of scope.
- **Conflicts:** places where the idea contradicts the glossary, a decision record or the code as built.
- **Found along the way:** bugs or gaps in the code near the idea that the owner didn't mention. Each becomes a question: fix it in this program, or leave it?

Done when the working notes hold the four lists, each Known item with where it came from, and the Frontier holds only owner decisions.

## 2. Grill the frontier

Ask in rounds of up to four questions, most consequential first. For each one:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

One decision per question: split "who can cancel, and how do they prove it?" into two. Word each question so "yes" accepts your recommended answer. Use AskUserQuestion when the answers fit choices; plain text otherwise.

After each round:

- Move answered items off the frontier and add the new questions the answers opened.
- When a term is settled or changes meaning, or the owner decides something hard to reverse, call the Skill tool with `domain-docs` with the terms and decisions. It updates the glossary and decision records in the project's own formats and says which choices need no record.
- Unless voice called you with a copy deck or design with a token deck, run the design part in [design-part.md](references/design-part.md) when the idea changes a file people see (markup, templates, style sheets, components, screens, and the images and fonts they load), or when that's unclear. It runs design's Set up when there's no design file, Explore, then a prototype, critiqued each round. For a UI idea the prototype is required, not recommended.
- When a frontier question is whether a state model or flow holds up, recommend a logic prototype. On yes, call the Skill tool with `prototype` with the question, saying shape is the caller. Its answer's Winner and Why become the owner's decision; put its `Kept on:` line in the brief beside that decision. A `Winner: none` answer leaves the question on the frontier; ask it next round as a plain question.
- Call the Skill tool with `voice` for Set up, saying shape is the caller, before you write the brief's wording: once per shape run when the frontier has wording people read and the project has no voice file (the config's `Voice and tone` is none or missing, and no voice run this session wrote one); and once more for each audience the idea adds that the voice file doesn't name. Each item under its report's `For the owner:` becomes a question in the next round. When the owner answers voice's questions, call the Skill tool with `voice` again with those answers, saying shape is the caller, and handle its report the same way; that call finishes the same Set up, so it isn't one of those calls.
- When voice called you with a copy deck, or design with a token deck, the deck's `To confirm` items join the frontier. With a copy deck, the no-voice-file Set up call above is skipped, and when its `Voice file:` line reads `none (default rules)`, add a To confirm question: run voice's Set up, then Audit again, before approving; on yes, write no brief and tell the owner to run them. Don't call voice for Audit yourself. Write each answer into the deck line or table cell it changes: wording into a copy deck's Proposed cells; a token, a value or the token source into a token deck's tables or its `Token source:` line. Last, ask the owner to approve the deck. On no, write what they'd change into the deck, keep it `draft` and ask again next round. On yes, when `Draft:` is a link, compare its text with the file and, when they differ, ask the owner which wins; copy the draft back only when it wins. Then set `Status: approved`.
- With either deck and no one to answer (a headless run, or the caller says the owner isn't there), print every open question in one round, each of the deck's To confirm items and the approval question among them, each with its recommended answer; leave the deck `draft`; name each file you changed but didn't commit; and stop. Never set `approved` and write no brief.
- A term the idea uses that the glossary lacks is a question.
- Each `For the owner:` item domain-docs returns (a glossary clash, a proposed lock, a refused config line, a locked decision it couldn't change, code that still assumes an old decision, a file proposed for a `none` field, a file left uncommitted, and any other item) becomes a question in the next round.
- When an answer conflicts with a decision record or the code, say so plainly and ask which wins.

Done when the frontier is empty and the owner confirms there's nothing left to decide, and, when the design part ran, its Design section is ready as design-part.md's Done when says (with no one to answer, or with no UI code yet, its open questions are printed and no brief is written); with either deck, when its `Status:` line also reads `approved`, or, with no one to answer, when the round's questions and uncommitted files are printed and the deck reads `draft`, or, when the owner said yes to running Set up, then Audit again, when that next step is printed for the owner and the deck reads `draft`.

## 3. Check it from the builder's seat

Dispatch a fresh subagent with no history from this conversation. Give it the draft brief (step 4's shape, filled so far), the glossary path and the config path, and the prompt in [builder-check.md](references/builder-check.md).

Bring back only the questions where a wrong guess would matter. Answer the ones the code settles yourself; put the rest to the owner as one more round of step 2.

Done when the builder-check's questions are each answered, by you with a source or by the owner.

## 4. Write the brief

Use the template in [brief-template.md](references/brief-template.md). Save it where the config's Workflow section says specs and briefs live, named `<date>-<program>-design.md`, and create the progress log beside it from [progress-log-template.md](references/progress-log-template.md).

- Number every point, so plans and reviews can cite them.
- Keep the owner's decisions apart from the calls the builder may make. Each owner decision says what and why.
- The brief's `## Design` holds the design part's filled Design section, or Explore's `none:` line, with every answer from the critique rounds in it. With a copy deck from voice it reads `none: copy only; the voice skill handles it.`, and with a token deck from design `none: a token deck is this brief's spec; design's System chose its values.` When it isn't true that the idea changes a file people see (markup, templates, style sheets, components, screens, and the images and fonts they load), write `none: no change to what people see.` yourself. Write a `none:` line from nothing else.
- Name anti-goals: what this program deliberately won't do.
- Each phase is one session and one pull request, sized so one session's context can plan, build and review it. Each ends on a "Done when" a person can check.
- Global constraints are the rules every phase obeys. Plans copy them word for word, and every review checks against them.
- Words people will read (labels, messages, emails) are written out in full, following the voice file. With a copy deck, the brief points at the deck for them instead of copying them.
- With either deck, the deck is the brief's spec: the brief names it on a `Copy deck: <path>` or `Token deck: <path>` line under its `Progress log:` line. A copy deck's phases split it by screen, and voice's Write takes the approved deck as approved wording. A token deck's first phase makes or extends the token source (the deck's `Token source:` line says which; with an adopted system, it adds the role tokens), later phases swap the hard-coded values by file or screen, and the last points the design file's `## Design system` at the source, through design's Set up.

Done when the brief is saved, every frontier answer appears in it, and every file domain-docs changed in step 2 is saved too.

## 5. Confirm and hand off

Show the owner the phase list with each "Done when", and the anti-goals. Ask one question: is this the program to build?

On yes, commit the brief, the progress log, the files domain-docs changed (glossary, decision records, invariants, locked decisions, tried-already log, `.claude/project.md`), the voice file voice wrote or updated in step 2 and the files on its report's `Check built:` line, the design file design's Set up wrote in step 2, and the copy deck voice or the token deck design called you with, on a branch and open a pull request titled `Brief: <program>`. Stage each file you commit with `git add -- <path>` first, since a new voice file or deck isn't tracked yet, then run `git commit -- <those paths>`. Add each config line from voice's report (`Voice and tone`, `Copy lives in`, `Voice check`) and each design config line (`Design file`, `Accessibility target`, `Accessibility check`) the owner said yes to into `.claude/project.md` in this commit. When domain-docs listed `.claude/project.md` as not committed, don't edit it: give the owner those lines to add. Leave out each file domain-docs listed as not committed because it had uncommitted changes before its run, and every file on voice's `Not committed:` line, and tell the owner which files those are. Then say what comes next: planning phase 1. When voice or design called you, stop here, since the caller still has steps to finish: give the kickoff line from the brief's How to work section and don't call plan. Otherwise call the Skill tool with `plan` when the owner wants to continue in this session, or give that kickoff line.

Done when the brief is in a pull request and the owner has the next step.

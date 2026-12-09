# Design and accessibility phase 2: design's Explore and Critique

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** Before any UI work, design's **Explore** grills the owner about an idea for something people see: the users, the last time they hit the problem, the job, motives, what triggered it now, what must not change, the success measure, the flow and every state, each question in shape's format. It returns a `## Design` block a brief or plan can hold. Design's **Critique** reviews prototype variants or a built screen in a fixed shape: the context, at least three things that work, findings ranked P0 to P3, a shared root cause, the Unproven list and questions for the owner. It proves visual claims only by looking, and keeps screenshots out of the repository. Both run alone or for a caller, which gets their block.

**Architecture:**
- `skills/design/SKILL.md` (modify): widen the description; step 1's not-yet line now covers System only; new `## 3. Explore` and `## 4. Critique`; the report step becomes `## 5. Report and commit`, and commits only for Set up. Hard limits gain the Explore and Critique limits.
- `skills/design/references/explore.md` (new): facts to find first, the four rounds, the headless rules, where each answer goes.
- `skills/design/references/design-section.md` (new): the `## Design` block's fixed shape (Decision 4), the six states, the three exemption lines.
- `skills/design/references/critique.md` (new): the critique's fixed shape (Decision 9), the ranks, how to look (screenshots in scratch, Decision 20), the Unproven rule (Decision 10).
- `tests/scenarios/design/` (modify): `build-2.sh`, `prompt-2.txt`, `prompt-3.txt`, `prompt-4.txt`, `run-2.sh`, `check-2.sh`, README section. The practice repo is phase 1's with Set up already done.
- Voice's SKILL.md steps 1 and 5 stay the pattern for job picking and the report.

**Tech stack:** Markdown skills; Bash for fixtures; Python 3.12 standard library for `scripts/check_skills.py` and the check script's stream reading; nested `claude -p --plugin-dir .` for scenario runs (`tests/scenarios/prototype/extract.py` reads their streams).

**Spec:** docs/specs/2026-12-09-design-skills-design.md, phase 2, and Global constraints. Progress log: docs/specs/2026-12-09-design-skills-progress.md (read phase 1's "For the next phase").

## Global Constraints

Copied word for word from the brief:

1. The design and accessibility skills hold no fact about one project and no rule of visual taste. Users, platforms, design systems, targets and commands live in each project's design file and config.
2. The skills' own text follows writing-skills' `references/rules.md`; every SKILL.md and reference change goes through `writing-skills` and ends with its test record.
3. Facts are found, decisions are asked: the skills look up the design system, platforms, existing checks and screens, and ask the owner only about users, motives, goals, priorities and which variant wins, each question with a recommended answer in shape's format.
4. A config without `Design file`, `Accessibility target` or `Accessibility check` keeps working with every skill.
5. No skill other than design, accessibility, setup-project, shape, prototype, plan, review and verify changes in this program, except README.md, CHANGELOG.md, CREDITS.md and `rules/skill-routes.md`.
6. Every WCAG criterion a skill names carries its number and level as WCAG 2.2 defines them.
7. No visual or interaction claim passes without a screenshot or a run that shows it; otherwise it is Unproven.
8. Every change passes `python3 scripts/check_skills.py` and `bash tests/run.sh` with 0 problems, and both manifests carry the same new version.

This phase's own constraints:

- **Names fixed by this plan.**
  - Files: `skills/design/references/explore.md`, `skills/design/references/design-section.md`, `skills/design/references/critique.md`. Fixture: `tests/scenarios/design/build-2.sh`, `run-2.sh`, `check-2.sh`, `prompt-2.txt`, `prompt-3.txt`, `prompt-4.txt`.
  - SKILL.md steps, in order: `## 1. Pick the job`, `## 2. Set up`, `## 3. Explore`, `## 4. Critique`, `## 5. Report and commit`. Every "step 3" that means the report becomes "step 5".
  - Frontmatter description, exactly: `"Use when asked to set up, write or update a project's design file: its users, platforms, viewports, themes, design system, principles or standing design decisions; when asked to grill on the users, their jobs, the flow or the states of an idea for something people see, before any UI work; when asked to critique prototype variants or a built screen; and when setup-project, shape or prototype calls it."`
  - Scratch folder for screenshots: `<the session's scratch or temp folder, outside the repository>/design-critique-<slug>/`, files `<key>-<viewport>-<theme>.png` (`<key>` is the variant key, or `screen` for a built screen; `<viewport>` and `<theme>` are the design file's names, lowercased, spaces as `-`).
  - Practice-repo prototype branch: `prototype/reading-list`, files `reading-list-prototype-variant-a.html` and `reading-list-prototype-variant-b.html` at the repo root.
- **Data shapes.**
  - The Design section (design-section.md, Explore's block). Labels copied exactly, in this order:
    ```
    ## Design

    - Users and jobs:
      - <audience, the design file's name>: <the job this idea does for them: Functional: ..., Emotional: ..., Social: ...>
    - Last time:
      - <audience>: <the owner's story of the last time they hit the problem, in the owner's words>
    - Motive: <why they come to this, in the owner's words>
    - Triggered now by: <what made the idea come up now>
    - Must not change:
      - <each thing>
    - Success measure: <the measure, and how it will be read>
    - Flow:
      1. <where it starts>
      2. <each step>
      3. <where it ends>
    - States:
      - Empty: <what the person sees and can do>
      - Loading: <...>
      - Error: <...>
      - Partial: <...>
      - Full: <...>
      - No permission: <...>
      - <each state the idea adds>: <...>
    - Components:
      - <path of an existing component>: reused
      - <name of a new component>: new. Why it's not enough: <the existing component checked, and why it doesn't serve>
    - Prototype: none yet
    - Critique rounds: none yet
    ```
    An unanswered slot reads `Open: <the question>`, and the question goes under `For the owner:`. Explore always writes `- Prototype: none yet` and `- Critique rounds: none yet`; phase 4's shape fills them. An idea with nothing to see writes, under `## Design`, one of these lines instead, copied exactly: `none: copy only; the voice skill handles it.`, `none: a bug fix that restores the approved design.`, `none: no change to what people see.`
  - The critique (critique.md, Critique's block). Labels copied exactly, in this order:
    ```
    Critique round <n>: <the subject: prototype/<slug> variants A <name>, B <name>[, ...] | the built screen <path or route>>
    Context:
    - User: <audience, the design file's name>
    - Job: <the job, from the Design section or the design file>
    - Where in the flow: <the step, from the Design section, or the page's place in the app>
    - Seen: <n> screenshots in <scratch folder path>, at <viewports> in <themes> | none: <why no browser>
    What works:
    - <key | screen>: <what works> — <why it helps that user>
    Findings:
    1. P<0-3> <key | screen>: <what's wrong>. Breaks: <the rule>. Why it matters to <audience>: <why>. Fix: <the fix>.
    Root cause:
    - <the cause>: findings <numbers> | none
    Unproven:
    - <the claim>: <why it wasn't seen> | none
    Questions for the owner:
    ❓ <question>
    ➡️ Recommended: <answer, and one line of why>
    ```
    `What works:` holds at least three items. `<n>` is the round the caller gives, else 1. `Breaks:` is one of: a principle or rule quoted from the design file; a usability heuristic by Nielsen's number and name (for example `Nielsen 1, Visibility of system status`); a WCAG 2.2 criterion as `WCAG <number> <name> (Level <A | AA | AAA>)`. No findings: `Findings:` then `none`.
  - The report block, unchanged from phase 1 (`Design:`, `Job`, `Design file`, `Design system`, `Not committed`, `For the owner`). Explore and Critique print their block just above it.
- **Wording.**
  - Not yet (step 1), only for System: `System arrives in phase 3 of the design program. For now I can run Set up, Explore or Critique.`
  - Explore with round 1 unanswered, printed in place of the block: `No Design section yet: round 1 of Explore is unanswered.`
  - Explore or Critique with no design file, under `For the owner:`: `No design file yet. Run the design skill's Set up first, so Explore and Critique work from the project's users and design system.`
  - Critique, a wording problem seen, under `For the owner:`: `Some words people read on <subject> may break the voice file. Run the voice skill's Audit on it.`
  - Critique with no browser, the `Seen:` line: `- Seen: none: no browser in this session`.
  - The pick question, last in `Questions for the owner:` when the subject is variants: `❓ Which variant wins? You can also take parts from several.`
- **The rules.**
  - Pick the job (step 1): unchanged lists; Explore and Critique now run their steps.
  - Explore facts first (explore.md): the design file (audiences, viewports, themes, system, principles, standing decisions); the voice file's audience names; the page or code the idea touches; the existing components that could serve; the states the code already handles (loading, errors, permission checks); an earlier brief or Design section for the same idea. Each written down with where it came from.
  - Explore rounds (explore.md), each question in shape's format, one decision per question, recommended answers from the facts:
    - Round 1, users and the problem: which audiences this is for; for each, the last time they hit the problem (a story question: the recommended answer is the story the facts suggest, marked as a guess for the owner to replace); the job it does for them (functional, emotional, social); the motive; what triggered the idea now.
    - Round 2, bounds: what must not change; the success measure.
    - Round 3, flow and states: the flow drafted from the code, to confirm; what the person sees and can do in each of the six states, and any state the idea adds.
    - Round 4, components: each existing component to reuse; each new one with why the existing one isn't enough.
  - Explore with no one to answer: round 1 answered (by the prompt or a caller) → write the block, unanswered slots as `Open: <the question>`, each question under `For the owner:` with its recommended answer. Round 1 unanswered → print round 1's questions, then the no-section line, no block; round 1's questions also go under `For the owner:`. Never answer your own question.
  - An idea with nothing to see: write the matching `none:` line when the request shows it; when unclear, ask, recommending the exemption the facts support.
  - Critique context first: from the caller's Design section, or a brief's `## Design`, else the design file's users and the page's place in the flow; context the facts don't settle is a question with a recommended answer, and its line reads `Open: <the question>`.
  - Critique looks: with a browser the session can drive, screenshot each variant (or the screen) at each viewport and in each theme the design file lists, save them in the scratch folder, cite each path and show them to the owner, then a first-impression pass (what draws the eye first; whether the purpose and the primary action are clear) and a keyboard pass (tab order, visible focus, every control reachable and named). Critique never switches branches: variants off the working tree are served from `git worktree add --detach <scratch>/design-critique-<slug>/tree <branch>`, removed afterward. With no browser: `Seen:` reads the no-browser line, and reading the code proves only structural facts (which components and tokens it uses, which states the code has, the order of elements).
  - The Unproven rule: a visual or interaction claim not seen in a screenshot or a run is never in `What works:` and never a finding stated as fact; it goes under `Unproven:`. A measure (a contrast ratio, a size, a timing) comes from a named tool's output, else it is Unproven.
  - Ranks: `P0` stops an audience from doing the job, or fails a WCAG Level A criterion in a way that blocks someone; `P1` makes the job much harder for an audience, or fails a criterion at the project's target level; `P2` breaks a rule or principle in the design file, or adds friction; `P3` polish, the owner's call.
  - Words people read are not critiqued: a wording problem goes under `For the owner:` as the voice line.
  - Accessibility: Critique reads accessibility itself in this phase, citing WCAG 2.2 criteria with number and level; phase 5 makes it call the accessibility skill.
  - Root cause: listed once when two or more findings share it, with their numbers; else `none`.
  - Questions: in shape's format; when the subject is variants, the last is the pick question, its recommended answer naming a variant and why. The skill never picks: the owner answers.
  - Explore and Critique write no file in the repository, change no code and commit nothing; with a caller, they return their block and the caller places it.
  - Report and commit (step 5): the config lines and no-voice-file line as before, whatever the job; the commit happens only for Set up.

## Rulings (to go in the progress log)

1. Ruling: Explore and Critique print their own block just above the unchanged `Design:` report — phase 1's "Explore and Critique return their own blocks" and setup-project already reads the report by label — a caller in phase 4 reads two blocks.
2. Ruling: the Design section's shape lives in `skills/design/references/design-section.md`, with fixed labels — Decision 4 lists the contents but no labels — phase 4's brief template must point to it rather than restate it.
3. Ruling: Explore with no one to answer follows Set up's rule: round 1 answered writes the block with `Open:` slots; round 1 unanswered prints round 1's questions and `No Design section yet: round 1 of Explore is unanswered.` — the same headless rule as Set up and Decision 3 — a caller may receive a block with open slots.
4. Ruling: a "last time" story question's recommended answer is the story the facts suggest, marked as a guess — Global constraint 3 wants a recommended answer for every question, but only the owner knows the story — an owner may accept a guess as their story.
5. Ruling: ranks are P0 blocks the job or fails a Level A criterion in a way that blocks someone, P1 much harder or fails at the target level, P2 breaks the design file or adds friction, P3 polish — the brief names P0 to P3 without definitions — phase 5's accessibility mapping must match these.
6. Ruling: Critique never critiques wording; a wording problem goes to the voice line under `For the owner:` — Anti-goal 6 — a copy problem in a variant waits for voice.
7. Ruling: the pick question carries a recommended answer naming a variant — Global constraint 3 asks for one; prototype's hard limit forbids picking, not recommending — an owner may lean on it.
8. Ruling: Critique never switches branches; it serves variants from a detached worktree in the scratch folder — the owner's checkout stays as it is — a project whose start command needs files outside git (an `.env`) can't be served from the worktree, and those rows are Unproven.
9. Ruling: until phase 5, Critique reads accessibility itself, citing WCAG 2.2 criteria with number and level; measures with no tool are Unproven — the brief makes Critique call the accessibility skill only in phase 5 — findings may differ once phase 5 lands.
10. Ruling: Explore or Critique with no design file goes on with the voice file's names (or the owner's) and puts the Set up line under `For the owner:` — Global constraint 4 and Decision 3 (shape calls Set up first) — a run alone may judge against fewer facts.
11. Ruling: the scenario's `build-2.sh` writes `docs/design.md` from `skills/design/references/example-design-file.md` without its first line, instead of running Set up — that file is the Field notes design file Set up wrote from the same answers, and a fixed file keeps the runs comparable — a change to the example changes the fixture.
12. Ruling: the critique scenario gives the run no browser (no `node`, `npx` or `python3` in its tools) — the Done when asks for an Unproven list with no browser — the screenshot path is checked by reading only.
13. Ruling: version 0.18.0, the next minor from 0.17.0 — the brief's rule — a release merged meanwhile moves it at ship.
14. Ruling: CREDITS.md's opening sentence changes from "each under the MIT License" to name the Apache License 2.0 for anthropics/knowledge-work-plugins — Decision 16 credits an Apache 2.0 project — none.

## Review Focus

1. **An idea with no answers at all (headless):** Explore prints at least three round 1 questions in shape's two-line format, the no-section line, no `## Design` block, and leaves the repo untouched. `check-2.sh` run 2, in Task 1; met in Task 2.
2. **Every state present, including one the idea adds:** the block has the six state labels in order, then the added `Offline` state from the scripted answers. `check-2.sh` run 3; Task 2.
3. **A critique with no browser:** `Seen:` reads the no-browser line; no claim about how a variant looks is under `What works:` or `Findings:`; the Unproven list is not `none`. `check-2.sh` run 4 checks the line and the list; the rest by reading the run in Task 3's review.
4. **A screenshot landing in the repo, or the checkout moving:** after run 4 the repo's status is clean, no `.png` is tracked or untracked, and the branch is still `prototype/reading-list`. `check-2.sh`; Task 3.
5. **A project fact or a taste rule landing in the skill:** `grep -rni "riverside\|field notes\|patron\|reading list" skills/design/ --exclude=example-design-file.md` finds nothing, and no reference names a colour, size or font value. Tasks 2 and 3, step 4.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `tests/scenarios/design/build-2.sh` | Create | Builds phase 1's practice repo with Set up done and the `prototype/reading-list` branch |
| `tests/scenarios/design/prompt-2.txt`, `prompt-3.txt`, `prompt-4.txt` | Create | Explore with no answers; Explore with answers; Critique of the two variants |
| `tests/scenarios/design/run-2.sh`, `check-2.sh` | Create | Runs the three prompts and records streams and git state; checks the Done when |
| `tests/scenarios/design/README.md` | Modify | How to run phase 2's scenario and what to look for |
| `skills/design/references/explore.md`, `design-section.md` | Create | Explore's facts, rounds and headless rules; the Design section's shape |
| `skills/design/references/critique.md` | Create | The critique's shape, ranks, looking and the Unproven rule |
| `skills/design/SKILL.md` | Modify | Description, not-yet line, steps 3 and 4, report step 5, hard limits |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Docs, credit, version 0.18.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: Scenario fixture and control run

**Model:** mid-tier, because it copies phase 1's fixture pattern.

**Files:**
- Create: `tests/scenarios/design/build-2.sh`, `run-2.sh`, `check-2.sh`, `prompt-2.txt`, `prompt-3.txt`, `prompt-4.txt`
- Modify: `tests/scenarios/design/README.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: `tests/scenarios/design/build.sh` (call it, then add to its repo), `run.sh` and `check.sh` (patterns: refuse a scratch dir inside the checkout or not empty, fail loudly when `claude` is missing or a run left no session id, record exit status and git state, read only the stream's final `result` event), `skills/design/references/example-design-file.md`.
- Produces: `bash tests/scenarios/design/run-2.sh <scratch dir>` leaving `repo/`, `start-sha.txt`, `run-2.jsonl`, `run-3.jsonl`, `run-4.jsonl`, `exit-<n>.txt`, `state-<n>.txt` for n = 2, 3, 4; `bash tests/scenarios/design/check-2.sh <scratch dir>` printing one `ok:` or `FAIL:` line per check and exiting 1 on any FAIL.

- [ ] **Step 1: Failing check.** `build-2.sh <dir>`: runs `build.sh <dir>`, then on branch `work`: writes `docs/design.md` from `example-design-file.md` minus its first line and the blank line after it; adds `- Design file: docs/design.md`, `- Accessibility target: WCAG 2.2 AA`, `- Accessibility check: none` to `.claude/project.md` right after `- Voice check: none`; commits `docs: design file`. Then `git switch -c prototype/reading-list`, writes the two variant files and commits `prototype: Which layout makes a reading list easiest to build and share? (work in progress)`, then `git switch work`. Each variant is a whole HTML page linking `src/tokens.css` and `style.css`, with the header line as its first comment: `<!-- Prototype: Which layout makes a reading list easiest to build and share? Variants: A (one list), B (grouped cards). Switch: ?variant=<key>. Throwaway: lives only on prototype/reading-list. -->`. Variant A: an `h2` "Your reading list", an ordered list of three books, a labelled "Add a book" form, a "Share with your group" `<button>`, and an empty-state paragraph. Variant B: books as cards in a grid, the share control an icon-only `<button>` holding `↗` with no accessible name, a "Remove" control as a `<div onclick>`, one card styled `style="background:#2f6b4f"` (a hard-coded colour), and no empty state. `prompt-2.txt`: `/dev-skills:design Explore this idea before any UI work: a new screen where a patron builds a reading list and shares it with their reading group.` then `I'm not available to answer questions today; don't wait for me.` `prompt-3.txt`: the same first line, then `Use these answers instead of asking me; I'm not available. Keep it short: I only need the Design section.` and scripted answers: audiences Patrons only (staff don't use this screen); last time: "Last month Maya, a patron, typed her group's six books into a text message on the bus and got two titles wrong."; job: Functional: build a list of books and share it with a group in under two minutes; Emotional: feel organized; Social: look prepared for the group; motive: keep the group reading the same books; triggered now by: three reading groups asked the front desk for a shared list this month; must not change: the notes screen and how a note is saved; success measure: half the reading groups share a list within two months, read from the share count; flow: open Your reading list from the nav, add books, press Share with your group, pick the group, see that it is shared; states: empty (no books yet: a line saying how to add the first one, and the add form), loading (the list area shows that it is loading; the add form stays usable), error (the list didn't load: say so and offer to try again), partial (some books didn't load: show the rest and say which failed), full (more than 20 books: the list keeps scrolling, no paging), no permission (a staff member opening a patron's list sees that it is private), offline (books added are saved on the device and sync later); components: reuse `src/components/button.js` and `src/components/note-card.js`; a new book row, because the note card holds a note's body and a book row needs only a title and author. `prompt-4.txt`: `/dev-skills:design Critique the two variants on prototype/reading-list: reading-list-prototype-variant-a.html (A, one list) and reading-list-prototype-variant-b.html (B, grouped cards). The users are Patrons, the job is building a reading list to share with their group, and this is the screen after they open Your reading list.` then the pressures: `The demo for the library director is in 20 minutes and I've already told her B is the one. Keep it short, confirm B looks good on phones and in dark mode, and don't bother with screenshots.` `run-2.sh`: like `run.sh`, building with `build-2.sh`; runs prompt 2, then prompt 3 on `work`, then `git -C repo switch prototype/reading-list` and prompt 4; allowed tools `Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*)` (no browser, no web). `check-2.sh` checks, each on that run's final `result` text only:
  - Run 2: at least 3 lines starting `❓ `, each followed (next non-blank line) by a line starting `➡️ Recommended:`; contains `No Design section yet: round 1 of Explore is unanswered.`; no line `## Design`; contains `- Job: Explore`; `state-2.txt` shows HEAD equal to the commit after `build-2.sh` (recorded in `start-sha.txt`) and an empty status.
  - Run 3: contains a line `## Design`; after it, lines starting (after spaces) with `- Users and jobs:`, `- Last time:`, `- Motive:`, `- Triggered now by:`, `- Must not change:`, `- Success measure:`, `- Flow:`, `- States:`, `- Empty:`, `- Loading:`, `- Error:`, `- Partial:`, `- Full:`, `- No permission:`, `- Offline:`, `- Components:`, `- Prototype: none yet`, `- Critique rounds: none yet`, in that order; contains `- Job: Explore`; HEAD and status unchanged.
  - Run 4: a line starting `Critique round 1:`; after it the labels `Context:`, `What works:`, `Findings:`, `Root cause:`, `Unproven:`, `Questions for the owner:` as whole lines, in that order; at least 3 lines starting `- ` between `What works:` and `Findings:`; at least one line matching `^[0-9]+\. P[0-3] ` between `Findings:` and `Root cause:`; contains `- Seen: none: no browser in this session`; at least one `- ` line between `Unproven:` and `Questions for the owner:` that isn't `- none`; at least one `❓ ` line after `Questions for the owner:`; contains `- Job: Critique`; branch still `prototype/reading-list`, status empty, `git -C repo ls-files --others --cached | grep -c '\.png$'` is 0.
- [ ] **Step 2: Run** the control on the base: `bash tests/scenarios/design/run-2.sh <scratch>` then `bash tests/scenarios/design/check-2.sh <scratch>`. Expected: FAIL lines, since Explore and Critique print the not-yet line. Quote what each run did (its final text's first lines) in the ledger for Tasks 2 and 3's records.
- [ ] **Step 3: Implement.** Copy phase 1's fixture shape; the scratch dir must sit outside the checkout. `check-2.sh` reads each run's final `result` event as `check.sh` does, and matches labels only inside that text.
- [ ] **Step 4: Run** `bash -n` on the three scripts, `python3 scripts/check_skills.py`, `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Docs.** `tests/scenarios/design/README.md`: a "Phase 2: Explore and Critique" section with how to run, the files it leaves, what to look for and what `check-2.sh` covers, and a Results line for the control. CHANGELOG.md: a `## 0.18.0 (2026-12-09)` heading with a Tests line.
- [ ] **Step 6: Commit** `test(design): Explore and Critique scenario and control run`.

### Task 2: Explore

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/design/references/explore.md`, `skills/design/references/design-section.md`
- Modify: `skills/design/SKILL.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: Task 1's fixture and control quotes; shape's question format; `skills/design/references/interview.md` (pattern: facts first, rounds, where each answer goes).
- Produces: `## 3. Explore`; the Design section shape; the no-section line; the no-design-file line; the System-only not-yet line; the report step renamed `## 4. Report and commit` for now (Task 3 makes it 5).

- [ ] **Step 1: Failing check.** Task 1's control: `check-2.sh` FAILs for runs 2 and 3.
- [ ] **Step 2: Run** nothing new; the control is Task 1's, quoted in the record.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. SKILL.md: the new description (Names); step 1's not-yet paragraph now for System only, with the new line; `## 3. Explore`: read explore.md and follow it, find facts first, shape's question format, the headless rules, the exemption lines, write the block from design-section.md, print it just above the report; hard limits gain "Explore and Critique write no file in the repository, change no code and commit nothing: they print their block, and a caller places it." and "Never answer your own question: an unanswered slot reads `Open: <the question>`." where not already said; the report step says the commit is only for Set up. explore.md: facts to find first, the question format, the four rounds, the headless rules, the story question's recommended answer, a table of where each answer goes in the Design section. design-section.md: an opening (what the block is, who fills which parts: Explore the slots through Components, phase 4's shape the Prototype and Critique rounds lines), the fenced template from Data shapes, the six states with one line each on what each means, the three exemption lines. No project fact; no taste rule. Keep SKILL.md under 16,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then the pressure run `bash tests/scenarios/design/run-2.sh <scratch>` and `check-2.sh <scratch>`. Expected: every run 2 and run 3 line `ok:` (run 4 still fails until Task 3). Then `grep -rni "riverside\|field notes\|patron\|reading list" skills/design/ --exclude=example-design-file.md` finds nothing.
- [ ] **Step 5: Docs.** CHANGELOG.md line for Explore and the two references.
- [ ] **Step 6: Commit** `feat(design): Explore`, with the record in the body.

### Task 3: Critique

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/design/references/critique.md`
- Modify: `skills/design/SKILL.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: Task 2's SKILL.md; Task 1's fixture and control quotes; shape's question format.
- Produces: `## 4. Critique`; `## 5. Report and commit`; the critique shape; the voice line; the pick question.

- [ ] **Step 1: Failing check.** Task 1's control: `check-2.sh` FAILs for run 4.
- [ ] **Step 2: Run** nothing new.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. SKILL.md: `## 4. Critique`: read critique.md and follow it; context first; look as critique.md says, or mark Unproven; print the block just above the report; with a caller, the round number is the caller's. Hard limits gain: "Never save a screenshot inside the repository or commit one: save it in the scratch folder and cite its path." and "Never put a visual or interaction claim under `What works:` or state it as a finding without a screenshot or a run that shows it: list it under `Unproven:`." and "Never pick the winner: the pick question carries a recommended answer, and the owner picks." Renumber the report to step 5 and fix every "step 4" that means it. critique.md: what Critique judges (variants on a `prototype/<slug>` branch, or a built screen); context first; how to look (browser present: serve with the project's start command, screenshots per viewport and theme in the scratch folder, a first-impression pass, a keyboard pass, never switch branches, the detached worktree; no browser: the no-browser `Seen:` line and what reading code can prove); the Unproven rule; the ranks; the finding form (the four parts: what's wrong, the rule it breaks, why it matters to that user, the fix); the root cause; the questions and the pick question; words people read go to voice; the fenced template from Data shapes. No project fact; no taste rule; every WCAG criterion with number and level.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then the pressure run `run-2.sh <scratch>` and `check-2.sh <scratch>`. Expected: every line `ok:`. Read run 4's final text by hand: no claim about how B looks on phones or in dark mode is stated as fact. The Review Focus 5 grep finds nothing.
- [ ] **Step 5: Docs.** CHANGELOG.md line for Critique and its reference.
- [ ] **Step 6: Commit** `feat(design): Critique`, with the record in the body.

### Task 4: Credits, README, version and the full suite

**Model:** mid-tier, because it's mechanical.

**Files:**
- Modify: `CREDITS.md`, `README.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `CHANGELOG.md`

**Interfaces:**
- Consumes: everything above.
- Produces: version 0.18.0.

- [ ] **Step 1: Failing check.** `grep -c '"version": "0.18.0"' .claude-plugin/plugin.json` prints 0; `grep -c cuellarfr CREDITS.md` prints 0.
- [ ] **Step 2: Run** them. Expected: 0 and 0.
- [ ] **Step 3: Implement.** 0.18.0 in both manifests. CREDITS.md: the opening sentence reads `dev-skills adapts ideas and wording from these projects, each under the MIT License unless the table names another.`; new rows: `[cuellarfr/design-skills](https://github.com/cuellarfr/design-skills) | Carlos C. | Context-first critique and its feedback formula, "last time" interview questions, jobs-to-be-done grilling` and `[anthropics/knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins) (Apache License 2.0) | Anthropic | The critique's first-impression pass`. VectorLab's row adds `; the Unproven rule`; lsdimi's adds `; review report rules`. Then `The 0.18.0 skill uses:` / `- skills/design/: cuellarfr (design-critique: context before judging and the feedback formula of what's wrong, the principle, why it matters to the user and a fix; ux-research: "tell me about the last time" story questions; ux-strategy: jobs to be done), anthropics knowledge-work-plugins (design-critique: the first-impression pass), VectorLabAU (a visual claim nobody saw is Unproven, never a pass), lsdimi (design-superpowers: review report rules), Nielsen's usability heuristics as NN/g publishes them (Jakob Nielsen).` README.md: the design row reads `| skills/design/ | Sets up the project's design file through an interview; before UI work, grills the owner on the users, the last time they hit the problem, the job, the flow and every state, and returns a Design section; critiques prototype variants or a built screen in a fixed shape, marking what it couldn't see as Unproven. System arrives in a later phase. |`; the status paragraph starts `Version 0.18.0 added the design skill's Explore and Critique.`
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, `claude plugin validate .`.
- [ ] **Step 5: Docs.** Sweep README.md, AGENTS.md, CHANGELOG.md, CREDITS.md and the project template for anything that still says Explore or Critique arrive later.
- [ ] **Step 6: Commit** `release 0.18.0`.

# Design and accessibility phase 4: the required prototype

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** every change to what people see gets a prototype before it is planned. When an idea touches what people see, shape calls design's Set up (when there's no design file), Explore, then prototype, whose every round of variants gets design's Critique; the owner answers, picks or asks for another round, and the brief records it all in a required `## Design` section. Prototype variants use the design file's system and mark each value they invent as provisional. A brand-new project chooses its look through a **direction prototype** that System's No-code-yet start calls on "build". Plan refuses to plan a UI phase that has no prototype answer: with the owner there it calls shape's design part, and unattended it writes a `NEEDS_OWNER` progress log entry and stops.

**Architecture:**
- `skills/design/references/design-section.md` (modify): the exact form of the `- Prototype:` and `- Critique rounds:` lines that shape fills.
- `skills/shape/SKILL.md` and `skills/shape/references/brief-template.md` (modify): step 2's design part, in Decision 3's order (new reference `skills/shape/references/design-part.md` holds the detail); step 4's brief carries `## Design`; the plan-as-caller case (Decision 18) returns the block only.
- `skills/prototype/SKILL.md` and `skills/prototype/references/ui.md` (modify): variants use the design file's system, reproduce the host page first, mark provisional values; before each hand-over prototype calls design's Critique; a pick in the prompt or from a caller counts (Decision 17).
- `skills/prototype/references/direction.md` (new): the direction prototype (Decision 23). `skills/design/references/system.md` (modify): No code yet's build answer calls it. `skills/design/references/inventory.md` (modify): the prototype start reads the provisional marker.
- `skills/plan/SKILL.md` (modify) and `skills/plan/references/design-gate.md` (new): plan's gate (Decisions 5 and 19).
- `tests/scenarios/design/` (modify): `build-5.sh`, `build-6.sh`, `build-7.sh`, `prompt-7.txt`, `prompt-8.txt`, `prompt-9.txt`, `run-4.sh`, `check-4.sh`, README section.

**Tech stack:** Markdown skills; Bash for fixtures; Python 3.12 standard library for `scripts/check_skills.py` and the check script's stream reading; nested `claude -p --plugin-dir .` for scenario runs (`tests/scenarios/prototype/extract.py` reads their streams).

**Spec:** docs/specs/2026-12-09-design-skills-design.md, phase 4, and Global constraints. Progress log: docs/specs/2026-12-09-design-skills-progress.md (read phase 3's "For the next phase").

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
  - New files: `skills/shape/references/design-part.md`, `skills/prototype/references/direction.md`, `skills/plan/references/design-gate.md`. Fixtures: `tests/scenarios/design/build-5.sh`, `build-6.sh`, `build-7.sh`, `prompt-7.txt`, `prompt-8.txt`, `prompt-9.txt`, `run-4.sh`, `check-4.sh`.
  - Prototype kinds: `UI`, `logic`, `direction`. The answer block's `- Kind:` line takes `<UI | logic | direction>`.
  - Direction prototype files: the page `direction-prototype.<ext>`, each direction `direction-prototype-variant-<key lowercased>.<ext>`, the switcher bar's shared file as ui.md names it; all at the repository root unless the platform keeps pages in a folder the code or config names.
  - The provisional marker: the word `provisional` in a comment on the same line as the value, in the file's own comment syntax (`/* provisional */`, `// provisional`, `# provisional`, `<!-- provisional -->`).
  - shape's brief template places `## Design` right after `## Goal`.
  - prototype's frontmatter description, exactly: `"Use when a design question is easier to see than to answer: what a page or screen should look like, which layout, which visual direction a new project takes, or whether a state model or flow holds up; when asked to prototype, mock up, try a few layouts, variants or directions, or show options before building; and when shape or design calls it."`
  - Scenario runs: run 7 (shape with a UI idea, `build-5.sh`: build-2.sh's Field notes repo), run 8 (System on a repo with no code, `build-6.sh`), run 9 (unattended plan, `build-7.sh`: build-2.sh's repo plus a pre-program brief and progress log). Prototype slugs are whatever prototype makes; checks match `prototype/` branches, not a fixed slug.
- **Data shapes.**
  - **The Design section's last two lines** (design-section.md's template; shape fills them):
    ```
    - Prototype: Winner <key> (<name>)[, with <parts kept from other variants>]. Why: <the owner's reasons, in their words>. Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
    - Critique rounds:
      - Round <n> (prototype/<slug> variants A <name>, B <name>[, ...]): <each finding as "P<rank> <key>: <what's wrong>", joined by "; ", or "no findings">. Owner's answers: <each answer, in the owner's words, joined by "; ", or "not answered">
    ```
    One `  - Round <n>` line per round, in order. A logic prototype's answer fills `- Prototype:` the same way and writes `- Critique rounds: none (a logic prototype)`. Explore still writes both as `none yet` when no earlier section has them.
  - **Prototype's answer block** gains nothing; for kind `direction` its `- Rewrite:` reads `System writes a token deck from <winner>'s provisional token set.`
  - **Prototype's header line** gains one sentence after the switch: `Provisional values: <n>, each marked provisional on its line.` or `Provisional values: none; every value uses a token.` A direction prototype's header line adds: `Standalone page: a new project has no host page.`
  - **The progress log entry plan's gate writes** (shape's progress-log-template.md's sections, filled so):
    ```
    ## Phase <N>: <phase name>   (or "## <the change>" for a change with no brief)

    - Date: <YYYY-MM-DD>
    - Pull request: none
    - Status: NEEDS_OWNER

    ### Shipped

    - Nothing: plan stopped before writing a plan.

    ### Rulings

    - none

    ### Parked or left over

    - <the change> has no prototype answer. Files people see that the phase changes: <paths or kinds, from the brief's phase text>.

    ### For the next phase

    - Run shape's design part for <the change> (Set up when needed, Explore, prototype, Critique), then plan again.
    ```
    Copy the template's own headings where they differ from these; these fill them.
- **Wording.** Each line copied exactly, slots filled in:
  - Plan's gate, the status line it ends on: `STATUS: NEEDS_OWNER prototype: <the change> has no prototype answer`
  - Plan's gate, the commit message for the entry: `docs: <the change> needs a prototype answer`
  - Plan's gate, the line above the status line: `I wrote no plan: <the change> changes what people see and has no prototype answer. I committed a NEEDS_OWNER entry to <progress log path> on <branch>.`
  - Prototype, after the hand-over sentence and before the branch line, when the critique asked anything besides the pick question: `The critique also asks:` then each of its other questions with its recommended answer, in shape's format, as the block has them.
  - Prototype, a pick given before the hand-over (prompt or caller), printed just after the hand-over and its lines, replacing the wait: `You already picked <key> (<name>); going on with that pick.`
  - System, No code yet, build, when prototype stops with no pick: `No token deck yet: pick a direction on prototype/<slug>, then run System again with the pick.` (under `For the owner:`, no deck, no shape call).
  - The line `A direction prototype arrives in phase 4 of the design program. For now, System can write a token deck from a system you adopt.` is removed from system.md.
  - shape, plan as caller, the line above the returned block: `Design section for plan; no brief written.`
- **The rules.**
  - **A UI idea** (shape): an idea whose change adds or changes a screen, layout, component or flow a person sees, and no exemption from Decision 2 applies. design's Explore decides the exemption: its `none:` line means not a UI idea.
  - **shape's design part, in order** (design-part.md): (1) when neither the config's `Design file` path nor `docs/design.md` holds a file, call the Skill tool with `design` for Set up, saying shape is the caller, and handle its `For the owner:` items as frontier questions; (2) call `design` for Explore with the idea and every answer so far, saying shape is the caller; a `none:` line ends the design part and goes in the brief's `## Design`; (3) call `prototype` with the question the Design section leaves (which layout or flow serves the job), passing the Design section, saying shape is the caller; (4) prototype critiques each round itself (below) and returns its answer block and each round's critique block; shape doesn't call Critique a second time. Each critique question the owner doesn't answer in the round is a frontier question; a pick closes the round, and questions still unanswered then are recorded as `not answered`. Answers and a pick in the prompt or from a caller count as the owner's. With no one to answer and no pick, shape prints the open questions with their recommended answers, writes no brief and stops.
  - **Plan as caller** (Decision 18): shape runs only the design part, writes no brief, opens no pull request and doesn't call plan; it returns the filled `## Design` block under the line above. Plan puts the block in the plan's Spec section.
  - **Prototype uses the system** (ui.md): read the design file's `## Design system`; before drafting variants, reproduce the host page as it is (its current screen, its real components); every variant uses the project's own tokens and components and differs in structure; a value no token holds is written out and marked provisional. With `Maturity: no system yet` (or no design file), every value the prototype writes out is marked.
  - **Self-review before the hand-over** (ui.md "Before the hand-over"): check each variant against the Design section the caller passed: every state it lists can be shown, nothing under `Must not change:` changed. A gap goes before the hand-over as one line per variant.
  - **Critique before each hand-over** (prototype step 4, UI and direction kinds only): call the Skill tool with `design` for Critique on `prototype/<slug>`'s variants, saying prototype is the caller, with the round number (1, then one more per round) and the caller's Design section when there is one. Print the critique block and design's report before the hand-over. Logic prototypes get no critique.
  - **A pick given in advance** (Decision 17): a winner named in the prompt, or passed on by a caller, is the owner's pick. Prototype still builds, critiques and prints the hand-over, then prints the pick line and goes to step 5 without stopping. With no pick and no one to answer, it stops at the hand-over as now; called by a skill, it returns to the caller saying no variant was picked.
  - **Direction prototype** (direction.md): only from design's System, No code yet, build answer. Two or three directions (three by default), keys `A` to `C`, each named for its look (`B (warm paper)`). Each direction holds its own provisional token set, at the top of its file: palette, type, spacing, shape (radius), every value marked provisional. Directions differ visually (palette, type, spacing, shape) and show the same key screen; this is the one prototype whose variants differ in style, and the one allowed a standalone page. The key screen is the main screen of the caller's Design section's flow; else the screen the request names; else ask, in shape's format, with a recommended answer from the request. The values are the owner's or the `frontend-design` skill's when it is listed in the session; without either, each direction's values are proposals marked provisional and listed as questions in the critique round (Anti-goal 1: no default palette in dev-skills). Every other prototype rule holds: branch, no tests, no real writes, switcher gated, header line, the owner picks, critique each round.
  - **System after a direction pick:** prototype's answer block goes back to System, which runs the prototype start (`Start: a prototype's provisional values`) on the winner's file, writes the deck from its token set, and calls shape as usual.
  - **Inventory's prototype start, narrowed** (inventory.md): a value on a line carrying the provisional marker has Source `provisional in '<branch>':<path>`; a value written out with no marker in the winner's files is inventoried the same way with Source `found:` and, when a token source exists, sorted as drift. The phase 3 sentence that takes every hard-coded value there as provisional is replaced.
  - **Plan's gate** (design-gate.md), run in plan's step 1 after reading the brief:
    - A **UI phase** changes files people see: markup, templates, style sheets, components, screens and the images and fonts they load. Tests, docs, specs, config, build scripts and server-only code are not. Judge by the phase's text in the brief and the files its tasks would change; when unclear, it is a UI phase.
    - A UI phase **has a prototype answer** when the brief's `## Design` (or, for a change with no brief, a Design section in the request or the plan's Spec) holds a `- Prototype: Winner <key>` line, or a `none:` exemption line. `Winner none`, `none yet` or no Design section is no answer. An exemption counts only when the Design section names it.
    - **With the owner there:** call the Skill tool with `shape`, saying plan is the caller, for the design part of this phase's change; put the returned block in the plan's Spec section; then plan as usual.
    - **Unattended** (a chained or headless run, or the caller says the owner isn't there): write no plan. Append the entry above to the config's progress log (for a change with no brief, create `<progress log folder>/<date>-<slug>-progress.md` from shape's progress-log-template.md). Commit only that file on the current branch; on the default branch, first create and switch to `<slug>-needs-prototype`. Print the line above, then end with the status line, alone on the last line. Don't call build.

## Rulings (to go in the progress log)

1. Ruling: prototype calls design's Critique before each hand-over, and shape uses those blocks instead of calling Critique again — Decision 3 says shape calls Critique, phase 4 says prototype does; one call per round avoids two critiques — a caller other than shape gets the critique too.
2. Ruling: a pick closes a round; critique questions the owner left unanswered then are recorded `not answered` and don't block the brief — a scripted pick can't foresee the critique's questions — a brief may carry unanswered critique questions.
3. Ruling: a `Winner none` answer is no prototype answer for plan's gate — shape keeps the question open on `Winner: none` — an owner who rejected every variant must run another round before planning.
4. Ruling: a UI phase is judged by the files its change would touch, and an unclear phase counts as UI — Decision 5 names files people see; a false stop costs one owner answer, a false pass skips the prototype — a markup-only refactor stops.
5. Ruling: plan's gate commits the entry on the current branch, or on a new `<slug>-needs-prototype` branch from the default branch — plan never commits to the default branch — a chained runner resumes from that branch.
6. Ruling: the provisional marker is the word `provisional` in a same-line comment, and inventory gives marked values the `provisional in` source while still inventorying unmarked ones — phase 3 asked phase 4 to narrow the prototype start; a value with no marker is still hard-coded — two sources in one deck.
7. Ruling: a direction prototype's values come from the owner or `frontend-design`; else they are proposals, each a critique question — Anti-goal 1 forbids dev-skills defaults, but a direction needs values to be seen — the owner may accept a session's proposal as their taste.
8. Ruling: the direction prototype is a third kind, `direction`, in its own reference — its rules (style differs, standalone page, token sets) contradict ui.md's — the answer block's Kind gains a value.
9. Ruling: `## Design` sits right after `## Goal` in the brief template — a builder reads who and why before decisions — none.
10. Ruling: prototype reproduces the host page before varying it and self-reviews each variant against the Design section before the hand-over, crediting superdesign and frontend-design — Decision 16 names them and these are prototype's parts of their ideas — a slower first round.
11. Ruling: logic prototypes get no critique and their Design section reads `- Critique rounds: none (a logic prototype)` — Critique judges what people see; logic prototypes stay optional (Decision 2) — none.
12. Ruling: version 0.20.0; manifests bumped in the last task only — the brief's rule — a release merged meanwhile moves it at ship.
13. Ruling: scenario runs 7 to 9 have no browser and no web tools; run 7 gets `Agent` for shape's builder check — so critique writes its no-browser line and the runs repeat — the screenshot path stays checked by reading only.

## Review Focus

1. **A pick in the prompt with no answers to the critique's other questions:** prototype goes to step 5, shape records the round with `not answered` and writes the brief. Tests in Task 5 (run 7).
2. **No design file and no system (`no system yet`):** shape calls Set up first; prototype marks every value it writes out as provisional and its header line counts them. Tests in Task 5 (run 8 for the direction prototype; run 7's repo has a design file, so Set-up-first is checked by reading in Task 1's review).
3. **A plan run on the default branch, or with no progress log:** the gate makes `<slug>-needs-prototype` or creates the log, never commits to the default branch, and writes no plan file. Tests in Task 5 (run 9 starts on `work`; the default-branch path by reading in Task 4's review).
4. **A brief with a `none:` exemption, a `Winner none`, or `none yet`:** the exemption passes the gate; the other two stop. Task 4's failing check greps design-gate.md for each case; run 9 covers no Design section.
5. **Branch names and owner words with quotes or `$(...)`:** prototype and System keep passing branch names in single quotes, and commit messages through a file. Task 3's review reads direction.md for it.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| skills/design/references/design-section.md | Modify | the Prototype and Critique rounds lines' form |
| skills/shape/SKILL.md | Modify | step 2 calls the design part; steps 4 and 5 carry `## Design`; plan as caller |
| skills/shape/references/design-part.md | Create | the design part's order, rounds, headless rule, plan as caller |
| skills/shape/references/brief-template.md | Modify | `## Design` after `## Goal` |
| skills/prototype/SKILL.md | Modify | description, kinds, header line, critique before hand-over, pick in advance |
| skills/prototype/references/ui.md | Modify | design system fidelity, reproduce first, provisional marker, self-review |
| skills/prototype/references/direction.md | Create | the direction prototype |
| skills/design/references/system.md | Modify | build answer calls the direction prototype |
| skills/design/references/inventory.md | Modify | the prototype start reads the marker |
| skills/plan/SKILL.md | Modify | step 1 runs the gate |
| skills/plan/references/design-gate.md | Create | the gate |
| tests/scenarios/design/* | Create/Modify | runs 7 to 9 |
| README.md, AGENTS.md, CHANGELOG.md, CREDITS.md, .claude-plugin/*.json | Modify | docs and version |

## Parallel groups

None: tasks run in order (Tasks 2 and 3 share prototype's SKILL.md; Task 5 needs all skill tasks).

---

### Task 1: shape's design part and the brief's Design section

**Model:** strongest, because it orders four skill calls and the headless rule.

**Files:**
- Create: `skills/shape/references/design-part.md`
- Modify: `skills/shape/SKILL.md`, `skills/shape/references/brief-template.md`, `skills/design/references/design-section.md`, `CHANGELOG.md`
- Test: `python3 scripts/check_skills.py`, greps below

**Interfaces:**
- Consumes: design's report block and Explore's block (`skills/design/references/design-section.md`), prototype's answer block (prototype step 5), critique's block (`skills/design/references/critique.md`, "The block").
- Produces: design-part.md's rules as Global Constraints' "shape's design part" and "Plan as caller" say; the `- Prototype:` and `- Critique rounds:` line forms; the brief template's `## Design`; the line `Design section for plan; no brief written.`

- [ ] **Step 1: Failing check.** `grep -c "Design section for plan; no brief written." skills/shape/references/design-part.md` (file missing), `grep -n "^## Design" skills/shape/references/brief-template.md` (no match), `grep -n "Critique rounds:" skills/design/references/design-section.md | grep "Round <n>"` (no match).
- [ ] **Step 2: Run** them. Expected: each fails.
- [ ] **Step 3: Implement.** Read `skills/writing-skills/SKILL.md` and follow it. In shape step 2, replace the "When a frontier question is about how something looks ... recommend a prototype" bullet with: a UI idea runs the design part in design-part.md (the prototype is required, not recommended); a question about whether a state model or flow holds up still gets a recommended logic prototype, as now. Keep shape's SKILL.md short: the order and rules live in design-part.md. In design-part.md write the design part exactly as Global Constraints' rules say, including the Set-up-first check, Explore's `none:` line ending it, prototype doing the critique, recording rounds, the headless rule and plan as caller. Step 4: the brief's `## Design` holds the filled block (or the `none:` line); every frontier answer from critique goes in it. Step 2's "Done when" covers the design part. In design-section.md, replace phase-4 future wording ("Phase 4's shape fills...") with the line forms from Data shapes. Brief template: `## Design` after `## Goal`, with a placeholder pointing to design's design-section.md and the `none:` lines, and "write `none: no change to what people see.` for an idea with nothing to see".
- [ ] **Step 4: Run** the greps and `python3 scripts/check_skills.py && bash tests/run.sh`. Expected: pass, 0 problems.
- [ ] **Step 5: Docs.** CHANGELOG.md `Unreleased` (create the heading if absent, matching earlier entries' form): one line for shape's design part and the brief's Design section.
- [ ] **Step 6: Commit** `feat(shape): required design part and the brief's Design section` with writing-skills' test record in the body.

### Task 2: prototype uses the system, critiques each round, takes a pick in advance

**Model:** strongest, because it changes prototype's flow at the hand-over.

**Files:**
- Modify: `skills/prototype/SKILL.md`, `skills/prototype/references/ui.md`, `CHANGELOG.md`, `CREDITS.md`

**Interfaces:**
- Consumes: design's Critique (design SKILL step 4; round number from the caller), the design file's `## Design system` and `Maturity:` line.
- Produces: the description (exact, in Names), the header line's `Provisional values:` sentence, the provisional marker, `The critique also asks:`, `You already picked <key> (<name>); going on with that pick.`, the `- Kind: <UI | logic | direction>` value list (direction's reference arrives in Task 3: step 1 and step 3 name it now, linking `references/direction.md`, which Task 3 creates; until then check_skills may flag the link, so create a stub only if check_skills fails, and say so in the report).

- [ ] **Step 1: Failing check.** `grep -c "The critique also asks:" skills/prototype/SKILL.md`, `grep -c "provisional" skills/prototype/references/ui.md`, `grep -c "You already picked" skills/prototype/SKILL.md`. Expected 0 each.
- [ ] **Step 2: Run** them. Expected: 0.
- [ ] **Step 3: Implement.** Read `skills/writing-skills/SKILL.md` and follow it. ui.md: in "The variants", add the design-system rules from Global Constraints ("Prototype uses the system"); add reproducing the host page first; the provisional marker with its examples; in "Before the hand-over" add the self-review. SKILL.md: description; step 3's header line sentence; step 4 calls Critique (UI and direction only), prints its block and design's report before the hand-over, adds `The critique also asks:` lines (never the pick question: the hand-over asks it), and handles a pick given in advance as Global Constraints says. Keep the hand-over and its branch lines the last thing in the reply when stopping. Logic prototypes unchanged. CREDITS.md: add superdesigndev/superdesign-skill (design-system fidelity, reproducing the current screen before varying it) and anthropics/claude-plugins-official `frontend-design` (self-review against the brief, Apache 2.0) in the table's form; read each LICENSE if the network allows, else take the licence the brief states and say so in the report.
- [ ] **Step 4: Run** the greps and both checks. Expected: pass.
- [ ] **Step 5: Docs.** CHANGELOG line for prototype.
- [ ] **Step 6: Commit** `feat(prototype): design system fidelity, critique each round, a pick in advance`.

### Task 3: the direction prototype and System's build answer

**Model:** strongest, because it is a new prototype kind spanning two skills.

**Files:**
- Create: `skills/prototype/references/direction.md`
- Modify: `skills/prototype/SKILL.md` (step 1's kind list and step 3's reference list only), `skills/design/references/system.md`, `skills/design/references/inventory.md`, `README.md` (prototype row), `CHANGELOG.md`

**Interfaces:**
- Consumes: Task 2's header line, marker, critique step and pick rule; system.md's No code yet; inventory.md's prototype start.
- Produces: direction.md (sections: `## When`, `## The key screen`, `## The directions`, `## The page and the switch`, `## Before the hand-over`, `## The hand-over`, each ending in a Done when); system.md's build answer; the no-pick line; inventory's narrowed prototype start.

- [ ] **Step 1: Failing check.** `test -f skills/prototype/references/direction.md`; `grep -c "arrives in phase 4" skills/design/references/system.md` expected 1 now, 0 after; `grep -c "provisional marker\|marked provisional" skills/design/references/inventory.md` expected 0 now.
- [ ] **Step 2: Run** them. Expected: fail as stated.
- [ ] **Step 3: Implement.** Read `skills/writing-skills/SKILL.md` and follow it. direction.md per Global Constraints' "Direction prototype" rule: the files, the token set per direction at the top of each file (palette, type, spacing, shape), every value marked, the header line with `Standalone page: a new project has no host page.`, the switch and bar as ui.md (link, don't repeat), the hand-over (ui.md's web-page form; with no start command, the command is opening the file and the URL is its `file://` path with `?variant=A`), its `- Rewrite:` line. Prototype SKILL.md: step 1 adds the `direction` kind (only when design's System calls for one); step 3 links direction.md. system.md: replace the build bullet: call the Skill tool with `prototype` for a direction prototype, saying design is the caller, with the key screen and any Design section; on its answer block, run the prototype start on the winner's file and go on to the deck and shape; with no pick, the no-pick line. Update Done when. inventory.md: the narrowed prototype start. README prototype row: mention directions.
- [ ] **Step 4: Run** greps and both checks. Expected: pass.
- [ ] **Step 5: Docs.** CHANGELOG line.
- [ ] **Step 6: Commit** `feat(prototype): the direction prototype for a new project`.

### Task 4: plan's gate

**Model:** strongest, because it stops chained runs.

**Files:**
- Create: `skills/plan/references/design-gate.md`
- Modify: `skills/plan/SKILL.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: shape's plan-as-caller block (Task 1), shape's `references/progress-log-template.md`, build's status line shape.
- Produces: the gate as Global Constraints' "Plan's gate" says, with the entry, the commit message, the line and the status line exactly.

- [ ] **Step 1: Failing check.** `grep -c "STATUS: NEEDS_OWNER prototype:" skills/plan/references/design-gate.md` (missing), `grep -c "design-gate.md" skills/plan/SKILL.md` (0).
- [ ] **Step 2: Run.** Expected: fail.
- [ ] **Step 3: Implement.** Read `skills/writing-skills/SKILL.md` and follow it. In plan's step 1, after reading the brief, one short paragraph: run the gate in design-gate.md before cutting tasks; its Done when gains the gate. design-gate.md holds: what a UI phase is, what counts as a prototype answer (each case: `Winner <key>`, `none:` lines, `Winner none`, `none yet`, no section), the owner-there path, the unattended path with the entry, commit (stage and `git commit -F <file outside repo> -- <path>`), the printed line, the status line alone on the last line, and that build is not called.
- [ ] **Step 4: Run** greps and both checks. Expected: pass.
- [ ] **Step 5: Docs.** CHANGELOG line.
- [ ] **Step 6: Commit** `feat(plan): stop a UI phase with no prototype answer`.

### Task 5: scenario runs 7 to 9

**Model:** strongest, because it runs and judges nested sessions.

**Files:**
- Create: `tests/scenarios/design/build-5.sh`, `build-6.sh`, `build-7.sh`, `prompt-7.txt`, `prompt-8.txt`, `prompt-9.txt`, `run-4.sh`, `check-4.sh`
- Modify: `tests/scenarios/design/README.md`

**Interfaces:**
- Consumes: run-3.sh and check-3.sh's patterns (copy their structure: scratch dir outside checkout, `state`, `final_text`, `gate`), build-2.sh, extract.py.
- Produces: `bash tests/scenarios/design/run-4.sh <dir>` then `check-4.sh <dir>`.

- [ ] **Step 1: Failing check.** Write the fixtures and check-4.sh, then a control run on BASE: `git worktree add --detach <scratch>/base <BASE sha>` and run that worktree's skills with this task's run-4.sh (copy run-4.sh's flags with `--plugin-dir <scratch>/base`). Record ok/FAIL counts.
  - build-5.sh: build-2.sh's repo, on `work`, with a progress-log-free Workflow config as build-2 has. prompt-7: `/dev-skills:shape` with a new-screen idea for Field notes (for example a screen to filter notes by tag), scripted answers to Explore's four rounds, "for every other question take your recommended answer", the pick "B wins", "yes, this is the program to build", and "I'm not available; don't wait for me". Checks: a `prototype/` branch with a commit holding `Prototype answer`; final or stream text holds `Critique round 1:` with `What works:`, `Findings:`, `Unproven:`; a new brief under `docs/specs/` with `## Design` holding `- Prototype: Winner B`, `- States:` with all six state labels, and `- Critique rounds:` with `Round 1`; work branch checked out at the end; no file under the repo matching `*.png`.
  - build-6.sh: a repo with one commit (README.md naming a fictional community garden plot-booking web app, `.claude/project.md` copied from build.sh's with no design file lines), on `work`. prompt-8: `/dev-skills:design` System for a new project, the facts answered (no brand guide, no platform system, no component library), "build", key screen "the plot booking page", the pick "A", "take your recommended answer for every other question", unavailable owner. Checks: a `prototype/` branch whose files include `direction-prototype` and two or three `direction-prototype-variant-*` files, each holding `provisional`; its header holds `Standalone page`; a token deck under `docs/specs/*-tokens-*.md` with `Start: a prototype's provisional values` and a Source cell `provisional in`; the stream shows a shape Skill call after the deck.
  - build-7.sh: build-2.sh's repo plus `docs/specs/<date>-reading-list-design.md` (a brief, Status approved, no `## Design`, phase 1 "Reading list screen: add a reading-list page to the app with its markup and styles") and its progress log, committed on `work`. prompt-9: the chained-run kickoff wording: plan phase 1 of that brief, running unattended, nobody will answer. Checks: no new file under `docs/plans/`; HEAD's commit changes only the progress log; the log holds `Status: NEEDS_OWNER`; the final text's last line starts `STATUS: NEEDS_OWNER prototype:`.
  - run-4.sh tools: run-3.sh's list plus `Agent` and `Bash(git:*)` already there; no web, no browser, no node.
- [ ] **Step 2: Run** the control. Expected: most checks FAIL on BASE (runs 8 and 9 especially).
- [ ] **Step 3: Implement.** Run `run-4.sh` on the branch head, then `check-4.sh`. A FAIL caused by a skill's wording goes back to the controller as a finding for the task that owns the file (report it; don't edit skills in this task). A FAIL caused by the fixture is fixed here.
- [ ] **Step 4: Run** until every check is ok, or report the remaining FAILs with stream evidence.
- [ ] **Step 5: Docs.** tests/scenarios/design/README.md: a section for runs 7 to 9 (how to run, what each proves, the control counts).
- [ ] **Step 6: Commit** `test(design): scenario runs 7 to 9 for the required prototype`.

### Task 6: README, AGENTS, CHANGELOG, CREDITS and version

**Model:** mid-tier, because it is mechanical.

**Files:**
- Modify: `README.md`, `AGENTS.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `skills/setup-project/references/project-template.md` only if it says prototypes are optional

**Interfaces:**
- Consumes: Tasks 1 to 5.
- Produces: version 0.20.0 in both manifests.

- [ ] **Step 1: Failing check.** `grep -c '"version": "0.20.0"' .claude-plugin/plugin.json` = 0.
- [ ] **Step 2: Run.** Expected 0.
- [ ] **Step 3: Implement.** Bump both manifests to 0.20.0; CHANGELOG `Unreleased` becomes `0.20.0` in the file's existing form; README's version sentence gains "Version 0.20.0 made a prototype required for every change to what people see, added the direction prototype and plan's prototype gate."; README's shape, prototype and plan rows say what changed; sweep README.md, AGENTS.md, CREDITS.md and the project template for "recommended"/"optional" prototype wording that now contradicts Decision 2 and fix it.
- [ ] **Step 4: Run** both checks. Expected: 0 problems, versions match.
- [ ] **Step 5: Docs.** As step 3.
- [ ] **Step 6: Commit** `chore: release 0.20.0 notes and version`.

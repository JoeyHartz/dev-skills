# dev-skills: design and accessibility: progress

Brief: docs/specs/2026-12-09-design-skills-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase 1: The design skill: Set up

- Date: 2026-12-09
- Pull request: #35
- Status: DONE

### Shipped

- `skills/design/`: a new skill. Set up writes or updates the project's design file (default `docs/design.md`) through a four-round interview, each question with a recommended answer: users under the voice file's audience names (jobs, motives, context, abilities and assistive tech), platforms and viewports, themes, where the design system lives (pointed to, never copied), principles, standing design decisions and open questions. It prints the `Design file`, `Accessibility target` and `Accessibility check` config lines under `For the owner:` and commits `docs: design file` when started alone on a non-default branch. Explore, Critique and System have entry points that print the not-yet line.
- References: `interview.md`, `design-file-template.md` (`# Design` plus eight sections) and `example-design-file.md` (a fictional project, structure only).
- Config: three new lines after `Voice check` in the template and both examples (`none` in both).
- setup-project: step 1 finds the design facts; step 2 offers design's Set up when a repo with screens has no design file, and passes design the draft's values; step 5 commits the design file.
- `tests/scenarios/design/`: practice-repo builder, prompt, `run.sh` and `check.sh` (11 checks). Control on the base: 3 ok, 8 FAIL. With the skill: 11 ok (three runs, the last on the final code).
- Version 0.17.0; README, CHANGELOG and CREDITS (VectorLab, Dimitrios Arapis).

### Rulings

- Ruling: phase 1's description covers only Set up's triggers; phases 2 and 3 widen it — a description that names Explore's and Critique's triggers now would route UI work to a skill that only prints "arrives in phase 2" — a request to critique gets no design suggestion until phase 2.
- Ruling: one not-yet line covers Explore, Critique and System — three jobs, one message — a later phase must edit one sentence instead of three.
- Ruling: `Maturity` takes three found values (`no system yet`, `tokens only`, `tokens and components`); components with no tokens read `no system yet` — the brief names no scale — drift shows only after System's inventory (phase 3).
- Ruling: the design file's `## Accessibility` section is one fixed pointer line; an existing file's target and check go to the config lines, its other accessibility rules to Principles or Standing design decisions — Builder's call 3 — none known.
- Ruling: the accessibility target needs no answer: the owner's, else a target the repo states, else WCAG 2.2 AA — Decision 11 — an owner who wanted none must say so.
- Ruling: the example design file fills the fictional Field notes app with process and behaviour principles, not visual values — Anti-goal 1 — an agent might copy a fictional principle; its first line says to copy structure only.
- Ruling: both setup-project examples get `none` for all three lines — neither repo was read this session — the owner corrects them after running Set up there.
- Ruling: the scenario's practice repo starts on branch `work` — so the run tests design's commit — the default-branch path is tested only by reading.
- Ruling: phase 1 credits VectorLabAU/skills (VectorLab) and lsdimi/design-superpowers (Dimitrios Arapis), both MIT, read from their LICENSE files — those are what Set up adapts — the others arrive with their phases.
- Ruling: version 0.17.0, from main's 0.16.0 — the brief's rule — a release merged meanwhile moves it at ship.
- Ruling: the plan's Task 2 grep expected 9 `## ` lines; the template has 8 plus `# Design` — a miscount — none.
- Ruling: Set up's gap line states the code fact and marks any measure no tool took `Unproven`, naming WCAG 2.2 criteria with number and level — Global constraints 6 and 7; a pressure run wrote a hand-worked contrast ratio as fact — Set up reports gaps more cautiously.
- Ruling: no pressure run of setup-project's design offer — nested runs refuse edits under `.claude/`, which setup-project writes — the offer, the repeated call and the step 5 commit are checked by reading only.
- Ruling: `check.sh` accepts a config line wrapped as "Add to `.claude/project.md` under Domain and docs: `` `- Design file: ...` ``" — the passing runs wrote it so — a caller parsing bare lines must strip the lead-in.

### Parked or left over

- Paths checked by reading only, no run: round 1 unanswered, the not-yet path, an existing, noted or value-holding design file, a stated target, components without tokens, no voice file, setup-project's offer.
- The example's Themes line ("no switch in the app") and Phone viewport ("one column") infer a little beyond the scenario's answers.
- Commit cde13b7's body keeps an older Pressure run line; 6e57c64 holds the ruled one.

### For the next phase

- Widen `skills/design/SKILL.md`'s description for Explore and Critique (Ruling 1), and replace the not-yet line in step 1 and the gap line's "arrives in phase 5" wording as jobs arrive.
- The report block is `Design:` with `Job`, `Design file`, `Design system`, `Not committed`, `For the owner`; Explore and Critique return their own blocks, as the brief says.
- The scenario is `bash tests/scenarios/design/run.sh <fresh dir>` then `check.sh <dir>`; phase 2 can build on its practice repo (Set up already run), as the brief asks. In nested runs, a commit message file under /tmp was refused once; the session used `git commit -F -`.

## Phase 2: design's Explore and Critique

- Date: 2026-12-09
- Pull request: pending
- Status: DONE

### Shipped

- design's **Explore** (step 3, `references/explore.md`, `references/design-section.md`): before UI work it finds the facts, then grills the owner in four rounds in shape's format (users and the last time they hit the problem, the job, motive and trigger; what must not change and the success measure; the flow and every state; components reused, each new one with why the existing one isn't enough). It returns a `## Design` block with the six states plus any the idea adds, `Open:` slots for unanswered questions, and `none:` lines for the three exemptions. With round 1 unanswered it prints round 1's questions and `No Design section yet: round 1 of Explore is unanswered.` Real people's names in stories become audience names. With `frontend-design` installed, it informs the recommended answers.
- design's **Critique** (step 4, `references/critique.md`): a fixed-shape critique (context, at least three things that work, findings P0 to P3 with what's wrong, the rule it breaks, why it matters and a fix, a shared root cause, the Unproven list, questions ending on the pick question). It looks with a browser when the session has one, screenshots each variant at each viewport and theme into the scratch folder (`r<n>-<key>-<viewport>-<theme>.png`), never switches branches (a detached worktree, removed on every path), and marks every visual or interaction claim nobody saw as Unproven, anywhere in the reply. Without a browser `Seen:` reads `- Seen: none: no browser in this session`.
- Both run alone or for a caller, print their block just above the unchanged `Design:` report, write no file and commit nothing. The not-yet line now covers System only.
- `tests/scenarios/design/`: `build-2.sh` (phase 1's repo with Set up done and `prototype/reading-list`), prompts 2 to 4, `run-2.sh`, `check-2.sh` (19 checks). Control on the base: 9 ok, 5 FAIL. With the skill, on the final code: 19 ok.
- Version 0.18.0; README, CHANGELOG, CREDITS (cuellarfr/design-skills, anthropics/knowledge-work-plugins under Apache 2.0; VectorLab's Unproven rule; lsdimi's report rules).

### Rulings

- Ruling: Explore and Critique print their own block just above the unchanged `Design:` report — phase 1's "Explore and Critique return their own blocks" and setup-project reads the report by label — a caller in phase 4 reads two blocks.
- Ruling: the Design section's shape lives in `skills/design/references/design-section.md`, with fixed labels — Decision 4 lists contents, not labels — phase 4's brief template must point to it.
- Ruling: Explore with no one to answer follows Set up's rule; round 1 counts as answered when the owner's answers (the prompt, a caller or an earlier Design section) give any of round 1's answers, never the idea's own description — the branch review found an earlier "last time, motive or trigger" threshold threw away audience and job answers — a caller may receive a block with many `Open:` slots.
- Ruling: a "last time" question's recommended answer is the story the facts suggest, marked as a guess — Global constraint 3 — an owner may accept a guess as their story.
- Ruling: P0 blocks the job or fails a Level A criterion in a way that blocks someone; P1 much harder, or fails at the target level; P2 breaks the design file or adds friction; P3 polish — the brief names ranks without definitions — phase 5's accessibility mapping must match.
- Ruling: Critique never critiques wording; the voice line goes under `For the owner:` only when a string and the voice rule it differs from can be quoted — Anti-goal 6 — a copy problem waits for voice.
- Ruling: the pick question carries a recommended answer naming a variant; the owner picks — Global constraint 3; prototype forbids picking, not recommending — an owner may lean on it.
- Ruling: Critique never switches branches; it serves variants from a detached worktree in the scratch folder, removing a leftover one first and its own on every path, and passes branch names in single quotes — the owner's checkout stays as it is — a start command needing untracked files installs them there or the look is Unproven.
- Ruling: until phase 5, Critique reads accessibility itself, citing WCAG 2.2 criteria with number and level; measures with no tool are Unproven — the brief — findings may differ once phase 5 lands.
- Ruling: Explore or Critique with no design file goes on with the voice file's names, else the owner's, and puts the Set up line under `For the owner:` — Global constraint 4 and Decision 3 — a run alone judges against fewer facts.
- Ruling: Critique's questions sit in its block and are also copied under the report's `For the owner:`, whoever is there — a caller reads the report block — duplication in the reply.
- Ruling: `build-2.sh` writes `docs/design.md` from `example-design-file.md` without its first line instead of running Set up — the same answers, and fixed runs compare — a change to the example changes the fixture.
- Ruling: the critique scenario gives the run no browser — the Done when asks for an Unproven list with no browser — the screenshot path is checked by reading only.
- Ruling: version 0.18.0; manifests bumped in the last task only — the brief's rule — a release merged meanwhile moves it at ship.
- Ruling: CREDITS.md's opening says each project is MIT unless the table names another; knowledge-work-plugins is marked Apache License 2.0 — Decision 16 — none.
- Ruling: the `Open: <the question>` hard limit applies only to Explore's and Critique's blocks — Set up leaves unanswered slots out of the design file — none.
- Ruling: Task 2's review fix had no scenario run of its own; the later scenario runs on the final code (Task 3, its fix, the branch fixes) re-ran prompts 2 and 3 — the scenario runs all three prompts together — a partly answered round 1 stays untested by any prompt.
- Ruling: Critique's Unproven prohibition got one scenario run per wording, not a three-run micro-test — five scenario runs across the fix rounds converged on the target — a wording that holds once may slip later.
- Ruling: the controller validated the whole-branch review's findings itself and re-checked the last two-finding fix (0f1afdf) by reading — the findings were concrete and overlapping, and the last fix was nine lines — a validator or re-reviewer might have caught one more.
- Ruling: one phrase in the last run 4 ("so the card's text colour changes in dark mode but its background doesn't") is a code fact worded as behaviour; parked — dark mode is on the Unproven list and critique.md forbids the form — a reader may take that phrase as seen.

### Parked or left over

- No scenario has a browser: screenshots, the first-impression and keyboard passes, the worktree path, stopping a server, the stop for secrets or production data, and branch names holding `$(...)` or quotes are checked by reading only.
- No prompt covers: round 1 answered by audiences only, an earlier Design section carrying Prototype and Critique rounds lines, the `frontend-design` conditional, Critique with no design file, a built screen, an owner answering live.
- Motive and Triggered-now slots can still carry a real person's name (the name rule names Last time); run 3's prose above the block repeated "Maya" while the block was clean.
- Explore proposes `Accessibility check: none` without looking for a check (as the not-yet path did).
- Some commit bodies' test records list several forms on the `Form:` line and depart from `none — ...` on Control run lines.

### For the next phase

- design's steps are now 1 Pick the job, 2 Set up, 3 Explore, 4 Critique, 5 Report and commit. System is the only not-yet job: replace `System arrives in phase 3 of the design program. For now I can run Set up, Explore or Critique.` and widen the description for System.
- Explore's block shape is `references/design-section.md`; Critique's is the fenced template at the end of `references/critique.md`. Phase 4's shape and prototype should point to them, and fill `Prototype:` and `Critique rounds:` (Explore copies them from an earlier section, else `none yet`).
- The scenario is `bash tests/scenarios/design/run-2.sh <fresh dir>` then `check-2.sh <dir>` (about 7 minutes); `build-2.sh` gives a repo with Set up done and a prototype branch to build on. Nested runs still commit with `git commit -F -`.

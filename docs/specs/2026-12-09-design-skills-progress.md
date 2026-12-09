# dev-skills: design and accessibility: progress

Brief: docs/specs/2026-12-09-design-skills-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase 1: The design skill: Set up

- Date: 2026-12-09
- Pull request: pending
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

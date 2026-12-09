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
- Pull request: #37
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

## Phase 3: design's System

- Date: 2026-12-09
- Pull request: pending
- Status: DONE

### Shipped

- design's **System** (step 5; the report is now step 6): it picks one of four starts (`code with no system`, `a system with gaps or drift`, `a prototype's provisional values`, or No code yet, whose adopt answer gives `an adopted system`), inventories every colour, size, spacing, radius, shadow, font and motion value the tracked files hard-code (each place one value at a path and line), groups near-duplicates for the owner to confirm, finds drift (values that match a token, in every theme or some; near-duplicates of a token; tokens nobody uses), and writes a token deck: raw values, roles and component tokens, each with its value, source and every place it replaces, plus To confirm items (naming scheme, each kind's scale, near-duplicate groups, theme-only matches, the token source path). It writes no code, calls shape with the deck (even headless) and commits the deck alone (`docs: token deck <scope>`) when started alone on a non-default branch.
- No code yet: the facts first, then `❓ Should this project adopt an existing design system rather than build its own?`; "build" prints the phase 4 line; unanswered writes no deck.
- References: `system.md` (starts and steps), `inventory.md` (what counts, same value, near-duplicates, drift), `token-deck.md` (path, template, filling in). The report gains `- Token deck:`.
- shape takes a token deck as it takes a copy deck: its To confirm items join the frontier, answers go into the deck line or cell they change, the approved deck is the brief's spec (`Token deck: <path>`), and a headless run prints every open question in one round (copy decks too).
- `tests/scenarios/design/`: `build-3.sh` (Shift board, no tokens, 25 places), `build-4.sh` (Field notes plus a drift commit), prompts 5 and 6, `run-3.sh`, `check-3.sh` (24 checks). Control on the base: 5 ok, 19 FAIL. On the final code: 24 ok.
- Version 0.19.0; README, CHANGELOG, CREDITS (no outside source).

### Rulings

- Ruling: System is step 5 and the report step 6 — the brief lists System fourth, voice puts the report last — none cites the old number.
- Ruling: the deck holds a fixed `## Drift` with three sub-tables; with no source it reads `None: no token source yet.` — Decision 22's three kinds of drift — a new system's deck carries an empty section.
- Ruling: every place appears exactly once, on the row of the token the code will use there; a place is one value at one path and line — avoids double listing — a raw value's places may sit under its role.
- Ruling: near-duplicate thresholds are mechanical (RGB channels within 8; lengths within 1px or 10%; durations within 10%; same first font family) and only propose a group; the recommended answer is yes or no from the facts — repeatable runs without a taste rule — the owner says no to a close scale step.
- Ruling: a role gets one role token per raw token it uses, with a To confirm item when a role uses several — one token per role would merge a navy header and a white page — more role tokens than the plan said.
- Ruling: System inventories every kind even when the request names only some — Decision 22 lists all seven kinds and the deck becomes the brief's spec — an owner can't ask for a one-kind deck.
- Ruling: a breakpoint counts only when the token format works in a media query — CSS custom properties don't — a skipped breakpoint isn't mentioned in the deck.
- Ruling: the prototype start inventories only the winner's files, diffing from the `Started from:` sha, else the current branch when it isn't the prototype branch, else asks; every hard-coded value there counts as provisional until phase 4 fixes the marker — phase 4 owns the marker — phase 4 must narrow system.md's prototype start.
- Ruling: No code yet stops at the adopt-or-build question; build prints the phase 4 line — the direction prototype is phase 4 — none until then.
- Ruling: the report gains `- Token deck:`, printed by every job — callers read by label — one more line for setup-project.
- Ruling: System commits the deck alone unless shape did — voice's copy-deck rule — none.
- Ruling: the inventory reads tracked files only and skips the token source, dependencies, build output, tests, docs and specs (and so do the unused-token references) — not the project's UI code — a style in an untracked file is missed.
- Ruling: shape's headless deck rule prints every open question in one round, for copy decks too — rounds of four left 10 of 12 To confirm items unprinted — a longer For the owner list for voice's Audit (its headless scenario still passes).
- Ruling: token-deck.md's "After it's approved" points to shape by name — one rule, one home — none.
- Ruling: the brand-guide fact is asked when the session has no web tool — the plan, as voice's Set up — an owner answers a fact.
- Ruling: run 6 uses phase 1's repo plus a drift commit (`#2f6b4f`, `#fbfaf6`, `1rem`, `0.45rem` in `style.css`) — phase 1's repo hard-codes nothing — the drift is the fixture's.
- Ruling: reruns that write a `-2` deck and call shape again are parked — never overwriting is the safe half — a same-day rerun can open a second brief.
- Ruling: no size bound on the inventory, parked — the request's scope narrows a run — a very large repo may overrun a session.
- Ruling: the controller re-checked small fix rounds by reading (Task 2 round 2, Task 3 round 1, Task 4, branch round 2) — each a few lines against named findings — a fresh re-reviewer might find one more.
- Ruling: CREDITS gets a 0.19.0 entry with no outside source — Decision 16 names none for System — none.
- Ruling: version 0.19.0 — the brief's rule — a release merged meanwhile moves it at ship.

### Parked or left over

- Checked by reading only, no scenario: the prototype start (its `<base>` question, the winner's files), No code yet (adopt, build, unanswered), a deck path taken, theme-only blocks, a token used only through another token, a near-duplicate answered no, a breakpoint in a preprocessor format, shape's steps 4 and 5 with an owner answering a token deck.
- check-3.sh doesn't catch a place listed twice or a cross-kind merge; it and check-2.sh share copied helpers (a `lib.sh` would remove that).
- Same-day reruns pile up `-2` decks and shape calls; the inventory has no size bound for very large repos.
- Run 5 once recommended "Use 16px for 15px? yes; a smaller shift title deserves its own step" (a reason against its own answer; written before the yes-or-no fix).
- Voice's audit scenario counted 26 strings to change against its README's 25 (voice's own behaviour).
- The plan's Global Constraints still show `Recommended: yes, <why>`; the skill's form is `<yes | no>`.

### For the next phase

- design's steps: 1 Pick the job, 2 Set up, 3 Explore, 4 Critique, 5 System, 6 Report and commit. There is no not-yet job left. The report block has `- Token deck:` after `- Design system:`.
- Phase 4: prototype's provisional-value marker should be what `skills/design/references/inventory.md`'s prototype start reads (it now takes every hard-coded value in the winner's files); No code yet's build answer prints `A direction prototype arrives in phase 4 of the design program. For now, System can write a token deck from a system you adopt.` in `system.md`: replace it with the call to prototype's direction prototype.
- shape's step 2 already handles both decks; phase 4's shape changes (Design section, Set up/Explore/prototype/Critique order) sit beside those bullets.
- The scenario is `bash tests/scenarios/design/run-3.sh <fresh dir>` then `check-3.sh <dir>` (about 10 minutes, two runs). Nested runs commit with the session's trailers in scratch repos only.

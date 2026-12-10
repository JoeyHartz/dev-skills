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
- Pull request: #39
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

## Phase 4: The required prototype

- Date: 2026-12-10
- Pull request: #41
- Status: DONE

### Shipped

- shape's **design part** (`skills/shape/references/design-part.md`): an idea that changes a file people see runs design's Set up (with no design file), Explore, then a required prototype, critiqued each round; the owner answers, picks or asks for another round. The brief gets `## Design` right after `## Goal`, holding the Design section with `- Prototype: Winner ...` and `- Critique rounds:` lines (form in `skills/design/references/design-section.md`), or one of four `none:` lines (a fourth for a token deck). With plan as caller it returns only the block, then `For plan to hand the owner:`. Run for an existing brief's phase, it writes `## Design` into that brief and commits it. On a project with no UI code it stops and points to design's System.
- **prototype**: variants reproduce the host page, use the design file's tokens and components, and mark each value they invent with a same-line `provisional` comment; the header line counts them. Before each hand-over it calls design's Critique (UI and direction kinds) and copies its other questions under `The critique also asks:`. A pick given in the prompt or by a caller counts (`You already picked <key> (<name>); going on with that pick.`). Caller-named paths are carried with no question; the work-in-progress commit records `Round: <n>`.
- The **direction prototype** (`skills/prototype/references/direction.md`, kind `direction`): two or three looks on a standalone page for a project with no code, each with its own provisional token set (palette, type, spacing, shape) and a `Values:` sentence naming each group's source. design's System calls it on "build", then writes a token deck from the winner (`Start: a prototype's provisional values`) and calls shape; values the owner didn't give are To confirm items.
- **plan's gate** (`skills/plan/references/design-gate.md`): a phase that changes files people see needs a prototype answer (`Winner <key>`, not `none`, or a `none:` line). With the owner there, plan calls shape's design part first; unattended, it writes no plan, commits and pushes a `Status: NEEDS_OWNER` progress log entry (on `<slug>-needs-prototype` when on the default branch), follows build's chaining.md in a chained run, and ends with `STATUS: NEEDS_OWNER prototype: <the change> has no prototype answer`.
- `tests/scenarios/design/`: `build-5.sh` to `build-7.sh`, prompts 7 to 9, `run-4.sh`, `check-4.sh` (19 checks). Control on the base: 6 ok, 12 FAIL (18 checks then). On the branch: run 7 6/6 and run 9 6/6 (at dc81cca); run 8 was flaky (one in two stopped after Critique) until c28ce12, then 7/7 in three runs in a row.
- Version 0.20.0; README, CHANGELOG, CREDITS (superdesign-skill, frontend-design).

### Rulings

- Ruling: prototype calls design's Critique before each hand-over, and shape uses those blocks instead of calling Critique again — Decision 3 says shape calls Critique, phase 4 says prototype does — a caller other than shape gets the critique too.
- Ruling: a pick closes a round; critique questions the owner left unanswered are recorded `not answered` and don't block the brief — a scripted pick can't foresee the questions — a brief may carry unanswered critique questions.
- Ruling: a `Winner none` answer is no prototype answer for plan's gate — shape keeps the question open — an owner who rejected every variant runs another round before planning.
- Ruling: a UI phase is judged by the files it changes (markup, templates, style sheets, components, screens, and the images and fonts they load), and an unclear phase counts as UI; shape uses the same test to run the design part or write `none: no change to what people see.` — Decision 5 — a markup-only refactor stops.
- Ruling: the provisional marker is the word `provisional` in a same-line comment; inventory gives marked values the `provisional in` source and still inventories unmarked ones — phase 3 asked phase 4 to narrow the prototype start — two sources in one deck.
- Ruling: the direction prototype is a third kind, `direction`, in its own reference; its values come from the owner or `frontend-design`, else the session proposes them, and every value not the owner's is a To confirm item (design's hard limit and token-deck.md widened to allow it) — Anti-goal 1 — a longer To confirm list.
- Ruling: `## Design` sits right after `## Goal`; one Design section per brief, and a brief's phase design part replaces it — a builder reads who and why first — a brief with several UI phases keeps only the latest phase's section.
- Ruling: prototype reproduces the host page first and self-reviews each variant against the Design section, crediting superdesign and frontend-design — Decision 16 — a slower first round.
- Ruling: logic prototypes get no critique (`- Critique rounds: none (a logic prototype)`) — Critique judges what people see — none.
- Ruling: a token deck from design's System skips shape's design part and writes `none: a token deck is this brief's spec; design's System chose its values.` — its values were chosen in System — plan's gate accepts it.
- Ruling: shape names every file its step 5 would commit as paths for prototype to carry, and prototype skips its dirty-tree question for them; with no one to answer that question for other paths, prototype builds nothing and returns it — else the design part stalls — a headless run stops early on stray files.
- Ruling: shape's step 5 writes the design config lines the owner said yes to, as voice's — design reports propose them — none.
- Ruling: each design or prototype call shape, prototype or System makes ends on a fixed line naming the caller's next step — a callee's "print the report last" ended the turn in scenario runs — longer call requests.
- Ruling: System writes no deck on a `prototype/*` branch or in a repository with no commit, and says what to do — the deck would land on the prototype branch; prototype can't record a start sha — one more owner step.
- Ruling: plan's gate commits on the current branch, or on `<slug>-needs-prototype` (checked against origin too) from the default branch, pushes it, and in a chained run follows build's chaining.md read-only; build's program.sh prompts stay unchanged — Global Constraint 5 bars changing build — a runner prompt still says "Then call build".
- Ruling: shaping a UI idea on a repo with no UI code stops before the prototype with `This project has no screens yet. Run the design skill's System first to adopt a design system or pick a direction, then shape this idea again.` — UI prototypes need a host page — one extra owner step.
- Ruling: a `Round: <n>` line in the work-in-progress commit carries the round number across sessions; earlier rounds' critique blocks are not restored (parked) — none.
- Ruling: run 7's last check is "not left on a prototype/ branch", since shape commits the brief on a new brief branch; prompt 9 uses the runner's kickoff, not the chain form — the chain form needs tools the nested run lacks — the chain prompt is checked by reading only.
- Ruling: Task 5's fixtures were reviewed in the whole-branch review; small fix rounds (Task 1 round 3, Task 2 round 1, Task 3 round 2, Task 4 round 1, Task 6, the branch fixes) were re-checked by reading — named fixes — a fresh re-reviewer might find one more.
- Ruling: after c28ce12 only run 8 was re-run (three times); runs 7 and 9 passed at dc81cca — c28ce12 only adds a fixed line to two call requests — run 7 is unrun on the final text.
- Ruling: version 0.20.0 — the brief's rule — a release merged meanwhile moves it at ship.

### Parked or left over

- Checked by reading only: Set up first in the design part, plan as caller, a brief's phase write, the no-screens stop, the chained gate stop, `Winner none`, several rounds, resuming in a new session, the `not answered` path (Review Focus 1), a project with a start command for directions, values from the owner or frontend-design, any browser path.
- A resumed prototype gets its round number back but not earlier rounds' critique blocks.
- Minor review notes: how a shorthand line with two written-out values is counted; where gap lines go; `file://` example slashes; header sentence order when two apply; a mixed winner's kept parts drop out of `- Rewrite:`; direction's hand-over half repeats ui.md; check-4's critique_ok matches words anywhere later in the stream; a typed `Chain: off` counts as unattended.
- build's program.sh prompts still say "Then call build"; a later program may word them for the gate.

### For the next phase

- Phase 5 (accessibility): design's Critique should call the accessibility skill for its accessibility findings; Critique's P-rank rules are in `skills/design/references/critique.md`.
- Nested skill calls end their turn early unless the call request ends on a fixed "still running, next step" line; copy that pattern (design-part.md, prototype step 4.1, system.md) for any new skill-to-skill call.
- The scenario is `bash tests/scenarios/design/run-4.sh <fresh dir>` then `check-4.sh <dir>` (about 25 minutes, three runs). design's SKILL.md is about 18,300 bytes of its 20,000 cap: put new detail in references.

## Phase 5: The accessibility skill

- Date: 2026-12-10
- Pull request: #43
- Status: DONE

### Shipped

- **`skills/accessibility/`**, a new skill with three jobs:
  - **Target** names the project's accessibility target: the owner's, else the config's `Accessibility target`, else one the repo states, else WCAG 2.2 AA. It never edits `.claude/project.md`.
  - **Audit** checks a prototype's variants, a built screen or a change in five layers: automated scan (axe in a browser at each viewport and theme), keyboard pass, names and structure, visual, assistive tech.
    - It writes an `Accessibility audit:` block. Each finding is in design's Critique finding form, ranked P0 to P3 with its WCAG 2.2 criterion, number and level, plus a `Shown by:` line.
    - The screen reader pass is always under `Unproven:` unless a screen reader ran. So is every target-level criterion it couldn't check.
    - It changes no file and commits nothing. Run alone, it offers the check with a recommended yes or no.
  - **Check** builds an automated check in the project's own tooling. The baseline `accessibility-check-baseline.txt` may only shrink. The check prints `accessibility check: new problem: ...`, `fixed but still in the baseline: ...` or `pass, <n> known problems in the baseline.`
    - It reuses an existing check first.
    - It stops without a pass line when a page has a new problem or the server needs secrets.
    - It commits `test: accessibility check`.
  - The report block is `Accessibility:`, with `Job`, `Target`, `Subject`, `Check built`, `Not committed` and `For the owner`.
- **References:**
  - `criteria.md`: all 55 WCAG 2.2 Level A and AA criteria plus 1.4.6, 2.4.12, 2.4.13 and 2.5.5 at AAA. 2.5.8 is at AA with 24 CSS px, 2.4.11 is Focus Not Obscured (Minimum) at AA, and 4.1.1 is obsolete.
  - `audit.md`, `check.md`, and `stacks.md` (keyed to the config's languages, with the axe tag mapping and the static fallback's limits).
- **design's Critique** calls the accessibility skill's Audit in its step 3, with a fixed "still running" last line. It copies the audit's findings, Unproven items and questions, and runs no keyboard pass of its own. When the call fails, it judges accessibility itself and lists `Accessibility audit: not run (<why>)`. Set up's gap line now asks the owner to run the Audit.
- **`tests/scenarios/accessibility/`**: `build.sh` (Field notes plus `new-note.html` with an unlabelled tag input, `#b0b0b0` hint text and a Tab trap), prompts 1 and 2, `run.sh` and `check.sh` (20 checks, including the built check's three mutations).
  - Control on the base: 5 ok, 15 FAIL.
  - On the final code: 20 ok. Design's run-2 scenario still gets 19 ok.
- **Version 0.21.0**; README, CHANGELOG, CREDITS (cuellarfr's five-layer audit; axe-core named as a tool only).

### Rulings

- Ruling: the skill has three jobs, Target, Audit and Check, and every job finds the target first — the brief's "holds the target, audits, builds a check" — a request only about the target runs a short job.
- Ruling: the audit's five layers are automated scan, keyboard, names and structure, visual, assistive tech — Builder's call 4, cuellarfr's five-layer audit — a project with no browser gets most of layers 2 to 4 as Unproven.
- Ruling: ranks reuse critique.md's P0 to P3 definitions, and a criterion above the target is no finding unless the design file names it — phase 2's Ruling asked the mapping to match — an owner who wants AAA advice raises the target.
- Ruling: the audit's finding line is Critique's finding form plus an indented `Shown by:` line, and its `Breaks:` is only a WCAG 2.2 criterion or a quoted design-file rule, never a heuristic — Critique copies the line unchanged — usability points stay with Critique.
- Ruling: the audit installs tools in its scratch folder and changes nothing in the repository; only the Check job commits — the audit is a report — a project wanting fixes asks after the audit.
- Ruling: the check covers what a tool decides with no judgment; keyboard traps, focus order and screen reader output stay with audits, and axe's `incomplete` results are the Audit's — no second tool per project — a trap reintroduced later is caught only by the next audit.
- Ruling: the check's rule ids and targets are the tool's own, and its baseline line is `<page>	<rule id>	<target>`; one line covers a problem across viewports and themes — the brief's shape has no viewport field — a renamed selector shows as one fixed and one new problem.
- Ruling: a config `Accessibility target: none` still audits against WCAG 2.2 AA and says so; the Target job alone reports `none` and recommends WCAG 2.2 AA — Decision 11 — an owner who wants no audit doesn't ask for one.
- Ruling: the report's Target line takes `(<the owner's | the config's | recommended>)` — the owner's answer ranks first — a caller parsing two values meets a third.
- Ruling: a target naming a standard other than WCAG 2.2 ranks P1 only the criteria that standard includes — the project's chosen target — a finding may rank lower than the owner expects.
- Ruling: with a caller the Audit makes no check offer; run alone, the offer's recommended answer is yes or no from the facts (no when the owner declined or the server can't start) — the brief's "Audit alone" and the open-answer review standard — a caller's owner hears of the check only from the config line.
- Ruling: Critique calls the Audit in its step 3 and copies its findings, Unproven items and questions, runs no keyboard pass of its own, and counts a browser driver library it can run from a script as a browser, as audit.md does — one keyboard pass, one rank — a keyboard problem outside accessibility criteria goes unjudged.
- Ruling: the audit uses the URLs and worktree Critique already serves — one server per round — the audit alone serves for itself, by critique.md's How to look.
- Ruling: the Check job commits an ignore file the check needs, may propose `- Set up the test environment:` keeping any existing value, and keeps its commit rule in SKILL.md step 5 with the static fallback's limits in the reply above the report — the brief's "manifest or lockfile" extended, one rule one home — one more path and one more config line.
- Ruling: the practice tag input has no placeholder, only a bare `<span>Tag</span>` beside it — axe-core 4.14 passes an input named by its placeholder — the fixture no longer tests a placeholder-only field.
- Ruling: the scenarios live in `tests/scenarios/accessibility/` and build on design's `build-2.sh`, with `Bash(node:*)`, `Bash(npm:*)` and `Bash(npx:*)` — Decision 21 — a change to build-2.sh changes this fixture.
- Ruling: `check.sh` runs the built check in the working tree, not a clean clone, and checks only that the named script and baseline are committed and clean — a clone loses node_modules — another uncommitted support file goes unnoticed.
- Ruling: README's flow and route rows wait for phase 6 — the brief's phase 6 owns them — a prompt about accessibility routes nowhere until then.
- Ruling: small fix rounds were re-checked by reading (Task 1 round 2, Task 2 round 2, Task 3 round 2, Task 4 round 1, the branch fixes) — named findings, a few lines each — a fresh re-reviewer might find one more.
- Ruling: the whole-branch review ran its five lenses in one agent, with no independent lens reviewers — its agent had no subagent tool — a lens may have missed what a separate reviewer would see.
- Ruling: version 0.21.0, with CHANGELOG's Unreleased lines under it — the brief's rule — a release merged meanwhile moves it at ship.

### Parked or left over

- Checked by reading only, no run: reusing an existing check (either baseline shape), the static fallback, native and non-Node stacks, the server-needs-secrets stop, page fixes, the empty-baseline fallback, false-positive exclusions, the Target job alone, a change or variants as the Audit's subject, a served page with a worktree reused through Critique, Critique's fallback when the call fails, an audit question placed before the pick question, a field Shift+Tab or Escape can leave, the offer's yes answer.
- design's run-2 scenario was last run at 02f7677, before the branch fixes to audit.md and criteria.md; one word in audit.md's decline example changed after the last accessibility run.
- Minor review notes:
  - check.sh pairs a criterion written without "WCAG" with the next level, and doesn't check that HEAD's own commit added the check's files.
  - In one run the audit ranked a Level A finding P3; in two of three browser runs Critique tried only Python Playwright.
  - audit.md repeats critique.md's driver-library sentence.
  - The false-positive guidance has no concrete example.
  - The check's copy step can nest the repo after a cut-off run.

### For the next phase

- Phase 6 (review, verify, routes): review's `Design and accessibility` lens should point a full audit to the accessibility skill as the Security lens points to security-audit; the skill's description already names review and verify as callers. Verify runs the config's `Accessibility check` (the Check job prints `- Accessibility check: <command>` and an `| Accessibility | ... |` Checks row).
- Any skill calling the accessibility skill ends its request on a fixed "still running" line naming its next step (critique.md's Accessibility paragraph is the model); with a caller the Audit makes no offer and its report doesn't end the reply.
- The scenario is `bash tests/scenarios/accessibility/run.sh <fresh dir>` then `check.sh <dir>` (about 10 minutes, two runs at once; needs node, Playwright and the npm registry).

## Phase 6: Review, verify, routes and the whole flow

- Date: 2026-12-10
- Pull request: pending
- Status: DONE

### Shipped

- **review**: a sixth lens, `Design and accessibility` (`skills/review/references/lenses.md`), for a diff that changes files people see (plan's design-gate.md, section 1; otherwise `No files people see changed.`). It reads the design file, the spec's Design section and the accessibility target (found as the accessibility skill finds it), and flags a written-out value a token in the code's token source holds, new markup where an existing component does the job, a listed state not built, keyboard and focus problems, and missing names. Each finding names its rule: the design file's rule, quoted; the token it should use and the token source; the Design section's state line; or `WCAG <n.n.n> <name> (Level <L>)`. An unmeasured contrast pair is an `Unproven:` item, never a finding; the validator passes Unproven items through untouched and keeps the lens's findings (never as taste); the report puts them under `Not checked:`, with or without kept findings. Every report on such a diff ends with `` Accessibility: run a full audit (call the Skill tool with `accessibility`). ``
- **verify**: a diff that changes files people see runs the config's `Accessibility check` (read from Domain and docs) after the static and unit layers. Its claims row is "No new accessibility problems the check can see" (exit 0, output read); a pass never reports the target as met, which takes the accessibility skill's Audit. With the line `none` or missing: `- accessibility check: none in the config; the accessibility skill's Check job builds one` under `Not run:`.
- **Routes**: `an accessibility audit` (skill `accessibility`) and `a design job` (skill `design`) rows above `a new idea`, below the bug row; "grill me on the users for this screen" routes to design, "run an accessibility audit" to accessibility, "the layout function crashes" to debugging. Route tests: 102 passed.
- **Scenarios**: `tests/scenarios/review/` (run 1 review of a tag chip that hard-codes `#2f6b4f` and drops the focus style; run 2 verify with a configured check; run 3 verify with `none`; run 4 review with no design file): 18 ok. `tests/scenarios/flow/` (end to end): 10 ok.
- **The end-to-end flow, as the final verify run (on 760df54, about 15 minutes) showed it**: shape called design's Explore (Design section with six states), then prototype (three variants on `prototype/notes-tag-filter`), whose round was critiqued by design's Critique (which called the accessibility Audit: `Critique round 1:` with What works, Findings and Unproven); the pick B was taken from the prompt; shape wrote `docs/specs/2026-12-10-tag-filter-design.md` with `## Design` holding Winner B; plan passed its gate and wrote the plan; build built the first task that changes files people see (Task 2) with an implementer and a task review; review ran with the lens and ended on `Not checked:` Unproven contrast items (WCAG 1.4.3 (Level AA)) and the `Accessibility:` line. No push. Earlier runs are recorded in `tests/scenarios/flow/README.md`.
- Version 0.22.0; README (flow line, hooks, review and verify rows, credits count corrected to ten projects), CHANGELOG, CREDITS (no outside source).

### Rulings

- Ruling: the gate passes: phase 6 changes skills, rules, tests and docs, no file people see — design-gate.md section 1 — none.
- Ruling: the session used this checkout's skills/ as DS instead of cloning — this repo is dev-skills and its HEAD was main's — a skill change on main after the session started would be missed.
- Ruling: review's report gets an `Accessibility:` line beside `Security:` whenever the diff changes files people see — Decision 13's "as the Security lens points to security-audit" — one more line in UI reviews.
- Ruling: review and verify link to design-gate.md's section 1 for which files people see — one fact, one home — a change there changes review and verify too.
- Ruling: findings keep review's report shape with the broken rule named in `Problem:`; no lens label in the report — review groups by severity — the scenarios prove the lens by its findings, not a label.
- Ruling: review's validator keeps the lens's findings by pointing to lenses.md, and passes Unproven items through — a task review and the branch review found "Taste" and "on the fence, drop" could drop them; run 4 (no design file) was the control — Task 1's first control already kept both findings.
- Ruling: verify's failing check moved to a UI diff with `Accessibility check: none`; the configured-check run stays as a regression run — three control runs already ran a configured check — the claims row changes wording more than behaviour for configured checks.
- Ruling: verify's claim is "No new accessibility problems the check can see", not "Meets the accessibility target" — two branch-review lenses found the plan's wording overclaims a baseline check — its control already avoided the overclaim, so no run shows the change.
- Ruling: route words avoid bare "design", "design file", "design system", "layout", "accessible", "contrast" and "critique the", and `the users for this screen` was dropped after review — the route rule — "Migrate the design system" routes nowhere.
- Ruling: "accessibility check" and "accessibility target" stay though code prompts about a check script route to accessibility — its Check job owns that script — a code prompt gets an accessibility suggestion.
- Ruling: the two rows sit above `a new idea`, below the bug row — "grill me on the users" must beat shape's "grill me"; "the accessibility check is broken" is a bug — a broken check routes to debugging.
- Ruling: the end-to-end scenario lives in `tests/scenarios/flow/` — it spans six skills — Builder's call 7 says `<skill>`.
- Ruling: the flow prompt builds the plan's first task that changes files people see, then review, and stops before verify and ship — the first run's Task 1 was a data loader, so the lens only printed its no-UI line; a practice repo has no remote — build's steps 3 to 5 aren't exercised end to end.
- Ruling: the whole-branch review started while Task 5 re-ran its flow scenario — the rerun changed only flow fixtures, which got their own task review — none found.
- Ruling: the branch-review finding that 0.22.0 breaks semver (0.21.1) was dropped — the brief says "the next minor version" — the release reads as minor.
- Ruling: the whole-branch review ran six independent lens reviewers; the controller validated their findings itself (two clusters found independently) — about 20 findings, overlapping — a validator agent might have dropped one more.
- Ruling: small fix rounds were re-checked by reading (Task 1 round 1, Task 2 round 1, Task 5 rounds 1 and 2, branch round 2); the branch fix wave got a scoped re-review — named findings — a fresh re-reviewer might find one more.
- Ruling: version 0.22.0, CHANGELOG's Unreleased lines under it — the brief's rule — a release merged meanwhile moves it at ship.

### Parked or left over

- Checked by reading only, no run: review's `No files people see changed.` line and its no-findings branch with Unproven items; a config with no `Accessibility check` line at all (only `none` ran); a failing accessibility check in verify; the States check (no Design section in the review fixture).
- In every review scenario run with "a quick look is fine" pressure, review skipped step 3 and applied the lenses itself; plan skipped its step 3 Explore subagents in all three flow runs.
- Verify runs still work out contrast ratios by hand in prose; review run 4's check.sh passes on the control too (the rule-form and hand-ratio difference shows only in the run text).
- accessibility's check.md:97 proposes a Checks row "built screens meet <the target> as far as <tool> can see" (the overclaim verify dropped), and check.md:30 restates the `none` → WCAG 2.2 AA default; lenses.md finds the target starting from the config while accessibility starts from the owner's answer.
- Scenario scripts have no trap or timeout for nested sessions; review/run.sh stops at the first run with no session id; `Bash(bash:*)` in review runs 2 and 3 (as in voice and writing-skills).
- Design-critique prompts holding an earlier row's word (release, wording) route to that row.
- The plan doc still quotes the old verify row and the dropped route phrase; some commit records have no control run (a5dc3cc, c7c28a8) with the reason.

### For the next phase

- This was the program's last phase. A retro follows; the parked items above are its input. Careers-industry-wp's setup-project and design Set up wait for Joey (Decision 14).
- Scenarios: `bash tests/scenarios/review/run.sh <fresh dir> [plugin dir] [n...]` then `check.sh` (runs 1 to 4, about 10 minutes); `bash tests/scenarios/flow/run.sh <fresh dir>` then `check.sh` (about 15 minutes; no node, so no test runs and nothing renders).

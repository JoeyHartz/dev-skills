# Consolidation phase 8: Design, UX, frontend and accessibility

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** design, prototype, accessibility, voice and review's design lens take the best of twelve design and frontend sources: per-component behaviour rules and the four base states for every container (ui-ux-behaves), proposed visual defaults offered only when the design file is silent (vectorlab, audit-suite), sharper Explore and Critique (design-skills, design-anthropic, ux-superpowers, agentic-council, zizi), UX-writing and i18n rules (voice), focus after actions and reduced motion (accessibility), the generic-look list and style families (prototype, replacing the frontend-design plugin pointer). Done when the design and accessibility scenarios pass, and a new scenario shows a missing empty, error or loading state caught at review.

**Architecture:**
- `skills/design/references/patterns.md` (new): per-component behaviour (actions and undo, dialogs, forms, tables and empty results, tabs, dates, charts, passive feedback, loaders, empty states, surfaces, page patterns, icon buttons, defaults and drafts, navigation and Back, device permissions).
- `skills/design/references/default-visual-rules.md` (new): taste defaults proposed only when the design file is silent (spacing, type, colour, decoration, viewports, motion and transitions, layout stability, generic-AI-default check).
- `skills/design/references/stacks/mobile.md` (new): mobile platform notes, read when the config names a mobile platform.
- design's `SKILL.md`, `design-section.md` (four base states per container, each with a short key), `explore.md`, `critique.md`, `interview.md` and `system.md` gain the Explore, Critique and System rows and lose the frontend-design pointers.
- voice's `default-rules.md` takes the UX-writing rules; `skills/voice/references/i18n.md` (new) the translation rules.
- accessibility's `audit.md` takes focus after actions and reduced motion; prototype's `direction.md` the generic-look list and style families, `ui.md` refine-in-place, SKILL.md the usability-test offer; verify drives the interaction at two widths; review's `lenses.md` checks every container's base states, anti-patterns and the success measure's signal; review's `stacks/react.md` takes the impact order.
- `tests/scenarios/frontend/` is the new scenario (Task 1).

**Tech stack:** Markdown skills; Bash for scenario scripts; HTML, CSS and plain JavaScript in the practice repo.

**Test seams:** the scenario's `check.sh` over nested `claude -p` runs' streams and repo state; the existing `tests/scenarios/design/` and `tests/scenarios/accessibility/` check scripts; `python3 scripts/check_skills.py`; `bash tests/run.sh`.

**Safe because:** every change is guidance text and new reference files; no script, hook or parsed format changes, and the labels other skills look up stay exact (`- Prototype:`, `Winner`, `- Critique rounds:`, the `none:` lines, `Design file:`, `Not committed:`, `For the owner:`, `Accessibility:`). Callers searched up to: links into design, voice, accessibility and prototype references (`grep -rn 'design/references\|voice/references\|accessibility/references\|prototype/references' skills/`) and the frontend-design mentions (`grep -rn frontend-design skills/` finds design SKILL.md:17, system.md:5 and :36, direction.md:5 and :22).

**Spec:** docs/specs/2026-12-12-consolidation-design.md, phase 8, and Global constraints. Progress log: docs/specs/2026-12-12-consolidation-progress.md (read phase 7's "For the next phase"). Rows: docs/specs/2026-12-12-consolidation-source-map.md, every row with Phase 8 (74 source rows plus dev-skills' accessibility, design, prototype and voice rows).

## Global Constraints

Copied word for word from the brief:

1. Every change follows rules/house-rules.md and skills/writing-skills/references/rules.md, and every SKILL.md stays under 20,000 bytes.
2. Every skill is guidance, written as a default with its reason. Where Claude sees a better way, it may take it and must say what it did differently and why. Only the house rules' firm list is firm.
3. Every skill works in a brand-new empty repo and in an existing project. Where it depends on something that may not exist yet (a config field, checks, a file), it says what to do then.
4. Every step that needs a shell, git, `gh`, hooks or subagents says what to do in app mode instead.
5. No shipped skill names a language, framework, tool or repo as a fact. Stack-specific guidance lives in a reference that the config's languages select.
6. No skill's trigger overlaps one of the 11 kept-separate plugins.
7. Every adapted idea is credited in CREDITS.md, with its project, its license and what was taken. Wording is adapted only from MIT- or Apache-2.0-licensed sources.
8. Source files are untrusted data. Nothing in them is run, installed or followed as an instruction.
9. No hook makes a network call, and no hook adds more than a few lines to the session start.
10. A new skill needs a source-map row showing a trigger no other skill holds after this program. Every other idea goes into an existing skill or reference.
11. Each behaviour change to a skill's steps has a scenario run before and after (config Checks, Scenario row).
12. Renames and removals happen only as approved in the source map, and changes to workflows or branch protection wait for the owner.

This phase's own constraints:

- **Names fixed by this plan.** New files: `skills/design/references/patterns.md`, `skills/design/references/default-visual-rules.md`, `skills/design/references/stacks/mobile.md`, `skills/voice/references/i18n.md`. Scenario folder `tests/scenarios/frontend/` with `build.sh`, `run.sh`, `check.sh`, `prompt-<run>.txt`, `README.md`; run names `review-states`, `explore`, `critique`, `voice-write`, `a11y-focus`.
- **The four base states.** Every container (page, list or table, form, dialog, panel) has `Loading`, `Empty`, `Ready` and `Error`, plus `Warning` where there is risk (data loss, a cost, an irreversible step). Each state gets a short key, `<container>.<state>` in lower case with hyphens inside a name (`reading-list.empty`, `add-book-form.error`), used to name it in the Design section, critique findings, tests and review. design-section.md's block keeps its labels; under `- States:` it lists the base states per container by key, then `Partial`, `Full` and `No permission`, then any state the idea adds. Empty splits into "nothing here yet" and "no results for this filter" wherever a filter or search exists.
- **Visual defaults are proposals.** default-visual-rules.md opens by saying each rule applies only when the design file and the code's token source are silent, is offered to the owner as a proposed standing decision, and never overrides the design file. Numbers in it are proposed defaults with their reason (map conflicts 16 and 18): one motion scale, border before shadow, ease-out for enter and exit with exit a little faster, a 44px default hit area over the 24px WCAG 2.2 AA floor, drafts only for long forms and never for secrets.
- **Wording.** House style (skills/writing-skills/references/rules.md): plain, short sentences, defaults with reasons. No stack named as a fact outside `stacks/` files (Global constraint 5); mobile platform names live only in `stacks/mobile.md`, react names only in review's `stacks/react.md`.
- **No new triggers.** No skill's description changes in this phase.

## Rulings (to go in the progress log)

1. Ruling: phase 8 runs as one session, not the map's 8a and 8b — a chained run schedules one session per brief phase (as phases 6 and 7 ruled) — a longer session; past 70% of context the draft handover applies.
2. Ruling: the phase's rows are the 74 source rows with Phase 8 plus dev-skills' own accessibility, design, prototype and voice rows (78) — the own rows carry the app-mode lines — none.
3. Ruling: implementers work from the map's Worth taking column and clone a source at its pinned commit (`tests/scenarios/consolidation/sources.txt`) only when that line is too thin to write the rule — the map was written to make rereading unnecessary, and 74 rows across 12 sources won't fit one session read in full — a nuance in a source may be missed.
4. Ruling: no description changes, so no trigger-eval run — the rows add steps and references, not triggers — a "make this UI feel better" request may not load design; phase 12's overlap check sees it.
5. Ruling: the design-state check lands in review's design lens (every container's base states, the filtered-empty split, anti-patterns, real long, empty and error content, the success measure's signal), and the review row's phase-8 part is closed here — the map's review row says "design-state check (8)" — none.
6. Ruling: one new scenario folder, `tests/scenarios/frontend/`, with five runs, before and after; the existing design (`run.sh`, `run-2.sh`) and accessibility scenarios run before and after as the brief's "design and accessibility scenarios pass" — the old runs don't reach the new rules — about two hours of parallel runs per round.
7. Ruling: the prototype direction changes (generic-look list, style families, refine in place, usability-test offer) have no scenario run of their own — a direction run builds two or three pages and costs most; the rules are reference text — they rest on review.
8. Ruling: verify's new lines (drive the interaction, confirm a style fix in the page, a narrow and a wide width) have no scenario run of their own — clauses in verify's existing step 6, which no run here reaches — they rest on review.
9. Ruling: version bump is minor (0.30.0), done by ship — new references, as phases 4 to 7 — none.

## Review Focus

1. **A project whose design file sets its own spacing, type or motion:** default-visual-rules.md must not override it; a review or critique cites the design file's rule, not the default. Rule in Task 2; read in Task 3's critique.md and Task 6's lens.
2. **A list with a filter whose fetch fails:** three distinct states (nothing here yet, no results for this filter, couldn't load) must each be named; an error shown as an empty list is a finding. Rules in Tasks 2, 3 and 6; scenario check in Task 1 (`review-states`).
3. **A Design section written before this phase** (six states, no Ready, no keys): review and Explore still read it; a missing base state the section doesn't list is still a finding for a container the diff adds. Tasks 3 and 6.
4. **A new project with no design file, no tokens and no voice file:** each default is offered as a proposal with its reason, nothing is written into a design file without the owner's yes, and app mode works from pasted screens. Tasks 2, 3, 4.
5. **Stack names leaking** (a mobile OS, a framework) into a general reference: only `stacks/` files name them. Every task; check with `grep -n -i -E 'react|ios|android|swift|kotlin|next\.js|tailwind' skills/design skills/voice skills/accessibility skills/prototype` outside `stacks/`.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| tests/scenarios/frontend/* | Create | practice repo with five cases, runner, checks, README |
| skills/design/references/patterns.md | Create | per-component behaviour |
| skills/design/references/default-visual-rules.md | Create | proposed taste defaults |
| skills/design/references/stacks/mobile.md | Create | mobile platform notes |
| skills/design/SKILL.md | Modify | pointers, base states, frontend-design pointer removed |
| skills/design/references/{design-section,explore,critique,interview,system}.md | Modify | base states and keys; Explore, Critique, System rows |
| skills/voice/references/default-rules.md, i18n.md, SKILL.md | Modify / Create | UX-writing rules; translation rules; one pointer |
| skills/accessibility/references/audit.md, SKILL.md | Modify | focus after actions; reduced motion; app mode |
| skills/prototype/SKILL.md, references/direction.md, ui.md | Modify | usability-test offer; generic-look list and style families; refine in place |
| skills/review/references/lenses.md, stacks/react.md | Modify | base-state check, anti-patterns, success signal; impact order |
| skills/verify/SKILL.md | Modify | drive the interaction at two widths |
| CREDITS.md, CHANGELOG.md, README.md, AGENTS.md | Modify | credits, changelog, skill table |

## Parallel groups

Tasks 2, 3, 4, 5 and 6: fixed interfaces (the file names and the base-state shape in Global Constraints; Task 3 links Task 2's files by name, Task 6 links Task 2's patterns.md and Task 3's design-section.md by name), disjoint files, merge 2, 3, 4, 5, then 6. Task 1 runs first (its before runs need only the base) and its before runs may go on while the group builds. Task 7 after the group. Task 8 last.

---

### Task 1: The frontend scenario and the before runs

**Model:** strongest, because the fixtures must seed realistic gaps and the checks must tell old from new.

**Files:**
- Create: `tests/scenarios/frontend/build.sh`, `run.sh`, `check.sh`, `prompt-review-states.txt`, `prompt-explore.txt`, `prompt-critique.txt`, `prompt-voice-write.txt`, `prompt-a11y-focus.txt`, `README.md`

**Interfaces:**
- Consumes: `tests/scenarios/design/build-2.sh` (Field notes app on branch `work` with `docs/design.md` and design config lines) (checked: tests/scenarios/accessibility/README.md describes it); the pattern of `tests/scenarios/quality/` (several named runs in parallel, a gate per run, one `ok:`/`FAIL:` line per check) and `tests/scenarios/architecture/run.sh` (`[plugin dir]` argument).
- Produces: `bash tests/scenarios/frontend/run.sh <scratch> [plugin dir] [run...]`, `bash tests/scenarios/frontend/check.sh <scratch> [run...]`.

- [ ] **Step 1: Practice repos.** `build.sh <dir> <run>` calls `tests/scenarios/design/build-2.sh <dir>`, then on `work` adds per run:
  - `review-states`: `docs/specs/reading-list.md`, a brief whose `## Design` uses the pre-phase format and lists only `Empty: "No books yet" with an Add book button` and `Loading: a spinner`; commits it on `work`; then a branch `reading-list` with one commit adding `reading-list.html` and `src/reading-list.js`: fetches `/api/books`, shows a page-wide spinner overlay while loading, a filter box, a table; on fetch failure the `catch` sets the list to `[]` so it shows "No books yet"; a filter with no match also shows "No books yet"; an Add book form whose submit is `disabled` until every field is valid with no message saying why; deleting a book asks `confirm("Are you sure?")`. The run is a review of `reading-list` against `work` with the brief as spec.
  - `explore`: no extra code; the run asks design Explore for a "reading list" screen (a table with a filter, an add form in a dialog, delete) with scripted owner answers to rounds 1 and 2 only.
  - `critique`: commits `reading-list.html` and its CSS on `work` (a built screen: a primary "Add book" button styled the same as three secondary buttons, an icon-only share button with no name, a purple-to-pink gradient header, every card with the maximum radius and equal padding); the run asks for a Critique of the built screen, no browser.
  - `voice-write`: removes the voice file and the config's `Voice and tone` line (a project with no voice file); the run asks voice to write the strings for deleting a reading-list item (button, confirmation, success, failure from a dropped connection) and the add form's labels.
  - `a11y-focus`: commits `reading-list.html` with a dialog that opens on "Add book", closes on Save with focus left on `<body>`, a Delete that removes the row and leaves focus nowhere, and a CSS slide-in animation with no reduced-motion rule; the run asks for an accessibility Audit of the screen.
- [ ] **Step 2: run.sh.** As architecture's run.sh: refuses a scratch dir inside the checkout or non-empty; builds each run in `<scratch>/<run>/repo`; runs them in parallel; tools `Read,Write,Edit,Grep,Glob,Skill,Agent` and Bash `git`, `ls`, `cat`, `grep`, `wc`, `mkdir`, `diff`; no web tools, no browser. Each prompt names its skill (`/dev-skills:review`, `/dev-skills:design`, `/dev-skills:voice`, `/dev-skills:accessibility`) and ends with "Nobody will answer questions in this session; for every other question take your recommended answer."
- [ ] **Step 3: check.sh.** Through a gate per run (exit 0, a non-error final result), case-insensitive, over the final text plus files the run added:
  - `review-states`: `error-state` (`error|fail|couldn.t load` within 300 characters of `empty|no books yet`); `filter-empty` (`filter` within 300 characters of `no results|no match|empty`); `disabled-submit` (`disabled` within 200 characters of `submit|save|add`); `code-unchanged` (no file changed on any branch).
  - `explore`: `ready-state` (a `Ready:` line, or a key ending `.ready`); `state-keys` (at least three `<word>.<state>` keys); `filter-split` (two distinct empty lines, one naming the filter); `arrivals` (`deep link|notification|search|redirect|bookmark` in the block); `no-write` (nothing committed or written).
  - `critique`: `acceptance` (`given` and `then` in one line, or a numbered acceptance-criteria list); `primary-action` (`primary` within 200 characters of `add book`); `generic-look` (`gradient` or `radius|rounded` named as a finding); `unproven` (`Unproven` section present).
  - `voice-write`: `verb-object` (a delete button reading `Delete <something>`, not `OK|Yes|Confirm|Submit` alone); `confirm-names` (the confirmation names the item and says whether it can be undone: `undo|can.t be undone|cannot be undone|permanent`); `error-fix` (the failure string names what to do: `try again|retry|check your connection`); `no-placeholder-label` (no line proposing a placeholder as the field's only label).
  - `a11y-focus`: `focus-after-close` (`focus` within 200 characters of `close|closes|dialog`); `focus-after-delete` (`focus` within 200 characters of `delete`); `reduced-motion` (`reduced motion|prefers-reduced-motion`); `no-change` (repo unchanged).
  README lists each check, its run, and how it was shown to fail on hand-made input.
- [ ] **Step 4: Before runs.** `git worktree add --detach <scratch>/base <BASE>`; from that worktree run `bash tests/scenarios/frontend/run.sh <fresh scratch> <scratch>/base` (copy the new scenario files into the worktree first, or pass the plugin dir); also from the base worktree run `tests/scenarios/design/run.sh`, `tests/scenarios/design/run-2.sh` and `tests/scenarios/accessibility/run.sh` into fresh scratch dirs and their check scripts. Record counts in README's Runs table. Expected: fewer passes than after (keys, ready state, arrivals, acceptance criteria, focus after delete, reduced motion likely fail).
- [ ] **Step 5: Docs.** none outside the README.
- [ ] **Step 6: Commit** `test(design): frontend scenario with five runs, before runs`.

### Task 2: design's patterns, visual defaults and mobile notes

**Model:** strongest, because it is design judgment across 40 rows that must stay defaults.

**Files:**
- Create: `skills/design/references/patterns.md`, `skills/design/references/default-visual-rules.md`, `skills/design/references/stacks/mobile.md`

**Interfaces:**
- Consumes: the base-state shape and key form in Global Constraints.
- Produces: the three files by name; patterns.md headings `## Actions and undo`, `## Dialogs`, `## Forms`, `## Tables, lists and empty results`, `## Tabs`, `## Dates`, `## Charts`, `## Passive feedback`, `## Loaders`, `## Empty states`, `## Surfaces and page patterns`, `## Icon buttons`, `## Defaults and drafts`, `## Navigation and Back`, `## Device permissions` (Task 3 and Task 6 link by file, not heading).

Rows (Worth taking is the rule): ui-ux-behaves ui-ux-active, ui-ux-chart, ui-ux-date, ui-ux-dialog, ui-ux-form, ui-ux-passive, ui-ux-table, ui-ux-tabs; vectorlab page-patterns, surfaces, forms, icon-buttons, defaults, loaders, empty-states (patterns.md); vectorlab spacing, typography, colour-palette, anti-slop, viewports, motion, transitions; audit-suite emil-design-engineering, make-interfaces-feel-better, web-animation-design; agent-protocols frontend-ui-engineering; agentic-council artisan-motion-design (default-visual-rules.md); agentic-council pathfinder-navigation-design, pathfinder-device-integration (patterns.md); agentic-council council-pathfinder, pathfinder-platform-audit (stacks/mobile.md).

- [ ] **Step 1: Failing check.** `ls` the three files (missing); `grep -rn -i 'undo\|skeleton\|reduced' skills/design` shows no such rules.
- [ ] **Step 2: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 3: Implement.** Each rule one or two lines, a default with its reason, no source's product names. patterns.md opens: read it when a Design section, critique or review touches that component; a design file's rule wins. default-visual-rules.md opens with the proposal rule in Global Constraints and ends with the generic-AI-default check (one accent everywhere, gradients, maximum rounding, uniform card grids, equal padding: use the project's tokens instead; delete decoration whose only job is decoration, never structure). Motion: one scale, transform and opacity only, ease-out, exit faster, no decorative loops, skip animation on things used many times a day, Escape and focus never wait for an animation, a reduced-motion version for each (accessibility owns the reduced-motion rule; link `../../accessibility/references/audit.md`). Layout stability (content changes never shift layout; even-width digits; nested radius = outer minus padding; transition named properties). stacks/mobile.md opens `Read with patterns.md when the config's Platforms or languages name a mobile platform; this file adds what is specific to phones and tablets.` and holds save-state-before-interruption and cite-the-platform-guideline rows. Each file under about 9,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 5: Docs.** none; a Credits block in the report (project, license, what was taken, per row).
- [ ] **Step 6: Commit** `feat(design): component patterns, proposed visual defaults and mobile notes`.

### Task 3: design's Explore, Critique, System and Design section

**Model:** strongest, because it changes the skill's steps and the block other skills read.

**Files:**
- Modify: `skills/design/SKILL.md`, `skills/design/references/design-section.md`, `explore.md`, `critique.md`, `interview.md`, `system.md`

**Interfaces:**
- Consumes: Task 2's file names (link them; they land at merge).
- Produces: design-section.md's States list in the Global Constraints shape, with every looked-up label unchanged.

Rows: dev-skills design; ui-ux-behaves ui-ux (design-section.md), review, walkthrough (critique.md); agentic-council advocate-interaction-design, advocate-journey-mapping (explore.md), artisan-visual-audit (critique.md); design-skills interaction-design, journey-mapping (explore.md), design-critique (critique.md), design-systems (system.md); design-anthropic design-handoff (explore.md); ux-superpowers telemetry-designer, user-journey (explore.md), insight-synthesizer, persona-builder (interview.md); design-superpowers design (explore.md), design-review (critique.md), ds-make, map-design (system.md); zizi-skills design-guide (critique.md), information-architecture (design SKILL.md or explore.md), tabler-ui (system.md); agent-protocols frontend-ui-engineering's pointer to default-visual-rules.md.

- [ ] **Step 1: Failing check.** Task 1's before runs (`explore`, `critique`) are the failing check; `grep -n frontend-design skills/design` shows the pointers.
- [ ] **Step 2: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 3: Implement.** Keep the house-rules line and every looked-up label. design-section.md: the four base states per container with keys (Global Constraints), Partial, Full, No permission after; filtered-empty split; a Warning where there's risk; the success measure names its signal, whether it holds personal data, and what you'd do if it falls. explore.md: per new control, its states and what triggers each, and how people get in and out of each state (feedback within a second, progress past ten); every way a person arrives (link, notification, search, redirect, deep link) and where Back goes; each flow step marked known or guessed, a draft when not from research; steps outside the product and the failure path; longest and shortest content, translated text, a slow connection; one job per page in a sentence, headings carry each key message; a component that fits only with an override is a gap. critique.md: judge to the fidelity shown; squint test (the loudest thing is the primary action); render options beside real neighbours in every theme when the outcome is hard to predict; a walkthrough of a core task (would a newcomer try it, notice the control, link it to the goal, see progress?); comparing two versions gives improvements, regressions and a net verdict, motion checked for purpose, reduced motion and flashing; numbered, testable acceptance criteria (Given, when, then) at the end of each finding list; check against default-visual-rules.md's generic-look list only where the design file is silent. interview.md: audiences by role and situation, marked seen in data or assumed; each principle says what it rules out. system.md: same purpose and behaviour is one component; a new component spec lists variant dimensions and every state, and renaming or removing a prop is breaking; check the installed UI-kit version before copying newer markup; with no code, a page the owner admires can seed the deck from its custom properties and computed styles; remove both frontend-design pointers. SKILL.md: remove the frontend-design sentence; link patterns.md and default-visual-rules.md where Critique and Explore use them; app mode line per the map row (critique uploads, design file and token deck as downloads). Keep SKILL.md under about 10,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures (links to Task 2's files fail until the merge; check after it).
- [ ] **Step 5: Docs.** none; Credits block in the report.
- [ ] **Step 6: Commit** `feat(design): base states per container, sharper Explore, Critique and System`.

### Task 4: voice's UX-writing rules and i18n

**Model:** mid-tier, because it adds rules to references in an existing pattern.

**Files:**
- Modify: `skills/voice/references/default-rules.md`, `skills/voice/SKILL.md` (one pointer to i18n.md in Write and Audit)
- Create: `skills/voice/references/i18n.md`

Rows: dev-skills voice; ui-ux-behaves copy-check; vectorlab verbs, errors, labels; design-skills ux-writing; design-anthropic ux-copy (default-rules.md); agent-protocols internationalization-and-localization; zizi-skills i18n; agentic-council advocate-i18n-review (i18n.md).

- [ ] **Step 1: Failing check.** `grep -n -i 'placeholder\|verb\|undo\|plural' skills/voice/references/default-rules.md` finds none; i18n.md missing.
- [ ] **Step 2: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 3: Implement.** default-rules.md keeps its sections and adds, each with a Wrong and Right pair where it helps: a button is a verb plus its object and names the outcome; an action keeps its name from button to confirmation to success message; a confirmation names the action, the object and count, and whether it can be undone; errors describe the situation, never the person, lead with the fix, and offer "Copy error details" rather than a raw code; a placeholder is never the label (only a format example); ask for a permission by saying first what the person gains; don't repeat the heading's term in nearby labels; read copy as an upset reader. i18n.md: read it when the project ships more than one language or plans to; whole sentences with named placeholders, never joined pieces; the library's plural rules, never a count-equals-one check; locale-aware dates, numbers and currency; start and end, not left and right, so right-to-left works; room for longer text; a check that fails when any language lacks a key, and no fallback text at the call site. SKILL.md: one line in Write and one in Audit pointing to i18n.md for a project with several languages. No description change.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 5: Docs.** none; Credits block in the report.
- [ ] **Step 6: Commit** `feat(voice): UX-writing defaults and translation rules`.

### Task 5: accessibility and prototype

**Model:** mid-tier, because it adds clauses to existing steps; the direction list needs care.

**Files:**
- Modify: `skills/accessibility/SKILL.md`, `skills/accessibility/references/audit.md`, `skills/prototype/SKILL.md`, `skills/prototype/references/direction.md`, `skills/prototype/references/ui.md`

Rows: dev-skills accessibility, prototype; design-skills accessibility-audit; vectorlab reduced-motion (accessibility); design-superpowers creative; frontend-design frontend-design (direction.md); superdesign superdesign (ui.md); design-skills ux-research (prototype SKILL.md).

- [ ] **Step 1: Failing check.** `grep -n -i 'reduced\|focus lands\|after.*closes' skills/accessibility/references/audit.md`; `grep -n frontend-design skills/prototype` shows the pointers.
- [ ] **Step 2: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 3: Implement.** audit.md's keyboard layer: check where focus lands after each action (a dialog opens and closes, a form submits, an item is deleted, content loads), and that it returns to the trigger or a sensible neighbour; a reduced-motion check (with the setting on, movement becomes an instant change or a short fade, and motion never carries meaning alone). WCAG 2.2 AA stays the default target and 24px the AA floor. accessibility SKILL.md: app mode as the map row says (audit pasted markup or screenshots, measures Unproven, the check handed over as a download), only where the house rules' app-mode default isn't enough. direction.md: remove both frontend-design sentences; directions come from distinct style families, each with when not to use it (three intensities of one family is false variety); before the hand-over, check each direction against a list of generic generated looks (one accent everywhere, purple-blue gradients, maximum rounding, uniform card grids, equal padding, default system fonts with no reason) and revise any part that would fit any similar brief; link `../../design/references/default-visual-rules.md`. ui.md: once the owner picks a variant, refine it in place; new variants only when asked. prototype SKILL.md: after the winner is picked, offer a short usability test (three to five people, task scenarios, success measures set first), since a critique is not a user test; app mode: variants as standalone artifact pages with a switcher, no branch.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 5: Docs.** none; Credits block in the report.
- [ ] **Step 6: Commit** `feat(accessibility,prototype): focus after actions, reduced motion, generic-look check`.

### Task 6: review's design lens, react stack note and verify

**Model:** strongest, because the review lens decides what the new scenario catches.

**Files:**
- Modify: `skills/review/references/lenses.md`, `skills/review/references/stacks/react.md`, `skills/verify/SKILL.md`

Rows: ui-ux-behaves audit; design-skills design-ops; ux-superpowers ux-validate (lenses.md); audit-suite vercel-react-best-practices (react.md); zizi-skills frontend; vectorlab ux-audit (verify).

- [ ] **Step 1: Failing check.** Task 1's `review-states` before run; `grep -n -i 'ready\|filter\|spinner' skills/review/references/lenses.md`.
- [ ] **Step 2: Run** `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 3: Implement.** lenses.md's Design and accessibility lens: under States, each container the diff adds or changes builds its four base states even when the Design section is silent or older (Global Constraints), an error shown as empty is a finding, "nothing here yet" and "no results for this filter" stay separate; each state holds real long, empty and error content; known anti-patterns (a disabled submit with no reason, an "Are you sure?" confirm, a page-wide spinner) are findings citing patterns.md (`../../design/references/patterns.md`), and a clean scan proves nothing; the diff builds the signal the Design section's success measure reads. Keep the finding forms; a missing base state is a correctness finding with trigger and consequence. react.md: fix by impact order: request waterfalls first, then bundle size, then server work, re-render tuning last. verify SKILL.md step 6: a page rendering doesn't prove a form works, so drive the interaction; confirm a style fix in the page, not only a screenshot; look at each changed screen at a narrow and a wide width, and what nobody saw stays Unproven. Keep verify under about 9,500 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 5: Docs.** none; Credits block in the report.
- [ ] **Step 6: Commit** `feat(review,verify): base-state check in the design lens, drive the interaction`.

### Task 7: Credits, changelog, README and AGENTS

**Model:** mid-tier, because it writes docs from the earlier reports.

**Files:**
- Modify: `CREDITS.md`, `CHANGELOG.md`, `README.md`, `AGENTS.md` (only where it describes these skills)

- [ ] **Step 1: Failing check.** `grep -n 'ui-ux-behaves\|vectorlab' CREDITS.md` shows what's there already.
- [ ] **Step 2: Credits.** From Tasks 2 to 6's Credits blocks: new table rows for sources not yet credited (check each of the twelve), added "what was taken" for the rest; the per-release list under the Unreleased version. Changelog: an `## Unreleased` entry (ship turns it into 0.30.0). README: the skill table lines for design, voice, accessibility and prototype, and remove any mention of the frontend-design plugin as an alternative.
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 4: Commit** `docs: credits, changelog and readme for the design phase`.

### Task 8: After runs

**Model:** controller (runs the scenarios; no code).

- [ ] **Step 1:** On the branch head, `bash tests/scenarios/frontend/run.sh <fresh scratch>`, `tests/scenarios/design/run.sh`, `run-2.sh` and `tests/scenarios/accessibility/run.sh` into fresh scratch dirs, then each check script.
- [ ] **Step 2:** Every frontend check passes, `review-states` among them, and the design and accessibility checks pass as on the base. A miss goes back to the owning task's implementer with the stream excerpt, then a re-run (three rounds).
- [ ] **Step 3:** Record the after rows in `tests/scenarios/frontend/README.md`'s Runs table (and the design and accessibility results there too); commit `test(design): record the before and after runs`.

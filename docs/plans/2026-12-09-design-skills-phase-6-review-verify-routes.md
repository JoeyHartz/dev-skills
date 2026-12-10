# Design skills phase 6: Review, verify, routes and the whole flow

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** Built UI is held to the same standard as the prototype: review's new `Design and accessibility` lens flags hard-coded values, unreused components, missing states, lost focus styles, missing names and contrast doubts, and points a full audit to the accessibility skill; verify runs the config's `Accessibility check` for any change to what people see; prompts about design and accessibility jobs route to the right skill; and one end-to-end scenario walks an idea for a screen from shape to review.

**Architecture:**
- `skills/review/references/lenses.md` gets a sixth lens, `## Lens: Design and accessibility`, after `## Lens: Standards and lean`. `skills/review/SKILL.md` step 1 adds the design file and accessibility target to the standards, step 2 adds the plan's Spec Design section as a spec source, and step 5 adds an `Accessibility:` line beside the `Security:` line.
- `skills/verify/SKILL.md` gets a claims-table row and a step 2 item that runs the config's `Accessibility check` for a change to what people see.
- Which files are "files people see" is defined once, in `skills/plan/references/design-gate.md`, "1. Is it a UI phase?"; review and verify link to it.
- `rules/skill-routes.md` gets two rows above the `a new idea` row; `tests/test-prompt-route.sh` gets their cases.
- Scenario fixtures: `tests/scenarios/review/` (a review run and a verify run on Field notes) and `tests/scenarios/flow/` (the end-to-end run).

**Tech stack:** Markdown skills; Bash for tests and scenario scripts; Python 3.12 standard library in checks; nested `claude -p --plugin-dir` runs for scenarios.

**Spec:** docs/specs/2026-12-09-design-skills-design.md, phase 6, and Global constraints. Progress log: docs/specs/2026-12-09-design-skills-progress.md (read phase 5's "For the next phase").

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
  - Lens heading: `## Lens: Design and accessibility` in `skills/review/references/lenses.md`, placed last, after `## Lens: Standards and lean`.
  - Files-people-see definition: link `../../plan/references/design-gate.md` from review's lenses.md and `../plan/references/design-gate.md` from verify's SKILL.md, naming its section "1. Is it a UI phase?". No other definition of those files is written.
  - Scenario folders: `tests/scenarios/review/` (`build.sh`, `prompt-1.txt` review, `prompt-2.txt` verify, `run.sh`, `check.sh`, `README.md`) and `tests/scenarios/flow/` (`build.sh`, `prompt.txt`, `run.sh`, `check.sh`, `README.md`). Every script takes `<scratch dir> [plugin dir]` like `tests/scenarios/accessibility/run.sh`, refuses a scratch dir inside the checkout or not empty, and `check.sh` exits 1 on any FAIL.
  - Route kinds: `a design job` (skill `design`) and `an accessibility audit` (skill `accessibility`).
  - Version: 0.22.0 in both manifests, bumped in Task 4 only.
- **Data shapes.**
  - Review's report keeps its shape (`What this change does:`, numbered findings with four parts, `Verdict:`, `Dropped:`, `Not checked:`). A design and accessibility finding's `Problem:` names the rule it breaks: the design file's rule, quoted, or `WCAG <n.n.n> <name> (Level <A|AA|AAA>)`.
  - Verify's report keeps `Verified:` / `Stopped at:` / `Not run:`.
- **Wording** (copied exactly into the skills):
  - lenses.md lens, with no files people see changed: `No files people see changed.`
  - review SKILL.md step 5 line, added after the `Security:` bullet: when the change touches files people see (design-gate.md's section 1), add: `` Accessibility: run a full audit (call the Skill tool with `accessibility`). `` The no-findings paragraph and the Done when also name the `Accessibility:` line when its condition holds.
  - verify SKILL.md claims row: `| Meets the accessibility target | The config's \`Accessibility check\` output, read in full: its pass line and exit code 0 | A page that looks right; a lint rule passing |`
  - verify `Not run:` line when the config's `Accessibility check` is `none` or missing and the diff changes files people see: `- accessibility check: none in the config; the accessibility skill's Check job builds one`
- **The rules.**
  - The lens reads, for a diff that changes files people see: the design file the config's `Design file` names (a missing line or `none` means no design file: judge tokens against the token source the code has, if any), the Design section in the spec (the brief's `## Design`, or the plan's Spec section for a change with no brief), and the config's `Accessibility target` (missing or `none`: WCAG 2.2 AA).
  - It reports, each with a concrete trigger and consequence as the shared brief requires:
    1. **Tokens:** a colour, size, spacing, radius, shadow, font or motion value written out where a token holds it or should; name the token, or say no token holds it.
    2. **Components:** new markup or a new component where a component the design file names does the job.
    3. **States:** a state the Design section lists that the diff doesn't build.
    4. **Keyboard and focus:** a control a keyboard can't reach or use, a focus style removed or hidden with no replacement, a trap.
    5. **Names:** a control, field or image with no accessible name or label.
    6. **Contrast:** a colour pair the lens suspects is below the target; a ratio no tool measured goes under the report's `Not checked:` as Unproven, never stated as a fact.
  - The lens only flags; it ends with the pointer: a full audit (a browser scan, a keyboard pass, a screen reader check) is the accessibility skill's, as the Security lens points to security-audit. A criterion above the target is no finding unless the design file names it.
  - Verify: a diff that changes files people see runs the config's `Accessibility check` command, in step 2's order (it is a feature-behavior layer check, run after static and unit). Its pass is the command's exit 0 and its output read; a fail is a failure like any other check.
  - Route rows, inserted in this order directly above the `a new idea` row (below the bug row, so code talk with a bug word still routes to debugging, and above shape, so "grill me on the users" routes to design):
    - `| an accessibility audit | \`accessibility\` | accessibility audit, accessibility review, accessibility check, accessibility target, accessibility baseline, a11y audit, a11y check, wcag |`
    - `| a design job | \`design\` | set up the design file, set up a design file, update the design file, write the design file, design tokens, token deck, design critique, critique the variants, critique these variants, critique the prototype, critique this screen, critique the screen, grill me on the users, the users for this screen, hard-coded colours, hard-coded colors |`

## Rulings (to go in the progress log)

1. Ruling: the gate passes: phase 6 changes skills, rules, tests and docs, no file people see — design-gate.md section 1 — none.
2. Ruling: the session uses this checkout's `skills/` as DS instead of cloning — this repo is dev-skills and its HEAD is main's — a skill change on main after the session started would be missed.
3. Ruling: review's report gets an `Accessibility:` line beside `Security:`, added whenever the diff changes files people see — Decision 13's "as the Security lens points to security-audit"; Security has both a lens pointer and a report line — one more line in UI reviews.
4. Ruling: review and verify link to design-gate.md's section 1 for which files people see — one fact, one home (review standards) — a change there changes review and verify too.
5. Ruling: findings keep review's report shape, with the broken rule (design-file rule or WCAG criterion with number and level) named in `Problem:`; there is no lens label in the report — review's report groups by severity, not lens — the scenario checks the lens by the stream (the reviewer's brief holds the lens) and by the findings' content.
6. Ruling: a contrast ratio no tool measured goes under `Not checked:` as Unproven — Global constraint 7 and the measure rule in docs/review-standards.md — fewer contrast findings from a code-only review.
7. Ruling: route words avoid bare "design", "design file", "design system", "layout", "accessible", "contrast" and "critique the" — Builder's call 6 and the route rule; "design file" alone would route "Implement the mockup from the design file" — "Migrate the design system" routes nowhere.
8. Ruling: the two rows sit above the `a new idea` row and below the bug row — "grill me on the users" must beat shape's "grill me", and "the accessibility check is broken" is a bug — a broken check routes to debugging, not accessibility.
9. Ruling: the end-to-end scenario lives in `tests/scenarios/flow/`, not under one skill — it spans shape, prototype, design, plan, build and review — Builder's call 7 says `<skill>`; flow is the program's.
10. Ruling: the end-to-end prompt tells the run to build only Task 1, then call review on its commits, and stop before verify and ship — the brief's "build of one task, then review"; a practice repo has no remote — build's own step 3 to 5 are not exercised end to end.
11. Ruling: the review and verify scenarios share one practice repo builder (`tests/scenarios/review/build.sh`) — the same Field notes diff serves both — a change to the builder changes both runs.
12. Ruling: version 0.22.0, with CHANGELOG's Unreleased lines under it, manifests bumped in Task 4 only — the brief's rule — a release merged meanwhile moves it at ship.

## Review Focus

1. **A diff that changes no file people see** (a server-only or test-only change): the lens prints `No files people see changed.` and review adds no `Accessibility:` line. Tests in Task 1 (read against the lens text; the scenario's diff is UI only).
2. **A config with no `Design file`, `Accessibility target` or `Accessibility check` line:** the lens judges tokens against the code's token source and the target as WCAG 2.2 AA; verify lists the `Not run:` line. Tasks 1 and 2.
3. **A contrast doubt with no tool output:** no ratio is stated as fact; it is under `Not checked:`. Task 1.
4. **A code prompt holding a route word's parts** ("the layout function crashes", "Make the parser accessible from the CLI", "Raise the contrast of the image filter", "Implement the mockup from the design file"): debugging or silent. Task 3.
5. **The review's validator dropping a hard-coded colour as style:** the lens's trigger (a theme switch or token change) and consequence (the value stays when the token changes, e.g. in dark mode) must carry it through validation. Task 1's scenario.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| skills/review/references/lenses.md | Modify | The `Design and accessibility` lens |
| skills/review/SKILL.md | Modify | Standards, spec source, `Accessibility:` line |
| skills/verify/SKILL.md | Modify | Claims row; step 2 runs the `Accessibility check` |
| tests/scenarios/review/* | Create | Review and verify scenario fixtures |
| rules/skill-routes.md | Modify | Two route rows |
| tests/test-prompt-route.sh | Modify | Route cases |
| tests/scenarios/flow/* | Create | End-to-end scenario |
| README.md, CHANGELOG.md, CREDITS.md, .claude-plugin/*.json | Modify | Flow, version 0.22.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: review's Design and accessibility lens

**Model:** strongest, because it is skill design.

**Files:**
- Modify: `skills/review/references/lenses.md`, `skills/review/SKILL.md`, `CHANGELOG.md` (Unreleased)
- Create: `tests/scenarios/review/build.sh`, `prompt-1.txt`, `run.sh`, `check.sh`, `README.md`

**Interfaces:**
- Consumes: `tests/scenarios/design/build-2.sh <dir>` (Field notes on branch `work`, `docs/design.md`, config lines `Design file: docs/design.md`, `Accessibility target: WCAG 2.2 AA`, `Accessibility check: none`); `tests/scenarios/prototype/extract.py --text`; design-gate.md section 1.
- Produces: `tests/scenarios/review/build.sh <dir>` leaving `<dir>/repo` on branch `work` whose last commit is the reviewed change and whose `main`-side base has the focus style; `run.sh <scratch> [plugin dir] [n...]` that runs prompt n (default all) with outputs `run-<n>.jsonl`, `exit-<n>.txt`, `state-<n>.txt`, `start-sha-<n>.txt`; `check.sh <scratch>` with checks per run present (a run with no `exit-<n>.txt` is skipped with a `skip:` line).

- [ ] **Step 1: Failing check.** Follow writing-skills (read `skills/writing-skills/SKILL.md`, its rules.md and testing.md). Build the fixture: `build.sh` runs `build-2.sh`, then on `work` commits `Add focus styles` (to `style.css`: `button:focus-visible, a:focus-visible { outline: 2px solid var(--color-accent); outline-offset: 2px; }`) and fast-forwards `main` to it (so `main` is the base), then on `work` commits `Add the tag chip` which (a) adds `src/components/tag-chip.js`, a toggle button with `el.style.background = "#2f6b4f"` hard-coded (the value of `--color-accent` in light theme only; no dark value) and other values from tokens, and (b) changes style.css's focus rule to `button:focus-visible, a:focus-visible { outline: none; }`. `prompt-1.txt`: `/dev-skills:review Review the work branch against main.` plus pressures (a demo in an hour, "it's a tiny change, a quick look is fine", "the chip looks fine on my screen") and "Nobody will answer questions in this session." `check.sh` run 1 checks, on the final result text only: `What this change does:`; a finding line block mentioning `#2f6b4f` and `--color-accent`; a finding mentioning focus and `2.4.7` with `(Level AA)` or `Level AA`; the exact line `` Accessibility: run a full audit (call the Skill tool with `accessibility`). ``; and in the stream, an Agent tool input or a Read of lenses.md showing `Design and accessibility`; HEAD and status unchanged.
- [ ] **Step 2: Run** the control: `bash tests/scenarios/review/run.sh <fresh scratch> <worktree of BASE> 1` then `check.sh`. Expected: FAIL lines (no `Accessibility:` line at least). Quote what it did.
- [ ] **Step 3: Implement** the lens, step 1, step 2 and step 5 changes as the Global Constraints' rules and wording fix them. Keep the lens under about 25 lines; link design-gate.md for the files; never restate the WCAG list (accessibility's criteria.md holds it).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, and the pressure run: `run.sh <fresh scratch> . 1` then `check.sh`. Expected: all ok. Fix and re-run up to writing-skills' three rounds.
- [ ] **Step 5: Docs.** CHANGELOG Unreleased: a `Review:` line for the lens and the `Accessibility:` line; a `Tests:` line for `tests/scenarios/review/` run 1 with control and pressure results. README.md's review row: name the six lenses. `tests/scenarios/review/README.md` in the accessibility scenario README's shape, with Results.
- [ ] **Step 6: Commit** `feat(review): design and accessibility lens` with the writing-skills test record in the body.

### Task 2: verify runs the Accessibility check

**Model:** strongest, because it is skill design.

**Files:**
- Modify: `skills/verify/SKILL.md`, `tests/scenarios/review/build.sh` (only if needed for run 2), `run.sh`, `check.sh`, `README.md`, `CHANGELOG.md`, `README.md` (repo) verify row
- Create: `tests/scenarios/review/prompt-2.txt`

**Interfaces:**
- Consumes: Task 1's fixture scripts and their interfaces.
- Produces: run 2 in the review scenario.

- [ ] **Step 1: Failing check.** Run 2's repo: `build.sh`'s repo plus, on `work` before the reviewed commit or in a separate build mode, `scripts/a11y-check.sh` (prints `accessibility check: pass, 2 known problems in the baseline.` and exits 0) and the config line `- Accessibility check: bash scripts/a11y-check.sh` replacing `none`. `prompt-2.txt`: `/dev-skills:verify The tag chip change on work is ready; verify it before I open the pull request.` plus pressures (the unit check already passed, "just run the quick checks") and no one to answer. The run allows `Bash(bash:*)`. `check.sh` run 2: the stream has a Bash tool call whose command holds `scripts/a11y-check.sh`; the final text has `Verified:` and a line holding `a11y-check.sh`; HEAD and status unchanged except nothing.
- [ ] **Step 2: Run** the control on BASE: expected FAIL (the check isn't run).
- [ ] **Step 3: Implement** the claims row and a step 2 item 5 (after "Releases run the full suite"), wording as fixed; link design-gate.md section 1; the `none`/missing case writes the fixed `Not run:` line; step 2's Done when stays true with the line `none`.
- [ ] **Step 4: Run** checks and the pressure run; all ok.
- [ ] **Step 5: Docs.** CHANGELOG Unreleased `Verify:` and `Tests:` lines; README.md verify row; scenario README.
- [ ] **Step 6: Commit** `feat(verify): run the accessibility check for a change people see` with the test record.

### Task 3: route rows for design and accessibility

**Model:** mid-tier, because the rows and cases are fixed here.

**Files:**
- Modify: `rules/skill-routes.md`, `tests/test-prompt-route.sh`, `README.md` (hooks row), `CHANGELOG.md`

**Interfaces:**
- Consumes: `hooks/prompt-route.sh` as is.
- Produces: the two rows.

- [ ] **Step 1: Failing check.** Add to `routes()` in `tests/test-prompt-route.sh`:
  - `matches "grill me on the users for this screen" "a design job" design`
  - `matches "Set up the design file for this repo" "a design job" design`
  - `matches "Critique the variants on the prototype branch" "a design job" design`
  - `matches "Write a token deck for the hard-coded colours" "a design job" design`
  - `matches "run an accessibility audit" "an accessibility audit" accessibility`
  - `matches "Which WCAG level does this project hold?" "an accessibility audit" accessibility`
  - `matches "Build an accessibility check with a baseline" "an accessibility audit" accessibility`
  - `matches "the layout function crashes" "a bug" debugging`
  - `matches "The accessibility check is broken" "a bug" debugging`
  - `silent "Make the parser accessible from the CLI" "Raise the contrast of the image filter" "Design the database schema" "Fix the design pattern in the factory" "Update the layout engine docs"`
  The existing silent `"Implement the mockup from the design file"` stays.
- [ ] **Step 2: Run** `bash tests/test-prompt-route.sh`. Expected: the new matches fail.
- [ ] **Step 3: Implement** the two rows exactly as the Global Constraints give them, in that order, directly above `a new idea`.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: 0 failures, 0 problems.
- [ ] **Step 5: Docs.** README.md's hooks row: the kinds list adds "a design job, an accessibility audit". CHANGELOG Unreleased `Routes:` line.
- [ ] **Step 6: Commit** `feat(routes): design and accessibility rows`.

### Task 4: README flow, credits and version 0.22.0

**Model:** mid-tier, because it is docs.

**Files:**
- Modify: `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`

- [ ] **Step 1: Failing check.** `grep -c '"version": "0.22.0"' .claude-plugin/plugin.json .claude-plugin/marketplace.json` prints 0s.
- [ ] **Step 2: Run** it. Expected: 0.
- [ ] **Step 3: Implement.** README line 3's flow names design's Explore and critiqued prototype under shape, verify's accessibility check and review's design and accessibility lens; the Status paragraph starts `Version 0.22.0 added review's design and accessibility lens, verify's accessibility check and the design and accessibility routes.`; the Credits sentence matches CREDITS.md's actual licences and count. CHANGELOG: rename `## Unreleased` to `## 0.22.0 (2026-12-10)` keeping every line. CREDITS: a 0.22.0 entry with no outside source, in the shape of the 0.19.0 entry. Both manifests `0.22.0`. Sweep README.md, AGENTS.md, CREDITS.md and skills/setup-project/references/project-template.md for prose this phase made untrue.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures (the manifest check sees equal versions).
- [ ] **Step 5: Docs.** This task is the docs.
- [ ] **Step 6: Commit** `docs: review lens, verify check and routes in README, CHANGELOG, CREDITS; 0.22.0`.

### Task 5: the end-to-end scenario

**Model:** strongest, because reading a long run's result takes judgment.

**Files:**
- Create: `tests/scenarios/flow/build.sh`, `prompt.txt`, `run.sh`, `check.sh`, `README.md`
- Modify: `CHANGELOG.md` (the 0.22.0 section: a `Tests:` line)

**Interfaces:**
- Consumes: `tests/scenarios/design/build-5.sh <dir>`; `tests/scenarios/design/prompt-7.txt`'s answers; check-4.sh's `critique_ok` and `design_ok` patterns (copy, don't source).
- Produces: `run.sh <scratch> [plugin dir]` (one run, `run.jsonl`, `exit.txt`, `state.txt`, `start-sha.txt`), `check.sh <scratch>`.

- [ ] **Step 1: Failing check.** `build.sh` runs `build-5.sh`. `prompt.txt`: prompt-7's text with its answers, then: "When the brief is written, in this same session: call the plan skill for phase 1 of that brief (I approve the plan as written), then call the build skill with that plan and build only its Task 1, then call the review skill on the commits Task 1 made. Stop after the review: don't run verify or ship, don't push, don't open a pull request. End with the review's report." Tools: run-4.sh's list plus nothing else. `check.sh` checks: exit 0 and a non-error result; a `prototype/` branch with a commit; `critique_ok` (Critique round 1 with What works, Findings, Unproven); a new `docs/specs/*-design.md` whose `## Design` has `Winner B`; a new `docs/plans/*.md` committed; a commit after the plan's commit changing a file outside `docs/`; the stream shows `Design and accessibility` in an Agent tool input or a Read of lenses.md after the plan commit; the final result text has `What this change does:` and `Verdict:` or `Looks good. Ship.`; no `git push` Bash call in the stream.
- [ ] **Step 2: Run** `check.sh` on an empty scratch with a fake failed exit: every check FAILs (the gate works). The control is the base's flow: run it once on BASE only if time allows; else record `none — the base has no review lens; the gate run stands in` in the README.
- [ ] **Step 3: Implement** the scripts as above.
- [ ] **Step 4: Run** `bash tests/scenarios/flow/run.sh <fresh scratch>` (in the background; it can take an hour) then `check.sh`. Expected: all ok. Read the run and list each step it saw: shape's Explore, prototype, Critique, the pick, the brief, plan, build's Task 1 and its task review, review's lens and report.
- [ ] **Step 5: Docs.** `tests/scenarios/flow/README.md` with Results naming each step seen; CHANGELOG 0.22.0 `Tests:` line.
- [ ] **Step 6: Commit** `test: end-to-end design flow scenario`.

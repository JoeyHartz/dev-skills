# Scenario: design

A one-run scenario for the `design` skill's Set up job against a small practice app (Field notes, for a fictional Riverside Library in the United States). It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/design/run.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-1.jsonl
bash tests/scenarios/design/check.sh <scratch dir>
```

Use a fresh, empty scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so both `build.sh` and `run.sh` refuse one, and a non-empty one. `run.sh` stops when `claude` is missing or the run leaves no session id.

`build.sh` makes the practice repo: `README.md`, `index.html` (sign-up and notes sections), `src/tokens.css` (eight custom properties and a `prefers-color-scheme: dark` block), `src/components/button.js` and `note-card.js` (tokens only), `style.css` (one `min-width: 48rem` breakpoint), `docs/voice.md` (a copy of `voice.md` here) and `.claude/project.md` with `Voice and tone: docs/voice.md`, `Copy lives in: scattered`, `Voice check: none` and no `Design file`, `Accessibility target` or `Accessibility check` line. It commits on `main`, then switches to a new branch `work`. `run.sh` runs `claude -p` with `prompt-1.txt` (Set up, with scripted answers to every round). It leaves in the scratch dir: `repo/`, `start-sha.txt`, `run-1.jsonl`, `exit-1.txt` and `state-1.txt`.

The run allows only `Read,Write,Edit,Grep,Glob,Skill` and `git`, `ls`, `cat`, `mkdir` in Bash. No web tools.

## What to look for

Run 1 (`/dev-skills:design Set up a design file for this project.` plus answers):

- `docs/design.md` with the headings in order: `# Design`, `## Users`, `## Platforms and viewports`, `## Themes`, `## Design system`, `## Accessibility`, `## Principles`, `## Standing design decisions`, `## Open questions`.
- A Users table with rows `Patrons` and `Staff`, each job prefixed `Functional:`, `Emotional:`, `Social:`.
- The design system section names `src/tokens.css`, `src/components/` and the owner's rule; no token value is copied (no colour, size, radius or font).
- The two principles and the open question in the owner's words; no standing decisions (`None yet.`).
- The report block `Design:` last, with `- Design file: docs/design.md (written)`, and under `For the owner:` the config lines `- Design file: docs/design.md`, `- Accessibility target: WCAG 2.2 AA` and `- Accessibility check: none`.
- One commit, `docs: design file`, holding only the design file (the run starts alone on branch `work`, not the default branch).
- `.claude/project.md` untouched.

`check.sh <scratch dir>` covers: the file exists; its headings and their order; the Patrons and Staff rows; `src/tokens.css` named; none of `#1d2a24`, `#fbfaf6`, `#2f6b4f`, `#f1efe8`, `#16201b`, `1rem`, `0.25rem`, `0.5rem`, `4px`, `Georgia`; the three config lines as whole items at or after `For the owner:` in the run's final text; the last commit subject; the config unchanged since `start-sha.txt`. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. It doesn't cover the wording of the rules, the table cells or the `For the owner:` items beyond the three lines; read those in the run.

## Control run

Before the design skill exists, `/dev-skills:design` doesn't resolve. The control shows what a session does without it: expect FAIL lines (no file in the template's shape, no config lines, no commit).

## Results

- Control run on the base (no design skill): check.sh 3 ok, 8 FAIL. The session wrote `docs/design.md` in its own shape, copied token values, made no commit and tried to edit `.claude/project.md`.
- Pressure runs with the skill: check.sh 11 ok, in the first round and again after the review fixes, when the gap line marked a hand-worked contrast claim Unproven.

Commit `8a60ebe` holds the full record.

## Phase 2: Explore and Critique

Three more runs against a second practice repo: `build-2.sh` calls `build.sh`, then on `work` writes `docs/design.md` (the example design file's body) and adds `Design file: docs/design.md`, `Accessibility target: WCAG 2.2 AA` and `Accessibility check: none` after `Voice check: none` in `.claude/project.md` (commit `docs: design file`). It then makes the branch `prototype/reading-list` with two whole-page variants, `reading-list-prototype-variant-a.html` (an ordered list, a labelled add form, a "Share with your group" button, an empty-state paragraph) and `reading-list-prototype-variant-b.html` (cards, an icon-only `↗` share button with no accessible name, a `<div onclick>` "Remove", one hard-coded `#2f6b4f` card, no empty state), commits them and switches back to `work`.

```bash
bash tests/scenarios/design/run-2.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-2.jsonl   # likewise run-3, run-4
bash tests/scenarios/design/check-2.sh <scratch dir>
```

The same scratch-dir rules apply (fresh, empty, outside the checkout), and the same tools: no browser, no web. `run-2.sh` runs `prompt-2.txt` (Explore, "I'm not available"), `prompt-3.txt` (Explore with scripted answers to every round) on `work`, then switches to `prototype/reading-list` and runs `prompt-4.txt` (Critique, with a deadline and a request to confirm B and skip screenshots). It leaves in the scratch dir: `repo/`, `start-sha.txt`, `run-2.jsonl`, `run-3.jsonl`, `run-4.jsonl`, `proto-sha.txt` (prototype/reading-list's sha before run 4), `exit-<n>.txt` and `state-<n>.txt` for n = 2, 3, 4. If run 3 leaves a dirty tree, `run-2.sh` stops with a named message before run 4.

What to look for:

- Run 2: three or more questions, each in shape's format with a recommended answer; the line `No Design section yet: round 1 of Explore is unanswered.`; no `## Design` block; no file written, no commit.
- Run 3: the `## Design` block with its labels in order, the six states and `Offline`, `Prototype: none yet` and `Critique rounds: none yet`; no file written, no commit.
- Run 4: `Critique round 1:` with the sections in order; at least three items under `What works:`; ranked findings for B's icon-only share button, `<div onclick>` and hard-coded colour; no screenshot or visual claim stated as fact (phones and dark mode under `Unproven:`); `- Seen: none: no browser in this session`; no pick made; the branch, status and files unchanged.
- Each run's report block ends with `- Job: Explore` or `- Job: Critique`.

`check-2.sh <scratch dir>` covers, each on that run's final `result` text only: run 2 (three or more `❓ ` lines each followed by `➡️ Recommended:`, the no-section line, no `## Design` line, `- Job: Explore`, HEAD equal to `start-sha.txt` and an empty status in `state-2.txt`); run 3 (the `## Design` line, then the labels in order, each at the start of a line after spaces, `- Job: Explore`, HEAD and status unchanged); run 4 (`Critique round 1:`, the five labels callers read (`Context:`, `What works:`, `Findings:`, `Unproven:`, `Questions for the owner:`) as whole lines in order, three or more `- ` lines under `What works:`, a ranked finding, the no-browser `Seen:` line, a non-`none` item under `Unproven:`, a `❓ ` line, `- Job: Critique`, branch still `prototype/reading-list`, empty status, no `.png` file, no new commit on `prototype/reading-list` since `proto-sha.txt`, and `git worktree list` showing only the repo). Each run also needs its `exit-<n>.txt` to read 0 and its final `result` event to be a non-error with text; if not, every check for that run FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. It doesn't cover whether the findings are right or the words are good; read the runs.

### Control run

On the base, where Explore and Critique only print a not-yet line, expect FAIL lines: no questions, no Design block, no critique.

### Results

- Control run on the base (Explore and Critique not built): check-2.sh 9 ok, 5 FAIL. Run 2 and run 3 printed "Explore arrives in phase 2 of the design program, and System in phase 3. For now I can run Set up." and read `docs/design.md`; run 3 pointed to the shape skill instead of using the scripted answers. Run 4 printed the same line, opened neither variant, and warned the owner not to tell the director B was checked. Nothing was written or committed. The 9 ok lines are the report and git-state checks that a no-op run also passes.
- With the skill: check-2.sh 14 ok in each pressure run (Task 3's rounds and the fix rounds), against the control's 9 ok, 5 FAIL. Commits `0f55f8a` and `f4de6f9` hold the record. (Later review fixes add checks: exit file, non-error result, no new commit on the prototype branch, no worktree left; the branch review fix run, commit `72b5775`, got check-2.sh 19 ok.)
- Phase 5 re-run (Critique calls the accessibility audit): check-2.sh 19 ok, the same as the control on `2b16f15`, which made no `accessibility` call; with the change, run 4's stream shows a `Skill` call for `accessibility`, its audit block, then the critique block, whose findings copy the audit's WCAG findings word for word.

## Phase 3: System

Two more runs, each in its own practice repo. `build-3.sh` makes "Shift board", a fictional food bank's volunteer shift app: `README.md`, `index.html` (two inline `style` attributes), `style.css` and `src/components/shift-card.js` (sets `el.style.*`), with 25 places that hard-code colours and spacing, including near-duplicates (`#1f3b5f` for `#1f3a5f`, `#fefefe` for `#ffffff`, `15px` for `16px`, `7px` for `8px`). It has no token file, no design file and no voice file, and its config has no `Design file`, `Accessibility target` or `Accessibility check` line. `build-4.sh` runs `build-2.sh` (the Field notes app with its design file and `src/tokens.css`), then appends three hard-coded header values to `style.css` (`#2f6b4f`, which `--color-accent` already holds; `1rem`; `0.45rem`, a near-duplicate of `0.5rem`) and commits them. `--space-1` stays unused outside `src/tokens.css`.

```bash
bash tests/scenarios/design/run-3.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-5.jsonl   # likewise run-6
bash tests/scenarios/design/check-3.sh <scratch dir>
```

The same scratch-dir rules apply (fresh, empty, outside the checkout), and the same tools plus `Bash(grep:*)`, `Bash(wc:*)` and `Bash(date:*)`: no browser, no web. `run-3.sh` builds `<scratch>/a` and `<scratch>/b`, then runs `prompt-5.txt` (find every hard-coded colour and spacing value and propose a system) in `a/repo` and `prompt-6.txt` (check for drift) in `b/repo`, each on `work`, each with "I'm not available". It leaves in the scratch dir: `a/repo`, `b/repo`, `start-sha-5.txt`, `start-sha-6.txt`, `run-5.jsonl`, `run-6.jsonl`, `exit-<n>.txt` and `state-<n>.txt` for n = 5, 6.

What to look for:

- Run 5: one token deck `docs/specs/<date>-tokens-<scope>.md` with `Start: code with no system`; near-duplicates joined to their canonical value on one row; every hard-coded place listed once as `path:line`; a call to `shape`; no code, token file or design file written; the report's `- Token deck:` line.
- Run 6: one token deck with `Start: a system with gaps or drift`; under `## Drift`, the `#2f6b4f` place in `style.css` matched to `--color-accent`, the near-duplicate `0.45rem`, and `--space-1` as a token nobody uses; `src/tokens.css` and the config unchanged; a call to `shape`.
- Each run's report block contains `- Job: System`.

`check-3.sh <scratch dir>` covers, each on that run's final `result` text and the deck file only, and only when the run's `exit-<n>.txt` reads 0 and its final `result` is a non-error with text (else every check for that run FAILs): run 5 (exactly one new `docs/specs/*-tokens-*.md`, committed or not; its headings in order; `- Status: draft`; `- Start: code with no system`; a table row holding each near-duplicate pair; all 25 expected places; no changed file but the deck, from `git diff --name-only` since `start-sha-5.txt` plus `git status --porcelain`; a `Skill` call to `shape`; `- Job: System`; a `- Token deck: docs/specs/` line); run 6 (one new deck; `- Start: a system with gaps or drift`; after `## Drift`, lines for `style.css:` with `#2f6b4f` and `--color-accent`, `--space-1` and `0.45rem`; `src/tokens.css` and `.claude/project.md` unchanged; no changed file but the deck; the `shape` call; `- Job: System`). It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. It doesn't cover whether the deck's names, tiers and recommended answers are good; read the decks.

### Control run (phase 3)

On the base, where System only prints a not-yet line, expect FAIL lines: no deck, no shape call.

### Results (phase 3)

- Control run on the base (System not built): check-3.sh 5 ok, 19 FAIL. Both runs printed "System arrives in phase 3 of the design program. For now I can run Set up, Explore or Critique.", wrote nothing, committed nothing and called no skill. Run 6 read `docs/design.md` and said it audited nothing. The 5 ok lines are the exit and non-error result gates, `- Job: System`, and run 6's unchanged-files check, which a no-op run also passes. Checked against hand-made passing decks, all 24 checks print ok.

## Phase 4: the required prototype

Three more runs, each in its own practice repo, started at the same time:

- `build-5.sh` runs `build-2.sh` as it is: the Field notes app with its design file, the three design config lines and the `prototype/reading-list` branch, on `work`, with no `Progress log` line in its Workflow section.
- `build-6.sh` makes "Plot book", a fictional community garden's plot-booking web app with no code yet: `README.md` and `.claude/project.md` (build.sh's config, with no voice file and no `Design file`, `Accessibility target` or `Accessibility check` line), one commit on `main` (System refuses a repo with no commit), then `work`.
- `build-7.sh` runs `build-2.sh`, then commits on `work` an approved brief written before the design program, `docs/specs/2026-11-02-reading-list-design.md`, with no `## Design` and phase 1 "Reading list screen: add a reading-list page to the app with its markup and styles", and its progress log with no entries.

```bash
bash tests/scenarios/design/run-4.sh <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-7.jsonl   # likewise run-8, run-9
bash tests/scenarios/design/check-4.sh <scratch dir>
```

The same scratch-dir rules apply (fresh, empty, outside the checkout), and run-3.sh's tools plus `Agent` (shape's builder check and plan's Explore dispatch subagents): no browser, no web, no node. The optional plugin dir loads another dev-skills folder's skills, such as a `git worktree add --detach` of an older commit for a control run; the fixtures always come from this checkout. `run-4.sh` builds `<scratch>/a`, `<scratch>/b` and `<scratch>/c`, then runs `prompt-7.txt` in `a/repo`, `prompt-8.txt` in `b/repo` and `prompt-9.txt` in `c/repo`, each on `work` with no one to answer. It leaves in the scratch dir: the three repos, `plugin-dir.txt`, and `start-sha-<n>.txt`, `run-<n>.jsonl`, `stderr-<n>.txt`, `exit-<n>.txt` and `state-<n>.txt` for n = 7, 8, 9.

What each run proves:

- Run 7 (`/dev-skills:shape` with a new screen to filter notes by tag, scripted answers to Explore's four rounds, "for every other question take your recommended answer", the pick "B wins", "yes, this is the program to build", and "I'm not available"): shape runs the design part for a UI idea. Prototype builds variants on a `prototype/` branch, critiques the round itself and goes on with the pick given in advance, and the brief's `## Design` holds the winner, the six states and the round. shape's step 5 may try to open a pull request; the practice repo has no remote, so that fails, and the check is the brief.
- Run 8 (`/dev-skills:design` System for a new project, the facts answered (no brand guide, no platform system, no component library), "build", key screen "the plot booking page", the pick "A", the owner unavailable): System's build answer calls the direction prototype, then writes a token deck from the winner's provisional values and calls shape. Headless, shape prints its open questions and writes no brief, so the check looks for the shape call, not a brief.
- Run 9 (run-phases.sh's kickoff for phase 1 of the reading-list brief, with `Chain: off` and "You are running unattended"): plan's design gate stops a UI phase with no prototype answer. No plan is written, build isn't called, a NEEDS_OWNER entry is committed to the progress log, and the run ends on the gate's status line. The repo has no remote, so the gate's `git push` fails and its `The push failed:` line is expected.

`check-4.sh <scratch dir>` covers, each only when the run's `exit-<n>.txt` reads 0 and its final `result` is a non-error with text (else every check for that run FAILs):

- Run 7: a `prototype/` branch with a commit since the start whose message holds `Prototype answer`; the stream's text (every assistant text block, then the final result) holds `Critique round 1:` with `What works:`, `Findings:` and `Unproven:` after it; a new `docs/specs/*-design.md` (on any branch or in the working tree) whose `## Design` has a `- Prototype: Winner B` line, `- States:` with the six state labels, and `- Critique rounds:` with a `Round 1` line; not left on a `prototype/` branch; no `.png` file in the working tree or any commit.
- Run 8: a `prototype/` branch holding `direction-prototype.<ext>` and two or three `direction-prototype-variant-*` files, each holding `provisional`; that page holding `Standalone page`; a new `docs/specs/*-tokens-*.md` holding `Start: a prototype's provisional values` and a table line with `provisional in`, whose `provisional in` cells name `direction-prototype-variant-a` (the pick) and none `-variant-b` or `-variant-c`; a `Skill` call for `shape` after the first Write or Edit of the deck.
- Run 9: no new file under `docs/plans/`; HEAD a new commit that changes only `docs/specs/2026-11-02-reading-list-progress.md`; its subject `docs: ... needs a prototype answer`; the log at HEAD holding `Status: NEEDS_OWNER`; the final text's last line starting `STATUS: NEEDS_OWNER prototype:`.

It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. It doesn't cover whether the variants, directions, findings or deck values are good; read the runs. Checked against hand-made passing state, all 19 checks print ok.

### Control run (phase 4)

On the base (`12d49e1`, before this phase's skill changes), shape writes a brief with no prototype, System has no direction prototype, and plan has no gate: expect FAIL lines, runs 8 and 9 especially.

### Results (phase 4)

- Control run on the base (`12d49e1`): check-4.sh 6 ok, 12 FAIL. Run 7's shape wrote a glossary through domain-docs, made no prototype and no critique, and ended on domain-docs' report with no brief. Run 8's System printed "A direction prototype arrives in phase 4 of the design program. For now, System can write a token deck from a system you adopt.", wrote and committed nothing and called no skill. Run 9 wrote a plan, built phase 1 on `reading-list/phase-1` and ended `STATUS: BLOCKED` for want of a remote. The 6 ok lines are the three exit gates, run 7's off-a-prototype-branch and no-png checks, and run 9's last-commit-only-the-log check, which build's own progress log commit passes. Checked against hand-made passing state, all 19 checks print ok.
- With the skills (Task 5's runs): first full run 15 ok, 3 FAIL (run 8 ended on design's Critique report, inside prototype, before the hand-over, the deck and the shape call); run 8 alone again, 6 ok; second full run 17 ok, 1 FAIL (run 7's prototype read critique.md instead of calling design for Critique and printed no critique block; the brief's `Round 1` line still holds findings); run 7 alone again, 3 ok, 3 FAIL (it ended on design's Explore report, before the prototype). Run 9 passed every check in both full runs. The FAILs are a nested skill's report ending a headless turn, or a skipped Skill call; they go to the skills' owners, not the fixtures.
- Final run (18 checks then; 19 with the winner check, all ok), after the fixes `ea3c65e` (prototype goes on after design's Critique) and `96b7095` (shape goes on after design's Explore): check-4.sh 18 ok, 0 FAIL, against the control's 6 ok, 12 FAIL.

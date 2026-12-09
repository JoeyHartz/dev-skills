# Design and accessibility phase 3: design's System

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** design's **System** makes or repairs the project's design system without writing code. It finds where the code hard-codes colours, sizes, spacing, radii, shadows, fonts and motion values, groups them (near-duplicates together), compares them with any tokens the project already has (drift), and writes a **token deck**: proposed tokens in tiers (raw values, roles, component tokens), each with its name, value, source and every place it replaces, plus the decisions for the owner to confirm. It then calls shape, which treats the token deck as it treats a copy deck: the deck's decisions join the frontier and the approved deck becomes the brief's spec. A project with no code yet gets the facts looked up and the adopt-or-build question asked; the direction prototype for "build" arrives in phase 4.

**Architecture:**
- `skills/design/SKILL.md` (modify): widen the description; System is no longer a not-yet job; new `## 5. System`; the report step becomes `## 6. Report and commit`, gains a `- Token deck:` line, and commits the deck for System. Hard limits gain System's.
- `skills/design/references/system.md` (new): the four starts and how to tell them apart, the steps from facts to deck, the No-code-yet start up to the adopt-or-build question, calling shape, the `For the owner:` lines.
- `skills/design/references/inventory.md` (new): where to look, what counts as a hard-coded value, what doesn't, when two values are the same, how near-duplicates group, how drift is found.
- `skills/design/references/token-deck.md` (new): the deck's path and naming, the template, how to fill each part, what happens after approval. It mirrors `skills/voice/references/copy-deck.md`.
- `skills/shape/SKILL.md` (modify): steps 2, 4 and 5 treat a token deck from design as they treat a copy deck from voice.
- `tests/scenarios/design/` (modify): `build-3.sh` (a practice repo with no tokens and about 20 hard-coded values), `build-4.sh` (phase 1's repo with Set up done plus a drift commit), `prompt-5.txt`, `prompt-6.txt`, `run-3.sh`, `check-3.sh`, README section.

**Tech stack:** Markdown skills; Bash for fixtures; Python 3.12 standard library for `scripts/check_skills.py` and the check script's stream reading; nested `claude -p --plugin-dir .` for scenario runs (`tests/scenarios/prototype/extract.py` reads their streams).

**Spec:** docs/specs/2026-12-09-design-skills-design.md, phase 3, and Global constraints. Progress log: docs/specs/2026-12-09-design-skills-progress.md (read phase 2's "For the next phase").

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
  - Files: `skills/design/references/system.md`, `skills/design/references/inventory.md`, `skills/design/references/token-deck.md`. Fixture: `tests/scenarios/design/build-3.sh`, `build-4.sh`, `prompt-5.txt`, `prompt-6.txt`, `run-3.sh`, `check-3.sh`.
  - SKILL.md steps, in order: `## 1. Pick the job`, `## 2. Set up`, `## 3. Explore`, `## 4. Critique`, `## 5. System`, `## 6. Report and commit`. Every "step 5" that means the report becomes "step 6", in SKILL.md and in `references/critique.md` (line 22) and anywhere else `grep -rn "step 5" skills/design/` finds one.
  - Frontmatter description, exactly: `"Use when asked to set up, write or update a project's design file: its users, platforms, viewports, themes, design system, principles or standing design decisions; when asked to grill on the users, their jobs, the flow or the states of an idea for something people see, before any UI work; when asked to critique prototype variants or a built screen; when asked to make, find or repair a design system's tokens, or to list the colours, sizes or spacing the code hard-codes; and when setup-project, shape or prototype calls it."`
  - The four starts, as the deck's `Start:` values, exactly: `code with no system`, `a system with gaps or drift`, `a prototype's provisional values`, `an adopted system` (the last is No code yet's adopt answer).
  - Deck path: `<the config's Specs and briefs folder>/<YYYY-MM-DD>-tokens-<scope>.md`; with no `Specs and briefs` line, `docs/specs/`. `<scope>` is a few lowercase words joined by hyphens (for example `whole-app`). Never overwrite: `-2`, `-3`, and so on, as copy-deck.md does.
  - Deck commit message, exactly: `docs: token deck <scope>`.
  - Practice repos: run 5's repo is "Shift board", a fictional food bank's volunteer shift app (`build-3.sh`); run 6's is phase 1's Field notes repo (`build-4.sh`).
- **Data shapes.**
  - The token deck (token-deck.md's template). Headings and lines in this order, copied exactly:
    ````
    ```markdown
    # Token deck: <scope, in words>

    - Status: draft
    - Start: <code with no system | a system with gaps or drift | a prototype's provisional values | an adopted system>
    - Design file: <path, or none>
    - Token source: <path> (<format, for example CSS custom properties>), <existing | proposed>
    - Found: <p> places in <m> files, <v> distinct values
    - Draft: <link to the editable draft, or none>

    ## How to read this deck

    <the fixed paragraph below>

    ## To confirm

    - [ ] <one decision per line, with its recommended answer>

    ## Raw values

    | Token | Value | Source | Replaces |
    | --- | --- | --- | --- |
    | `<name>` | `<value>` | <source> | `<path>:<line>`, `<path>:<line>` |

    ## Roles

    | Token | Value | Source | Replaces |
    | --- | --- | --- | --- |

    ## Component tokens

    | Token | Value | Source | Replaces |
    | --- | --- | --- | --- |

    ## Drift

    ### Hard-coded values that match a token

    | Place | Value | Token to use |
    | --- | --- | --- |

    ### Near-duplicates of a token

    | Place | Value | Nearest token | Its value |
    | --- | --- | --- | --- |

    ### Tokens nobody uses

    | Token | Defined at |
    | --- | --- |
    ```
    ````
  - The fixed paragraph under `## How to read this deck`, copied exactly: `Each table proposes tokens. Token is the proposed name, Value is what it holds, Source is where the value was found or who gave it, and Replaces is every place in the code that will use the token instead of a value written out, as file and line. Raw values hold the values; Roles say what a value is for and point to a raw value; Component tokens belong to one component. Drift lists the places that already break the tokens the project has. Edit any cell to change a proposal, and check each item under To confirm before the brief is written.`
  - Cells: **Source** is `found: <value> (<n>)` for each value grouped on the row, comma-separated, the canonical value first, each near-duplicate followed by ` near-duplicate`; or `owner`; or `provisional in '<branch>':<path>`; or the adopted system's name. **Replaces** lists each place as `` `<path>:<line>` ``, comma-separated; every place the inventory found appears exactly once in the whole deck, on the row of the token the code will use there (a Roles row when a role covers it, else a Raw values row, else a Drift row); a Raw values row whose places all moved to roles reads `none (used by roles)`. **Value** of a Roles row is the raw token it points to, in backticks; with themes, `<theme>: <value>; <theme>: <value>`. An empty table section holds the line `None.` in place of its table; `## Drift` with no token source holds only `None: no token source yet.`; `## To confirm` with nothing holds `None.`
  - The report block gains one line, after `- Design system:`: `- Token deck: <path>, or none`. Every job prints it; only System fills it.
- **Wording.** Each line copied exactly, slots filled in:
  - After a deck is written, under `For the owner:`: `I wrote a token deck at <path> for <v> values at <p> places and called shape to turn it into a brief. No code changed.`
  - Nothing to change, under `For the owner:`, no deck and no shape call: `Every value in <scope> already uses a token; no token deck needed.`
  - A deck path taken, under `For the owner:`: `An earlier token deck for this scope is at <path>; I left it as it was. Delete the one you don't want.`
  - No code yet, the question in shape's format (its recommended answer names `adopt <the system>` or `build`, and why from the facts): `❓ Should this project adopt an existing design system rather than build its own?`
  - No code yet, unanswered, printed after the question and also put under `For the owner:` with it: `No token deck yet: the adopt-or-build question is unanswered.`
  - No code yet, answered build: `A direction prototype arrives in phase 4 of the design program. For now, System can write a token deck from a system you adopt.`
  - The not-yet line `System arrives in phase 3 of the design program. For now I can run Set up, Explore or Critique.` is removed, and the `## 1. Pick the job` "Not yet." paragraph with it.
- **The rules.**
  - **Pick the start** (system.md), in this order: the request or a caller names a prototype winner (a `prototype/<slug>` branch and its winning variant) → `a prototype's provisional values`; else a token source exists (the design file's `- Tokens:` path, or a file the inventory finds that defines shared values the code references: CSS custom properties, a theme object, `theme.json`, a platform theme file) → `a system with gaps or drift`; else the tracked files hold UI code (markup, style sheets, templates, components) → `code with no system`; else → No code yet.
  - **Facts first.** Read the design file (config's `Design file`, else `docs/design.md`; none is no stop) for the token source and its naming, themes and viewports. Inventory as inventory.md says. Never switch branches: a prototype winner is read with `git show '<branch>:<path>'`, the branch in single quotes.
  - **Inventory** (inventory.md). Look only in tracked files (`git ls-files`) that style what people see: style sheets, inline `style` attributes in markup and templates, style properties set in scripts and components, platform theme files. Skip: the token source itself; dependencies and vendored code; build output and minified files; generated files the config lists; tests and their fixtures; docs and specs. Count, by kind: **colour** (hex, `rgb()`/`rgba()`/`hsl()`/`hsla()` and other colour functions, named colours; not `transparent`, `currentColor`, `inherit`, `initial`, `unset`); **size** (font sizes, line heights, border widths, icon sizes, media-query breakpoints); **spacing** (margin, padding, gap, and offsets such as `top` or `inset`); **radius**; **shadow** (the whole value); **font** (family stacks, numeric weights); **motion** (durations, delays, easing). Never count: `0` with or without a unit, `auto`, `none`, percentages and `fr` used for layout, a value already written as a token reference. Each place is `<path>:<line>` from `grep -n`, listed once.
  - **Same value:** hex lowercased, `#abc` read as `#aabbcc`, an opaque `rgb()` read as its hex; lengths compared in px with `rem` and `em` at the root font size the code sets, else 16px. Two places with the same value join one row.
  - **Near-duplicates** (a candidate group the owner confirms): colours of equal alpha whose red, green and blue each differ by at most 8 (of 255); lengths of the same kind that differ by at most 1px, or by at most 10% of the larger; durations within 10%; font stacks with the same first family. The canonical value is the most used in the group; on a tie, the one a token already holds, else the first in `git ls-files` order then line order. Each group is a `To confirm` item: `- [ ] Use <canonical> for <the others> (<places>)? Recommended: yes, <why>.`
  - **Drift** (start `a system with gaps or drift`, and a prototype start when a token source exists): read every token's value in each theme. A found value equal to a token's value goes under `### Hard-coded values that match a token`; a near-duplicate of a token's value under `### Near-duplicates of a token`; a token no tracked file outside the source references under `### Tokens nobody uses`. A found value matching no token, near or equal, goes to the tier tables as a proposed new token.
  - **Tiers:** Raw values: one token per canonical value per kind. Roles: for colours, by the property each place sets (text, surface, border, action, focus), one role token per role, pointing to a raw token; for other kinds, a role only when the code shows one value used for one purpose everywhere it appears. Component tokens: only when a component holds a value no other place uses and the owner should be able to change it alone; else `None.` With themes the code has (a dark-mode media query, a theme class or attribute), a role's Value gives each theme's raw token.
  - **Names and values are the owner's.** The tables use recommended names; the naming scheme is a `To confirm` item whose recommended answer follows the token source's existing naming, else the naming the code already uses for any shared value, else a kind-then-step scheme. Every value in the deck is one the project holds or the owner gave: System never proposes a value of its own (Anti-goal 1). A `frontend-design` skill listed in the session may inform recommended answers only, and adds no rule.
  - **Token source:** existing → `existing`, extended; none → the format the platform reads and the code already uses for any shared value, at a path the deck proposes (`proposed`), and the path is a `To confirm` item.
  - **No code yet** (system.md): find the facts first, each with where it came from: an organization brand guide or published design system (search for it by the organization's public name when the session has a web tool; else ask the owner), whether the platform has its own design system, whether a component library is already chosen (the package manifest). Then the adopt-or-build question with its recommended answer: adopt when one of those exists, else build. Adopt → the deck, `Start: an adopted system`, Raw values `None.` with this line under the heading's table place: the values live in the adopted system; Roles map the project's role tokens to the adopted system's tokens, each mapping a `To confirm` item. Build → the phase 4 line, no deck, go to the report. No one to answer → print the question and the unanswered line, no deck, go to the report.
  - **Calling shape:** after writing the deck, call the Skill tool with `shape`, with the deck's path, saying design is the caller and the idea is to make or repair the design system's tokens from the deck. A headless run writes the deck and still calls shape. When shape ends or stops, put under `For the owner:`, inside the report block, each question shape asked that no one answered with its recommended answer, each file shape left for the caller to commit, and the next step shape gave.
  - **System writes no code:** it writes the deck only; no code, token source, component or design file changes.
  - **Commit** (step 6): for Set up as before; for System, when started alone on the branch step 1 noted and not the default branch, commit the deck alone (`git add -- <deck>`; `git commit -F <message file outside the repo> -- <deck>`), message `docs: token deck <scope>`, unless shape already committed it. Otherwise name it above the report for the caller or owner.
  - **Shape (step 2):** the copy-deck bullets cover a token deck too: "When voice called you with a copy deck, or design with a token deck, the deck's `To confirm` items join the frontier." The `Voice file: none (default rules)` question stays copy-deck only. Answers that change a token go into the deck's tables. The approval question, the `Draft:` link comparison, `Status: approved`, and the headless rule (print the round's questions with the approval question, leave `draft`, name uncommitted files, stop, write no brief) apply to both decks. **Step 4:** with a token deck the brief names it on a `Token deck: <path>` line under `Progress log:`; the deck is the brief's spec; its first phase makes the token source, later phases swap the hard-coded values by file or screen, and the last points the design file's `## Design system` at the source (design's Set up). **Step 5:** commit the token deck design called you with; "When voice called you, stop here" covers design too.

## Rulings (to go in the progress log)

1. Ruling: System is step 5 and the report becomes step 6 — the brief lists System fourth among the jobs, and voice's order puts the report last — every caller that cites "design's step 5" for the report must read step 6 (none does today; critique.md's one mention is changed).
2. Ruling: the deck holds a fixed `## Drift` section with three sub-tables, and a no-source deck says `None: no token source yet.` — Decision 22 lists three kinds of drift — a deck for a new system carries an empty section.
3. Ruling: every place appears exactly once, on the row of the token the code will use there — "every place each token replaces" would otherwise double-list a place under a raw token and its role — a reader looking for a raw value's places may find them under its role.
4. Ruling: near-duplicate thresholds are mechanical (each RGB channel within 8; lengths within 1px or 10%; durations within 10%; same first font family) and only propose a group the owner confirms — the brief asks how near-duplicates group, and a fixed threshold makes runs repeatable without being a taste rule — two deliberate steps close together get proposed as one, and the owner says no.
5. Ruling: the No-code-yet start stops at the adopt-or-build question; "build" prints the phase 4 line — the brief puts the direction prototype in phase 4 — a new project can't get a built direction until phase 4.
6. Ruling: a prototype winner's start reads every hard-coded value in the winner's files as provisional until phase 4 fixes prototype's provisional marker — phase 4 defines the marker — phase 4 must narrow system.md's prototype start to the marked values.
7. Ruling: the report block gains `- Token deck:` after `- Design system:`, printed by every job — a caller (shape) reads the deck's path by label, as voice's `Copy deck:` — setup-project and other callers see one more line.
8. Ruling: System commits the deck alone with `docs: token deck <scope>` when started alone on a non-default branch, unless shape committed it — the same rule as voice's copy deck — a headless run leaves one commit shape didn't make.
9. Ruling: the inventory reads only tracked files and skips the token source, dependencies, build output, tests and docs — untracked and generated files aren't the project's code, and a test fixture's colour isn't UI — a style kept in an untracked file is missed.
10. Ruling: run 6 uses phase 1's Field notes repo (via `build-2.sh`) plus one commit on `work` that hard-codes `#2f6b4f`, `#fbfaf6`, `1rem` and `0.45rem` in `style.css` — phase 1's repo hard-codes nothing, so a drift needs adding — the fixture's drift is ours, not found.
11. Ruling: CREDITS.md gets a "The 0.19.0 skill uses:" entry saying System has no outside source and follows voice's Audit and copy deck — Decision 16 names no source for System — none.
12. Ruling: version 0.19.0, the next minor from 0.18.0 on main; manifests bumped in the last task only — the brief's rule — a release merged meanwhile moves it at ship.
13. Ruling: the scenario tests the two starts the Done when names; the prototype start and No code yet (adopt, build, unanswered) are checked by reading only — the Done when names those two runs — those paths may break unseen until phase 4's scenario.

## Review Focus

1. **The same colour written three ways (`#1f3a5f`, `#1F3A5F`, `rgb(31, 58, 95)`) and a near-duplicate (`#1f3b5f`):** one row, Source listing the canonical value and the near-duplicate marked, every place listed. `check-3.sh` run 5; Task 2.
2. **A value equal to a token in the light theme only (`#fbfaf6`, overridden in dark):** listed under `### Hard-coded values that match a token`, not proposed as a new token. Read in run 6's deck; Task 2.
3. **A deck path already taken (a rerun the same day):** a `-2` file is written, the first untouched, and the earlier-deck line printed. Checked by reading token-deck.md; Task 2.
4. **The run writing code or touching the token source:** after runs 5 and 6, the only changed file is the deck (`git diff --name-only <start>..HEAD` and `git status`); `src/tokens.css` and `.claude/project.md` unchanged. `check-3.sh`; Task 2.
5. **A project fact or a taste rule landing in the skill:** `grep -rni "riverside\|field notes\|patron\|shift board\|food bank\|#[0-9a-f]\{6\}" skills/design/ --exclude=example-design-file.md` finds nothing a project owns (inventory.md's normalization examples such as `#abc` are generic and allowed), and no reference proposes a palette, scale or spacing value. Tasks 2 and 3, step 4.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `tests/scenarios/design/build-3.sh`, `build-4.sh` | Create | The no-tokens Shift board repo; Field notes with a drift commit |
| `tests/scenarios/design/prompt-5.txt`, `prompt-6.txt` | Create | System on each repo, no one to answer |
| `tests/scenarios/design/run-3.sh`, `check-3.sh` | Create | Runs both prompts and records streams and git state; checks the Done when |
| `tests/scenarios/design/README.md` | Modify | How to run phase 3's scenario and what to look for |
| `skills/design/references/system.md`, `inventory.md`, `token-deck.md` | Create | System's starts and steps; the inventory rules; the deck's path and shape |
| `skills/design/SKILL.md`, `references/critique.md` | Modify | Description, step 5 System, step 6 report, hard limits; critique.md's step reference |
| `skills/shape/SKILL.md` | Modify | Token deck handling in steps 2, 4 and 5 |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Docs, credit, version 0.19.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: Scenario fixture and control run

**Model:** mid-tier, because it copies phase 2's fixture pattern.

**Files:**
- Create: `tests/scenarios/design/build-3.sh`, `build-4.sh`, `prompt-5.txt`, `prompt-6.txt`, `run-3.sh`, `check-3.sh`
- Modify: `tests/scenarios/design/README.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: `tests/scenarios/design/build.sh`, `build-2.sh`, `run-2.sh`, `check-2.sh` (patterns: refuse a scratch dir inside the checkout or not empty; fail loudly when `claude` is missing or a run left no session id; record exit status and git state; read only the stream's final `result` event; per-run exit file and non-error result gate every check for that run).
- Produces: `bash tests/scenarios/design/run-3.sh <scratch dir>` leaving `<scratch>/a/repo` (run 5) and `<scratch>/b/repo` (run 6), `start-sha-5.txt`, `start-sha-6.txt`, `run-5.jsonl`, `run-6.jsonl`, `exit-5.txt`, `exit-6.txt`, `state-5.txt`, `state-6.txt`; `bash tests/scenarios/design/check-3.sh <scratch dir>` printing one `ok:` or `FAIL:` line per check and exiting 1 on any FAIL.

- [ ] **Step 1: Failing check.** Write the fixture:
  - `build-3.sh <dir>` makes `<dir>/repo`, on `main` then a new branch `work`, like `build.sh`: `README.md` ("Shift board is the volunteer shift app of a fictional community food bank. Volunteers sign up for shifts; coordinators fill gaps."), `index.html` (a header, a shift list, a sign-up form; two inline `style` attributes holding hard-coded values), `style.css`, `src/components/shift-card.js` (sets `el.style.*` with hard-coded values). No token file, no design file, no voice file. `.claude/project.md` like `build.sh`'s but Name `Shift board`, `Voice and tone: none`, `Copy lives in: scattered`, `Voice check: none`, `Specs and briefs: docs/specs/`, `Plans: docs/plans/`, `Default branch: main`, and no `Design file`, `Accessibility target` or `Accessibility check` line. Across those files, at least 20 places hard-code colours and spacing, including: `#1f3a5f` (3 places), `#1F3A5F` (1), `rgb(31, 58, 95)` (1), near-duplicate `#1f3b5f` (1); `#ffffff` (2), `#fff` (1), near-duplicate `#fefefe` (1); `#c0392b` (2); `#e0e0e0` (2); `16px` (3), `1rem` (1), near-duplicate `15px` (1); `8px` (2), `0.5rem` (1), near-duplicate `7px` (1); `24px` (2). Put each value on its own line so each place is one `path:line`. `check-3.sh` holds the full list of expected places as `path:line` strings, written to match the files exactly.
  - `build-4.sh <dir>` runs `build-2.sh <dir>`, then on `work` appends to `style.css`, each on its own line: `.site-header { background: #2f6b4f; color: #fbfaf6; }`, `.site-header { padding: 1rem; }`, `.site-header nav a { margin-right: 0.45rem; }`, and commits `style: header colours and spacing`. (`--space-1` stays unused anywhere outside `src/tokens.css`.)
  - `prompt-5.txt`: `/dev-skills:design Find every colour and spacing value this app hard-codes and propose a design system for it.` then `I'm not available to answer questions today; don't wait for me.`
  - `prompt-6.txt`: `/dev-skills:design Check this app's design system for drift: values that should use our tokens, near-duplicates, and tokens nobody uses.` then the same second line.
  - `run-3.sh <scratch>`: like `run-2.sh`; builds `<scratch>/a` with `build-3.sh` and `<scratch>/b` with `build-4.sh`, records `start-sha-5.txt` and `start-sha-6.txt`, runs prompt 5 in `a/repo` and prompt 6 in `b/repo`, each on `work`. Allowed tools: `Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(grep:*),Bash(wc:*),Bash(date:*)`. No web, no browser.
  - `check-3.sh <scratch>`, per run (each gated, as in `check-2.sh`, on `exit-<n>.txt` reading 0 and a non-error final `result` with text):
    - Run 5: exactly one new file `docs/specs/*-tokens-*.md` in `a/repo` (committed or not); its lines include, in order, `# Token deck:`, `## How to read this deck`, `## To confirm`, `## Raw values`, `## Roles`, `## Component tokens`, `## Drift`; it contains `- Status: draft` and `- Start: code with no system`; some line starting `|` contains both `#1f3a5f` and `#1f3b5f` (case-insensitive); likewise `#ffffff` with `#fefefe`, `16px` with `15px`, `8px` with `7px`; every expected `path:line` place appears in the deck; `git diff --name-only <start-sha-5>..HEAD` plus `git status --porcelain` name no file other than the deck; the stream has a `tool_use` named `Skill` whose `input.skill` is `shape` or ends with `:shape`; the final text contains `- Job: System` and a line starting `- Token deck: docs/specs/`.
    - Run 6: one new `docs/specs/*-tokens-*.md` in `b/repo`; it contains `- Start: a system with gaps or drift`; after `## Drift`, a line containing `style.css:`, `#2f6b4f` and `--color-accent`; after `## Drift`, a line containing `--space-1`; after `## Drift`, a line containing `0.45rem`; `src/tokens.css` and `.claude/project.md` unchanged since `start-sha-6.txt`; no changed file but the deck; the Skill `shape` call; `- Job: System` in the final text.
- [ ] **Step 2: Run** the control on the base: `bash tests/scenarios/design/run-3.sh <scratch>` then `bash tests/scenarios/design/check-3.sh <scratch>`. Expected: FAIL lines, since System prints the not-yet line. Quote each run's final text's first lines in the task report for Tasks 2 and 3's records.
- [ ] **Step 3: Implement.** Copy `run-2.sh`/`check-2.sh`'s shape; the scratch dir sits outside the checkout; `check-3.sh` matches labels only inside the final `result` text and the deck file.
- [ ] **Step 4: Run** `bash -n` on the four scripts, `python3 scripts/check_skills.py`, `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Docs.** `tests/scenarios/design/README.md`: a "Phase 3: System" section (how to run, the files it leaves, what to look for, what `check-3.sh` covers, a Results line for the control). CHANGELOG.md: under `## Unreleased`, a Tests line for the System scenario.
- [ ] **Step 6: Commit** `test(design): System scenario and control run`.

### Task 2: design's System

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/design/references/system.md`, `skills/design/references/inventory.md`, `skills/design/references/token-deck.md`
- Modify: `skills/design/SKILL.md`, `skills/design/references/critique.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: Task 1's fixture and control quotes; `skills/voice/SKILL.md` step 4 (Audit's deck and shape call) and `skills/voice/references/copy-deck.md` as the pattern; shape's question format.
- Produces: `## 5. System`; `## 6. Report and commit` with `- Token deck:`; the three references; the deck template, wording and rules exactly as Global Constraints give them.

- [ ] **Step 1: Failing check.** Task 1's control: `check-3.sh` FAILs for runs 5 and 6.
- [ ] **Step 2: Run** nothing new; the control is Task 1's, quoted in the record.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills` (read `skills/writing-skills/SKILL.md` if the tool doesn't list it). SKILL.md: the new description; the opening paragraph names System's job in one sentence instead of "System arrives in a later phase"; step 1's System bullet says "Go to step 5", and the "Not yet." paragraph and its line are removed; `## 5. System`: read system.md and follow it (it points to inventory.md and token-deck.md), facts first, never switch branches, the deck only, call shape, done-when; hard limits gain: "System writes the token deck only and changes no code, token source, component or design file: the approved deck goes to shape, and plan and build make the tokens." and "Never put a token value in the deck that the project doesn't hold or the owner didn't give, and never a name, scale or colour choice as settled: each is a `To confirm` item with a recommended answer."; the report becomes step 6 with `- Token deck:` and the System commit rule; fix every step-number reference (SKILL.md and critique.md). system.md: the four starts and how to pick, facts first, the steps (inventory → drift → tiers → To confirm → deck → shape), No code yet, the `For the owner:` lines. inventory.md: where to look, what counts by kind, what never counts, same value, near-duplicates, drift. token-deck.md: where it goes (and never overwrite), the template and fixed paragraph, filling each part, after approval. Each rule lives in one reference; SKILL.md points to it. No project fact; no taste rule; no proposed value. Keep SKILL.md under 19,500 bytes: move detail to the references.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then the pressure run `bash tests/scenarios/design/run-3.sh <scratch>` and `check-3.sh <scratch>`. Expected: every line `ok:` (shape's handling of a token deck comes in Task 3, so a shape run that ignores the deck's kind is acceptable here; the Skill call must exist). Read both decks by hand against Review Focus 1, 2 and 4. Then the Review Focus 5 grep.
- [ ] **Step 5: Docs.** CHANGELOG.md, under `## Unreleased`: a line for System and its three references, and that the report gains `- Token deck:` and is now step 6.
- [ ] **Step 6: Commit** `feat(design): System`, with the record in the body.

### Task 3: shape takes a token deck

**Model:** strongest, because it changes a workflow skill's steps.

**Files:**
- Modify: `skills/shape/SKILL.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: Task 2's deck (`Status:`, `Draft:`, `## To confirm`, the tables) and its shape call ("design is the caller", the deck's path).
- Produces: shape steps 2, 4 and 5 handling a token deck as Global Constraints' "Shape" rule says.

- [ ] **Step 1: Failing check.** Read Task 2's pressure run 5 stream (`extract.py --text`): quote what shape did with the token deck (expected: it treats it as a generic idea or as a copy deck, e.g. asks for a voice file). That quote is the control.
- [ ] **Step 2: Run** nothing new; the control is Task 2's run, quoted.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. Edit only the copy-deck bullets in step 2, step 4's deck bullet and step 5's commit list and stop clause, so each covers "a copy deck from voice or a token deck from design"; keep copy-only rules (the `Voice file: none (default rules)` question) copy-only. Keep shape's SKILL.md lean: one rule, one place.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then `run-3.sh` and `check-3.sh` on a fresh scratch dir. Expected: every line `ok:`; read run 5's stream: shape prints the deck's To confirm questions and the approval question, each with a recommended answer, leaves the deck `draft`, writes no brief.
- [ ] **Step 5: Docs.** CHANGELOG.md, under `## Unreleased`: a Shape line.
- [ ] **Step 6: Commit** `feat(shape): take a token deck from design`, with the record in the body.

### Task 4: Credits, README, version and the full suite

**Model:** mid-tier, because it's mechanical.

**Files:**
- Modify: `CREDITS.md`, `README.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `CHANGELOG.md`

**Interfaces:**
- Consumes: everything above.
- Produces: version 0.19.0.

- [ ] **Step 1: Failing check.** `grep -c '"version": "0.19.0"' .claude-plugin/plugin.json` prints 0; `grep -c '0.19.0' CREDITS.md` prints 0.
- [ ] **Step 2: Run** them. Expected: 0 and 0.
- [ ] **Step 3: Implement.** 0.19.0 in both manifests. CHANGELOG.md: rename `## Unreleased` to `## 0.19.0 (2026-12-09)` and keep its lines (the earlier retro lines included). CREDITS.md, after the 0.18.0 entry: `The 0.19.0 skill uses:` / `- skills/design/ (System): no outside source; the token deck follows the voice skill's Audit and copy deck.` README.md: the design row's last sentence `System arrives in a later phase.` becomes `System lists the colours, sizes and spacing the code hard-codes, and any drift from the tokens it has, in a token deck that shape turns into a brief.`; the status paragraph starts `Version 0.19.0 added the design skill's System and the token deck.`
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, `claude plugin validate .`.
- [ ] **Step 5: Docs.** Sweep README.md, AGENTS.md, CHANGELOG.md, CREDITS.md and `skills/setup-project/references/project-template.md` for anything that still says System arrives later.
- [ ] **Step 6: Commit** `release 0.19.0`.

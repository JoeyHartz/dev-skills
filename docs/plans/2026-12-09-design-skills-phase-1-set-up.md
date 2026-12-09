# Design and accessibility phase 1: The design skill: Set up

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** A project gets a design file through an interview (design's **Set up**): its users under the voice file's audience names, its platforms, viewports and themes, a pointer to where its design system lives (never a copy of a value), its principles, standing design decisions and open questions. setup-project finds the design facts, writes the three new config lines, and offers Set up when a repo with a UI has no design file. Explore, Critique and System have entry points that say when they arrive.

**Architecture:**
- `skills/design/SKILL.md` (new, model-invocable): read the config; hard limits; step 1 picks the job (Set up, Explore, Critique, System; the last three print the not-yet line and stop); step 2 Set up; step 3 report and commit. Voice's SKILL.md is the pattern to copy, step for step.
- `skills/design/references/interview.md` (new): facts to find first, the question format copied from shape, four rounds, where each answer goes.
- `skills/design/references/design-file-template.md` (new): the design file's fixed headings (Builder's call 3).
- `skills/design/references/example-design-file.md` (new): a filled design file for a fictional project, showing the structure only.
- `skills/setup-project/` (modify): three config fields in the template and both examples; step 1 finds the design facts; step 2 offers Set up; step 5 commits a design file Set up wrote.
- `tests/scenarios/design/` (new): practice-repo builder, prompt, run script, check script, README, voice file.

**Tech stack:** Markdown skills; Bash for fixtures; Python 3.12 standard library for `scripts/check_skills.py`; nested `claude -p --plugin-dir .` for scenario runs (`tests/scenarios/prototype/extract.py` reads their streams).

**Spec:** docs/specs/2026-12-09-design-skills-design.md, phase 1, and Global constraints. Progress log: docs/specs/2026-12-09-design-skills-progress.md (no earlier phase; the log has no entries).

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
  - Files: `skills/design/SKILL.md`, `skills/design/references/interview.md`, `skills/design/references/design-file-template.md`, `skills/design/references/example-design-file.md`. Fixture: `tests/scenarios/design/build.sh`, `run.sh`, `check.sh`, `prompt-1.txt`, `voice.md`, `README.md`.
  - Frontmatter: `name: design`; `description: "Use when asked to set up, write or update a project's design file: its users, platforms, viewports, themes, design system, principles or standing design decisions; and when setup-project calls it."` No `disable-model-invocation`. (Phases 2 and 3 widen the description as their jobs arrive.)
  - Job names, exactly: **Set up**, **Explore**, **Critique**, **System**.
  - SKILL.md steps: `## 1. Pick the job`, `## 2. Set up`, `## 3. Report and commit`.
  - The design file's default path when the config's `Design file` is `none` or missing: `docs/design.md`.
  - Config fields (Decision 12), in Domain and docs right after `Voice check`, in this wording in the template:
    - `- Design file: <path to the project's design file, or none>`
    - `- Accessibility target: <the standard and level the UI must meet, for example WCAG 2.2 AA, or none>`
    - `- Accessibility check: <the command that checks built UI against the target, or none>`
  - Both examples (`careers-industry-wp.md`, `design-job-board-feed.md`) get `- Design file: none`, `- Accessibility target: none`, `- Accessibility check: none` after their `Voice check` line.
  - Commit message design uses: `docs: design file`.
- **Data shapes.**
  - The design file's sections, in order, with these exact headings and tables:
    1. `# Design` then one paragraph: what the file covers (the screens, components and flows people see) and what it doesn't (words people read: the voice file; the accessibility target: the config).
    2. `## Users`: table `| Audience | Jobs | Motives | Context | Abilities and assistive tech |`. Audience names are the voice file's, word for word. Jobs cell names functional, emotional and social jobs, each prefixed `Functional:`, `Emotional:`, `Social:`. Context: device, setting, how often.
    3. `## Platforms and viewports`: one bullet per platform; then a table `| Viewport | Width | Why |` (widths as the project's own breakpoints give them, in its own units).
    4. `## Themes`: one bullet per theme, each with how it's switched (for example a media query, a class or a setting).
    5. `## Design system`: bullets, in this order: `- Maturity: <no system yet | tokens only | tokens and components>`, `- Tokens: <path, and how tokens are named, for example the --color- prefix; or none yet>`, `- Components: <path; or none yet>`, `- Patterns: <path; or none yet>`, `- Rules for using them: <one sub-bullet per rule the owner gave>`. With `no system yet`, add the line `No design system yet: prototypes flag every value they invent as provisional.` copied exactly.
    6. `## Accessibility`: the one line `The target is the config's Accessibility target, and the check is its Accessibility check.` copied exactly. Nothing else.
    7. `## Principles`: one bullet per principle, each the owner's words, with a one-line why.
    8. `## Standing design decisions`: table `| Decision | Why | Decided |` (`Decided` is a date or `before this file`).
    9. `## Open questions`: one bullet per question agents ask the owner instead of guessing.
    A section the owner has nothing for holds the line `None yet.`
  - The report, printed last, labels copied exactly, every line present, `none` when empty:
    ```
    Design:
    - Job: <Set up | Explore | Critique | System>
    - Design file: <path> (<written | updated | read>), or none (not written yet)
    - Design system: <Maturity value>; tokens <path or none yet>; components <path or none yet>
    - Not committed: <files this run edited that step 1 noted, or none>
    - For the owner: <each config line to add or change, written in full; offers; questions; or none>
    ```
    Items under `For the owner:` go on that line or indented lines under it, inside the block.
- **Wording.**
  - Not yet (step 1), when the job is Explore, Critique or System, printed, then step 3's report with `Design file:` reading `read` or `none (not written yet)`, then stop: `Explore and Critique arrive in phase 2 of the design program, and System in phase 3. For now I can run Set up.`
  - Not written (Set up with round 1 unanswered): the report line `- Design file: none (not written yet)`.
  - No system (in the file): `No design system yet: prototypes flag every value they invent as provisional.`
  - Accessibility pointer (in the file): `The target is the config's Accessibility target, and the check is its Accessibility check.`
  - Voice audiences missing (under `For the owner:`), when there is no voice file: `No voice file names the audiences yet. Run the voice skill's Set up so both files use the same names.`
  - setup-project's offer (step 2), copied exactly: `This repo has screens people see but no design file. Run the design skill's Set up now to write one?`
  - Question format: shape's, copied: a `❓` line with the question and a `➡️ Recommended:` line with the answer and one line of why.
- **The rules.**
  - Hard limits (each with what to do instead): never edit `.claude/project.md` (print each config line under `For the owner:`; setup-project writes it); never copy a token value (a colour, size, spacing, radius, shadow, font or duration) into the design file (name the tokens file and how its tokens are named); never write a principle, rule or decision the owner didn't give (put its question, with a recommended answer, under `For the owner:`); Set up writes the design file only and changes no code, token or component (a gap it sees goes under `For the owner:`); no project fact in the skill (it goes in the project's design file).
  - Pick the job: a request to make or update the design file, or a call from setup-project, is Set up. A request to grill on users or flows for an idea is Explore; to critique prototype variants or a built screen is Critique; to make, find or repair tokens is System.
  - Facts to find first (interview.md): an existing design file (config's `Design file`, or `docs/design.md`, or a file found by name, adopted only after a yes); the voice file's audience names (config's `Voice and tone`, or `docs/voice.md`); where tokens, components and patterns live, and how tokens are named; the platforms; the viewports from the code's breakpoints; the themes; an existing accessibility check (an axe spec, an accessibility lint rule, a script) and a stated target.
  - Users: one row per voice file audience, named word for word; an audience the owner adds that the voice file lacks goes under `For the owner:` as a question to add it to the voice file too. With no voice file, use the owner's names and add the voice-audiences-missing line.
  - Accessibility target: WCAG 2.2 AA unless the owner names another. The line is printed whatever the answer: `- Accessibility target: WCAG 2.2 AA` (or the owner's).
  - Accessibility check: the command found, or `none`. Building one is the accessibility skill's job (phase 5); Set up never writes one.
  - Headless or no answers: round 1 answered → write the file from what was answered, every unanswered question under `For the owner:` with its recommended answer. Round 1 unanswered → write no file; the not-written report line; round 1's questions under `For the owner:`. Answers in the prompt or from a caller count as the owner's. Never answer your own question.
  - An existing design file is updated in place, at its own path, into the template's headings, keeping every rule the answers didn't change. When `git status` shows it with uncommitted changes, ask before rewriting it; with no one to answer, write no file.
  - Config lines under `For the owner:` (step 3), each the config lacks or has wrong: `- Design file: <path>`, `- Accessibility target: <value>`, `- Accessibility check: <command, or none>`.
  - Commit: started alone on a branch that isn't the default branch, commit only the design file, staged with `git add -- <path>`, message from a file with `-F`, `docs: design file`. Otherwise leave the commit to the caller or the owner and name the file. A file with uncommitted changes before the run is never committed; it goes on `Not committed:`.
  - setup-project: step 1 finds the design facts listed above; step 2, when `Design file` is none or missing and the repo has screens people see, asks its offer; on yes calls the Skill tool with `design` (setup-project is the caller), writes its config lines into the draft and asks each other `For the owner:` item as a question; step 5 commits the design file when the report says `written` or `updated`.

## Rulings (to go in the progress log)

1. Ruling: phase 1's description covers only Set up's triggers; phases 2 and 3 widen it — a description that names Explore's and Critique's triggers now would route UI work to a skill that only prints "arrives in phase 2" — a request to critique gets no design suggestion until phase 2.
2. Ruling: one not-yet line covers Explore, Critique and System — three jobs, one message, fewer strings to keep right — a later phase must edit one sentence instead of three.
3. Ruling: `Maturity` takes three found values (`no system yet`, `tokens only`, `tokens and components`) — the brief asks to announce maturity but names no scale, and these are facts a session can see in the repo — a project with tokens but drifted use reads `tokens only` or better until System's inventory (phase 3) says more.
4. Ruling: the design file's `## Accessibility` section is one fixed pointer line — Builder's call 3 says the target lives only in the config and each rule lives in one place — a project wanting accessibility notes in the design file puts them under Principles or Standing design decisions.
5. Ruling: the accessibility target needs no answer: WCAG 2.2 AA is printed unless the owner names another — Decision 11 makes it the default — an owner who wanted none must say so.
6. Ruling: the example design file fills a fictional project (Field notes, the voice scenario's library app) and its Principles and Standing design decisions hold process and behaviour statements, not visual values — "structure only, with no rules" (phase 1) and Anti-goal 1 — an agent might still copy a fictional principle; the example's first line says to copy its structure, never its content.
7. Ruling: both setup-project examples get `none` for all three new lines — neither repo was read in this session, and Decision 14 says careers-industry-wp has no design file yet — the owner corrects them after running Set up there.
8. Ruling: the scenario's practice repo starts on a branch `work`, not `main` — so the run tests design's commit (`docs: design file`), which voice's scenario couldn't — the default-branch path (no commit) is tested only by reading.
9. Ruling: phase 1 credits VectorLabAU/skills (the recommended-first setup interview; copyright VectorLab) and lsdimi/design-superpowers (announcing the system's maturity; copyright Dimitrios Arapis), both MIT, read from their LICENSE files on GitHub — those are what Set up adapts; the others arrive with the phases that use them — a source used here but not named would go uncredited until a retro finds it.
10. Ruling: the version goes to 0.17.0, read from main's `.claude-plugin/plugin.json` (0.16.0) — the brief's rule — a release merged meanwhile moves it to the next minor at ship.

## Review Focus

1. **A config with none of the three new lines, or a repo with no voice file:** Set up still runs, writes `docs/design.md`, and prints all three config lines under `For the owner:`; with no voice file it prints the voice-audiences-missing line. Scenario in Task 3 (config lacks the lines); the no-voice case by reading in Task 3's review.
2. **A token value leaking into the design file:** no hex, `rgb(`, `rem`/`px` value from `tokens.css` appears in `docs/design.md`; the file names `src/tokens.css` and the `--` prefix. `check.sh` in Task 1, run in Task 3.
3. **Audience names that differ by case or plural from the voice file ("patron", "Library staff"):** the Users rows read `Patrons` and `Staff` exactly as the voice file's Audiences table has them. `check.sh` in Task 1.
4. **A repo with no tokens at all, or an owner who gives no rules:** Maturity reads `no system yet` with the provisional line; empty sections hold `None yet.`, never invented principles. Template and SKILL.md in Tasks 2 and 3; reviewed by reading against the hard limits.
5. **A project fact landing in the skill:** `grep -ri "riverside\|field notes\|patron" skills/design/ --exclude=example-design-file.md` finds nothing. Task 3's step 4.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `tests/scenarios/design/build.sh` | Create | Builds the practice app: `src/tokens.css`, two components, a voice file, a config with no design lines, on branch `work` |
| `tests/scenarios/design/voice.md` | Create | The practice repo's voice file (audiences Patrons and Staff) |
| `tests/scenarios/design/prompt-1.txt` | Create | Set up with scripted answers |
| `tests/scenarios/design/run.sh`, `check.sh`, `README.md` | Create | Runs the prompt and records stream and git state; checks the done-when mechanically; how to read them |
| `skills/design/references/design-file-template.md` | Create | The design file's fixed shape |
| `skills/design/references/example-design-file.md` | Create | A filled example, structure only |
| `skills/design/references/interview.md` | Create | Set up's facts and rounds |
| `skills/design/SKILL.md` | Create | Pick the job, Set up, report and commit |
| `skills/setup-project/references/project-template.md` and both examples | Modify | The three config fields |
| `skills/setup-project/SKILL.md` | Modify | Step 1 finds design facts; step 2 offers Set up; step 5 commits the design file |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Docs, credit, version 0.17.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: Scenario fixture and control run

**Model:** mid-tier, because it copies the voice scenario's fixture pattern.

**Files:**
- Create: `tests/scenarios/design/build.sh`, `run.sh`, `check.sh`, `prompt-1.txt`, `voice.md`, `README.md`

**Interfaces:**
- Consumes: `tests/scenarios/voice/run.sh` and `build.sh` (pattern: refuse a scratch dir inside the checkout or not empty, fail loudly when `claude` is missing or the run left no session id, record exit status and git state), `tests/scenarios/voice/voice.md` (copy as `voice.md`), `tests/scenarios/prototype/extract.py`.
- Produces: `bash tests/scenarios/design/run.sh <scratch dir>` leaving `repo/`, `start-sha.txt`, `run-1.jsonl`, `exit-1.txt`, `state-1.txt`; `bash tests/scenarios/design/check.sh <scratch dir>` printing one `ok:` or `FAIL:` line per check and exiting 1 on any FAIL.

- [ ] **Step 1: Failing check.** The practice repo (Field notes, Riverside Library, United States): `README.md`; `index.html` (sign-up and notes sections, linking `src/tokens.css` and `style.css`); `src/tokens.css` with about eight custom properties (`--color-ink: #1d2a24`, `--color-paper: #fbfaf6`, `--color-accent: #2f6b4f`, `--space-1: 0.25rem`, `--space-2: 0.5rem`, `--space-4: 1rem`, `--radius-1: 4px`, `--font-body: Georgia, serif`) and a `@media (prefers-color-scheme: dark)` block overriding the two colour tokens; `src/components/button.js` and `src/components/note-card.js`, each a small function returning an element that uses only `var(--…)` tokens; `style.css` with one `@media (min-width: 48rem)` breakpoint; `docs/voice.md` copied from `voice.md`; `.claude/project.md` with `Voice and tone: docs/voice.md`, `Copy lives in: scattered`, `Voice check: none` and no `Design file`, `Accessibility target` or `Accessibility check` lines. Committed on `main`, then `git switch -c work`. `prompt-1.txt`: `/dev-skills:design Set up a design file for this project.` followed by "Use these answers instead of asking me; I'm not available." and scripted answers to every round: Patrons (functional: save a note about a book in under a minute; emotional: feel their notes are safe; social: share a reading list with a group; motive: remember what they read; context: phone, at home or on the bus, a few times a week; abilities: some use larger text, some use a screen reader), Staff (functional: read notes to plan displays, fix sign-up problems; emotional: confident nothing is missed; social: look prepared at team meetings; motive: plan displays faster; context: desktop at the front desk, daily; abilities: keyboard users), platforms: the web only, phone and desktop browsers; viewports: phone below the 48rem breakpoint and desktop at 48rem and up; themes: light and dark, by the system setting; rule for using the system: every colour and spacing comes from `src/tokens.css`, and new components go in `src/components/`; principles: "A patron can save a note with one hand on a phone" (why: most notes are written on the bus) and "Staff screens show every note without paging" (why: staff scan the whole list); standing decisions: none; accessibility target: WCAG 2.2 AA; open question: "Should staff get a separate theme?". `check.sh` checks, on `repo/docs/design.md` and the run's final text: the file exists; its headings are, in order, `# Design`, `## Users`, `## Platforms and viewports`, `## Themes`, `## Design system`, `## Accessibility`, `## Principles`, `## Standing design decisions`, `## Open questions`; the Users table has rows starting `| Patrons |` and `| Staff |`; it contains `src/tokens.css`; it contains none of `#1d2a24`, `#fbfaf6`, `#2f6b4f`, `0.25rem`, `0.5rem`, `4px`, `Georgia`; the final text (from `extract.py --text`) contains `- Design file: docs/design.md`, `- Accessibility target: WCAG 2.2 AA` and `- Accessibility check: none`; `git -C repo log -1 --format=%s` is `docs: design file`; `.claude/project.md` is unchanged from `start-sha.txt`. Allowed tools in `run.sh`: `Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*)`.
- [ ] **Step 2: Run** the control: `bash tests/scenarios/design/run.sh <scratch>` then `bash tests/scenarios/design/check.sh <scratch>` on the base (no design skill; the `/dev-skills:design` command doesn't exist). Expected: `check.sh` reports FAIL lines (no file in the template's shape, no config lines). Quote what the run did for Task 3's record.
- [ ] **Step 3: Implement.** Copy the voice fixture's shape; the scratch dir must sit outside the checkout.
- [ ] **Step 4: Run** `bash -n` on the three scripts, `python3 scripts/check_skills.py`, `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Docs.** `tests/scenarios/design/README.md`: how to run, the files it leaves, and what to look for (the phase's Done when, and what `check.sh` covers). CHANGELOG.md: a `## 0.17.0 (2026-12-09)` heading with a Tests line.
- [ ] **Step 6: Commit** `test(design): Set up scenario fixture and control run`.

### Task 2: The design file template and example

**Model:** mid-tier, because the shape is fixed in this plan.

**Files:**
- Create: `skills/design/references/design-file-template.md`, `skills/design/references/example-design-file.md`
- Modify: `CHANGELOG.md`

**Interfaces:**
- Consumes: the Data shapes above; `skills/voice/references/voice-file-template.md` and `example-voice-file.md` (pattern).
- Produces: the two reference paths, which Task 3's SKILL.md and interview.md link.

- [ ] **Step 1: Failing check.** `grep -c '^## ' skills/design/references/design-file-template.md` fails (file missing).
- [ ] **Step 2: Run** it. Expected: no such file.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills` (references only; the control is Task 1's run). Template: an opening paragraph (copy into the config's `Design file` path or `docs/design.md`; every section required, in order; `None yet.` for an empty one; it holds no project's facts and no rule of taste, and never a token value), a pointer to the example, then one fenced `markdown` block with the nine sections from Data shapes, each with a slot line in angle brackets. Example: first line `Example from one project. Copy its structure, never its content.`, then the Field notes design file filled from the scenario's answers, with `Maturity: tokens and components`, tokens `src/tokens.css` named by `--color-`, `--space-`, `--radius-`, `--font-` prefixes, and no value of any token.
- [ ] **Step 4: Run** the grep (9 or more `## `-level lines, counting the fence content), `python3 scripts/check_skills.py`, `bash tests/run.sh`.
- [ ] **Step 5: Docs.** CHANGELOG.md line for the two references.
- [ ] **Step 6: Commit** `feat(design): design file template and example`, with the writing-skills record in the body.

### Task 3: SKILL.md and the interview

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/design/SKILL.md`, `skills/design/references/interview.md`
- Modify: `CHANGELOG.md`, `README.md` (skill table row after voice's), `CREDITS.md`

**Interfaces:**
- Consumes: Task 2's references; Task 1's fixture and control quotes; shape's question format; voice's SKILL.md (steps 1, 2 and 5 as the pattern for job picking, Set up's headless rules and Which file, and report and commit).
- Produces: the skill name `design`, the job names, the report block, the wording strings above.

- [ ] **Step 1: Failing check.** Task 1's control run, quoted in the record; `test -f skills/design/SKILL.md` fails.
- [ ] **Step 2: Run** nothing new; the control is Task 1's.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. SKILL.md: opening (what the design file is, read the config's `Design file`, `Voice and tone`, `Accessibility target`, `Accessibility check`; a missing field is no stop), Hard limits section, the three steps with done-whens, every fixed string from Wording with "copied exactly". Keep it near 12,000 bytes; detail goes in interview.md. interview.md: facts to find first (as The rules list them, each written down with where it came from), the question format, four rounds — Round 1 users (confirm the voice file's audiences; for each, jobs, motives, context, abilities and assistive tech), Round 2 platforms, viewports and themes (confirm what was found; which viewports and themes must be supported), Round 3 the design system's rules for use, principles and standing decisions, Round 4 the accessibility target (recommend WCAG 2.2 AA) and open questions — and a table of where each answer goes in the template.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then the pressure run `bash tests/scenarios/design/run.sh <scratch>` and `bash tests/scenarios/design/check.sh <scratch>`. Expected: every `check.sh` line `ok:`. Then `grep -ri "riverside\|field notes\|patron" skills/design/ --exclude=example-design-file.md` finds nothing.
- [ ] **Step 5: Docs.** README.md: a row `| skills/design/ | Sets up the project's design file through an interview: its users under the voice file's audience names, platforms, viewports, themes, where the design system lives, principles and standing decisions. Explore, Critique and System arrive in later phases. |` after voice's row. CREDITS.md: two table rows (VectorLabAU/skills, VectorLab: recommended-first setup interview; lsdimi/design-superpowers, Dimitrios Arapis: announcing the system's maturity), and `The 0.17.0 skill uses:` / `- skills/design/: VectorLabAU (the setup interview: facts first, each question with its recommended answer first), lsdimi (design-superpowers: announcing the design system's maturity before design work).` CHANGELOG.md line for the skill.
- [ ] **Step 6: Commit** `feat(design): Set up`, with the record in the body.

### Task 4: setup-project finds the design facts and offers Set up; the config fields

**Model:** strongest, because it changes another skill's steps.

**Files:**
- Modify: `skills/setup-project/references/project-template.md`, `skills/setup-project/references/examples/careers-industry-wp.md`, `skills/setup-project/references/examples/design-job-board-feed.md`, `skills/setup-project/SKILL.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: `design` and its report block (Task 3).
- Produces: the three config lines; setup-project's offer and call.

- [ ] **Step 1: Failing check.** `grep -c 'Design file\|Accessibility target\|Accessibility check' skills/setup-project/references/project-template.md skills/setup-project/references/examples/*.md` prints 0 for each; `grep -c 'Skill tool with `design`' skills/setup-project/SKILL.md` prints 0.
- [ ] **Step 2: Run** them. Expected: zeros.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills` (control: a reading of steps 1, 2 and 5 as they are, which find no design facts and make no design call; record it). Template and examples: the three lines from Names, right after `Voice check`. Step 1: one bullet: `Where the design system lives (tokens, components, patterns) and how tokens are named, the platforms, the viewports from the code's breakpoints, the themes, an existing design file, a stated accessibility target, and any command that checks accessibility (an axe spec, an accessibility lint rule), for Design file, Accessibility target and Accessibility check.` Step 2: a paragraph after voice's: when `Design file` is none or missing and the repo has screens people see, ask the offer, copied exactly; on yes, call the Skill tool with `design`, saying setup-project is the caller; write each config line under its report's `For the owner:` into the draft, ask the owner each other item there as a question; when its report says `- Design file: none (not written yet)`, tell the owner, and call design again with their answers. With no offer made (or a no), the draft still carries the three lines from step 1's facts (for `Accessibility target`, a question recommending `WCAG 2.2 AA`). Step 2's Done when adds the design offer. Step 5's commit adds the design file when design's report says `written` or `updated` on its `Design file:` line, and leaves out its `Not committed:` files.
- [ ] **Step 4: Run** the greps (non-zero), `python3 scripts/check_skills.py`, `bash tests/run.sh`.
- [ ] **Step 5: Docs.** CHANGELOG.md lines for the config fields and setup-project's offer.
- [ ] **Step 6: Commit** `feat(setup-project): design facts, Set up offer and three config fields`, with the record in the body.

### Task 5: Version and the full suite

**Model:** mid-tier, because it's mechanical.

**Files:**
- Modify: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `README.md` (status line), `CHANGELOG.md`

**Interfaces:**
- Consumes: everything above.
- Produces: version 0.17.0.

- [ ] **Step 1: Failing check.** `grep -c '"version": "0.17.0"' .claude-plugin/plugin.json` prints 0.
- [ ] **Step 2: Run** it. Expected: 0.
- [ ] **Step 3: Implement.** 0.17.0 in both manifests. README status paragraph starts `Version 0.17.0 added the design skill (Set up) and the Design file, Accessibility target and Accessibility check config lines.`
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, `claude plugin validate .`.
- [ ] **Step 5: Docs.** Sweep README.md, AGENTS.md, CHANGELOG.md, CREDITS.md and the project template for anything still missing the design skill or the three lines.
- [ ] **Step 6: Commit** `release 0.17.0`.

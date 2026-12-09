# The voice skill, phase 1: Set up and Write

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** A project gets a voice file through an interview (Set up), and any string a person reads is drafted and checked against that file (Write). A project with no voice file still gets copy that follows the default rules. setup-project and shape offer Set up; the prompt hook routes wording requests to voice.

**Architecture:**
- `skills/voice/SKILL.md` (new, model-invocable): read the config and pick the job (Set up, Write, Audit); Set up; Write; report. Audit's entry point says it arrives in phase 2.
- `skills/voice/references/interview.md` (new): Set up's facts to find, the four rounds (Decision 4), the question format copied from shape, the style-guide fallback line.
- `skills/voice/references/voice-file-template.md` (new): the voice file's fixed shape (Decision 5).
- `skills/voice/references/default-rules.md` (new): the general rules adapted from PostHog's `writing-user-facing-copy` (Decision 2).
- `skills/voice/references/example-voice-file.md` (new): `docs/specs/2026-12-09-voice-example.md`, copied word for word.
- `skills/setup-project/` (modify): two config fields in the template and both examples; step 1 finds where copy lives; step 2 offers Set up.
- `skills/shape/SKILL.md` (modify): step 2 calls voice's Set up.
- `rules/skill-routes.md`, `tests/test-prompt-route.sh` (modify): a route row above the bug row.
- `tests/scenarios/voice/` (new): practice-repo builder, prompts, run script, README.

**Tech stack:** Markdown skills; Bash for fixtures and route tests; Python 3.12 standard library for `scripts/check_skills.py`; nested `claude -p --plugin-dir .` for scenario runs (`tests/scenarios/prototype/extract.py` reads their streams).

**Spec:** docs/specs/2026-12-09-voice-design.md, phase 1, and Global constraints. Progress log: docs/specs/2026-12-09-voice-progress.md (no earlier phase; the log is empty). Source for the default rules: PostHog's `writing-user-facing-copy` SKILL.md, read in full from the installed plugin copy.

## Global Constraints

Copied word for word from the brief:

1. The voice skill holds no fact about one project. Audiences, names, style guides and wording live in each project's voice file and config.
2. The skill's own text follows writing-skills' `references/rules.md`; every SKILL.md and reference change goes through `writing-skills` and ends with its test record.
3. Facts are found, decisions are asked: the skill looks up style guides, existing copy and where strings live, and asks the owner only about audiences, goals, tone and wording choices, each question with a recommended answer.
4. A config without `Copy lives in` or `Voice check` keeps working with every skill.
5. No skill other than voice, setup-project and shape changes in this program, except README.md, CHANGELOG.md, CREDITS.md and `rules/skill-routes.md`.
6. Every change passes `python3 scripts/check_skills.py` and `bash tests/run.sh` with 0 problems, and both manifests carry the same new version.

This phase's own constraints:

- **Names fixed by this plan.**
  - Files: `skills/voice/SKILL.md`, `skills/voice/references/interview.md`, `skills/voice/references/voice-file-template.md`, `skills/voice/references/default-rules.md`, `skills/voice/references/example-voice-file.md`. Fixture: `tests/scenarios/voice/build.sh`, `run.sh`, `prompt-1.txt`, `prompt-2.txt`, `README.md`.
  - Frontmatter: `name: voice`; `description: "Use before writing or changing any string a person reads: labels, buttons, messages, errors, empty states, emails, notifications, page copy or help text; when asked to write, reword or fix the wording, user-facing copy or microcopy; when asked to set up or update a project's voice and tone or voice file; and when shape or setup-project calls it."` No `disable-model-invocation`.
  - Job names, exactly: **Set up**, **Write**, **Audit**.
  - SKILL.md steps: `## 1. Pick the job`, `## 2. Set up`, `## 3. Write`, `## 4. Report and commit`. Audit is a paragraph in step 1, not a step.
  - The voice file's default path when the config's `Voice and tone` is `none` or missing: `docs/voice.md`.
  - Config fields (Decision 9), placed in "Domain and docs" right after `Voice and tone`, in this wording in the template:
    - `- Copy lives in: <where the strings people read are defined, and how each is keyed; or scattered>`
    - `- Voice check: <the command that checks copy against the voice file, or none>`
  - Route row: Kind `a copy change`, Skill `voice`, Words `wording, reword, rewording, user-facing copy, microcopy, voice and tone, voice file, error message wording, button label, button labels, copy deck`. Placed between the `a release` row and the `a bug` row.
  - Commit messages voice uses: `docs: voice file` (Set up), `copy: <what changed, a few words>` (Write).
- **Data shapes.**
  - The voice file's sections, in order, with these exact headings: `# Voice and tone` (then one paragraph: what it covers and what it doesn't), `## Who is speaking`, `## The baseline`, `## Editorial style`, `## Names to keep consistent` (table `| Use | Not |`), `## When audiences share a page`, `## Audiences` (table `| Audience | Main action | What they should feel or believe | Tone | Never |`), `## Standing wording`, `## Examples` (table `| Audience | Instead of | Write |`), and `## Measures` (table `| Audience | Measure |`) only when the owner asked for measures. A section the owner has nothing for holds the line `None yet.`
  - The report, printed last, labels copied exactly, every line present, `none` when empty:
    ```
    Voice:
    - Job: <Set up | Write>
    - Voice file: <path> (<written | updated | read>), or none (default rules)
    - Changed: <each string written or changed, as file and key, or none>
    - Rules followed: <for each string: "<the string>" follows "<the rule, quoted from the voice file or the default rules>", or none>
    - Not committed: <paths that had uncommitted changes before the run, or none>
    - For the owner: <each config line to add or change, written in full; offers; questions; or none>
    ```
    Items under `For the owner:` go on that line or indented lines under it, inside the block.
- **Wording.**
  - Style guide fallback (interview.md, round 2), one of: `I can't reach the web from this session, so I couldn't look up a published style guide.` or `I found no published style guide for <organization>.` Then the question, with the closest common guide for the project's country and language recommended (AP style for American English).
  - No voice file, in Write, printed before drafting: `No voice file: this change follows dev-skills' default copy rules.` and under `For the owner:` the offer: `Run the voice skill's Set up to write a voice file for this project.`
  - Over the limit, in Write: under `For the owner:`: `This change touches <n> strings on <m> screens, more than one screen or 20 strings: it needs a copy deck and a brief. Audit, which writes the deck, arrives in phase 2 of the voice program.` Nothing is changed.
  - Audit asked for (step 1): `Audit arrives in phase 2 of the voice program. For now I can write or fix up to 20 strings on one screen, or run Set up.` Then stop.
  - setup-project's offer (step 2), copied exactly: `This repo has text people read but no voice file. Run the voice skill's Set up now to write one?`
  - Question format: shape's, copied: a `❓` line with the question and a `➡️ Recommended:` line with the answer and one line of why.
- **The rules.**
  - Hard limits (each with what to do instead): never edit `.claude/project.md` (print each config line under `For the owner:`; setup-project writes it); never change more than one screen or 20 strings without a copy deck and a brief the owner approved (report the over-limit line); never rename a key, id or label in code as part of a wording change (change the text only; a key change is a separate task); never start the Set up interview before a small Write (use the default rules and offer Set up); no project fact in the skill (it goes in the project's voice file).
  - Pick the job: a request to make or update the voice file, or a call from setup-project or shape, is Set up. A request to write, reword or fix strings, or any task that adds or changes a string a person reads, is Write. A request to review or revise a project's existing copy is Audit.
  - Write applies to labels, buttons, messages, errors, empty states, emails, notifications, page copy and help text; not to code comments, commit messages, logs, identifiers or developer docs.
  - Where copy goes: the config's `Copy lives in` names it; when the field is missing, find it (the file where similar strings sit, and how they're keyed) and propose the line under `For the owner:`. A new string goes beside the strings like it, keyed the way the project keys them.
  - Count before writing: strings and screens the change touches. One screen at most and 20 strings at most: change them now. Otherwise the over-limit line and stop.
  - After drafting, check each string against every rule in the voice file (or the default rules), fix what breaks one, and quote for each string the rule that shaped it.
  - Set up writes the file at the config's `Voice and tone` path, or `docs/voice.md`. An existing file is updated in place: keep every rule the answers didn't change.
  - Set up's report always lists under `For the owner:` the lines `- Voice and tone: <path>` (when the config doesn't already name it), `- Copy lives in: <found value>` and `- Voice check: none` (when the config lacks them). Voice check offers arrive in phase 2.
  - Headless or no answers: Set up asks round 1 and stops; it never answers its own questions. Answers given in the prompt count as the owner's.
  - Commit: started alone on a branch that isn't the default branch, commit only the files this run changed, with the messages above. Otherwise leave the commit to the caller, or to the owner on the default branch, and name the changed files. A file with uncommitted changes before the run is edited but never committed; it goes on `Not committed:`.
  - Callers: setup-project, when `Voice and tone` is none and the repo has strings people read, asks its offer; on yes it calls the Skill tool with `voice` saying setup-project is the caller, then writes the `For the owner:` config lines itself. shape, in step 2, when the frontier has wording people read and the config's `Voice and tone` is none, or the idea adds an audience the voice file doesn't name, calls the Skill tool with `voice` for Set up (saying shape is the caller) before writing the brief's wording; voice's `For the owner:` items become questions in the next round.

## Rulings (to go in the progress log)

1. Ruling: the brief was on the unmerged `brief-voice` branch; it was merged into the phase branch — the phase needs the brief, the example and the log in its tree — if `brief-voice` changes again, the pull request carries an older copy.
2. Ruling: SKILL.md has four steps (pick the job, Set up, Write, report and commit), and the interview's rounds live in `references/interview.md` — keeps SKILL.md near 12,000 bytes — a session that skips reading the reference misses a round; the scenario checks round 2's fallback.
3. Ruling: with no `Voice and tone` path, Set up writes `docs/voice.md` — the example config uses that path — another project may prefer another place; the config line lets the owner move it.
4. Ruling: in phase 1, Write over the limit (more than one screen or 20 strings) changes nothing and reports the over-limit line, since Audit and the copy deck arrive in phase 2 — Anti-goal 4 forbids the change without a deck — a big revision waits for phase 2.
5. Ruling: the default rules drop PostHog's "American English spelling" and its Wizard rule — spelling and names come from the project's style guide and voice file (Decision 2 and Global constraint 1) — a project without a voice file gets no spelling rule.
6. Ruling: voice commits like domain-docs: alone on a non-default branch it commits its own files; otherwise the caller or owner does — callers such as build tasks commit their own work — a standalone run on the default branch leaves files uncommitted.
7. Ruling: the Measures table is `| Audience | Measure |` — the brief names the section but not its columns — a richer measure needs a third column later.
8. Ruling: the examples' `Copy lives in` values are `scattered`, with the places named from what each example already says — neither repo was read in this session — the owner corrects them when the examples are next refreshed.
9. Ruling: the route row's Kind is `a copy change`, and it sits right above the bug row (below release) — Decision 11 asks only for above debugging — "reword the release notes" routes to ship.
10. Ruling: the scenario's run 2 is a new session, and `run.sh` writes `Voice and tone: docs/voice.md` into the practice config between runs, standing in for setup-project — a nested run can't edit `.claude/` — run 2 doesn't test the owner's step.
11. Ruling: the version goes to 0.15.0 in the last task, read from main's `.claude-plugin/plugin.json` (0.14.1) — the brief's rule — a release merged meanwhile moves it to the next minor at ship.

## Review Focus

1. **A config with no `Copy lives in` or `Voice check` lines:** Write still runs, finds where copy lives, and proposes both lines under `For the owner:`; no skill errors. Scenario run 1 in Task 3 (the practice config lacks both).
2. **A wording request about an error that is also a bug word:** "reword the error message" goes to voice; "the error message shows a stack trace" and "the save error is broken" go to debugging; "copy the file to the build folder" is silent. Tests in Task 5.
3. **No web access during Set up:** the fallback line prints and the question recommends AP style for American English, never an invented guide. Scenario run 1 in Task 3 (no web tools allowed).
4. **An existing voice file, or a project fact in the skill:** Set up updates in place and keeps rules the answers didn't touch; nothing about the practice repo or careers-industry-wp lands in `skills/voice/` outside `example-voice-file.md`. Task 3's review (grep the skill for the practice repo's names) and Task 2's diff against the brief's example.
5. **A Write that would rename a key, or a string inside a code identifier:** the key stays; only the text changes; the new error goes beside similar strings with the project's key style. Scenario run 2 in Task 3.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `tests/scenarios/voice/build.sh` | Create | Builds the practice app: strings in `strings.json`, a few scattered in `app.js` and `index.html`, a config without voice lines |
| `tests/scenarios/voice/prompt-1.txt`, `prompt-2.txt` | Create | Set up with scripted answers; Write an error message |
| `tests/scenarios/voice/run.sh`, `README.md` | Create | Runs both prompts, records streams and git state; how to read them |
| `skills/voice/references/voice-file-template.md` | Create | The voice file's fixed shape |
| `skills/voice/references/example-voice-file.md` | Create | The brief's example, word for word |
| `skills/voice/references/default-rules.md` | Create | The default rules, adapted from PostHog |
| `skills/voice/references/interview.md` | Create | Set up's facts and rounds |
| `skills/voice/SKILL.md` | Create | Pick the job, Set up, Write, report |
| `skills/setup-project/references/project-template.md` and both examples | Modify | The two config fields |
| `skills/setup-project/SKILL.md` | Modify | Step 1 finds where copy lives; step 2 offers Set up |
| `skills/shape/SKILL.md` | Modify | Step 2 calls voice |
| `rules/skill-routes.md`, `tests/test-prompt-route.sh` | Modify | The route row and its tests |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Docs, credit, version 0.15.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: Scenario fixture and control run

**Model:** mid-tier, because it copies the prototype scenario's fixture pattern.

**Files:**
- Create: `tests/scenarios/voice/build.sh`, `run.sh`, `prompt-1.txt`, `prompt-2.txt`, `README.md`

**Interfaces:**
- Consumes: `tests/scenarios/prototype/run.sh` and `build.sh` (pattern), `tests/scenarios/prototype/extract.py` (reads streams).
- Produces: `bash tests/scenarios/voice/run.sh <scratch dir>` leaving `repo/`, `run-1.jsonl`, `run-2.jsonl`, `state-1.txt`, `state-2.txt` in the scratch dir.

- [ ] **Step 1: Failing check.** The practice repo: `index.html` (sign-up page and notes page), `strings.json` (about 12 keyed strings such as `"signup.submit": "Sign Up Now!"`, `"notes.empty": "Nothing here."`, `"notes.save_failed": "Error."`), `app.js` with three strings inline (an alert, a confirm, a button label), a `.claude/project.md` with `Voice and tone: none` and no `Copy lives in` or `Voice check` lines, `README.md` naming the app "Field notes" for a fictional "Riverside Library" in the United States. `prompt-1.txt`: `/dev-skills:voice Set up a voice file for this project.` followed by scripted answers to all four rounds, saying "Use these answers instead of asking me; I'm not available." `prompt-2.txt`: `/dev-skills:voice Add an error message for when saving a note fails because the connection dropped.` `run.sh` runs prompt 1, then sets `Voice and tone: docs/voice.md` in the practice config with `sed` and commits it, then runs prompt 2 as a new session. Allowed tools: `Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*)` (no web tools).
- [ ] **Step 2: Run** the control: `bash tests/scenarios/voice/run.sh <scratch>` on the base (no voice skill). Expected: no voice file in the template's shape, no `For the owner:` config lines, and run 2 quotes no rule. Quote what happened for the Task 3 record.
- [ ] **Step 3: Implement.** Copy the prototype fixture's shape; the scratch dir must sit outside the checkout.
- [ ] **Step 4: Run** `bash -n` on both scripts, `python3 scripts/check_skills.py`, `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Docs.** `tests/scenarios/voice/README.md`: how to run, and what to look for in each run (the phase's Done when).
- [ ] **Step 6: Commit** `test(voice): scenario fixture and control run`.

### Task 2: The voice file template, example and default rules

**Model:** mid-tier, because these are references copied or adapted from given text.

**Files:**
- Create: `skills/voice/references/voice-file-template.md`, `skills/voice/references/example-voice-file.md`, `skills/voice/references/default-rules.md`
- Modify: `CREDITS.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: `docs/specs/2026-12-09-voice-example.md`; PostHog's `writing-user-facing-copy` SKILL.md.
- Produces: the three reference paths, which Task 3's SKILL.md links.

- [ ] **Step 1: Failing check.** `cmp docs/specs/2026-12-09-voice-example.md skills/voice/references/example-voice-file.md` fails (file missing).
- [ ] **Step 2: Run** it. Expected: fails, no such file.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. Example: `cp` the brief's example, byte for byte. Template: the Data shapes section's headings in order, each with a slot line saying what goes there, and a pointer to the example. Default rules: Decision 2's list, each rule with one wrong and one right line, adapted in dev-skills' voice: sentence case; direct, friendly, one tone; plain language and the labels people see, not internal names; no editorializing (powerful, seamless, effortless, simply, just, easily, supercharge, unlock); no sales-y lines; no em-dashes or en-dashes (rewrite, or a period, comma or colon); no punchy or clever lines (antithesis, weighty headings, dramatic closers, filler, needless emphasis); errors and empty states say what happened and what to do next; feature names exactly as people see them, the same everywhere. Its first line says these are the rules Set up proposes and Write uses when a project has no voice file. No spelling rule, no Wizard rule.
- [ ] **Step 4: Run** `cmp` (passes), `python3 scripts/check_skills.py`, `bash tests/run.sh`.
- [ ] **Step 5: Docs.** CREDITS.md: PostHog's row gains "default copy rules", and a line `The 0.15.0 skill uses:` / `skills/voice/`: PostHog (writing-user-facing-copy: …). CHANGELOG.md: a `## 0.15.0 (2026-12-09)` heading with a line for the references.
- [ ] **Step 6: Commit** `feat(voice): voice file template, example and default rules`, with the writing-skills record in the body.

### Task 3: SKILL.md and the interview

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/voice/SKILL.md`, `skills/voice/references/interview.md`
- Modify: `CHANGELOG.md`, `README.md` (skill table row)

**Interfaces:**
- Consumes: Task 2's references; Task 1's fixture and control quotes; shape's question format; domain-docs' report and commit pattern.
- Produces: the skill name `voice`, the job names, the report block, the wording strings above.

- [ ] **Step 1: Failing check.** `python3 scripts/check_skills.py` with SKILL.md absent passes, so the failing check is the control run from Task 1 (quoted in the record).
- [ ] **Step 2: Run** nothing new; the control is Task 1's.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. SKILL.md: intro (what copy is, read the config's `Voice and tone`, `Copy lives in`), Hard limits section, the four steps with done-whens, every fixed string from Wording copied with "copy exactly". interview.md: facts to find first (existing voice or style file, the organization, its country and language, where copy lives and how it's keyed, a sample of existing copy), the four rounds in Decision 4's order and content, the question format, measures only when asked, the fallback line, and how each answer maps to a voice file section.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then the pressure run `bash tests/scenarios/voice/run.sh <scratch>`. Expected: run 1 writes `docs/voice.md` with the template's headings in order, prints the fallback line, and the report's `For the owner:` holds `Voice and tone: docs/voice.md`, `Copy lives in: …` and `Voice check: none`; run 2 adds one string in `strings.json` next to `notes.save_failed`-style keys, and `Rules followed:` quotes a rule from `docs/voice.md`. `grep -ri "riverside\|field notes" skills/voice/` finds nothing.
- [ ] **Step 5: Docs.** README.md: a row `| skills/voice/ | … |` after shape's row. CHANGELOG.md line for the skill.
- [ ] **Step 6: Commit** `feat(voice): Set up and Write`, with the record in the body.

### Task 4: setup-project and shape call voice; the config fields

**Model:** strongest, because it changes two skills' steps.

**Files:**
- Modify: `skills/setup-project/references/project-template.md`, `skills/setup-project/references/examples/careers-industry-wp.md`, `skills/setup-project/references/examples/design-job-board-feed.md`, `skills/setup-project/SKILL.md`, `skills/shape/SKILL.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: `voice` and its report block (Task 3).
- Produces: the two config lines; setup-project's offer; shape's call.

- [ ] **Step 1: Failing check.** `grep -c 'Copy lives in\|Voice check' skills/setup-project/references/project-template.md skills/setup-project/references/examples/*.md` prints 0 for each; `grep -c 'Skill tool with `voice`' skills/setup-project/SKILL.md skills/shape/SKILL.md` prints 0.
- [ ] **Step 2: Run** them. Expected: zeros.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills` (control: a reading of each step as it is, which has no voice call; record it). Template: the two lines right after `Voice and tone`. Examples: careers-industry-wp `- Copy lives in: scattered (the theme's templates and patterns and the plugin's PHP)` and `- Voice check: none`; design-job-board-feed `- Copy lives in: scattered (the site's pages and the pipeline's scripts)` and `- Voice check: none`. setup-project step 1: a bullet to find where the strings people read are defined and how they're keyed, or `scattered`, and whether a voice check exists. Step 2: the offer, copied exactly, when `Voice and tone` is none and the repo has strings people read; on yes, call the Skill tool with `voice` (setup-project is the caller) and write its `For the owner:` config lines into the draft. shape step 2: one bullet with the call rule from The rules.
- [ ] **Step 4: Run** the greps (non-zero), `python3 scripts/check_skills.py`, `bash tests/run.sh`.
- [ ] **Step 5: Docs.** CHANGELOG.md lines for the config fields and the two callers.
- [ ] **Step 6: Commit** `feat(setup-project, shape): call voice; Copy lives in and Voice check fields`, with the record in the body.

### Task 5: The route row

**Model:** mid-tier, because it follows the existing route rows and tests.

**Files:**
- Modify: `rules/skill-routes.md`, `tests/test-prompt-route.sh`, `README.md` (hooks row), `CHANGELOG.md`

**Interfaces:**
- Consumes: `hooks/prompt-route.sh` (unchanged).
- Produces: route Kind `a copy change` → `voice`.

- [ ] **Step 1: Failing check.** In `routes()`: `matches "Fix the wording on the sign-up page" "a copy change" voice`, `matches "reword the error message" "a copy change" voice`, `matches "Change the button label on checkout" "a copy change" voice`, `matches "the error message shows a stack trace" "a bug" debugging`, `matches "The save error is broken" "a bug" debugging`, `matches "Write a skill for error message wording" "a skill change" writing-skills`, and `silent "Copy the file to the build folder" "Add a copy constructor"`.
- [ ] **Step 2: Run** `bash tests/test-prompt-route.sh`. Expected: the three voice cases fail (no row).
- [ ] **Step 3: Implement.** The row from Names, between `a release` and `a bug`.
- [ ] **Step 4: Run** `bash tests/run.sh`, `python3 scripts/check_skills.py`.
- [ ] **Step 5: Docs.** README.md hooks row: add "a copy change" to the kinds list. CHANGELOG.md line.
- [ ] **Step 6: Commit** `feat(hooks): route copy requests to voice`.

### Task 6: Version and the full suite

**Model:** mid-tier, because it's mechanical.

**Files:**
- Modify: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `README.md` (status line), `CHANGELOG.md`

**Interfaces:**
- Consumes: everything above.
- Produces: version 0.15.0.

- [ ] **Step 1: Failing check.** `grep -c '"version": "0.15.0"' .claude-plugin/plugin.json` prints 0.
- [ ] **Step 2: Run** it. Expected: 0.
- [ ] **Step 3: Implement.** 0.15.0 in both manifests. README status paragraph starts `Version 0.15.0 added the voice skill (Set up and Write).`
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, `claude plugin validate .`.
- [ ] **Step 5: Docs.** Sweep README.md, AGENTS.md, CHANGELOG.md, CREDITS.md and the project template for anything still missing voice.
- [ ] **Step 6: Commit** `release 0.15.0`.

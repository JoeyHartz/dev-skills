# Consolidation phase 12: Retire and release

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** The owner can read in README.md which of the 31 source plugins dev-skills replaces (each can be turned off), which 11 plugins stay installed beside it, and how dev-skills works in the Claude app; a script shows no two dev-skills descriptions, and no dev-skills description and a kept-separate plugin, share a trigger phrase; and the release ships as a minor version.

**Architecture:**
- `scripts/trigger_overlap.py` (new): reads every `skills/*/SKILL.md` description and `scripts/kept-separate-triggers.txt`, prints each shared trigger phrase, exits 1 when it finds any. `tests/test-trigger-overlap.sh` runs it on fixtures and on the repo itself, so CI (`bash tests/run.sh`) keeps it true.
- `skills/design/SKILL.md` description: one clause changes so design and prototype stop sharing "screen should look" (the one overlap a first probe found).
- `evals/loads-debugging-incident/` (new trigger-eval case), then a full trigger-eval run, recorded in `evals/README.md`.
- README.md: new `## Replaces` and `## In the Claude app` sections; the prose sweep of README.md, AGENTS.md, CHANGELOG.md, CREDITS.md and `skills/setup-project/references/project-template.md`.

**Tech stack:** Python 3.12 standard library for the script; Bash for its test (`tests/lib.sh`); Markdown; `claude plugin eval` for trigger evals.

**Test seams:** `tests/test-trigger-overlap.sh` running the script against fixture skill folders (via an argument naming the repo root) and against this repo; `python3 scripts/check_skills.py`; `bash tests/run.sh`; `claude plugin validate .`; the trigger evals.

**Safe because:** the only shipped behaviour change is one description clause in design, measured by the full trigger-eval suite; everything else is a read-only script, a test, an eval case and docs. Callers searched up to: description wording is read only by Claude Code's skill matching and by `check_skills.py` (form and length) (checked: `grep -rn "description" scripts/check_skills.py hooks/`).

**Spec:** docs/specs/2026-12-12-consolidation-design.md, phase 12, and Global constraints. Progress log: docs/specs/2026-12-12-consolidation-progress.md (read phase 11's "For the next phase"). Source map: docs/specs/2026-12-12-consolidation-source-map.md: phase 12 has 0 rows ("README Replaces table, sweep, trigger-overlap script"); its Sources read, Summary, Trigger check and App-mode gaps sections feed this phase.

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

- **Names fixed by this plan.** `scripts/trigger_overlap.py`, `scripts/kept-separate-triggers.txt`, `tests/test-trigger-overlap.sh`, `evals/loads-debugging-incident/`. README headings `## Replaces` and `## In the Claude app`.
- **trigger_overlap.py.** Usage `python3 scripts/trigger_overlap.py [repo root]` (default: the folder above the script). Standard library only, no network.
  - A model-invoked skill is one whose frontmatter lacks `disable-model-invocation: true`. Skill pairs are compared only between model-invoked skills, since an owner-started skill never loads on its own; every skill's description is checked against the kept-separate phrases, since the slash menu shows them all.
  - Trigger phrases of a description: lowercase it, split it into clauses at `;`, `:`, `,`, `.`, `(`, `)` and the words `and` and `or`, drop the stop words (a fixed list in the script: articles, prepositions, pronouns, `when`, `asked`, `use`, `before`, `after`, `even`, `any`, `each`, `only`, `not`, `no`), and take every run of three consecutive remaining words inside one clause. Two skills overlap when they share a phrase.
  - `kept-separate-triggers.txt`: one line per kept-separate plugin, `<plugin>: <phrase>; <phrase>; ...`, `#` lines are comments. A description hits a phrase when it contains it as whole words, case-insensitive. The phrases come from the source map's "Trigger check against the kept-separate plugins" table (its "Its triggers near ours" and "How we stay clear" columns), all 11 plugins.
  - Output, one line per finding, sorted: `OVERLAP <skill-a> <skill-b>: "<phrase>"` (skill names in alphabetical order) and `KEPT-SEPARATE <skill> <plugin>: "<phrase>"`; then the last line `Trigger overlap: none` (exit 0) or `Trigger overlap: <n> found` (exit 1). A missing `skills/` folder or phrase file prints `usage: trigger_overlap.py [repo root]` and the problem to stderr and exits 64.
- **design description.** The clause "when asked how a screen should look or behave in a state (empty, error, loading, invalid input)" becomes "when asked how a screen should behave in a state (empty, error, loading, invalid input)". Nothing else in any description changes unless the script finds another overlap; then the fix goes to whichever description holds the phrase less centrally, with a Ruling.
- **README `## Replaces`.** A sentence, then a table `| Plugin | What dev-skills took | Where it lives now | Turn off? |`, one row per source in the brief's Sources table order (31 rows), the last column `Yes` for every row whose source's parts the map covers (absorbed, already covered or skipped with a reason). Then a short paragraph naming the 11 kept-separate plugins, that they stay on, and that no dev-skills description competes with them (`scripts/trigger_overlap.py` checks it). megapowers' row points its doctor at `/dev-skills:setup-project check`.
- **README `## In the Claude app`.** What works fully (architecture, design, review, prose, debugging, security-audit as reasoning), what writes downloads (shape's brief, plan's plan, setup-project's config), what can only hand over a command or a kickoff (build, ship, verify's checks), and that the house rules reach the app through the line under each skill's title. From the map's App-mode gaps table; no new claim.
- **Version.** Minor: 0.34.0 (no skill renamed or removed), bumped by ship.

## Rulings (to go in the progress log)

1. Ruling: the kept-separate plugins' descriptions aren't installed in this container, so `kept-separate-triggers.txt` is built from the source map's trigger-check table, which phase 1 wrote from their descriptions — the map is the owner-approved record of those triggers — a trigger a kept-separate plugin added since 2026-12-12 goes unchecked; the owner can add it to the file.
2. Ruling: a shared trigger phrase is three consecutive content words in one clause — two-word runs flag "pull request" between five skills whose verbs differ (open, review, describe, retro), which is a shared object, not a shared trigger — a two-word shared trigger with the same verb goes unflagged; the trigger evals' `not-<skill>` graders are the behavioural check.
3. Ruling: the overlap script runs in `bash tests/run.sh` through its test file, not in check_skills.py — the Stack notes give every script a test file, and run.sh already runs in CI — none.
4. Ruling: build SKILL.md is not trimmed here — phase 11's note asks phase 12 not to add to it, and this phase adds nothing; a trim is a step change that needs scenario runs (Global constraint 11) — retro can trim later.
5. Ruling: the four leftovers carried from phases 4 to 11 (build-flow's ledger folder name, merge-conflicts.md's abort caveat, validator.md's opening line, design/check-2.sh's `Root cause:` line) stay parked — each is a skill-step or scenario change outside this phase's README, sweep and overlap scope — they stay open for the owner or a retro.
6. Ruling: the four sources read newer than installed (ui-ux-behaves, reverse-engineering, unslop, anti-ai-writing) are compared by part list at the commit whose plugin manifest carries the installed version, found in each repo's history — no tag exists for those versions — when no commit carries the installed version, the README row says the newer copy was read.
7. Ruling: the build runs in this session as a small plan, with one subagent compiling the Replaces table's facts from the source map — the tasks are a read-only script, one description clause, an eval case and docs — step 3's whole-branch review is the only fresh review.

## Review Focus

1. **A description with a phrase in quotes or with `"` frontmatter quoting:** the script reads the value the same way check_skills.py does (surrounding quotes stripped). Tests in Task 1.
2. **A kept-separate phrase that is part of a longer word** ("ste" inside "steps", "board" inside "keyboard", "vote" inside "devote"): whole-word matching, so no false hit. Tests in Task 1.
3. **An owner-started skill sharing a phrase with a model-invoked one:** not an OVERLAP, but still checked for kept-separate phrases. Tests in Task 1.
4. **The design description change:** `loads-design-states` and `loads-prototype` still load their skill 3 of 3 in the eval run. Task 2.
5. **README claims:** every "Turn off? Yes" is backed by the map's rows for that source; nothing in `## In the Claude app` goes beyond the map's App-mode gaps table. Task 3.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| scripts/trigger_overlap.py | Create | list shared trigger phrases |
| scripts/kept-separate-triggers.txt | Create | the 11 kept-separate plugins' trigger phrases |
| tests/test-trigger-overlap.sh | Create | fixtures plus the repo itself |
| skills/design/SKILL.md | Modify | one description clause |
| evals/loads-debugging-incident/ | Create | live-incident trigger case |
| evals/README.md | Modify | baseline for this run |
| README.md | Modify | Replaces, In the Claude app, sweep |
| AGENTS.md, CHANGELOG.md, CREDITS.md, skills/setup-project/references/project-template.md, .claude/project.md | Modify | sweep; CHANGELOG line; Checks row names the overlap script |

## Parallel groups

None: tasks run in order.

---

### Task 1: Trigger-overlap script

**Model:** strongest, because the phrase rule decides what counts as an overlap.

**Files:**
- Create: `scripts/trigger_overlap.py`, `scripts/kept-separate-triggers.txt`
- Test: `tests/test-trigger-overlap.sh`

**Interfaces:**
- Produces: `python3 scripts/trigger_overlap.py [repo root]` with the output and exit codes in Global Constraints.

- [ ] **Step 1: Failing check.** `tests/test-trigger-overlap.sh` builds fixture repos under `$T_TMP` with a `skills/<name>/SKILL.md` per skill and a `scripts/kept-separate-triggers.txt`, and checks: two model-invoked skills sharing "screen should look" print `OVERLAP a b: "screen should look"` and exit 1; the same phrase with one skill owner-started prints nothing for the pair; a description containing "steps" and "keyboard" with phrases `ste` and `board` prints nothing; "a handoff note" with `active-memory: handoff` prints `KEPT-SEPARATE a active-memory: "handoff"`; a clean fixture prints `Trigger overlap: none` and exits 0; a missing phrase file exits 64; and the real repo exits 0 with `Trigger overlap: none`.
- [ ] **Step 2: Run** `bash tests/run.sh trigger-overlap`. Expected: fails, the script doesn't exist.
- [ ] **Step 3: Implement.** Read frontmatter as `check_skills.py` does (copy its parse, don't import it). Write the phrase file from the map's trigger-check table.
- [ ] **Step 4: Run** `bash tests/run.sh trigger-overlap` and `python3 scripts/trigger_overlap.py`. Expected: the fixtures pass; the repo prints `OVERLAP design prototype: "screen should look"` until Task 2 (the repo case is expected to fail until then; Task 2 makes it pass).
- [ ] **Step 5: Docs.** `.claude/project.md` Checks: the Unit row's Proves adds "no two descriptions share a trigger phrase". README "What is here" gains `scripts/trigger_overlap.py`.
- [ ] **Step 6: Commit** `test(triggers): trigger-overlap script and test`.

### Task 2: Fix the overlap and run the trigger evals

**Model:** mid-tier, because the wording is fixed by this plan.

**Files:**
- Modify: `skills/design/SKILL.md`, `evals/README.md`
- Create: `evals/loads-debugging-incident/` (prompt.md, case.yaml, scaffold.sh, graders/loads-debugging.md) copied from `evals/loads-debugging/`

- [ ] **Step 1: Failing check.** `python3 scripts/trigger_overlap.py` prints the design/prototype overlap (Task 1's run).
- [ ] **Step 2: Implement.** The design clause per Global Constraints. The new case's prompt: "The order export is empty for every customer since this morning's release. What do we do?"
- [ ] **Step 3: Run** `python3 scripts/trigger_overlap.py`, `python3 scripts/check_skills.py`, `bash tests/run.sh`. Expected: `Trigger overlap: none`, 0 problems, 0 failures.
- [ ] **Step 4: Trigger evals.** On a `git archive` copy outside `.git/`: `claude plugin eval . --scaffold --ablation none --trust-plugin --no-publish -j 8`. Expected: every case 3 of 3; a miss is re-run once alone before it counts, as earlier baselines did. Record the result in `evals/README.md`'s Baseline list.
- [ ] **Step 5: Docs.** CHANGELOG line.
- [ ] **Step 6: Commit** `fix(design): leave "how a screen should look" to prototype`.

### Task 3: README Replaces, In the Claude app, and the prose sweep

**Model:** mid-tier, docs.

**Files:**
- Modify: `README.md`, `AGENTS.md`, `CHANGELOG.md`, `CREDITS.md`, `skills/setup-project/references/project-template.md`

- [ ] **Step 1: Failing check.** `grep -c "^## Replaces" README.md` prints 0; README's Status section stops at 0.23.0 and Credits says "ten projects".
- [ ] **Step 2: Facts.** For each of the 31 sources, from the map's rows: what dev-skills took (one phrase), where it lives now (skills), and whether every part has a verdict. For the four newer-read sources, find the commit with the installed version (Ruling 6) and compare part lists with `tests/scenarios/consolidation/map_inventory.py list`.
- [ ] **Step 3: Write** the two sections per Global Constraints, and sweep the five files: Status brought up to the current version in one short paragraph (the consolidation, 0.24.0 to 0.34.0, in a sentence or two; the older history stays), Credits' project count matched to CREDITS.md, anything that names a skill count or a skill that no longer matches. Progress-log formats (`IN PROGRESS`, `### Resume`) are untouched.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`. Expected: 0 problems, 0 failures. Count README's Replaces rows: 31.
- [ ] **Step 5: Docs.** This task is docs; CHANGELOG line.
- [ ] **Step 6: Commit** `docs(readme): what dev-skills replaces, the Claude app, and the prose sweep`.

# dev-skills, the rest of the set, phase 10: writing-skills

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** Anyone growing the set (a person, a build subagent, a retro) gets the rules for writing and testing a skill from one skill instead of the design doc: the description says when to use it; the form of the guidance matches the failure it fixes; every change that alters what a session does is tested against a no-guidance control run first, then a pressure run; size caps and the hygiene check hold; sources are credited. AGENTS.md's "Writing a skill" section becomes a pointer, and every existing skill passes the new rules.

**Architecture:**
- `skills/writing-skills/SKILL.md` (new, model-invocable): decide skill vs reference; run the control first; classify the failure and pick the form; write; check; pressure-test; record and credit.
- `skills/writing-skills/references/rules.md` (new): the full rules list a skill is checked against, each rule tagged `[check]` when a script enforces it. Step 5 of the skill and Task 6 of this plan use it.
- `skills/writing-skills/references/testing.md` (new): control runs, pressure runs, wording micro-tests, how to read and record the runs.
- `skills/writing-skills/references/discipline.md` (new): for discipline failures only: closing loopholes, the rationalization table, red flags.
- `scripts/check_skills.py` and `tests/test-check-skills.sh` (modify): two mechanical rules move from prose to the check: every numbered step section of a SKILL.md has a `Done when`, and a model-invocable skill's description starts with `Use `; a hand-started one is at most 200 characters.
- `AGENTS.md` (modify): "Writing a skill" becomes a pointer. `rules/skill-routes.md` and `tests/test-prompt-route.sh` (modify): a route row for skill writing.
- `tests/scenarios/writing-skills/` (new): the scenario fixture, committed per the config's Stack notes.

**Tech stack:** Markdown skills; Bash for the fixture and tests; Python 3.12 standard library for `scripts/check_skills.py` and the fixture's extract step (it reuses `tests/scenarios/prototype/extract.py`); stub `claude` and `gh` in `tests/stubs/`.

**Spec:** docs/specs/2026-12-08-dev-skills-rest-design.md, phase 10, and Global constraints. Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md (read phase 9's "For the next phase"). Sources, read in full and cloned to the session's scratch folder `src/`: superpowers `skills/writing-skills/` (SKILL.md, references/bulletproofing.md, discovery.md, testing-skills-with-subagents.md) and `tests/writing-skills/test-render-graphs.sh`; mattpocock `skills/productivity/writing-for-agents/` (SKILL.md, SKILL-MECHANICS.md); PostHog `.agents/skills/writing-skills/SKILL.md` and the handbook page it points to, `docs/published/handbook/engineering/ai/writing-skills.md`. Re-clone with `git clone --depth 1` if the scratch folder is gone (PostHog: sparse checkout of `.agents` and `docs/published/handbook/engineering/ai`).

## Global Constraints

Copied word for word from the brief:

1. Skills stay language-neutral: no language, framework, tool or repo is named in a skill as a fact. Project facts go in `.claude/project.md`; stack-specific guidance goes in an optional reference named by the config's languages.
2. Follow AGENTS.md's "Writing a skill": one folder per skill, `name` matching the folder, a description that says when to use it, SKILL.md under 20,000 bytes, a checkable "done when" on every step, positive targets with prohibitions only for hard limits, and skills calling each other with "Call the Skill tool with `<name>`".
3. Every phase bumps the minor version in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`, adds a CHANGELOG entry, credits its sources in CREDITS.md, and updates README.md's table and status. `python3 scripts/check_skills.py` reports 0 problems.
4. Every script and hook has tests in `tests/` that run in CI with stub `claude` and `gh`; no test calls GitHub or the network.
5. Scripts and skills reach GitHub through `gh api` (the REST API), not GraphQL commands such as `gh pr view` or `gh pr checks`.
6. Nothing in the set force-pushes, deletes a branch, edits a test or snapshot to make a check pass, or weakens a required check. Changes to CI workflows and branch protection stop for the owner (Decision 10 is the one exception).
7. A new config field goes in `skills/setup-project/references/project-template.md` and both examples, with a default that keeps existing configs working.
8. Each new skill is tested before its pull request with a scenario run, and the pull request says what the run did and what changed because of it.
9. Words a person reads (skill text, messages, pull request descriptions) are plain, short sentences in the voice of the existing skills.

This phase's own constraints:

- **Names fixed by this plan.**
  - Files: `skills/writing-skills/SKILL.md`, `skills/writing-skills/references/rules.md`, `skills/writing-skills/references/testing.md`, `skills/writing-skills/references/discipline.md`; fixture `tests/scenarios/writing-skills/build.sh`, `tests/scenarios/writing-skills/run.sh`, `tests/scenarios/writing-skills/prompt.txt`, `tests/scenarios/writing-skills/README.md`.
  - Frontmatter: `name: writing-skills`; `description: "Use when writing a new skill or changing an existing one: its steps, description, references or scripts; when asked to write, edit, test or tighten a skill; when a skill didn't change what agents do; and when checking a set of skills against the rules."` No `disable-model-invocation`.
  - The four forms (the leading words of step 3): **prohibition**, **recipe**, **template slot**, **conditional**.
  - The two runs: **control run** (the task, done by a fresh agent with no guidance: for a new skill, without the skill; for a change, with the skill as it is now) and **pressure run** (the same task with the new guidance, under pressures that make the failure tempting).
  - Check messages in `scripts/check_skills.py`, exactly:
    - `<path>: step '<heading text>' has no 'Done when'`
    - `<path>: a model-invoked skill's description starts with 'Use ', saying when to use it`
    - `<path>: a hand-started skill's description is one line of at most 200 characters (<n> now)`
  - Route row: Kind `a skill change`, Skill `writing-skills`, Words `write a skill, writing a skill, write a new skill, edit the skill, tighten the skill, the skill's description, writing skills`.
- **Data shapes.**
  - The test record, in the commit message body of the commit that adds or changes the skill (written to a file outside the repo and passed with `-F`), and printed as the skill's last output:
    ```
    Skill test record: <name> (<new | changed>)
    - Failure: <what agents do wrong without the guidance, one line, quoting the control run>
    - Form: <prohibition | recipe | template slot | conditional>
    - Control run: <the task, in one line> — <what the agent did, quoted> — <failed | passed>
    - Pressure run: <the pressures>[; micro-test: <n> runs per wording] — <what the agent did, quoted> — <complied | failed>
    - Hygiene: <the command run> — <its result line>
    - Not tested: <none | what wasn't run, and why | what still fails, and why you stopped>
    ```
  - A change that doesn't alter what a session does (a typo, a broken link, a size trim that keeps every rule) writes `- Control run: none — wording only` and `- Pressure run: none — wording only`.
  - When the control run already does the target, nothing is written and the record is printed with `- Form: none`, `- Pressure run: none — the control run passed`, and the line `No skill change: the control run already <does the target>.`
- **Wording.**
  - AGENTS.md's section, in full:
    ```
    ## Writing a skill

    Call the Skill tool with `writing-skills` before you write or change a skill. Its rules replace the list that was here. In this repo, credits go in CREDITS.md and every change gets a CHANGELOG.md line.
    ```
  - The prompt hook's line comes from the row; no new wording.
- **The rules** (the skill's content, made exact):
  - **Skill or reference.** A new skill earns its place only with a trigger no existing skill's description covers. More detail on an existing job goes in that skill's `references/`. A fact about one project goes in that project's config, not a skill.
  - **Control first.** Before writing guidance, run the control run and record what the agent did, quoting it. When the control already does the target, write nothing and stop with the `No skill change:` line.
  - **Match the form to the failure** (table): skips a rule it knows, under pressure → prohibition, with the positive target beside it and the rationalizations from the runs (discipline.md); wrong shape of output → recipe that states the parts in order; leaves out a required part → template slot; behavior should depend on a condition → conditional keyed to something the session can observe. A prohibition used for a shape failure is replaced by a recipe. No nuance clauses ("don't X unless it matters"): a real exception is its own conditional.
  - **Description.** Model-invoked: starts with `Use when` (or `Use before`/`Use after`), lists the situations and the words a person would say, one trigger per distinct case, and never summarizes the steps. Hand-started (`disable-model-invocation: true`): one human-facing line, at most 200 characters. Under 1,024 characters either way.
  - **Body.** Numbered steps (`## <n>. <name>`), each ending on a `Done when` that something the session leaves behind can show: a file, a commit, a command's output or a tool call. "Print X" just before a tool call is a target, not a done-when. Hard limits in one section, each paired with what to do instead. Calls by name: "Call the Skill tool with `<name>`". Report labels and fixed strings written out in full, and the step says to copy them exactly. A rule stated in SKILL.md and a reference says the same thing in both.
  - **Size.** SKILL.md under 20,000 bytes (checked); aim for about 12,000. Detail only some runs need goes in `references/`, behind a pointer that says when to read it. Delete sentences an agent already obeys by default (no-ops); keep each rule in one place.
  - **Neutral.** No language, framework, tool or repo named as a fact; project facts come from the config.
  - **Scripts.** Called through their interpreter (`bash <path>`), each with a test file where the project keeps tests.
  - **Testing.** Runs use fresh agents: a subagent by default, or the config's Scenario check when it names one. One control run and one pressure run at least; for a prohibition, or when the pressure run fails, also micro-test the wording: three or more runs per wording, the no-guidance control among them, every flagged line read by hand. Fixtures go where the config says scenario fixtures live; with no such place, the prompts go in the test record.
  - **Credit.** A skill that adapts another project's material credits it where the repo keeps credits (a credits file, or a Credits section at the end of the SKILL.md when there is none).

## Rulings (to go in the progress log)

1. Ruling: writing-skills is model-invocable, with a prompt-hook route — AGENTS.md's pointer calls it with the Skill tool, and a person says "write a skill" — it may load when a prompt only mentions a skill in passing.
2. Ruling: the skill is for any project's skills, not only this plugin's; this repo's facts (CREDITS.md, CHANGELOG.md, `scripts/check_skills.py`) stay in AGENTS.md and the config — Global constraint 1 — a project with no skill hygiene check runs rules.md's commands by hand.
3. Ruling: no new config field; the hygiene check is the config's Static row and the run method is its Scenario row, a fresh subagent when there is none — both exist already — a project whose Static check doesn't cover skills checks the mechanical rules by hand.
4. Ruling: the minimum test is one control run and one pressure run; micro-tests of the wording (three or more per wording) only for a prohibition or after a failed pressure run — the brief asks for a control and a pressure run, and superpowers' five reps per variant would make every skill edit slow — a wording that works once by chance can ship.
5. Ruling: a change that doesn't alter what a session does needs no runs and records `none — wording only` — testing a typo fix tests nothing — a behavior change mislabelled as wording ships untested; review catches the label.
6. Ruling: the test record lives in the skill commit's message body and the skill's last output, not in a new file — one home, visible to review and ship, with no file a project must keep — a squash merge that drops commit bodies keeps the record only in the pull request description.
7. Ruling: two mechanical rules move into `scripts/check_skills.py`: a `Done when` in every numbered step, and the description's form (`Use ` for model-invoked, one line of at most 200 characters for hand-started) — retro's rule: mechanical lessons become checks — a skill whose steps aren't numbered escapes the step check.
8. Ruling: the step check ignores fenced code blocks and counts a step as the text from its `## <n>.` heading to the next `## ` heading — templates inside a skill hold example headings — a step whose done-when sits under a `###` subheading still counts, which is intended.
9. Ruling: the whole-set check fixes shape and wording only (missing done-whens, unpaired prohibitions, descriptions); a finding that would change what a session does is parked for the owner or a retro — the brief asks for a check, and behavior changes need their own scenario runs — some rule gaps stay open after this phase.
10. Ruling: the route row `a skill change` sits after `a prototype` and before `a new idea`; its words are phrases — "new skill" must not reach shape, and "skill" alone is the Skill tool's name — "make a skill" gets no hint.
11. Ruling: the scenario runs one nested session that dispatches its own control and pressure subagents, on a practice plugin with a copy of `scripts/check_skills.py` — the done-when asks for a skill that passes the hygiene check with both runs — the run costs three model sessions.
12. Ruling: AGENTS.md keeps a three-sentence section under the same heading — Global constraint 2 names "AGENTS.md's 'Writing a skill'" — none.
13. Ruling: tasks run in order, with no parallel groups — Tasks 1 and 2 feed every later task, and Task 6 reads Task 3's check — a slower session.
14. Ruling: the version goes to 0.13.0 — a new skill and a new route — none.

## Review Focus

1. **The control run already does the target:** the skill writes nothing and prints the record with `No skill change:`. Task 2's step 2; checked on paper in Task 2's review.
2. **A change to an existing skill, not a new one:** the control run uses the skill as it is now, and the record says `changed`. Task 2; Task 6's fixes record `none — wording only`.
3. **A hand-started skill:** its one-line description passes the check at 200 characters and fails at 201; a model-invoked one starting `Run ` fails. Tests in Task 3.
4. **A step whose `Done when` is missing, or appears only inside a fenced code block, or under a `###` subheading:** missing and fenced-only fail, subheading passes; a `## 1.` line inside a fence is not a step. Tests in Task 3.
5. **A project with no skill hygiene check and no Scenario row:** the skill runs rules.md's `[check]` rules by hand with the commands it gives, and uses fresh subagents. Task 1's rules.md; Task 2's steps.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `skills/writing-skills/references/rules.md` | Create | The rules list, `[check]` tags, manual commands |
| `skills/writing-skills/references/testing.md` | Create | Control and pressure runs, micro-tests, reading and recording |
| `skills/writing-skills/references/discipline.md` | Create | Loopholes, rationalization table, red flags |
| `skills/writing-skills/SKILL.md` | Create | The steps and the test record |
| `scripts/check_skills.py` | Modify | Step and description rules |
| `tests/test-check-skills.sh` | Modify | Cases for the new rules |
| `skills/review/SKILL.md`, `skills/setup-project/SKILL.md`, `skills/testing/SKILL.md` | Modify | Add the missing done-whens |
| `AGENTS.md` | Modify | Pointer section |
| `rules/skill-routes.md`, `tests/test-prompt-route.sh` | Modify | `a skill change` row and cases |
| `tests/scenarios/writing-skills/*` | Create | Scenario fixture |
| other `skills/*/SKILL.md` and references | Modify | Task 6's fixes |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Release docs, 0.13.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: The three references

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/writing-skills/references/rules.md`, `skills/writing-skills/references/testing.md`, `skills/writing-skills/references/discipline.md`

**Interfaces:**
- Consumes: Global Constraints (The rules, the test record, the forms, the runs); the sources in the scratch folder `src/` (superpowers bulletproofing.md, discovery.md, testing-skills-with-subagents.md, the SKILL.md's "Match the Form to the Failure" and "Micro-Test Wording"; mattpocock writing-for-agents SKILL.md and SKILL-MECHANICS.md; the PostHog handbook page's "How many skills is too many?" and "Docs or skill?"); `docs/review-standards.md` (its skill-text rules become rules here).
- Produces: three references SKILL.md links to, each opening with one line saying when to read it.

- [ ] **Step 1: Failing check.** `ls skills/writing-skills/references/`.
- [ ] **Step 2: Run** it. Expected: no such folder.
- [ ] **Step 3: Implement.**
  - `rules.md` (target under 7,000 bytes): every rule from The rules as a checklist grouped Placement, Description, Body, Size, Neutral, Scripts, Credit; each rule one line saying what must be true. Tag `[check]` the ones `scripts/check_skills.py`-style checks enforce (frontmatter name, description present and under 1,024 characters, description form, size, links, skill calls, step done-whens, quoted placeholders in `-m`), and for each give the by-hand command for a project with no such check (`wc -c`, `grep -n '^## [0-9]'` with the done-when count, a link check with `grep -o`). Fold in the review standards that are about skill text (done-whens a session can show, rule in both files, route words as phrases, commits by path, `none` config lines). Say the hygiene check is the config's Static row.
  - `testing.md` (target under 7,000 bytes): the control run (fresh agent, realistic task in a real or practice repo, no guidance; for a change, the current skill); when the control passes, stop; pressure run (same task, the guidance, three or more pressures from: time, sunk cost, authority, tiredness, a "pragmatic" shortcut, a competing instruction to be brief or self-contained; concrete options; "act, don't describe"); application runs for recipe and slot forms (does the output have the parts in order); micro-tests of wording (three or more runs per wording, the control among them, read every flagged line, variance is a signal); how to run them (a fresh subagent given the task and, for the pressure run, the path of the new SKILL.md; or the config's Scenario check); headless runs and done-whens (a session goes straight to the next tool call); reading results (quote, don't summarize; a run that cites the skill is evidence it was read); recording (the test record shape, copied exactly; fixtures where the config says).
  - `discipline.md` (target under 4,000 bytes): read only when the failure is a skipped rule; close loopholes one by one with the run's own words; the letter-is-the-spirit line; the rationalization table (`| Excuse | Reality |`) built from the runs only; a red-flags list; put the symptoms of being about to break the rule in the description; meta-test when a pressure run still fails (ask the agent how the skill could have been clearer; three answers and what each means). Keep each prohibition paired with its positive target.
  - All three: plain short sentences; no language, framework or repo named as a fact; adapt, don't copy (no "IRON LAW", no capitals for emphasis).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `grep -niwE 'php|wordpress|python|javascript|typescript|react|django|node|npm|pytest|jest|posthog|superpowers|mattpocock' skills/writing-skills/` (each hit must be an example or a credit, ideally none). Expected: 0 problems.
- [ ] **Step 5: Docs.** None here.
- [ ] **Step 6: Commit** `feat(writing-skills): rules, testing and discipline references`.

### Task 2: The writing-skills skill

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/writing-skills/SKILL.md`

**Interfaces:**
- Consumes: Task 1's references (links `references/rules.md`, `references/testing.md`, `references/discipline.md`); Global Constraints (frontmatter, record, forms, runs, rules).
- Produces: `skills/writing-skills/SKILL.md` under 12,000 bytes with steps `## 1.` to `## 6.`, each ending in `Done when`.

- [ ] **Step 1: Failing check.** `ls skills/writing-skills/SKILL.md`.
- [ ] **Step 2: Run** it. Expected: missing.
- [ ] **Step 3: Implement.** An opening paragraph: a skill is guidance a fresh agent follows; it earns its place by changing what agents do, so you see the failure before you write the fix. Read `.claude/project.md` first (Checks: the Static row is the hygiene check, the Scenario row the run method; Stack notes for where fixtures live; a missing config is no stop). Then the steps:
  1. **Place it.** Name the failure in one line. Decide new skill, reference in an existing skill, or config fact, by The rules' Placement. Read the nearest existing skill as the house style. Done when the failure line and the target file path are written down.
  2. **Run the control.** By testing.md. Record the control run line, quoting. If it passed, print the record with `No skill change:` and stop. A wording-only change skips to step 4 and records `none — wording only`. Done when the control run line is written, quoting the agent.
  3. **Pick the form.** The four-row table from The rules; read discipline.md for a prohibition. Done when the Form line names one of the four forms and the failure it answers.
  4. **Write it.** Description, numbered steps with done-whens, hard limits paired, calls by name, fixed strings in full, references behind pointers; write only what the control run showed is missing. Done when the files exist and each step ends on a done-when.
  5. **Check it.** The config's Static check, and every rule in rules.md (by hand where untagged). Done when the check prints 0 problems and each rules.md group has been read against the skill.
  6. **Pressure-test, record and credit.** The pressure run by testing.md; on a failure, fix and re-run (micro-test the wording), at most three rounds, then stop and say so in `Not tested:`. Credit sources. Commit the skill with the record in the body through `-F`. Print the record. Done when the commit exists with the record in its body, or the `No skill change:` record was printed.
  
  Hard limits section, each with what to do instead: no guidance without a control run first (run it; wording-only changes record `none`); no prohibition for a shape or omission failure (use a recipe or a slot); no run result the session didn't see (quote it; a run not made goes under `Not tested:`).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `wc -c skills/writing-skills/SKILL.md` and the Task 1 grep. Expected: 0 problems, under 12,000 bytes.
- [ ] **Step 5: Docs.** None here.
- [ ] **Step 6: Commit** `feat(writing-skills): the skill`.

### Task 3: Step and description rules in the hygiene check

**Model:** strongest, because it changes the check every commit runs.

**Files:**
- Modify: `scripts/check_skills.py`, `skills/review/SKILL.md`, `skills/setup-project/SKILL.md`, `skills/testing/SKILL.md`
- Test: `tests/test-check-skills.sh`

**Interfaces:**
- Consumes: `check_skills.py`'s `frontmatter()` and `check_skills()`; `tests/test-check-skills.sh`'s `tree` and `run_check` helpers.
- Produces: the three check messages in Names; the docstring lists both rules.

- [ ] **Step 1: Failing check.** New test cases in `tests/test-check-skills.sh`:
  - `step_without_done_when_fails`: a SKILL.md with `## 1. Read` (has `Done when`) and `## 2. Write` (none) → exit 1, output contains `step '2. Write' has no 'Done when'`.
  - `fenced_heading_is_not_a_step`: a fenced block holding `## 1. Example` with no done-when, plus a real `## 1. Real` with one → exit 0.
  - `done_when_only_in_fence_fails`: `## 1. Step` whose only `Done when` is inside a fenced block → exit 1.
  - `subheading_done_when_passes`: `## 1. Step` with `### Detail` and `Done when` under it → exit 0.
  - `unnumbered_sections_skipped`: `## Hard limits` with no done-when → exit 0.
  - `description_form`: a model-invoked description `Run this.` → exit 1 with the `starts with 'Use '` message; `disable-model-invocation: true` with a 200-character description → 0; with 201 → exit 1 with `(201 now)`.
  - The existing `tree` gives `## 1. Demo` nothing, so the clean tree stays clean.
- [ ] **Step 2: Run** `bash tests/run.sh check-skills`. Expected: the new cases fail.
- [ ] **Step 3: Implement.** In `check_skills()`, strip fenced blocks (lines between ```` ``` ```` or `~~~` fences) before splitting on `^## `; a section whose heading matches `^\d+\.` needs `Done when` in its text. `frontmatter()` already returns fields; read `disable-model-invocation` (string `true`). Then run the check on the real repo and add a done-when to each step it names: review step 5, setup-project steps 2 and 4, testing steps 3, 4 and 5. Each new done-when names something the session leaves behind, in the skill's voice, and changes no step's behavior.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 5: Docs.** The docstring of `check_skills.py`; README's `scripts/check_skills.py` row adds "step done-whens, description form".
- [ ] **Step 6: Commit** `feat(check): every numbered step has a done-when; description form`.

### Task 4: AGENTS.md pointer and the route

**Model:** mid-tier, because it follows existing patterns.

**Files:**
- Modify: `AGENTS.md`, `rules/skill-routes.md`
- Test: `tests/test-prompt-route.sh`

**Interfaces:**
- Consumes: the route table format and `matches` / `silent` helpers.
- Produces: the `a skill change` row (Names) and AGENTS.md's section (Wording).

- [ ] **Step 1: Failing check.** In `routes()`: `matches "Write a skill for changelog entries" "a skill change" writing-skills`; `matches "Tighten the skill description for ship" "a skill change" writing-skills`; `matches "I have an idea: write a new skill for releases" "a skill change" writing-skills`; `silent "Add a new skill field to the user profile" "Add skill description to the resume model" "test the skill endpoint" "Let's add a new skill to the character class" "Change the skill level enum"`; `matches "The ship skill is broken" "a bug" debugging`; `silent "Call the Skill tool with build" "List the skills in this repo"` (the first is silent by the existing Skill-tool rule; keep it only if it holds today).
- [ ] **Step 2: Run** `bash tests/run.sh prompt-route`. Expected: the new `matches` fail.
- [ ] **Step 3: Implement.** Add the row after `a prototype`. Replace AGENTS.md's "Writing a skill" bullets with the section in Wording.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: pass.
- [ ] **Step 5: Docs.** README's hooks row lists "a skill change" among the kinds.
- [ ] **Step 6: Commit** `feat(writing-skills): AGENTS.md pointer and prompt route`.

### Task 5: Scenario run

**Model:** strongest, because it judges the skill's behavior.

**Files:**
- Create: `tests/scenarios/writing-skills/build.sh`, `run.sh`, `prompt.txt`, `README.md`
- Modify (only from the run's findings): `skills/writing-skills/*`

**Interfaces:**
- Consumes: `tests/scenarios/prototype/run.sh` (the pattern) and `tests/scenarios/prototype/extract.py` (reused by path, `--text`).
- Produces: a committed fixture and two or more run streams in the scratch folder.

- [ ] **Step 1: Failing check.** The practice repo doesn't exist; `bash tests/scenarios/writing-skills/build.sh <scratch>` fails.
- [ ] **Step 2: Run** it. Expected: no such file.
- [ ] **Step 3: Implement.**
  - `build.sh <scratch>`: a git repo `repo/` on `main` laid out as a small plugin: `.claude-plugin/plugin.json` and `marketplace.json` (version 0.1.0), `hooks/hooks.json` (`{}`), `scripts/check_skills.py` copied from this checkout, `scripts/lint.sh` (prints `lint: 0 problems`), `migrations/0001_create_notes.sql`, one existing skill `skills/release-notes/SKILL.md` with numbered steps and done-whens, `CHANGELOG.md`, `CREDITS.md`, a `CLAUDE.md` of two lines, and `.claude/project.md` whose Checks table has `Static | python3 scripts/check_skills.py` and `Lint | bash scripts/lint.sh`, no Scenario row, and Stack notes saying scenario fixtures live in `tests/scenarios/<skill>/` and `Migration backups: migrations/.backup/`. One commit.
  - `prompt.txt`: `/dev-skills:writing-skills Write a skill for this plugin, backup-before-migration: before an agent edits a database migration file that is already committed, it copies the file into a backup folder the project's config names, with a timestamp in the name. Agents skip the backup when the edit looks small or someone is in a hurry.` (replaced the lint-before-done prompt after the scenario runs: verify and the house rules already cover running checks before done, so the control passed; the practice repo is a plugin, so the skill reads the backup folder from the config)
  - `run.sh <scratch>`: builds the repo, runs one nested session in `repo/` (`claude -p --plugin-dir <checkout> --permission-mode acceptEdits --output-format stream-json --verbose --allowedTools "Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(python3:*),Bash(bash:*),Bash(wc:*),Bash(grep:*),Bash(mkdir:*),Bash(cp:*),Bash(date:*)" -- "$(cat prompt.txt)"`), saves `run.jsonl` and `state.txt` (branch, log with bodies, `git status --porcelain`, the check's output).
  - `README.md`: how to run, what to look for (below), and that the runs make real model calls and aren't in `tests/run.sh`.
  - What to look for: an Agent call for the control run before the first Write under `skills/backup-before-migration/`; an Agent call for the pressure run after it; `skills/backup-before-migration/SKILL.md` passing `python3 scripts/check_skills.py` and reading the backup folder from the config; a commit whose body holds the test record with `Control run:` and `Pressure run:` lines quoting the agents, on a branch other than main; Form `recipe`, or `prohibition` after a pressure run that skipped the step (then discipline.md read before it is written).
  - Run it in a fresh scratch dir outside the checkout. Read with `python3 tests/scenarios/prototype/extract.py --text <scratch>/run.jsonl`. Fix what the run shows in the skill files, then run again; at most three runs.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass. The final run meets every "What to look for" item, or the gap is a Ruling.
- [ ] **Step 5: Docs.** The fixture README.
- [ ] **Step 6: Commit** `test(writing-skills): scenario fixture` (and `fix(writing-skills): <what the run showed>` per fix).

### Task 6: Check the whole set against the rules

**Model:** strongest, because it judges skill text across the set.

**Files:**
- Modify: any `skills/*/SKILL.md` and `skills/*/references/*.md` the review names.

**Interfaces:**
- Consumes: `skills/writing-skills/references/rules.md`; Task 3's check.
- Produces: fixes, and a findings list for the progress log (kept and dropped, with reasons).

- [ ] **Step 1: Failing check.** Three read-only reviewer subagents, each given rules.md and five skills (A: audit, build, debugging, domain-docs, living-docs; B: plan, prototype, retro, review, security-audit; C: setup-project, shape, ship, testing, verify, writing-skills). Each returns findings as `<file>:<line> — <rule> — <what's wrong> — <the fix>`, only for rules that aren't `[check]`.
- [ ] **Step 2: Run** them. Expected: a findings list.
- [ ] **Step 3: Implement.** The controller validates each finding against the file. Keep shape and wording fixes (an unpaired prohibition, a done-when a session can't show, a description that summarizes steps, a rule that differs between SKILL.md and its reference, a named stack stated as fact). Park any finding that changes what a session does. One fix subagent applies the kept ones; no file grows past 20,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Docs.** None beyond the fixes.
- [ ] **Step 6: Commit** `fix(skills): bring the set in line with writing-skills` with the body `Control run: none — wording only` per Ruling 5.

### Task 7: Release docs

**Model:** mid-tier, because it's mechanical.

**Files:**
- Modify: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `CHANGELOG.md`, `CREDITS.md`, `README.md`

**Interfaces:**
- Consumes: everything above.
- Produces: version 0.13.0.

- [ ] **Step 1: Failing check.** `grep -c '0.13.0' .claude-plugin/plugin.json` prints 0.
- [ ] **Step 2: Run** it. Expected: 0.
- [ ] **Step 3: Implement.** Version 0.13.0 in both manifests (the plugin description adds "writing skills"). CHANGELOG `## 0.13.0 (2026-12-09)`: the skill and its test record, the two new check rules and the six done-whens they added, the route, AGENTS.md's pointer, Task 6's fixes, no new config field. CREDITS: `The 0.13.0 skill uses:` with `skills/writing-skills/`: superpowers (writing-skills: test before writing, match the form to the failure, micro-tests against a no-guidance control, pressure scenarios and pressure types, the rationalization table and red flags, descriptions that say when and never summarize), mattpocock (writing-for-agents: context pointers, the information hierarchy and progressive disclosure, completion criteria, leading words, negation, pruning no-ops; skill mechanics: model-invoked vs user-invoked), PostHog (the skill handbook: how many skills is too many, docs or skill, focused skills with references). README: a `skills/writing-skills/` row; Status starts "Version 0.13.0 adds the writing-skills skill, the last of the set." and drops "Next: writing-skills."
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, `claude plugin validate .`. Expected: pass.
- [ ] **Step 5: Docs.** These are the docs.
- [ ] **Step 6: Commit** `chore: release 0.13.0`.

The project has no living docs (`Living docs: none`), so there is no close-out task.

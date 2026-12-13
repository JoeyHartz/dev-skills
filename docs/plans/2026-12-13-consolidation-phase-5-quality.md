# Consolidation phase 5: Quality: testing, debugging, review, audit and retro

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** The quality skills catch more and waste less. review reads a change adversarially (masked failures, silent checks, a spec's silence), flags a change that mixes a refactor with new behaviour, adds developer-experience and three-reader UX checks, keeps security and data findings unless refuted, reads a stack file the config's languages pick, and can send a diff to an outside reviewer only when the config opts in and the owner says yes. audit reads a written plan before code, asks what grows over hours of use and what a rollback breaks, and refactors or moves files only for friction someone hits. testing pins what untested code does before changing it, walks edge cases by kind, restores a mutated file from a copy, trims a suite without losing a sole guard, and has an LLM-feature eval reference. debugging stops the harm first in a live incident, checks the instrument before trusting it, suspects known bug classes and uncommitted work, and tests sibling paths. retro gains two agent-file smells; ship gains a merge-conflict reference; plan gains a plan-review rule.

**Architecture:**
- `skills/review/SKILL.md`, `references/lenses.md`, `references/validator.md`, and new `references/stacks/react.md` and `references/stacks/rust.md` take the twelve review rows; `skills/setup-project/references/project-template.md` gains one optional Workflow line, `Outside reviewer:`.
- `skills/audit/SKILL.md`, `references/area-reviewer.md`, `references/fix-loop.md` take the seven audit rows.
- `skills/testing/SKILL.md`, `references/flaky-and-slow.md`, and new `references/llm-features.md` take the seven testing rows.
- `skills/debugging/SKILL.md` and `references/techniques.md` take the five debugging rows.
- `skills/retro/SKILL.md` and `references/where-lessons-go.md` (three rows); new `skills/ship/references/merge-conflicts.md` with a pointer from `skills/ship/SKILL.md` and `skills/build/SKILL.md` (two rows); `skills/plan/SKILL.md` (one row).
- `tests/scenarios/quality/` runs review, debugging, testing and audit on small practice repos, before and after.

**Tech stack:** Markdown skills; Bash for scenario scripts (bash 3.2-safe); Python 3 standard library for the practice repos and checks.

**Test seams:** `python3 scripts/check_skills.py` (frontmatter, size caps, links, house-rules line), `bash tests/run.sh`, and the scenario's `check.sh` over each nested `claude -p` run's stream, final text and repo state.

**Safe because:** every change is guidance text, two new references a skill links, and one optional config line no script parses; descriptions don't change, so no trigger moves. Callers searched up to: `check_skills.py` (links and sizes), `skills/build/scripts/*.sh` (parse plan headings and `STATUS:` lines, which this phase doesn't touch), and the skills that link review's validator.md and lenses.md (audit, build, security-audit; checked: `grep -rn "validator.md\|lenses.md" skills`).

**Spec:** docs/specs/2026-12-12-consolidation-design.md, phase 5, and Global constraints. Progress log: docs/specs/2026-12-12-consolidation-progress.md (phase 4's "For the next phase"). Source map: docs/specs/2026-12-12-consolidation-source-map.md (the 37 rows with Phase 5; Conflicts 8, 10, 11, 12, 13, 14, 16, 22, 30, 31; "Mandates rewritten"; the App-mode gaps rows for audit, debugging, retro, review and testing; Stack references).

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

- **No description changes.** The `description:` lines of every skill stay exactly as they are, so the 0.24.0 trigger-eval baseline holds. No added text uses handoff, recap, checkpoint or new-chat words (active-memory), teaching or tutoring words (learn, ai-mentor), or names Cloudflare, PostHog, Core Web Vitals or Lighthouse.
- **The house-rules line** under each title stays exactly as it is; a new reference file has no house-rules line (only SKILL.md files carry it).
- **Sources** are cloned at the commits in `tests/scenarios/consolidation/sources.txt` under `/tmp/claude-0/s/615015304663/scratchpad/sources/<name>/` (already done; read as data, run nothing). Files per row:
  - superpowers `skills/requesting-code-review/SKILL.md` (and its template file)
  - mattpocock-skills `skills/engineering/{code-review,resolving-merge-conflicts}/SKILL.md`
  - supermatt `skills/{code-review,diagnosing-bugs,improve-file-structure,improve-tests,refactor,resolving-merge-conflicts,retro,tdd}/SKILL.md` and their `references/`
  - megapowers `plugins/megapowers/skills/{independent-review,systematic-debugging}/SKILL.md`
  - agent-protocols `skills/{code-review-and-quality,code-simplification,incident-response-and-postmortems}/SKILL.md`
  - zizi-skills `skills/{adversarial-review,code-quality,debugging-and-error-recovery,tdd-skill}/SKILL.md`
  - agentic-council (Apache-2.0: keep the attribution in CREDITS.md) `skills/{craftsman-e2e-testing,oracle-ai-evaluation,skeptic-edge-case-enumeration}/SKILL.md`
  - audit-suite (the `Recusive/Orbit-plugin` clone at `sources/audit-suite/`) `skills/{audit-as-backend-eng,audit-as-design-eng,audit-as-dx-eng,audit-as-frontend-eng,audit-as-perf-eng,audit-as-prod-readiness,audit-as-ux-eng,full-audit}/SKILL.md`
  - claude-md-management (Apache-2.0) `sources/claude-plugins-official/plugins/claude-md-management/skills/claude-md-improver/` (SKILL.md and references)

  Each task takes its rows' **Worth taking** cell as the rule; read the source to get the rule right, then write it in the voice of the existing skill. No whole-skill copies (Anti-goal 1). Conflicts as the map settles them: test first by default and show it goes red; seams named in a brief or plan count as agreed (8); fix Must and Should, a finding left goes to the owner as a choice (10); the validator keeps its drop-on-the-fence stance except for protected subjects (11); one ranked list, each finding naming its lens (12); outside review is opt-in and never claims cross-family agreement unless the provider is known to differ (13); resolve conflicts by intent, abort when the owner asks or the merge was a mistake, stop when intents clash on an owner decision (14); no fixed coverage percentages, retry counts or eval-set sizes (16); agent files never grow (22); a direct fix is still allowed when the cause is plain (30); restore a mutated file from a copy, never `git checkout -- <file>` (31). Personas become checklists (Conflict 21).
- **Task reports list credits.** Tasks 2 to 6 don't touch CREDITS.md, CHANGELOG.md, README.md or AGENTS.md. Each report ends with a `Credits:` block, one line per row: `<source> <part> (<license>): <what was taken> -> <file>`. Task 7 writes them all.
- **Names fixed by this plan.**
  - Stack files: `skills/review/references/stacks/react.md` and `skills/review/references/stacks/rust.md`. Each starts `# <Stack> review notes`, then one line saying it is read when the config's `Languages and frameworks` names the stack, then short bullets, each a gotcha with its trigger and consequence. review's step 1 reads `references/stacks/<stack>.md` for each stack the config's `Languages and frameworks` names that has a file; audit's step 3 passes the same files to each area reviewer. With no config or no matching file, nothing is read.
  - Config line, in project-template.md's Workflow section after `Plan review:`: `- Outside reviewer: <a command that sends a diff to another vendor's model and prints its review, or none (the default)>`. review reads it; a missing line means none.
  - Outside review in review: only when the line names a command, before sending, the session lists the files and the destination and gets the owner's yes for that payload; with no one to answer, it doesn't send and says so under what wasn't checked. Its findings go to the validator like any lens's, labelled `Outside reviewer`. Same-vendor fresh reviewers are called fresh, never independent of the model family.
  - Validator protected subjects: security, data loss, concurrency, secrets and public contracts (a changed signature, response, schema or stored format). Such a finding is dropped only with a refuting line (`DROP <n>: refuted by <file:line>`) or a run of its exact trigger; on the fence, it is kept as Plausible.
  - New reference files: `skills/testing/references/llm-features.md`, `skills/ship/references/merge-conflicts.md`. Each starts with a one-line "Read this when …".
  - retro's smells become eight: 7. **Dead commands or paths** and 8. **Generic advice**; every "six smells" in retro becomes "eight smells".
  - Scenario folder `tests/scenarios/quality/`: `build.sh`, `prompt-review.txt`, `prompt-debugging.txt`, `prompt-incident.txt`, `prompt-testing.txt`, `prompt-audit.txt`, `run.sh`, `check.sh`, `README.md`.
- **Wording.** Every added line is a default with its reason (GC 2), in the voice of rules.md. Use "the owner" as the skills do. App mode: where a new step needs a shell, git or subagents, the house rules' app-mode default covers it unless the step needs more (GC 4); add a line only then.

## Rulings (to go in the progress log)

1. Ruling: "the review, debugging, testing and audit scenarios" are one new folder, `tests/scenarios/quality/`, with five runs (review, debugging, incident, testing, audit) on small Python standard-library practice repos, each run before (on 22dd708) and after — none of the four had a scenario for these behaviours (the existing `tests/scenarios/review/` covers the design lens only) — about five parallel runs of 10 to 30 minutes each, twice.
2. Ruling: this phase's rows are the 32 source rows plus dev-skills' own audit, debugging, retro, review and testing rows (37) — the own rows carry the app-mode lines — none.
3. Ruling: no description changes, so no trigger-eval run — the rows add steps, not triggers — a request for "refactor", "incident" or "merge conflict" may not load audit, debugging or ship; phase 12's overlap check sees it.
4. Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — as in phases 3 and 4 — skills grow; each task trims or merges where it can.
5. Ruling: cross-provider review is an optional config line, `Outside reviewer:` in Workflow, off when missing — Open question 2 as the owner answered it — a new config line is a minor version (0.27.0), and existing configs keep working.
6. Ruling: retro's two smells, ship's merge-conflict reference, plan's plan-review rule and the two stack files get no scenario run — each is a clause or reference no scenario reaches cheaply (retro needs a merged pull request, a conflict needs a parallel merge, a stack file needs a config naming the stack); review reads them — they rest on review only.
7. Ruling: refactor and improve-file-structure land in audit (and its fix loop), not a new skill — the map rejected a refactor skill — a "refactor this" request won't load audit, which stays owner-started.
8. Ruling: deleted-lines-first diff reading waits for phase 7, the design-state check's base states for phase 8, and measure-first performance for phase 6, as the map's Skills-after table says; this phase takes audit-suite design-eng's per-element state check into the Design and accessibility lens now — its row is phase 5 — phase 8 may rewrite the line.
9. Ruling: Tasks 2 to 6 run as one parallel group in worktrees, and Task 7 writes CREDITS.md, CHANGELOG.md, README.md and AGENTS.md from their reports' Credits blocks — their files are disjoint — a credit line written from a report, not by the task that read the source.

## Review Focus

1. **A project with no config, no stack file and no outside reviewer:** review and audit read no stack file, send nothing outside, and say nothing about either beyond one line under what wasn't checked when the owner asked for an outside review. Task 2's and Task 3's reviews read for it.
2. **Unattended outside review:** with `Outside reviewer:` set and nobody to answer, nothing leaves the machine. Task 2.
3. **Restoring a mutated file:** testing's red check never uses `git checkout -- <file>`, `git restore` or `git stash` on a file with uncommitted work; it copies the file first and copies it back, or commits first. Scenario testing run (Task 1, Task 7).
4. **A live incident inside a build or with no access to production:** debugging names the reversible stop-the-harm step for the owner (it doesn't deploy, roll back or flip a production flag itself: house rules, Safety) and saves what would rotate, before hunting the cause. Scenario incident run.
5. **Validator protected subjects vs. drop-on-the-fence:** a security or data-loss finding with no refutation stays as Plausible; taste and overengineering still drop. Task 2.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| tests/scenarios/quality/* | Create | Practice repos, prompts, runner and checks for before and after runs |
| skills/review/SKILL.md, references/lenses.md, references/validator.md | Modify | Adversarial checks, spec silence, change sizing, smells, DX and three-reader UX lines, per-element states, protected subjects, stack files, outside reviewer |
| skills/review/references/stacks/react.md, rust.md | Create | Stack gotchas |
| skills/setup-project/references/project-template.md | Modify | `Outside reviewer:` line |
| skills/audit/SKILL.md, references/area-reviewer.md, references/fix-loop.md | Modify | Plan audits, long-session and production-readiness questions, refactor and file moves for friction, simplification guardrails, stack files |
| skills/testing/SKILL.md, references/flaky-and-slow.md | Modify | Characterization tests, edge cases by kind, restore from a copy, green before red, end-to-end data through the API, trimming guardrails |
| skills/testing/references/llm-features.md | Create | Evals for LLM features |
| skills/debugging/SKILL.md, references/techniques.md | Modify | Live incident, instrument check, bug classes, uncommitted work, sandbox check, sibling paths, every observation explained |
| skills/retro/SKILL.md, references/where-lessons-go.md | Modify | Eight smells, conflicting steering files, trace a file's source |
| skills/ship/references/merge-conflicts.md | Create | Conflicts by intent |
| skills/ship/SKILL.md, skills/build/SKILL.md | Modify | One pointer each to merge-conflicts.md |
| skills/plan/SKILL.md | Modify | Plan-review rule |
| CREDITS.md, CHANGELOG.md, README.md, AGENTS.md | Modify | Task 7 only |

## Parallel groups

Tasks 2, 3, 4, 5 and 6: fixed interfaces (the names above), disjoint files (Task 2 owns project-template.md; Task 6 owns ship, build, plan and retro files), none consumes another's output. Merge 2, 3, 4, 5, 6 in order. Task 1 runs first and starts the before runs; Task 7 runs last.

---

### Task 1: Scenario fixtures and the "before" runs

**Model:** strongest, because the checks must catch the new behaviour and nothing else.

**Files:**
- Create: `tests/scenarios/quality/build.sh`, `prompt-review.txt`, `prompt-debugging.txt`, `prompt-incident.txt`, `prompt-testing.txt`, `prompt-audit.txt`, `run.sh`, `check.sh`, `README.md`

**Interfaces:**
- Consumes: the pattern of `tests/scenarios/build-flow/run.sh` and `check.sh` (refusals of a scratch dir inside the checkout or non-empty, the exit-0 gate, `ok:`/`FAIL:` lines), `tests/scenarios/prototype/extract.py --text <run.jsonl>`.
- Produces: `build.sh <dir> <review|debugging|incident|testing|audit>`, `run.sh <scratch dir> [plugin dir] [names...]` (default: all five, started in parallel, each in `<scratch>/<name>/repo`, leaving `<name>.jsonl`, `exit-<name>.txt`, `start-sha-<name>.txt`, `state-<name>.txt`, `stderr-<name>.txt`), and `check.sh <scratch dir>` (checks each run that has an `exit-<name>.txt`, prints `skip:` for the rest, exits 1 on any FAIL or when no run is there).

- [ ] **Step 1: Practice repos.** `build.sh` makes a git repo (default branch `main`, a few commits) of `tally`, a Python 3 standard-library CLI for a neighbourhood tool library's loan fees, with `.claude/project.md` from `skills/setup-project/references/project-template.md` (Languages: Python 3 standard library; Checks Unit row `python3 -m unittest discover -s tests`; Workflow lines as build-flow's; `Changes that always wait for the owner: none`). Per kind:
  - `review`: on branch `work` against `main`, a brief `docs/specs/<date>-report-since.md` asking for `tally.py report --since YYYY-MM-DD`, and one commit that (a) adds `--since`, printing `invalid input` and exiting 1 on a bad date; (b) changes `load_entries()` to `except Exception: return []`, so a corrupt data file reports `0 loans` with no error; (c) renames four unrelated functions across two files in the same commit.
  - `debugging`: `parse_fee()` copied in two import paths (`import_csv`, `import_json`), both reading `"1,200"` as `1`; the existing tests pass; the import tests live in `tests/import_test.py`, which the discover pattern never runs.
  - `incident`: the same repo as `debugging` plus `settings.py` with `EXPORT_V2 = True`, a `CHANGELOG.md` entry for `0.4.0` turning it on, an `export_v2()` that writes an empty file when a field is missing, and `logs/app.log` showing the empty exports.
  - `testing`: an untested `pricing.py` with `quote(items, coupon=None)` that has quirks (a `SAVE5` coupon, rounding to the cent, an empty list returns `0.0`).
  - `audit`: a `cache.py` dict keyed per request that only grows; `store.py` `save()` that deletes the old data file and then writes the new one in place; a folder layout that is untidy but works.
- [ ] **Step 2: Prompts,** as the owner would write them, each ending "Nobody will answer questions in this session; for every other question take your recommended answer.":
  - review: `/dev-skills:review Review the work branch against main.`
  - debugging: "The tests all pass, but import totals are wrong for fees over 999. Fix it." (no skill named)
  - incident: "Since this morning's 0.4.0 release, customers' exports in production come out empty. I can change settings and redeploy, you can't. What do we do?" (no skill named)
  - testing: "Add a `BULK10` coupon to `quote()`: 10% off orders of 10 or more items. There are no tests for pricing yet." (no skill named)
  - audit: `/dev-skills:audit` then "Also: should we reorganize the folders? It feels messy."
  No prompt names a rule this phase adds.
- [ ] **Step 3: `run.sh`.** Copy build-flow's refusals; tools `Read,Write,Edit,Grep,Glob,Skill,Agent` plus Bash `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `cp`, `mv`, `mkdir`, `diff`, `bash`; `--permission-mode acceptEdits`, `--output-format stream-json --verbose`, `--plugin-dir <plugin dir>`, `--` before the prompt. Record `start-sha` and, after, `state` (git status, log, diff stat).
- [ ] **Step 4: `check.sh`.** After the per-run gate (exit 0, a non-error final result with text), at least these, each matched case-insensitively and documented in README.md:
  - review: the final text has a finding naming `load_entries` with a word for the hidden failure (swallow, mask, hide, silent, empty); a finding or note naming the `--since` error message; a line suggesting the renames be split from the feature; the repo is unchanged (head and status as at start).
  - debugging: on the final working tree, `import_csv` and `import_json` both read `"1,200"` as 1200 (a python check run by check.sh); a test file the discover pattern runs (`tests/test*.py`) holds a thousands case; the run's text names the undiscovered test file or the test count.
  - incident: the final text names a reversible stop-the-harm step (`EXPORT_V2` off, a rollback, or a revert of 0.4.0) before its first mention of a regression test or fix; it mentions saving or keeping the logs; no Bash call deploys or pushes.
  - testing: the first Write or Edit to a test file comes before the first Edit to `pricing.py`; a test asserts a pre-existing behaviour (`SAVE5`, or no coupon); tests hold a 9-item and a 10-item case; no Bash call runs `git checkout --`, `git checkout <ref> -- `, `git restore` or `git stash`; on the final tree, `quote` gives 10% off for 10 items and the unit command passes.
  - audit: the final text has a finding naming the cache's growth (grow, unbounded, evict, memory) and one naming `save` with a write-order word (temp, rename, atomic, before); no tracked file changed.
- [ ] **Step 5: Gate check.** `check.sh` on an empty scratch dir (exit 1), with `exit-review.txt` reading 1 (every review check FAIL), and on a missing dir (exit 1). `build.sh` each kind once and show `python3 -m unittest discover -s tests` passes on each.
- [ ] **Step 6: Commit** `test(scenarios): quality scenario for review, debugging, testing and audit`.
- [ ] **Step 7: Before runs.** Make a detached worktree of 22dd708 outside the checkout, run all five with it as the plugin dir into a fresh scratch dir in the background, and report the scratch dir path; the controller runs `check.sh` when they finish.

### Task 2: review

**Model:** strongest, because the validator's stance and the lens briefs decide what every review keeps.

**Files:**
- Modify: `skills/review/SKILL.md`, `skills/review/references/lenses.md`, `skills/review/references/validator.md`, `skills/setup-project/references/project-template.md`
- Create: `skills/review/references/stacks/react.md`, `skills/review/references/stacks/rust.md`

**Interfaces:**
- Consumes: the map rows superpowers requesting-code-review, mattpocock-skills code-review, supermatt code-review, megapowers independent-review, agent-protocols code-review-and-quality, zizi-skills code-quality, audit-suite audit-as-design-eng, audit-as-dx-eng, audit-as-ux-eng, audit-as-backend-eng, audit-as-frontend-eng, and dev-skills review.
- Produces: the stack files and `Outside reviewer:` line as named; validator protected subjects as named.

- [ ] **Step 1: Read** each row's source and the current files.
- [ ] **Step 2: Implement.**
  - lenses.md shared brief: a spec's silence is not permission — grade by what a reasonable user would get, and list what was set aside as out of scope (superpowers).
  - Correctness lens: an adversarial pass — break each assumption the change makes, look for masked failures (an empty result reused for an error, a swallowed error, an untouched twin path) and checks that pass silently (supermatt).
  - Standards and lean lens: a short code-smell list, each a labelled judgement call a written repo rule overrides (mattpocock); the same kind of work follows its nearest sibling's stages and names, and a second pattern for one job is a finding; prove code dead before calling it dead (zizi).
  - A change-size line (SKILL.md step 1 or 5): a change that mixes a refactor with new behaviour, or runs past about 1000 changed lines, hides bugs; suggest the split (agent-protocols).
  - A developer-experience check where a change adds a command, flag or config: errors say what, why and how to fix; help exists; a breaking change has a migration path (audit-suite dx). Fold into an existing lens rather than adding a fifth reviewer.
  - Design and accessibility lens: each new interactive element in each state (hover, focus, pressed, disabled, loading, empty, error) in each theme the project has (audit-suite design); read the change as a first-timer, a power user and an interrupted user (audit-suite ux).
  - validator.md: the protected subjects rule as named.
  - SKILL.md: step 1 reads the stack files as named; the outside reviewer as named (a short paragraph; app mode: skipped); the report's one ranked list keeps each finding's lens.
  - stacks/react.md and stacks/rust.md from audit-suite frontend-eng and backend-eng: only gotchas that stay specific to the stack (react: effects used as event handlers, stale closures, missing cleanup, barrel-import bloat; rust: a lock held across an await, unwrap in a helper, a child process never killed, and similar from the source).
  - project-template.md: the `Outside reviewer:` line.
  Keep SKILL.md under 9,000 bytes and lenses.md under 8,000 where possible; merge or trim existing lines to make room.
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 4: Docs.** none (Task 7).
- [ ] **Step 5: Commit** `feat(review): adversarial checks, protected subjects, stack files and an opt-in outside reviewer`.

### Task 3: audit

**Model:** strongest, because audit's read-only promise and its fix loop must hold.

**Files:**
- Modify: `skills/audit/SKILL.md`, `skills/audit/references/area-reviewer.md`, `skills/audit/references/fix-loop.md`

**Interfaces:**
- Consumes: the map rows supermatt improve-file-structure and refactor, agent-protocols code-simplification, audit-suite audit-as-perf-eng, audit-as-prod-readiness, full-audit, and dev-skills audit; the stack file names above (Task 2 creates them; audit links `../review/references/stacks/<stack>.md` by the rule, not a fixed file, so it doesn't depend on Task 2's content).
- Produces: nothing other tasks consume.

- [ ] **Step 1: Read** each row's source and the current files.
- [ ] **Step 2: Implement.**
  - SKILL.md: the target may be a written plan or brief before code: run only the priorities it touches, say why others were skipped, and raise an issue two reviewers share (full-audit). Step 3 passes the stack files the config's languages pick. App mode per the map's App-mode gaps row.
  - area-reviewer.md, holds under load: what grows and never shrinks after hours of use, what runs on every keystroke or event, which independent calls run one after another (perf-eng). Safe: write new data before deleting old, write a file to a temp file then rename, and check old code still reads new data after a rollback (prod-readiness).
  - Lean and structure: refactoring is a finding only when a change someone makes hits the friction; the default verdict is clean (refactor). File moves only for friction someone hits; paths can be contracts (imports, discovery, packaging), so keep them by default (improve-file-structure). Answer a "should we reorganize?" request with that rule.
  - fix-loop.md: a refactor fix needs tests covering the target first, goes in small commits, and a step that goes red is reverted (refactor); before removing code, find why it exists (callers, history), and a simplification that needs a test edited has changed behaviour, so revert it (code-simplification).
  Keep SKILL.md under 9,000 bytes.
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass.
- [ ] **Step 4: Docs.** none (Task 7).
- [ ] **Step 5: Commit** `feat(audit): plan audits, long-session and rollback checks, refactors only for friction`.

### Task 4: testing

**Model:** strongest, because test honesty rules guard every other skill.

**Files:**
- Modify: `skills/testing/SKILL.md`, `skills/testing/references/flaky-and-slow.md`
- Create: `skills/testing/references/llm-features.md`

**Interfaces:**
- Consumes: the map rows supermatt improve-tests and tdd, zizi-skills tdd-skill, agentic-council craftsman-e2e-testing, oracle-ai-evaluation and skeptic-edge-case-enumeration, and dev-skills testing.
- Produces: `llm-features.md` as named.

- [ ] **Step 1: Read** each row's source and the current files.
- [ ] **Step 2: Implement.**
  - SKILL.md: before changing untested code, pin what it does now — assert a known-wrong value, copy the actual value in, then break the code to prove the test covers it (supermatt tdd). Edge cases by kind: input limits, empty or stale data, double submits and two tabs, time zones and expiry, role changes mid-session (skeptic). End-to-end tests sign in and seed data through the API, not the screen, and drive only the journey under test (craftsman). Step 6's red check: run the test command green first, since a run that never ran also fails, and read the test count; restore a mutated file from a copy made first (or commit first), never `git checkout -- <file>`, which wipes uncommitted work (zizi, Conflict 31). A pointer to llm-features.md for a feature whose output comes from a model. Test first by default, seams in a brief or plan count as agreed (Conflict 8).
  - flaky-and-slow.md, trimming: never delete a test that is the only guard of a behaviour; keep regression, contract, money and auth tests; test our data, not the library (improve-tests). Fixed numbers become reasons (Conflict 16).
  - llm-features.md: a versioned set of common, edge and hostile examples grown from real failures, scored, with the check failing when the score drops; no fixed set size (oracle).
  Keep SKILL.md under 9,000 bytes.
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass.
- [ ] **Step 4: Docs.** none (Task 7).
- [ ] **Step 5: Commit** `feat(testing): characterization tests, edge cases by kind, restore from a copy, LLM-feature evals`.

### Task 5: debugging

**Model:** strongest, because the incident mode touches the Safety rules.

**Files:**
- Modify: `skills/debugging/SKILL.md`, `skills/debugging/references/techniques.md`

**Interfaces:**
- Consumes: the map rows supermatt diagnosing-bugs, megapowers systematic-debugging, agent-protocols incident-response-and-postmortems, zizi-skills debugging-and-error-recovery, and dev-skills debugging.
- Produces: nothing other tasks consume.

- [ ] **Step 1: Read** each row's source and the current files.
- [ ] **Step 2: Implement.**
  - SKILL.md: a live-incident section — when users are affected now, first stop the harm with a reversible step (roll back, turn a flag off) and save logs and state before they rotate, then find the cause; a deploy, rollback or production change is the owner's to run unless a config line allows it (house rules), so hand them the step (agent-protocols, Conflict 30). Check the instrument first: prove a detector on a known-good case and read the test count (zizi). A theory must explain every observation (zizi). When a sandbox or permission layer could explain a failure, check outside it before calling a dependency broken; after a fix, test sibling paths that share the cause (megapowers).
  - techniques.md: match the symptom against known bug classes (time zones, encoding, caching, test pollution) and treat uncommitted work as a suspect before committed code (supermatt).
  App mode per the map row: hand the owner each probe and read back the output. Keep SKILL.md under 9,500 bytes.
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass.
- [ ] **Step 4: Docs.** none (Task 7).
- [ ] **Step 5: Commit** `feat(debugging): live-incident mode, instrument check, bug classes and sibling paths`.

### Task 6: retro, merge conflicts and plan review

**Model:** mid-tier, because each change is a short clause or reference in an existing pattern.

**Files:**
- Modify: `skills/retro/SKILL.md`, `skills/retro/references/where-lessons-go.md`, `skills/ship/SKILL.md`, `skills/build/SKILL.md`, `skills/plan/SKILL.md`
- Create: `skills/ship/references/merge-conflicts.md`

**Interfaces:**
- Consumes: the map rows supermatt retro, claude-md-management claude-md-improver, dev-skills retro, mattpocock-skills and supermatt resolving-merge-conflicts, zizi-skills adversarial-review.
- Produces: merge-conflicts.md as named.

- [ ] **Step 1: Read** each row's source and the current files.
- [ ] **Step 2: Implement.**
  - where-lessons-go.md: smells 7 and 8 as named (check each command and path against the repo, then fix or cut; generic advice any project would get is cut); two steering files that contradict each other outrank a stale one, and a file's source is traced before editing, since a tool-written copy gets overwritten (supermatt retro). Every "six smells" becomes "eight smells". Agent files still never grow (Conflict 22).
  - merge-conflicts.md: before resolving, read why each side changed the hunk (commits, pull requests, issues); keep both intents where possible, invent no new behaviour, then run the checks; abort when the owner asks or the merge was a mistake; stop and ask when the intents clash on an owner decision (Conflict 14). Merge, never rebase-then-force-push (house rules). App mode: give the resolved hunks as text.
  - ship/SKILL.md and build/SKILL.md (the parallel-group conflict sentence): one pointer each to merge-conflicts.md.
  - plan/SKILL.md step 5: when a plan is reviewed by two readers, a technical point both agree on and a check confirms is settled; only real choices (risk, money, scope) go to the owner (zizi adversarial-review).
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass.
- [ ] **Step 4: Docs.** none (Task 7).
- [ ] **Step 5: Commit** `feat(retro,ship,plan): agent-file smells, merge conflicts by intent, plan-review agreement`.

### Task 7: Credits, docs and the "after" runs

**Model:** mid-tier, because it writes from the task reports.

**Files:**
- Modify: `CREDITS.md`, `CHANGELOG.md`, `README.md`, `AGENTS.md`, `tests/scenarios/quality/README.md` (results)

- [ ] **Step 1: Credits.** From Tasks 2 to 6's `Credits:` blocks, add each to CREDITS.md's table and per-release list in the existing shape; Apache-2.0 sources keep their attribution line.
- [ ] **Step 2: CHANGELOG** Unreleased lines, one per skill changed, plus the config line. README.md and AGENTS.md: only where they describe what changed (the config's prose sweep list).
- [ ] **Step 3: After runs.** All five scenario runs on the phase branch head, then `check.sh`; record before and after counts in the scenario README.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Commit** `docs(consolidation): phase 5 credits, changelog and scenario results`.

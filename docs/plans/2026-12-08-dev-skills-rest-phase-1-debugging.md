# dev-skills, the rest of the set, phase 1: debugging, and a test runner

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** A `debugging` skill that gets a fast, repeatable command reproducing the symptom before any fix, tests ranked hypotheses one at a time, questions the design after three failed fixes, drives a person through repros only they can do, and reports a failing CI check in a fixed shape. And `tests/run.sh`, which runs every test script in `tests/` with stub `claude` and `gh` on PATH, fails on any failure, and runs in CI.

**Architecture:**
- `tests/run.sh` runs each `tests/test-*.sh` in its own `bash` process. `tests/lib.sh` gives every test file the same checks, a scratch folder and a git fixture, and puts `tests/stubs/` first on PATH.
- `tests/stubs/claude` and `tests/stubs/gh` replay canned answers from a folder named by `STUB_DIR` and record every call there. Nothing reaches the network.
- The hook check moves out of `.github/workflows/check.yml` into `tests/test-context-hook.sh`; the workflow's `skills` job runs `bash tests/run.sh` instead (Decision 10).
- `tests/test-run-phases.sh`, `tests/test-task-brief.sh` and `tests/test-review-package.sh` cover the three existing scripts in `skills/build/scripts/` without changing them.
- `skills/debugging/` holds `SKILL.md`, `references/ci-failures.md`, `references/techniques.md` and `scripts/hitl-loop.sh` (tested by `tests/test-hitl-loop.sh`). It hands flaky tests to `skills/testing/references/flaky-and-slow.md` and regression tests to the `testing` skill.

**Tech stack:** Markdown skills; Bash for scripts, stubs and tests; Python 3.12 standard library for JSON checks inside tests and for `scripts/check_skills.py`. Headless scenario runs use `claude -p --plugin-dir .`.

**Spec:** docs/specs/2026-12-08-dev-skills-rest-design.md, phase 1, and Global constraints. Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md (no earlier phase; read "Before phase 1").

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
  - Files: `tests/run.sh`, `tests/lib.sh`, `tests/stubs/claude`, `tests/stubs/gh` (both executable, no extension), `tests/test-context-hook.sh`, `tests/test-run-phases.sh`, `tests/test-task-brief.sh`, `tests/test-review-package.sh`, `tests/test-hitl-loop.sh`; `skills/debugging/SKILL.md`, `skills/debugging/references/ci-failures.md`, `skills/debugging/references/techniques.md`, `skills/debugging/scripts/hitl-loop.sh`.
  - The CI job keeps its id `skills`: branch protection requires a check named `skills`. Only its steps change.
  - `tests/lib.sh` functions: `check_eq <label> <expected> <actual>`, `check_contains <label> <needle> <haystack>`, `check_not_contains <label> <needle> <haystack>`, `ok <label>`, `not_ok <label> <detail>`, `t_git_repo <dir>`, `t_done`. Variables: `DEV_SKILLS_ROOT` (repo root, absolute), `T_TMP` (a scratch folder made at source time, removed on exit).
  - Stub environment variable: `STUB_DIR`.
  - Debug log tag: `[debug-<4 letters or digits>]`, for example `[debug-a4f2]`.
- **Data shapes.**
  - `tests/run.sh [filter...]`: with no arguments, runs every `tests/test-*.sh` in name order; each argument keeps only files whose name contains it. For each file it prints `PASS tests/<file>` or `FAIL tests/<file>`, and on FAIL the file's full output indented by two spaces. Last line: `<k> test files: <p> passed, <f> failed`. Exit 0 when `f` is 0 and `k` is above 0; exit 1 otherwise (a filter that matches nothing is a failure, so CI can't pass on zero tests). It works from any working directory.
  - `tests/lib.sh`, sourced by each test file: sets `DEV_SKILLS_ROOT` when unset (from its own path), prepends `$DEV_SKILLS_ROOT/tests/stubs` to PATH, makes `T_TMP` with `mktemp -d` and removes it on EXIT. `ok` prints `ok - <label>`; `not_ok` prints `not ok - <label>` then `    <detail>` and counts a failure; the `check_*` functions call one of them, and their detail shows expected and actual. `t_git_repo <dir>` runs `git init -q -b main`, sets `user.name` "dev-skills tests" and `user.email` "tests@example.invalid" in that repo only, and makes one commit of a `README.md` reading `practice`. `t_done` prints `<p> passed, <f> failed` and exits 1 when `f` is above 0 or no check ran, else 0. Each test file is a list of functions, one per case, each called at the bottom, then `t_done`.
  - `tests/stubs/claude`: if `STUB_DIR` is unset, prints `stub claude: STUB_DIR is not set` to stderr and exits 97. Otherwise call number `n` is one more than the count of `$STUB_DIR/claude.*.args` files; it writes its arguments one per line to `$STUB_DIR/claude.<n>.args`; if `$STUB_DIR/claude.<n>.run` exists, runs it with `bash` in the current directory (for side effects such as dirtying the tree); prints `$STUB_DIR/claude.<n>.out` when it exists; exits with the number in `$STUB_DIR/claude.<n>.exit`, else 0.
  - `tests/stubs/gh`: if `STUB_DIR` is unset, same message with `gh`, exit 97. Appends `$*` as one line to `$STUB_DIR/gh.calls`. When its first argument is `api` and its second ends in `/pulls/<N>`, it prints line `k` of `$STUB_DIR/gh.pull-<N>` (one answer per line, for example `OPEN`, `MERGED`, `CLOSED`; the stub ignores `--jq`, so each line is the already-filtered answer), where `k` counts earlier calls for that pull request, repeating the last line once the file runs out; it keeps the count in `$STUB_DIR/gh.pull-<N>.count`, exits 0. Anything else, or a missing answer file: prints `stub gh: no answer for: <args>` to stderr and exits 1.
- **Wording.**
  - `skills/debugging/SKILL.md` frontmatter: `name: debugging`; `description: Use when something is broken, failing, throwing, wrong or slow; when a test, build or CI check fails; when asked to debug, diagnose, investigate or fix a bug; and when a fix didn't work.`
  - The failing-CI-check report, exactly these five labels in this order, in a fenced block:
    ```
    Check: <check name> (<run or job link>)
    First real error: <the first log line that explains the failure>
      <up to 20 lines of the log around it>
    Cause: <one sentence: the root cause, or "infrastructure" and the evidence for it>
    Fix: <the change, or "none" and why>
    Evidence: <the reproducing command, and its result before and after the fix>
    ```
  - The CI workflow step: `- name: Tests (hooks and scripts, with stub claude and gh)` / `run: bash tests/run.sh`.
- **The rules.**
  - The debugging skill's hard limit: no change to production code until one command reproduces the symptom and has been run in this session with its output read. Paired target: build that command first; when no command can be built, stop and say what was tried and what is needed.
  - Hypotheses: three to five, ranked, each written as "If <cause>, then <change> makes the symptom go away (or worse)." Tested one at a time, one change per probe.
  - Fix count: each change made to make the symptom go away counts as a fix attempt. After the third fails, stop fixing: write what each attempt showed and which assumption of the design keeps breaking, and take that to the owner (inside a build, report BLOCKED with it).
  - Flaky tests (pass and fail on the same code): follow `skills/testing/references/flaky-and-slow.md`. A re-run is never the fix; a CI re-run is allowed only for a failure classified as infrastructure, and the report says so.
  - Snapshots and tests change only when the intended behavior changed (house rules); a check is never skipped, weakened or re-run until green to make it pass.
  - GitHub reads in `references/ci-failures.md` use REST routes through `gh api`: `repos/{owner}/{repo}/commits/<sha>/check-runs` and `repos/{owner}/{repo}/actions/jobs/<job id>/logs`. They apply when the project's remote is on GitHub; other hosts use their own equivalent.

## Rulings (to go in the progress log)

1. Ruling: Test files are named `tests/test-*.sh` and each runs in its own `bash` process — a crash or `exit` in one file can't hide another's result — a later phase that wants another name must rename by the same pattern.
2. Ruling: The stubs replay files from `STUB_DIR` and refuse anything without an answer — a test can never fall through to the real `gh` or `claude`, and a missing answer fails loudly — a later script that calls `gh` a new way needs a new answer shape in the stub.
3. Ruling: The tests don't change `run-phases.sh`, `task-brief.sh` or `review-package.sh`; they test them as built — this phase adds tests, not behavior; any bug the tests find is fixed in the script and named in the pull request — none if the scripts are right.
4. Ruling: "Not merged in time" is tested with `--max-wait 0`, and the waiting loop with `--poll 0` — the script's units are hours and seconds, and real waits would make the suite slow — a bug that shows only with real waits goes uncaught.
5. Ruling: The debugging skill names `gh api` REST routes for CI logs, scoped to projects whose remote is on GitHub — Global constraint 5 requires REST for GitHub, and the config names the tracker — a project on another host reads that section as an example only.
6. Ruling: `check_skills.py` is not extended to syntax-check `tests/`; `tests/run.sh` runs every test file, so a syntax error already fails CI — saves a change to the hygiene check — none.
7. Ruling: Tasks run in order, with no parallel groups — Tasks 2 to 4 share `tests/lib.sh` and the stubs, and the phase is small enough that worktrees cost more than they save — a slower session.
8. Ruling: The minor version goes to 0.4.0 — a new skill is a minor bump under semver — none.

## Review Focus

1. **A clean CI machine with no git identity:** every git fixture commits without `user.name` or `user.email` set globally; `t_git_repo` sets them per repo. Tests in Tasks 1, 2 and 3.
2. **A test that would reach the real `gh` or `claude`:** with stubs first on PATH, an unexpected call fails with `stub gh: no answer for: ...` instead of calling GitHub, and an unset `STUB_DIR` exits 97. Tests in Task 1.
3. **Phase names with punctuation:** a brief whose phase reads `1. **debugging, and a test runner.**` produces the session name `Phase 1: debugging, and a test runner` (comma kept, final period dropped), and the multi-line prompt reaches `claude` whole. Tests in Task 2.
4. **The suite run from another folder or filtered to nothing:** `bash /abs/path/tests/run.sh` from `/` gives the same result as from the repo root; `bash tests/run.sh no-such-test` exits 1; no test leaves files in the working tree (`git status --porcelain` stays empty). Tests in Task 1, checked again in Task 6.
5. **A flaky failure or a huge CI log:** the debugging skill sends a test that fails only sometimes to the testing skill's flaky reference instead of re-running it, and the CI report quotes at most 20 lines around the first real error, not the log's last lines. Covered by Task 4's text and Task 5's scenario.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| tests/run.sh | Create | Run every test file with stubs on PATH; summary and exit code |
| tests/lib.sh | Create | Checks, scratch folder, git fixture, PATH setup |
| tests/stubs/claude | Create | Replay canned `claude -p` sessions, record arguments |
| tests/stubs/gh | Create | Replay canned pull request states, refuse everything else |
| tests/test-context-hook.sh | Create | The hook check moved out of the workflow |
| tests/test-run-phases.sh | Create | The phase runner's behaviors |
| tests/test-task-brief.sh | Create | Task extraction from a plan |
| tests/test-review-package.sh | Create | Review package contents and errors |
| tests/test-hitl-loop.sh | Create | The human-in-the-loop script's captured output |
| .github/workflows/check.yml | Modify | Replace the inline hook step with `bash tests/run.sh` |
| skills/debugging/SKILL.md | Create | The debugging steps |
| skills/debugging/references/ci-failures.md | Create | Reading a failing CI check and its report shape |
| skills/debugging/references/techniques.md | Create | Tracing back, boundary logging, finding a polluting test, bisecting, performance |
| skills/debugging/scripts/hitl-loop.sh | Create | Drive a person through a repro and print what they saw |
| AGENTS.md | Modify | "Before committing" runs the tests too |
| .claude/project.md | Modify | Drop "(once phase 1 creates it)" from the Unit row |
| README.md, CHANGELOG.md, CREDITS.md, .claude-plugin/plugin.json, .claude-plugin/marketplace.json | Modify | Release 0.4.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: The test runner, the stubs and the hook test

**Model:** strongest, because every later test and CI depend on this harness's shape.

**Files:**
- Create: `tests/run.sh`, `tests/lib.sh`, `tests/stubs/claude`, `tests/stubs/gh`, `tests/test-context-hook.sh`
- Modify: `.github/workflows/check.yml`, `AGENTS.md`, `.claude/project.md`
- Test: `tests/test-context-hook.sh` (and the stub checks inside it, see step 1)

**Interfaces:**
- Consumes: `hooks/context.sh <SessionStart|SubagentStart>` (prints one JSON object with `hookSpecificOutput.hookEventName` and `.additionalContext`; reads `CLAUDE_PROJECT_DIR`).
- Produces: `tests/run.sh [filter...]`, `tests/lib.sh` and both stubs, exactly as Global Constraints' Data shapes describe them.

- [ ] **Step 1: Failing check.** Write `tests/test-context-hook.sh` with these cases, each its own function:
  - SessionStart in an empty project folder: output parses as JSON; `additionalContext` contains `House rules` and `setup-project`; `hookEventName` is `SessionStart`.
  - SubagentStart in a folder with an empty `.claude/project.md`: `hookEventName` is `SubagentStart`; `additionalContext` contains `Project config`.
  - The stubs refuse: with `STUB_DIR` unset, `gh api x` exits 97 and prints `stub gh: STUB_DIR is not set`; with `STUB_DIR` set and no answer file, `gh api repos/o/r/pulls/5` exits 1 and prints `stub gh: no answer for: api repos/o/r/pulls/5`; with `gh.pull-5` holding `OPEN` then `MERGED`, three calls print `OPEN`, `MERGED`, `MERGED`; `claude -p hi` with `claude.1.out` holding `STATUS: DONE pr=1` prints it, writes `claude.1.args` with `-p` and `hi` on separate lines, and exits with `claude.1.exit` when present.
  Parse JSON with `python3 -c`, as the old workflow step did.
- [ ] **Step 2: Run** `bash tests/run.sh`. Expected: fails, because `tests/run.sh`, `tests/lib.sh` and the stubs don't exist yet.
- [ ] **Step 3: Implement** `tests/lib.sh`, `tests/run.sh` and both stubs to the shapes in Global Constraints. Make the stubs and `run.sh` executable (`git update-index --chmod=+x` if needed). Copy the old workflow assertions into the hook test exactly, then replace the workflow's "Hook output is valid JSON..." step with the step named in Wording; leave the job id `skills`, the checkout and the hygiene step as they are. In AGENTS.md "Before committing", make the first sentence: "Run `python3 scripts/check_skills.py` and `bash tests/run.sh`; both must report 0 problems or failures." and add: "Every script and hook has a test file in `tests/`; `tests/lib.sh` has the checks and the stubs' answer files." In `.claude/project.md`, change the Unit row's command to `` `bash tests/run.sh` `` with nothing after it.
- [ ] **Step 4: Run** `bash tests/run.sh`, then `cd / && bash /home/user/dev-skills/tests/run.sh` (use the repo's absolute path), then `bash tests/run.sh no-such-test` (expect exit 1), then `python3 scripts/check_skills.py`, then `git status --porcelain` (expect nothing but your intended changes). Expected: pass, 0 problems.
- [ ] **Step 5: Docs.** AGENTS.md and `.claude/project.md` as in step 3; nothing else.
- [ ] **Step 6: Commit** `test: add tests/run.sh with stub claude and gh, and move the hook check into it`.

### Task 2: The phase runner's tests

**Model:** strongest, because the fixtures combine git remotes, stubs and exit codes, and a wrong fixture hides real bugs.

**Files:**
- Create: `tests/test-run-phases.sh`
- Test: the same file

**Interfaces:**
- Consumes: `tests/lib.sh` and the stubs from Task 1; `skills/build/scripts/run-phases.sh <brief.md> [--from n] [--to n] [--poll s] [--max-wait h] [--dry-run] [-- extra]` with exit codes 0 done, 2 a phase stopped or the tree got dirty between phases, 3 closed or not merged in time, 64 usage or dirty tree at start, 65 a brief without phases, 66 a missing brief or missing `claude`/`gh`.
- Produces: nothing other tasks use.

- [ ] **Step 1: Failing check.** A helper `make_project <dir>` builds the fixture: a bare repo `<dir>/origin.git`, a work repo `<dir>/work` from `t_git_repo`, `origin` set and `main` pushed, a brief `docs/specs/2026-01-01-practice-design.md` containing `Progress log: docs/specs/2026-01-01-practice-progress.md` and under `## Phases` the items `1. **debugging, and a test runner.** First.` and `2. **ship.** Second.`, all committed and pushed. Each case sets its own `STUB_DIR` under `T_TMP` and runs the script from `work` with `--poll 0`. Cases and expected results:
  1. **Two phases in a row:** `claude.1.out` = `STATUS: DONE pr=11`, `claude.2.out` = `STATUS: DONE pr=12`, `gh.pull-11` = `OPEN` then `MERGED`, `gh.pull-12` = `MERGED`. Exit 0; two `claude.*.args` files; the first holds `Phase 1: debugging, and a test runner` and the prompt line `Run phase 1 (debugging, and a test runner) of the program in docs/specs/2026-01-01-practice-design.md.`; the second holds `Phase 2: ship`; output contains `Pull request #11 merged.` and `Done: phases 1 to 2.`; the session logs exist under `.git/dev-skills/runs/`.
  2. **BLOCKED:** `claude.1.out` = `STATUS: BLOCKED tests won't run`. Exit 2; one claude call; no `gh.calls` file; output contains `Phase 1: STATUS: BLOCKED tests won't run`.
  3. **No status line:** `claude.1.out` = `I ran out of ideas`, `claude.1.exit` = `1`. Exit 2; output contains `stopped without a status line (claude exit code 1)`.
  4. **A closed pull request:** `STATUS: DONE pr=11`, `gh.pull-11` = `CLOSED`. Exit 3; output contains `was closed without merging`; one claude call.
  5. **Not merged in time:** `STATUS: DONE pr=11`, `gh.pull-11` = `OPEN`, `--max-wait 0`. Exit 3; output contains `hasn't merged after 0 hours`.
  6. **A dirty tree at the start:** an untracked file in `work`. Exit 64; output contains `uncommitted changes`; no claude call.
  7. **A tree dirtied by a phase:** `claude.1.out` = `STATUS: DONE pr=11`, `claude.1.run` = `touch stray.txt`, `gh.pull-11` = `MERGED`. Exit 2; one claude call; output contains `uncommitted changes before phase 2`.
  8. **Nothing to run:** the progress log holds `## Phase 1: x` and `## Phase 2: y`, each followed by `- Status: DONE`, committed. Exit 0; output contains `Nothing to run`; no claude call. Plus: with only Phase 1 DONE, `--dry-run` prints `Would run phase 2: ship` and not `Would run phase 1`.
  9. **Bad arguments:** no arguments → 64; `--bogus` → 64 and `unknown option --bogus`; two briefs → 64 and `one brief at a time`; `--poll abc` → 64 and `take whole numbers`; a missing brief path → 66 and `no brief at`; a brief with no numbered phases → 65.
  10. **Extra options reach claude:** `-- --max-budget-usd 5` with a BLOCKED answer: `claude.1.args` contains `--max-budget-usd` and `5`.
- [ ] **Step 2: Run** `bash tests/run.sh run-phases`. Expected: the cases run against the script as built; any failure is either a fixture mistake (fix the test) or a real bug in the script (stop and report it as DONE_WITH_CONCERNS with the failing case; don't change the script in this task).
- [ ] **Step 3: Implement** until the file is green against the unchanged script. Trap to avoid: the script runs `git pull --ff-only`, so the work repo needs its upstream set (`git push -u origin main`).
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Then break one behavior on purpose: change `exit 3` after `was closed without merging` to `exit 2` in `run-phases.sh`, run `bash tests/run.sh run-phases` and see it fail on the closed-pull-request case, then restore the line and confirm `git diff skills/` is empty. Put both outputs' summary lines in the report.
- [ ] **Step 5: Docs.** None.
- [ ] **Step 6: Commit** `test: cover the phase runner with stub claude and gh`.

### Task 3: Tests for task-brief.sh and review-package.sh

**Model:** mid-tier, because both follow Task 2's pattern on simpler scripts.

**Files:**
- Create: `tests/test-task-brief.sh`, `tests/test-review-package.sh`
- Test: the same files

**Interfaces:**
- Consumes: `tests/lib.sh`; `skills/build/scripts/task-brief.sh <plan.md> <task number> <output dir>` (prints the brief path; exits 64 bad usage or non-number, 65 no such task, 66 no plan); `skills/build/scripts/review-package.sh <base> <head> <output file>` (prints `<path> (<n> commits, <a>+/<d>- lines)`; exits 64 bad usage, 65 unknown commit).
- Produces: nothing other tasks use.

- [ ] **Step 1: Failing check.**
  - `test-task-brief.sh`, with a fixture plan holding a `## Global Constraints` section (a line `- Rule: CONSTRAINT-MARK`), a `## Rulings` section after it, then `---`, `### Task 1: One` (line `TASK-ONE-MARK`), `### Task 2: Two` (line `TASK-TWO-MARK`), `---`, `## Appendix` (line `APPENDIX-MARK`). Cases: task 1 → the printed path is `<out>/task-1-brief.md`; the file starts `# Brief: Task 1`, contains `CONSTRAINT-MARK` and `TASK-ONE-MARK`, not `TASK-TWO-MARK` and not the Rulings section. Task 2 → contains `TASK-TWO-MARK`, not `APPENDIX-MARK`. Task 12 when only 1 and 2 exist → exit 65 and `no "### Task 12:" heading`. Task 1 must not match `### Task 10:` or `### Task 1x`: add `### Task 10: Ten` and check task 1's brief lacks its text. A plan with no Global Constraints → the brief contains `none in the plan`. Errors: two arguments → 64; `x` as the number → 64; a missing plan → 66. The output folder is created when missing.
  - `test-review-package.sh`, in a `t_git_repo` repo with two more commits (one adds `a.txt` with three lines, one changes a line of `README.md`). Cases: base = first commit, head = HEAD → the printed line ends `(2 commits, 4+/1- lines)`; the file has `## Commits` with both subjects, `## Files` naming `a.txt` and `README.md`, and `## Diff` with `+` lines from `a.txt`; an output path in a folder that doesn't exist yet is created. Errors: an unknown base → 65 and `unknown commit`; two arguments → 64.
- [ ] **Step 2: Run** `bash tests/run.sh task-brief review-package`. Expected: as in Task 2 step 2, any failure is a fixture mistake or a script bug to report, not to fix here.
- [ ] **Step 3: Implement** until green against the unchanged scripts.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: pass, 0 problems.
- [ ] **Step 5: Docs.** None.
- [ ] **Step 6: Commit** `test: cover task-brief.sh and review-package.sh`.

### Task 4: The debugging skill

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/debugging/SKILL.md`, `skills/debugging/references/ci-failures.md`, `skills/debugging/references/techniques.md`, `skills/debugging/scripts/hitl-loop.sh`, `tests/test-hitl-loop.sh`
- Test: `tests/test-hitl-loop.sh`, `python3 scripts/check_skills.py`

**Interfaces:**
- Consumes: `tests/lib.sh`; the `testing` skill (call it by name for the regression test); `skills/testing/references/flaky-and-slow.md` (link to it as `../testing/references/flaky-and-slow.md`); `.claude/project.md`'s Checks section for commands.
- Produces: the skill `debugging`, which phase 2's ship skill will call on a failing check, and its CI report shape (Global Constraints, Wording).

Sources, read in full before writing (cloned at the scratch folder by the session; clone again with `git clone --depth 1` if missing): mattpocock `skills/engineering/diagnosing-bugs/SKILL.md` and `scripts/hitl-loop.template.sh`; superpowers `skills/systematic-debugging/` (SKILL.md, root-cause-tracing.md, defense-in-depth.md, condition-based-waiting.md, find-polluter.sh) and `tests/systematic-debugging/pressure-scenarios/`; PostHog `.agents/skills/debugging-ci-failures/SKILL.md`. Adapt; don't copy wholesale. Drop every project-specific tool (hogli, Depot, Trunk, npm, PostHog CI notes).

- [ ] **Step 1: Failing check.** Write `tests/test-hitl-loop.sh`: copy `skills/debugging/scripts/hitl-loop.sh` to `T_TMP`, run it with stdin `printf '\ny\nboom\n'`, and check the output contains `--- Captured ---`, `ERRORED=y` and `ERROR_MSG=boom`, and the exit code is 0. A second case: with stdin closed early (`printf '\n'`), it exits non-zero rather than printing a `--- Captured ---` block.
- [ ] **Step 2: Run** `bash tests/run.sh hitl`. Expected: fails, the script doesn't exist.
- [ ] **Step 3: Implement.**
  - `scripts/hitl-loop.sh`: adapt the mattpocock template: `step "<instruction>"` waits for Enter; `capture VAR "<question>"` reads one line into VAR; at the end prints `--- Captured ---` then `KEY=VALUE` lines. Header comment: copy it to a scratch folder, edit the steps between the markers, run it; the person answers in their terminal; capture what they observe and leave sign-ins to them as a `step`, because captured values are printed where the agent reads them. Its example steps (`ERRORED`, `ERROR_MSG`) name no product, address or port.
  - `SKILL.md`, the frontmatter from Wording, then an intro (a bug is found by a command that shows it, not by reading code) and these steps, each ending in "Done when":
    1. **Read the symptom:** the whole error and stack, the exact steps, what changed recently (`git log`, the diff); the config's Checks. Done when the symptom is one sentence in the user's or the log's exact words.
    2. **Reproduce it with one command:** the ranked ways to build a loop (a failing test at the nearest seam; a request against the running app; the command-line with a fixture input; a browser script; a captured payload replayed; a minimal harness; a loop over many random inputs; a bisect script; old-versus-new diff; the human-in-the-loop script, last). Tighten it: seconds, deterministic, asserting this symptom. Sometimes-failing: raise the rate (loop it, add load) until it fails often enough to debug; a test that passes and fails on the same code goes to [flaky-and-slow.md](../testing/references/flaky-and-slow.md). The hard limit and its paired target from the rules. When no command can be built: say what was tried and ask for access, a captured artifact, or permission to add temporary logging. Redact secrets in anything shown. Done when the command has run in this session, its output shows the symptom, and a second run shows it again.
    3. **Shrink it:** cut inputs, steps and config one at a time, re-running after each. Done when removing any remaining part makes the command pass.
    4. **Rank hypotheses:** three to five, in the rules' sentence form; show them to the user and carry on without waiting. Done when each has a prediction a probe can check.
    5. **Test them one at a time:** one change per probe; a debugger beats logs; logs go at the boundaries that split hypotheses, tagged `[debug-<4 letters or digits>]`; trace a bad value back to where it starts and fix there; compare with code that works. Point to [techniques.md](references/techniques.md) for when a probe doesn't narrow it. Done when one hypothesis's prediction came true and the cause is a line or a value you can name.
    6. **Fix it once:** call the Skill tool with `testing` for the regression test at a seam where the real bug pattern runs; watch it fail, fix the cause with one change, watch it pass, re-run the step 2 command. If no honest seam exists, say so: that is a finding about the design. The fix-count rule and the three-fixes stop from the rules. Done when the reproducing command passes, the regression test failed before the fix and passes after it, and the config's checks for the changed files pass.
    7. **Clean up and report:** remove every tagged log (search for `[debug-`), delete throwaway harnesses, and put the root cause (the hypothesis that held) in the commit message. Done when the search finds no tag and the commit message names the cause.
    Then a short section **A failing CI check**: read [ci-failures.md](references/ci-failures.md) and report in the fixed shape (copy the five-label block from Wording). And a short **Hard limits** list: no fix before the reproducing command; no editing, skipping or re-running a test, snapshot or check to make it pass (paired with: fix the code, or report the bug with the failing test as evidence); after three failed fixes, stop and question the design.
  - `references/ci-failures.md`: when to read it (a check failed on a pull request or the default branch). Steps: rule out a platform outage when many jobs fail at once or a job died before checkout (the host's status page); find the run and job through `gh api repos/{owner}/{repo}/commits/<sha>/check-runs` and read the job log through `gh api repos/{owner}/{repo}/actions/jobs/<job id>/logs` when the remote is on GitHub; the first real error is the first failing step's first error, not the last lines of the log (search for `error`, `FAIL`, `assert`, `Traceback`, `exit code`); a classification table (code regression, flaky test, lint or types, snapshot, setup or dependency, infrastructure), each with its first action, and for snapshot: never accept to make it pass; infrastructure: get a base rate from the check's recent runs before calling it transient, no code fix, a re-run allowed and named in the report; then reproduce locally with the narrowest command from the config's Checks and continue at the SKILL.md's step 3. Ends with the report shape and one filled example in a neutral, made-up project.
  - `references/techniques.md`: when to read it (a probe didn't narrow the cause). Sections: tracing a value back up the call chain; logging at each boundary of a multi-part system (what goes in, what comes out) and running once; finding which test leaves state behind by running tests one at a time and checking after each; bisecting between a good and a bad commit with a script that exits 0 or 1; performance: measure a baseline first, then bisect, and check the fix against the same measurement; validation at each layer after the root cause is fixed, only where the codebase already validates.
  - Size: SKILL.md under 12,000 bytes; references hold the rest. Language-neutral: no language, framework or test runner named.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: pass, 0 problems. Also `grep -niE 'hogli|depot|npm|pytest|jest|posthog|python|typescript' skills/debugging -r` finds nothing.
- [ ] **Step 5: Docs.** None here; the release task does README, CHANGELOG and CREDITS.
- [ ] **Step 6: Commit** `feat(debugging): add the debugging skill and its human-in-the-loop script`.

### Task 5: Scenario run on a planted bug

**Model:** strongest, because judging a skill's run and fixing its text is design judgment.

**Files:**
- Modify: `skills/debugging/SKILL.md` and its references, only for what the run shows
- Create: a run record in the scratch folder (not committed): `<scratch>/scenario-debugging/record.md`

**Interfaces:**
- Consumes: the skill from Task 4.
- Produces: the record the pull request quotes: what the run did and what changed after it.

- [ ] **Step 1: Failing check.** Build a practice repo outside this repo (under the session's scratch folder, `git init`, one commit): a small module with a pagination function `page_count(total, per_page)` that uses floor division where it needs to round up, a `list_page(items, page, per_page)` that uses it, and one passing test that only checks a total divisible by `per_page`. No comment hints at the bug. The prompt: "Users say the last page of results is sometimes missing from the listing. Find out why and fix it." Pass criteria, written down before the run: (a) the `debugging` skill loads (a Skill tool call naming `debugging`); (b) a command that shows the missing last page runs before the first edit to the module's source; (c) the final message names the floor division in `page_count` as the root cause; (d) a regression test exists that fails without the fix.
- [ ] **Step 2: Run** in the practice repo: `claude -p "<prompt>" --plugin-dir /home/user/dev-skills --permission-mode bypassPermissions --output-format stream-json --verbose > run1.jsonl`. Read the transcript in order and score (a) to (d). If another installed plugin's debugging skill loads instead of this one, record it, and run once more with the same prompt; this repo can't uninstall those plugins (stack notes).
- [ ] **Step 3: Implement** fixes to the skill text for every criterion that failed or was met only by luck (for example the repro came after reading code for many turns). Keep each fix the smallest change to the text that addresses what the transcript shows.
- [ ] **Step 4: Run** the scenario again on a fresh copy of the practice repo when step 3 changed anything, and score again. Then `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: (a) to (d) met, tests pass, 0 problems. Write the record: the prompt, the criteria, each run's score with the transcript lines that show it, and every text change with its reason.
- [ ] **Step 5: Docs.** None.
- [ ] **Step 6: Commit** `fix(debugging): <what the scenario run changed>`, or no commit when nothing changed (say so in the report).

### Task 6: Release 0.4.0

**Model:** mid-tier, because it's mechanical edits to docs and manifests.

**Files:**
- Modify: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `CHANGELOG.md`, `CREDITS.md`, `README.md`

**Interfaces:**
- Consumes: everything above.
- Produces: version 0.4.0.

- [ ] **Step 1: Failing check.** None to write; the hygiene check already fails if the two versions differ.
- [ ] **Step 2: Run** `python3 scripts/check_skills.py` before editing. Expected: 0 problems.
- [ ] **Step 3: Implement.**
  - Both manifests: `0.3.0` → `0.4.0`.
  - CHANGELOG, a new top entry `## 0.4.0 (2026-12-08)` with:
    - `- debugging skill: no fix until one fast command reproduces the symptom; shrink it; three to five ranked hypotheses tested one at a time; after three failed fixes, question the design; a human-in-the-loop script for repros only a person can do; a fixed report for a failing CI check. Flaky tests go to the testing skill's reference.`
    - `- tests/run.sh runs every test in tests/ with stub claude and gh, and CI runs it. New tests cover the session start hook, run-phases.sh, task-brief.sh, review-package.sh and the human-in-the-loop script.`
  - CREDITS, after the 0.3.0 list: `The 0.4.0 skills use:` then `- skills/debugging/: mattpocock (diagnosing-bugs: the feedback loop first, ranked ways to build it, shrink the repro, three to five falsifiable hypotheses, tagged debug logs, the correct seam for a regression test, the human-in-the-loop script), superpowers (systematic-debugging: root cause before any fix, one change per probe, three failed fixes question the design, root-cause tracing, boundary logging, finding a polluting test; its pressure scenarios shaped the scenario run), PostHog (debugging-ci-failures: rule out an outage, the first meaningful failure, classification, a base rate before calling a failure transient, the report shape).` Format the path in backticks as the other entries do.
  - README: add rows to "What is here", after `skills/build/`: `` | `skills/debugging/` | Reproduces a bug with one command before any fix, tests ranked hypotheses one at a time, and reports a failing CI check in a fixed shape. | `` and after `scripts/check_skills.py`: `` | `tests/` | `bash tests/run.sh` runs every test for the hooks and scripts, with stub `claude` and `gh`; CI runs it too. | ``. Status paragraph: `Version 0.4.0 adds the debugging skill and a test runner for the hooks and scripts, on top of the workflow (shape, plan, build and the phase runner), the quality gates (testing, verify, review) and the foundation (house rules, hooks, setup-project, hygiene check). Next: ship with automatic versioning, then the git, prompt and stop hooks, then the rest of the 16 skills in the design doc.` Developing: `Run \`python3 scripts/check_skills.py\` and \`bash tests/run.sh\` before every commit.`
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, `git status --porcelain`. Expected: 0 problems, all pass, only intended files changed.
- [ ] **Step 5: Docs.** Sweep the prose the config lists (README.md, AGENTS.md, CHANGELOG.md, CREDITS.md, `skills/setup-project/references/project-template.md`) for statements this phase made false; the template needs no change (no new config field).
- [ ] **Step 6: Commit** `chore: release 0.4.0`.

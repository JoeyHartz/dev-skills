# dev-skills, the rest of the set: progress

Brief: docs/specs/2026-12-08-dev-skills-rest-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Before phase 1

What the 0.3.0 work left for this program, from its two end-to-end test runs:

- A build session once skipped the per-task reviews and the verify call when tasks were small. build now gates each task on its own review; watch for it anyway.
- In cloud sessions GitHub refuses GraphQL (`gh pr view`, `gh pr create`, `gh pr checks`) and branch deletion. Use `gh api` REST routes; branch deletion stays with Joey.
- The runner's stub tests were run by hand from a scratch folder, not kept. Phase 1 writes them into `tests/`.
- A build session stopped with NEEDS_OWNER rather than force-pushing over a leftover remote branch. Keep that behavior.
- Joey runs every phase in a Claude Code cloud session, started by hand. Scenario tests can still use `claude -p --plugin-dir .` inside the session; that worked for the 0.3.0 runs.

## Phase 1: debugging, and a test runner

- Date: 2026-12-08
- Pull request: #6 (https://github.com/JoeyHartz/dev-skills/pull/6)
- Status: DONE

### Shipped

- A `debugging` skill: no fix until one fast command reproduces the symptom; shrink it; three to five ranked hypotheses tested one at a time; after three failed fixes, question the design; a human-in-the-loop script the person runs in their own terminal; a fixed five-label report for a failing CI check. Flaky tests go to the testing skill's reference.
- `bash tests/run.sh` runs every `tests/test-*.sh` with stub `claude` and `gh` first on PATH, and fails on any failure. CI's `skills` job runs it in place of the inline hook check.
- Tests for the session start hook, `run-phases.sh` (two phases in a row, BLOCKED, no status line, a closed pull request, not merged in time, a dirty tree at the start and between phases, nothing to run, bad arguments, extra options, the whole prompt), `task-brief.sh`, `review-package.sh` and the human-in-the-loop script: 138 checks in 5 files.
- Version 0.4.0.

### Rulings

- Ruling: Test files are named `tests/test-*.sh` and each runs in its own `bash` process — a crash or `exit` in one file can't hide another's result — a later phase that wants another name must rename by the same pattern.
- Ruling: The stubs replay files from `STUB_DIR` and refuse anything without an answer — a test can never fall through to the real `gh` or `claude`, and a missing answer fails loudly — a later script that calls `gh` a new way needs a new answer shape in the stub.
- Ruling: The tests don't change `run-phases.sh`, `task-brief.sh` or `review-package.sh`; they test them as built — this phase adds tests, not behavior — none: the tests found no bug in them.
- Ruling: "Not merged in time" is tested with `--max-wait 0`, and the waiting loop with `--poll 0` — real waits would make the suite slow — a bug that shows only with real waits goes uncaught.
- Ruling: The debugging skill names `gh api` REST routes for CI logs, scoped to projects whose remote is on GitHub — Global constraint 5 requires REST for GitHub — a project on another host reads that section as an example only.
- Ruling: `check_skills.py` is not extended to syntax-check `tests/`; `tests/run.sh` runs every test file, so a syntax error already fails CI — none.
- Ruling: Tasks ran in order, with no parallel groups — they shared `tests/lib.sh` and the stubs — a slower session.
- Ruling: The minor version goes to 0.4.0, and the review fixes ship inside it — 0.4.0 wasn't released yet — none.
- Ruling: Test files source `lib.sh` with `|| exit 1` — without it a missing `lib.sh` fell through to the real `gh` during development — none.
- Ruling: The CI workflow change needed no owner stop — the brief's Decision 10 approves it for phase 1 — none.
- Ruling: `run.sh` also marks a file FAIL when it prints a `not ok - ` line — a broken `t_done` would otherwise pass its own test — a test file that prints that text on purpose must not.
- Ruling: `test-run-phases.sh` wraps each run in `timeout 60` where `timeout` exists — a stuck poll loop fails instead of hanging CI — no limit on machines without it (stock macOS).
- Ruling: The scenario task changed no files, so its review was the controller's own read of the transcript's tool-call order — there was no diff to review — a misread run would go unnoticed.
- Ruling: Probes in step 5 are all undone and don't count toward the three-fixes stop; fixes are made only in step 6 — counting experiments would trip the stop after three probes — an agent could still disguise guessed fixes as probes.
- Ruling: The CI report block and the hard limits stay repeated in SKILL.md and its reference — the plan asked for both — a label change must touch two files.
- Ruling: The human-in-the-loop script's `capture_lines` ends at a lone `.` and prints `VAR<<EOF` blocks — a pasted line that is exactly `EOF` cuts the value short (marked `shortcut:` in the script) — a rare misparse.
- Ruling: The last 3-line wording fix was checked by the controller against the re-reviewer's suggested wording rather than by a fourth reviewer — it is that wording verbatim — a wording slip goes unreviewed.

### Parked or left over

- Untested runner behaviors: `--to`, the missing-`gh` exit 66, pulling merged work between phases, picking the last `STATUS:` line, and the brief's own `Progress log:` path (the fixture's path equals the fallback). Good candidates when phase 2 or 3 touches `run-phases.sh`.
- `tests/lib.sh`: `not_ok` indents only the first line of a multi-line detail; the `claude` stub exits 0 when `STUB_DIR` names a missing folder; `T_TMP` isn't checked after `mktemp`.
- The human-in-the-loop script waits forever if the end line is `. ` or `.` with a carriage return; a last answer with no newline loses every answer.
- The debugging skill doesn't say whether tagged debug logs count as probe changes to undo (step 5) or are removed at cleanup (step 7).
- Both scenario runs fixed a one-line bug, so steps 3 and 4 (shrink, rank hypotheses) weren't exercised, and the run wrote its regression test without calling the testing skill. A harder planted bug would test them.

### For the next phase

- Every new script or hook gets a `tests/test-<name>.sh`. Copy `tests/test-run-phases.sh`: `source "$(dirname "$0")/lib.sh" || exit 1`, one function per case, `t_done` last. Run one file with `bash tests/run.sh <part of its name>`.
- The `gh` stub answers only `gh api .../pulls/<N>` from `$STUB_DIR/gh.pull-<N>` (one answer per line, the last repeating). ship will call other routes (check runs, merge): extend `tests/stubs/gh` with a new answer-file shape and test the refusals still hold.
- ship calls the Skill tool with `debugging` on a failing check; the report shape is the five-label block in `skills/debugging/SKILL.md` ("A failing CI check").
- The `skills` CI job id must stay `skills`: it's the required check.
- The Check workflow runs on pull requests and pushes to main only, so a pushed branch has no check runs until its pull request opens.
- Superpowers and mattpocock debugging skills were offered in scenario runs, but `dev-skills:debugging` was the one loaded both times.

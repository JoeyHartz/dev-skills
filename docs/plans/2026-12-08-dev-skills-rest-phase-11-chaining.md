# dev-skills, the rest of the set, phase 11: cloud sessions start the next one on their own

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** Joey pastes one kickoff prompt into a cloud session, and the program runs on: each phase that merges schedules its retro, each retro that ends DONE schedules the next phase, and the last retro says the program is done. Every hand-off is a one-time scheduled task a few minutes ahead. The chain stops at the first status other than DONE, schedules nothing, and notifies Joey. `run-phases.sh` and the chain take their kickoff prompts from one source.

**Architecture:**
- `skills/build/scripts/program.sh` (new, sourced, no side effects): reads a brief's progress log path, phase names and last phase, the progress log's last DONE phase, the program name, and writes the kickoff prompts for both callers (`runner` and `chain`). One source for the prompts (Builder's call 5).
- `skills/build/scripts/next-step.sh` (new): reads the brief, the progress log and the status line that just ended a session, and prints the next step (`phase`, `retro`, `done` or `stop`), the scheduled task's name and time, and the kickoff prompt.
- `skills/build/scripts/run-phases.sh` (modify): sources `program.sh` for its parsing and prompts; behavior and output unchanged.
- `skills/build/references/chaining.md` (new): the chaining step, read by build's step 5 and retro's step 7 when the session's prompt has the line `Chain: on`.
- `skills/build/SKILL.md`, `skills/retro/SKILL.md`, `skills/ship/SKILL.md` (modify): build and retro call the chaining step last; ship leaves out its `Next:` retro reminder in a chained session.
- `README.md` (modify): the kickoff prompt Joey pastes to start a chained run.
- `tests/test-next-step.sh` (new), `tests/test-run-phases.sh` (unchanged, must still pass).
- `tests/scenarios/chain/` (new): the sandbox fixture (toy brief, config, CI workflow, CLAUDE.md, README), committed per the config's Stack notes.

**Tech stack:** Bash for the scripts and tests; Markdown skills; stub `claude` and `gh` in `tests/stubs/`.

**Spec:** docs/specs/2026-12-08-dev-skills-rest-design.md, phase 11, Decisions 17 to 21, Builder's call 5, and Global constraints. Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md (phase 10's "For the next phase"). Sources: the scheduling tools' own descriptions in the session (`create_trigger`, `list_triggers`, `delete_trigger`, `send_later`, `PushNotification`), and `skills/build/scripts/run-phases.sh` as built.

## What a fired session gets (probed before planning)

A one-time scheduled task (`dev-skills: phase 11 probe`, fresh session on fire, push on) ran a read-only probe. Its findings are the Rulings marked "probe" below; the design works around each gap they show.

PROBE_FINDINGS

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

- **Names.**
  - Files: `skills/build/scripts/program.sh`, `skills/build/scripts/next-step.sh`, `skills/build/references/chaining.md`, `tests/test-next-step.sh`, `tests/scenarios/chain/` (`README.md`, `brief.md`, `brief-blocked.md`, `project.md`, `check.yml`, `CLAUDE.md`, `check.sh`).
  - `program.sh` functions (all print to stdout, return non-zero on error, never exit):
    - `program_log_path <brief>`: the brief's `Progress log:` line, else `<brief minus -design.md>-progress.md`. Same rule as run-phases.sh today.
    - `program_phases <brief>`: lines `<n><TAB><name>` from the numbered bold items under `## Phases`, as run-phases.sh's awk does today.
    - `program_phase_name <brief> <n>`, `program_last_phase <brief>`.
    - `program_last_done <log>`: the highest `## Phase <n>` whose Status is DONE, `0` when none or no log. Same awk as today.
    - `program_name <brief>`: the brief's file name without its folder, a leading `YYYY-MM-DD-` and a trailing `-design.md` (or `.md`). `docs/specs/2026-12-08-dev-skills-rest-design.md` → `dev-skills-rest`.
    - `program_phase_prompt <mode> <brief> <log> <n> <name>` and `program_retro_prompt <mode> <brief> <log> <n> <name> <pr>`, mode `runner` or `chain`.
  - `next-step.sh` usage: `next-step.sh <brief> --after <phase|retro> --status "<status line>" [--phase <n>] [--now <epoch seconds>] [--delay <minutes>]`. `--phase` defaults to `program_last_done` of the progress log. `--delay` defaults to 5. `--now` exists for tests.
  - Scheduled task names: `<program>: phase <n>` and `<program>: retro after phase <n>`.
  - The prompt marker: a line exactly `Chain: on`.
- **next-step.sh output and exit codes.** Lines in this order; a field that doesn't apply is left out:
  ```
  NEXT: <phase <n> | retro <n> pr=<pr> | done | stop>
  TASK: <scheduled task name>
  AT: <YYYY-MM-DDTHH:MM:00Z, now plus the delay, rounded up to the next whole minute>
  REASON: <for stop: the status line, or "no status line">
  PROMPT:
  <the kickoff prompt, every line>
  ```
  `phase` and `retro` print NEXT, TASK, AT, PROMPT and exit 0. `done` prints `NEXT: done` and `REASON: phase <n> was the last phase of <brief>` and exits 0. `stop` prints NEXT and REASON and exits 2. Usage errors exit 64, a brief with no phases or no phase `<n>` exits 65, a missing brief exits 66; each prints one line starting `next-step: ` to stderr.
- **The rules next-step.sh follows** (the status line has trailing whitespace trimmed first):
  - Empty status, or one not starting `STATUS: DONE` → stop.
  - `--after phase` and `STATUS: DONE pr=<digits>` (a leading `#` allowed) → `retro <n> pr=<digits>`.
  - `--after phase` and any other DONE line (no number, `pr=none`) → stop.
  - `--after retro` and `STATUS: DONE pr=none` or `STATUS: DONE pr=<digits>` → `phase <n+1>` when `n` is below the brief's last phase, else `done`.
  - `--after retro` and any other DONE line → stop.
- **The kickoff prompts.** `runner` mode is byte for byte what run-phases.sh sends today. `chain` mode, phase:
  ```
  Run phase <n> (<name>) of the program in <brief>.

  Read .claude/project.md, then the brief's How to work section, then the whole progress log at <log>.
  Call the Skill tool with `plan` for phase <n>. Then call the Skill tool with `build` with that plan.

  Chain: on
  This is a chained run: when this session ends, it schedules the next step itself (build's step 5).
  You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only for one of build's four stop conditions.

  End your final message with build's status line, alone on the last line.
  ```
  `chain` mode, retro:
  ```
  /dev-skills:retro <pr> — the merged pull request of phase <n> (<name>) of the program in <brief>. Progress log: <log>.

  Chain: on
  This is a chained run: when this session ends, it schedules the next step itself (retro's step 7).
  You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only where the retro skill says to.

  End your final message with the retro's status line, alone on the last line.
  ```
- **The chaining step** (`chaining.md`), run only when the session's prompt has the line `Chain: on`, after the session's status line is known and before it is printed:
  1. Run `bash <build skill folder>/scripts/next-step.sh <brief> --after <phase|retro> --phase <n> --status "<status line>"` from the repo root, with the brief and phase number from the session's prompt.
  2. `phase` or `retro`: call `list_triggers`; when an enabled task has exactly the TASK name, schedule nothing and say `Chain: <TASK> is already scheduled (<id>).` Otherwise call `create_trigger` with `name` TASK, `run_once_at` AT, `create_new_session_on_fire` true, `notifications` `{"push": true}`, `initiation` `human_schedule`, `prompt` the PROMPT lines exactly. Print `Chain: scheduled <TASK> for <AT> (<id>). To stop the run, delete that scheduled task.` just before the status line.
  3. `done`: schedule nothing; print `Chain: <program> is done; nothing more is scheduled.`; send a push notification `<program>: done after phase <n>.`
  4. `stop`: schedule nothing; print `Chain: stopped; nothing is scheduled.`; send a push notification `<program>: <the status line>`.
  5. When `create_trigger` is missing or refused: print the PROMPT under `Next prompt, to paste in a new session:` in a fenced block, then end with `STATUS: NEEDS_OWNER chain: could not schedule <TASK>: <the reason>; paste the prompt above in a new session` in place of the DONE line. The DONE line is printed just above the fenced block, so the merge isn't hidden.
  6. A push notification goes through the `PushNotification` tool when the session has it; a session started by a chained task also notifies through that task's own push setting. When neither exists, the status line is the notice.
  7. Write `Chain: <the printed Chain: line>` to the build ledger (build only).
- **Wording** is as written above; no other new strings a person reads.

## Rulings (to go in the progress log)

RULINGS

## Review Focus

1. **A status line with trailing spaces, a `#` before the number, or `pr=none` after a phase:** trimmed; `#` accepted; `pr=none` after a phase stops. Task 1's tests.
2. **The last phase's retro, and a brief whose phases skip a number:** `done` after the last; `phase <n+1>` missing from the brief exits 65 and the chain stops. Task 1's tests.
3. **A second chaining call in the same run** (a resumed build, a retried session): the `list_triggers` check finds the task and schedules nothing. Task 3's chaining.md; the scenario.
4. **The runner's prompts after the refactor:** byte for byte the same; `tests/test-run-phases.sh` passes unchanged. Task 2.
5. **A session without `Chain: on`:** build, retro and ship behave exactly as in 0.13.1, including ship's `Next:` line. Task 3's review reads every changed sentence against it.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `skills/build/scripts/program.sh` | Create | Brief and log parsing, kickoff prompts |
| `skills/build/scripts/next-step.sh` | Create | The next step and its prompt |
| `tests/test-next-step.sh` | Create | Stub tests for next-step.sh and program.sh |
| `skills/build/scripts/run-phases.sh` | Modify | Source program.sh |
| `skills/build/references/chaining.md` | Create | The chaining step |
| `skills/build/SKILL.md`, `skills/retro/SKILL.md`, `skills/ship/SKILL.md` | Modify | Call the chaining step; ship's `Next:` condition |
| `tests/scenarios/chain/*` | Create | Sandbox fixture |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `skills/shape/references/progress-log-template.md` | Modify | Release docs, 0.14.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: program.sh and next-step.sh, with tests

**Model:** strongest, because the next-step rules decide whether a run goes on.

**Files:**
- Create: `skills/build/scripts/program.sh`, `skills/build/scripts/next-step.sh`, `tests/test-next-step.sh`

**Interfaces:**
- Consumes: run-phases.sh's log-path rule, phase awk, last-done awk and the two prompt heredocs (copy them; Task 2 switches run-phases.sh over); `tests/lib.sh` (`check_eq`, `check_contains`, `ok`, `not_ok`, `t_done`, `T_TMP`).
- Produces: the functions, usage, output, exit codes and prompts in Global Constraints.

- [ ] **Step 1: Failing check.** Write `tests/test-next-step.sh` (copy `tests/test-run-phases.sh`'s shape: `source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1`, one function per case, `t_done` last). A practice brief in `$T_TMP` with two phases (`1. **debugging, and a test runner.**`, `2. **ship.**`) and a `Progress log:` line; a progress log with phase 1 DONE. Cases:
  - after phase, `STATUS: DONE pr=11` → exit 0; `NEXT: retro 1 pr=11`; `TASK: practice: retro after phase 1`; the PROMPT starts `/dev-skills:retro 11 — the merged pull request of phase 1 (debugging, and a test runner)` and has the line `Chain: on`.
  - after phase, `STATUS: DONE pr=#11   ` (hash, trailing spaces) → `NEXT: retro 1 pr=11`.
  - after phase, `STATUS: DONE pr=none` → exit 2, `NEXT: stop`.
  - after phase, `STATUS: BLOCKED tests won't run` → exit 2, `REASON: STATUS: BLOCKED tests won't run`, no `TASK:` line.
  - after phase, empty status → exit 2, `REASON: no status line`.
  - after retro, `STATUS: DONE pr=none`, `--phase 1` → `NEXT: phase 2`, `TASK: practice: phase 2`, PROMPT has `Run phase 2 (ship) of the program in <brief>.` and `Chain: on`.
  - after retro, `STATUS: DONE pr=21` → `NEXT: phase 2`.
  - after retro of the last phase → exit 0, `NEXT: done`, `REASON: phase 2 was the last phase of <brief>`.
  - after retro, `STATUS: NEEDS_OWNER retro of pull request #11: 2 proposals wait for the owner, listed above` → exit 2.
  - `--phase` left out: read from the progress log (phase 1 DONE → `retro 1`).
  - `--now 1797000000 --delay 5` → `AT:` is that epoch plus 300 seconds rounded up to the minute, in UTC, `Z` form (compute the expected value in the test with the same `date` fallback the script uses).
  - bad arguments (no brief, unknown option, `--after other`, non-numeric `--phase`) → exit 64; missing brief → 66; `--after retro --phase 1` on a brief that has phase 1 and 3 only → exit 65.
  - `program_name`: `docs/specs/2026-12-08-dev-skills-rest-design.md` → `dev-skills-rest`; `notes/plan.md` → `plan`.
  - `program_phase_prompt runner` equals run-phases.sh's current prompt text for the same arguments (paste the expected text in the test).
- [ ] **Step 2: Run** `bash tests/run.sh next-step`. Expected: FAIL (no script).
- [ ] **Step 3: Implement** `program.sh` (sourced; `set -u`-safe; no `set -e` changes to the caller) and `next-step.sh` (`set -euo pipefail`, sources program.sh by a path relative to itself). `AT:` uses `date -u -d "@<t>"`, falling back to `date -u -r <t>` (BSD). A `shortcut:` comment is not needed.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: 0 failures, 0 problems.
- [ ] **Step 5: Docs.** Header comments in both scripts say what they do and who calls them.
- [ ] **Step 6: Commit** `feat(build): next-step.sh prints a chained run's next step and its prompt`.

### Task 2: run-phases.sh takes its prompts from program.sh

**Model:** mid-tier, a mechanical refactor with tests already in place.

**Files:**
- Modify: `skills/build/scripts/run-phases.sh`

**Interfaces:**
- Consumes: Task 1's `program_log_path`, `program_phases`, `program_phase_name`, `program_last_phase`, `program_last_done`, `program_phase_prompt runner`, `program_retro_prompt runner`.
- Produces: run-phases.sh with the same options, output, exit codes and prompts.

- [ ] **Step 1: Failing check.** `grep -c 'cat <<EOF' skills/build/scripts/run-phases.sh` prints 2 (the prompts still live here).
- [ ] **Step 2: Run** it. Expected: 2.
- [ ] **Step 3: Implement.** Source `program.sh` by a path relative to the script (`exit 66` with `run-phases: can't read program.sh` when it fails); replace the log-path, phases, last-done and prompt code with the functions. Keep `phase_names` empty → exit 65 message as it is.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: every existing runner case passes unchanged; 0 problems; the grep prints 0.
- [ ] **Step 5: Docs.** The header comment says the prompts come from program.sh.
- [ ] **Step 6: Commit** `refactor(build): run-phases.sh takes its prompts from program.sh`.

### Task 3: The chaining step in build, retro and ship

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/build/references/chaining.md`
- Modify: `skills/build/SKILL.md`, `skills/retro/SKILL.md`, `skills/ship/SKILL.md`

**Interfaces:**
- Consumes: Task 1's next-step.sh usage and output; the chaining step, task names and wording in Global Constraints.
- Produces: `chaining.md`; build step 5 gains a sub-step after Status line handling; retro step 7 gains one paragraph; ship step 8.4's `Next:` condition gains "or the prompt has the line `Chain: on`".

- [ ] **Step 0: Call the Skill tool with `writing-skills`** (CLAUDE.md). The control is build and retro as they are; the pressure run is a fresh subagent given chaining.md and a session end (a DONE line, a BLOCKED line, and a refused `create_trigger`), asked to say exactly which tool calls it makes and what it prints. Put the record in the commit body.
- [ ] **Step 1: Failing check.** `grep -c 'chaining.md' skills/build/SKILL.md skills/retro/SKILL.md` prints 0 for each.
- [ ] **Step 2: Run** it.
- [ ] **Step 3: Implement.**
  - `chaining.md`: opens with when to read it (the prompt has `Chain: on`; otherwise never). Then the seven points of the chaining step from Global Constraints, as numbered steps with done-whens, the strings copied exactly. Say the scheduling tools are `create_trigger`, `list_triggers` and `PushNotification` (loaded with ToolSearch when deferred). Hard limits: never a recurring task (no `cron_expression`); never a second task with the same name; never schedule after a status other than DONE.
  - build step 5: a new sub-step 4, **Chain**: "When the session's prompt has the line `Chain: on`, follow [chaining.md](references/chaining.md) with `--after phase` before printing the status line." Also in step 1.1: a resumed build that stops at `Ship: STATUS: DONE pr=<n>` runs the chain step too before printing it. Update step 5's Done-when to include "and, in a chained run, the `Chain:` line is printed".
  - retro step 7: one paragraph after the three cases: "When the session's prompt has the line `Chain: on`, follow [chaining.md](../build/references/chaining.md) with `--after retro` and the phase number from the prompt, before printing the status line." Done-when gains the same clause.
  - ship step 8.4: `Next:` is also left out when the session's prompt has the line `Chain: on`.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, and `wc -c` on the three SKILL.md files. Expected: 0 problems, 0 failures, each under 20,000 bytes.
- [ ] **Step 5: Docs.** The "Running phases automatically" section of build mentions the chained run in two sentences and points to README.md for the kickoff prompt.
- [ ] **Step 6: Commit** `feat(build,retro): a chained run schedules its next step`, with the writing-skills record in the body.

### Task 4: README kickoff prompt and release docs

**Model:** mid-tier, docs.

**Files:**
- Modify: `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `skills/shape/references/progress-log-template.md`

**Interfaces:**
- Consumes: Task 1's chain phase prompt; Task 3's chaining step.
- Produces: README section "Running a chained program in the cloud" with the kickoff prompt (the chain phase prompt for `<n>` and `<name>`, written for a person to fill in), how to stop a run (delete the pending scheduled task named `<program>: ...`), what notifies you, and what the probe showed a fired session gets; version 0.14.0.

- [ ] **Step 1: Failing check.** `grep -c 'Chain: on' README.md` prints 0.
- [ ] **Step 2: Run** it.
- [ ] **Step 3: Implement.** README: the new section after "Running a program of phases"; the `skills/build/` table row names `next-step.sh`; Status line updated. CHANGELOG `## 0.14.0 (2026-12-09)`. CREDITS: no outside source adapted (the scheduling tools' descriptions are the platform's); say so only if CREDITS lists per-phase lines. progress-log-template.md: one sentence that a chained run reads the same Status lines.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems (versions match), 0 failures.
- [ ] **Step 5: Docs.** This task is the docs.
- [ ] **Step 6: Commit** `docs: chained runs in README; release 0.14.0`.

### Task 5: The sandbox scenario

**Model:** strongest, because the controller schedules real tasks and reads real sessions.

**Files:**
- Create: `tests/scenarios/chain/README.md`, `brief.md`, `brief-blocked.md`, `project.md`, `check.yml`, `CLAUDE.md`, `check.sh`

**Interfaces:**
- Consumes: Tasks 1 to 4 on this branch.
- Produces: the fixture and the evidence for the pull request: the sandbox pull requests and scheduled task names in order, each session's status line, and the BLOCKED run's stop.

- [ ] **Step 1: Failing check.** `ls tests/scenarios/chain`.
- [ ] **Step 2: Run** it. Expected: missing.
- [ ] **Step 3: Implement and run.** SCENARIO_DETAIL
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`.
- [ ] **Step 5: Docs.** The fixture README says how to run it again and what each run showed.
- [ ] **Step 6: Commit** `test(chain): sandbox scenario fixture`.

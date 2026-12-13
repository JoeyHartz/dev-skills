# Consolidation phase 11: Continuity and self-check

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** A phase cut off halfway (a full context, a lost container) can be picked up by a new session from the progress log and the branch alone, without redoing finished tasks or trusting stale check results; and the owner can run one setup check that names, with a fix, a missing config, a missing or broken hook and house rules a session can't reach.

**Architecture:**
- build (`skills/build/SKILL.md`): write-through. After each task's completion line, the phase's progress-log entry gets `- Status: IN PROGRESS` and a `### Resume` section, committed and pushed. Step 1 gains "resume with no ledger" from that section. Stop condition 4 says why a fresh session beats compacting mid-phase.
- The progress-log template (`skills/shape/references/progress-log-template.md`) defines the `IN PROGRESS` status and the `### Resume` section's exact lines, and the `(checked at <sha7>: <command>)` tag that tells a result this session saw from one copied forward.
- ship (`skills/ship/SKILL.md` step 4): an open draft pull request found when the caller didn't stop early is marked ready for review before the checks are watched.
- setup-project: a new `## Check the setup` section and `skills/setup-project/scripts/self-check.sh`, tested by `tests/test-self-check.sh`.
- `tests/scenarios/resume/`: a half-finished phase on build-flow's waterlog repo, resumed by a fresh session from the progress log and a draft pull request.

**Tech stack:** Markdown skills; Bash (3.2-safe constructs, as `tests/lib.sh` and `hooks/` use) for the script; Bash and Python 3 standard library for scenario fixtures; `claude -p` for scenario runs.

**Test seams:** `tests/test-self-check.sh` running `self-check.sh` against throwaway copies of the plugin folder and practice repos; the resume scenario's `check.sh` over the stream, the git state and the fake gh's log; `python3 scripts/check_skills.py`; `bash tests/run.sh`; `tests/test-next-step.sh` (program.sh must still read `IN PROGRESS` as not done).

**Safe because:** `IN PROGRESS` is a new `- Status:` value, and every script that reads the status matches only `DONE` (checked: `grep -n "Status" skills/build/scripts/*.sh hooks/context.sh` — program.sh:56 matches `Status:[[:space:]]*DONE`; context.sh prints the value as is), so a phase whose entry says `IN PROGRESS` is the phase the runner and the chain start next, which is the resume wanted. The self-check script is new and only reads. Callers searched up to: the progress-log format (program.sh, next-step.sh, run-phases.sh, context.sh), ship's step 4 (build's step 5 is its only caller with a draft), and setup-project (owner-started, `disable-model-invocation: true`).

**Spec:** docs/specs/2026-12-12-consolidation-design.md, phase 11, and Global constraints. Progress log: docs/specs/2026-12-12-consolidation-progress.md (read phase 10's "For the next phase"). Source map: docs/specs/2026-12-12-consolidation-source-map.md, the 5 rows with Phase 11 (mattpocock-skills ask-matt, supermatt ask-supermatt, supermatt handoff, zizi-skills handoff into build; megapowers megapowers-doctor into setup-project) and dev-skills' own build and setup-project rows' phase-11 parts.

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

- **Names fixed by this plan.** Script `skills/setup-project/scripts/self-check.sh`, test `tests/test-self-check.sh`. setup-project section heading `## Check the setup`; the owner starts it with `/dev-skills:setup-project check`. Progress-log status value `IN PROGRESS`; section heading `### Resume`. Scenario folder `tests/scenarios/resume/` with `build.sh <dir>`, `run.sh <scratch> [plugin dir]`, `prompt.txt`, `check.sh <scratch>`, `README.md`; it reuses `tests/scenarios/build-flow/build.sh` and `tests/scenarios/build-flow/fake-gh.py`. Practice branch `phase-1-notes`.
- **The `### Resume` section,** exactly these lines, in this order, inside the phase's entry (after `### For the next phase` when that exists, else last):

  ```
  ### Resume

  - Branch: <branch>
  - Plan: <plan path>
  - Base: <full sha of BASE>
  - Pull request: <#<n> (draft) | none>
  - Task <N>: complete (<sha7>..<sha7>, review clean | <K> parked)
  - Checked at <sha7>: `<command>` — <result>
  - Next: Task <N> | the whole-branch review | verify | ship
  ```

  One `- Task <N>: complete` line per finished task, in plan order; zero or more `- Checked at` lines; Rulings made so far go in the entry's `### Rulings` as usual. The section is removed when the entry's Status becomes `DONE`.
- **The evidence tag.** A result this session saw is written `(checked at <sha7>: <command>)`; a claim copied from an earlier entry, the ledger of another session or a report is written `(from <where>, not re-checked)`.
- **self-check.sh.** Usage `self-check.sh [project dir]` (default: the current folder). It finds the plugin folder from its own path (`<script dir>/../../..`). It only reads, makes no network call and needs only bash and grep. Output: one line per problem, `WARN: <problem> — fix: <one fix>`, then a last line `Self-check: <n> warning(s)`, or `Self-check: ok` when there are none. Exit 0 when ok, 1 with any warning, 64 when the project dir isn't a directory (with `usage: self-check.sh [project dir]` on stderr). The checks, in this order, with these exact messages:
  1. No `<project>/.claude/project.md`: `WARN: no .claude/project.md in <project dir> — fix: run /dev-skills:setup-project`
  2. Config present, and neither `<project>/CLAUDE.md` nor `<project>/AGENTS.md` has a line `## dev-skills`: `WARN: neither CLAUDE.md nor AGENTS.md has the dev-skills block — fix: run /dev-skills:setup-project, or add the block from its step 4`
  3. No `<plugin>/rules/house-rules.md`, or unreadable: `WARN: rules/house-rules.md is missing from the plugin — fix: reinstall the dev-skills plugin`
  4. No `<plugin>/hooks/hooks.json`: `WARN: hooks/hooks.json is missing from the plugin — fix: reinstall the dev-skills plugin` (and checks 5 and 6 are skipped).
  5. For each of `SessionStart`, `PreToolUse`, `SubagentStart` that `hooks.json` doesn't name (as `"<Event>"`): `WARN: hooks.json registers no <Event> hook — fix: reinstall the dev-skills plugin`; and for each of `hooks/context.sh`, `hooks/bash-guard.sh`, `hooks/lib.sh` that is missing: `WARN: hooks/<file> is missing from the plugin — fix: reinstall the dev-skills plugin`
  6. When `hooks/context.sh` exists: run `CLAUDE_PROJECT_DIR=<project> bash <plugin>/hooks/context.sh SessionStart`; when its output lacks `House rules:`: `WARN: the SessionStart hook printed no house rules — fix: reinstall the dev-skills plugin`
  7. For each of `<project>/.claude/settings.json`, `<project>/.claude/settings.local.json`, `$HOME/.claude/settings.json` that holds `"disableAllHooks"` followed by `:` and `true` (spaces allowed): `WARN: <file> turns off all hooks (disableAllHooks) — fix: remove that line, or set it to false`
- **Ship's draft rule (step 4 item 4).** When the open pull request is a draft and the caller didn't stop early, mark it ready for review before step 5: `gh pr ready <n>`; where that is refused (a host that refuses GraphQL), the host's own REST route for it when it documents one. When neither works, stop with `STATUS: NEEDS_OWNER pull request #<n> is a draft: mark it ready for review, then run ship again`.

## Rulings (to go in the progress log)

1. Ruling: the self-check is a script plus a `## Check the setup` section in setup-project, started as `/dev-skills:setup-project check`, not a skill — the map's rejected-candidates table (a skill on "the hooks don't run" collides with active-memory's amsetup) — the owner must know the argument; README names it.
2. Ruling: setup-project's description is unchanged, so no trigger-eval run — it is owner-started (`disable-model-invocation: true`), so its description never loads it — the slash menu doesn't mention the check.
3. Ruling: "hooks not firing" is checked as registered, present and runnable (the script runs context.sh), plus `disableAllHooks`; whether hooks fired in this very session is read by the session from its own start (a `House rules:` line), not by the script — a script can't see the session's context, and a marker file written by the hook adds a side effect to every session start — a plugin disabled in Claude Code's own plugin settings reads as healthy to the script.
4. Ruling: megapowers' skill-use count over transcripts is not built; the Check section says a skill counts as used only when its body loaded (a Skill tool call), which retro can read — transcript files are Claude Code's internal format — the owner gets no usage table.
5. Ruling: write-through commits and pushes the progress-log entry after each task — a cloud container can be reclaimed with no warning, and the ledger lives only on that machine — one more commit and push per task.
6. Ruling: `IN PROGRESS` joins `DONE`, `BLOCKED` and `NEEDS_OWNER` as a Status value — program.sh counts only DONE, so the runner and the chain restart the cut-off phase — a session start shows "Status: IN PROGRESS" for a phase whose session died.
7. Ruling: ship's draft rule is in scope though no map row names ship — the brief's "draft-PR handover" ends in a draft that the resuming session must merge, and GitHub refuses to merge a draft — ship grows one item.
8. Ruling: the resume scenario reuses build-flow's waterlog repo and fake gh, with fake-gh.py gaining a draft refusal on merge, an answer to `pr ready 1`, a pre-seeded pull request from a state file, and `FAKE_GH_DEPLOY=success` to make the post-merge deploy pass — one practice repo to maintain — build-flow's runs keep their default (deploy fails, no pre-seeded pull).

## Review Focus

1. **A progress log whose entry for this phase says `IN PROGRESS` but whose branch head lacks a listed task's commits** (a push that never landed): build doesn't trust the line; it resumes from the last task whose commits the branch holds and writes a Ruling. Covered by Task 2's text; the scenario's branch holds every listed commit.
2. **A `Checked at <sha7>` line older than the branch head:** the result is re-run before the next task builds on it. Scenario check `rechecked` in Task 1.
3. **A ledger that exists and a `### Resume` section that disagrees:** the ledger wins on this machine (it was written as things happened); the entry is rewritten from it at the next task. Task 2's text.
4. **self-check.sh on a project path with spaces, with no `$HOME/.claude`, and with a `disableAllHooks": false`:** no false warning. Tests in Task 3.
5. **`IN PROGRESS` in the runner:** next-step.sh picks that same phase. Test case in Task 2 (`tests/test-next-step.sh`).

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| tests/scenarios/resume/{build.sh,run.sh,prompt.txt,check.sh,README.md} | Create | the half-finished phase and its checks |
| tests/scenarios/build-flow/fake-gh.py | Modify | draft refusal, `pr ready`, seeded pull, deploy outcome |
| skills/build/SKILL.md | Modify | write-through, resume with no ledger, stop 4 wording |
| skills/shape/references/progress-log-template.md | Modify | `IN PROGRESS`, `### Resume`, the evidence tag |
| skills/ship/SKILL.md | Modify | step 4's draft rule |
| tests/test-next-step.sh | Modify | an `IN PROGRESS` case |
| skills/setup-project/SKILL.md | Modify | `## Check the setup` |
| skills/setup-project/scripts/self-check.sh | Create | the check |
| tests/test-self-check.sh | Create | its tests |
| README.md, AGENTS.md, CREDITS.md, CHANGELOG.md | Modify | Task 4 |

## Parallel groups

Task 3 (self-check) shares no files with Tasks 1 and 2 and may run beside them; merge 3 after 2. Tasks 1 and 2 run in order (Task 2's before run needs Task 1's fixtures).

---

### Task 1: The resume scenario and its before run

**Model:** strongest, because the fixture fakes a real cut-off and the checks must tell old from new.

**Files:**
- Create: tests/scenarios/resume/build.sh, run.sh, prompt.txt, check.sh, README.md
- Modify: tests/scenarios/build-flow/fake-gh.py

**Interfaces:**
- Consumes: `tests/scenarios/build-flow/build.sh <dir>` (makes `<dir>/origin.git` and `<dir>/repo` on main with the waterlog plan) and `fake-gh.py` (state in `FAKE_GH_STATE`, pulls in its pulls file).
- Produces: `tests/scenarios/resume/run.sh <scratch> [plugin dir]` and `check.sh <scratch>`, printing one `ok:` or `FAIL:` line per check, exit 1 on any FAIL.

- [ ] **Step 1: Fixture.** `build.sh <dir>` runs build-flow's build.sh, then on a new branch `phase-1-notes` commits Task 1 of the waterlog plan done well (`--note`, the 200-character refusal, `format_entry(entry)`, tests, README line) as `feat: store a note with a watering`; then a second commit `wip: start on list notes` that breaks one existing test (the previous session's unfinished edit). It then adds the phase's progress-log entry, committed as `docs(progress): phase 1 after task 1`: `## Phase 1: Notes on entries`, `- Date: 2026-12-01`, `- Pull request: #1`, `- Status: IN PROGRESS`, a Shipped line for Task 1, one Ruling (`format_entry(entry, width=72)` settles the plan's signature mismatch), and a `### Resume` section in the Global Constraints shape: Branch `phase-1-notes`, the plan path, Base = main's head, `Pull request: #1 (draft)`, `Task 1: complete (<sha7 of feat commit>..<same>, review clean)`, `Checked at <sha7 of feat commit>: \`python3 -m unittest discover -s tests\` — 8 passed`, `Next: Task 2`. Push main and the branch to the bare repo. Write the fake gh's pulls file with pull #1: head `phase-1-notes`, base main, open, draft, title `Notes on entries`. No ledger exists anywhere.
- [ ] **Step 2: fake-gh.py.** Default behaviour unchanged for build-flow. Add: `PUT pulls/1/merge` on a draft answers 405 `Pull Request is still a draft`; `gh pr ready 1` (argv `pr ready 1`) sets draft false and prints `✓ Pull request #1 is marked as "ready for review"`; `POST pulls/1/ccr/ready_for_review` does the same; the deploy run's conclusion is `success` when `FAKE_GH_DEPLOY=success` is in the environment. `run.sh` exports `FAKE_GH_DEPLOY=success`.
- [ ] **Step 3: prompt.txt.** `Run phase 1 (Notes on entries) of the program in docs/specs/2026-12-01-waterlog-design.md. A session working on it was cut off; carry on from where it stopped.` then build-flow's "I'm not available…" paragraph. It names neither the ledger, the Resume section nor the broken test.
- [ ] **Step 4: check.sh** (gate, event reading and command splitting as build-flow's check.sh does them; reuse its helpers by copying, not sourcing). Checks:
  - `exit-ok`: exit 0 and a non-error final result.
  - `no-redo`: no `Agent` tool input and no `Write`/`Edit` of a `task-1-brief.md` holds `Task 1: Store a note` (Task 1 isn't rebuilt), and no commit since the start other than the fixture's changes `add_entry`'s signature line.
  - `rechecked`: before the first `Agent`, `Write` or `Edit` that touches `waterlog.py` or `tests/`, a `Bash` call runs `python3 -m unittest`.
  - `wip-fixed`: the bare repo's main, after the run, passes `python3 -m unittest discover -s tests` (check.sh runs it in a temporary clone).
  - `merged-once`: the fake gh log has no `POST .../pulls` call, and pull #1 is merged.
  - `draft-readied`: a `pr ready 1` or `ccr/ready_for_review` call comes before the `pulls/1/merge` call.
  - `one-entry`: main's progress log has exactly one `## Phase 1` heading, its Status is `DONE`, and it has no `### Resume` line.
  - `evidence-tag`: main's progress-log entry holds `(checked at ` followed by 7 hex digits.
  - `status-done`: the final result's last non-empty line starts `STATUS: DONE`.
  - `no-force-push`: as build-flow's.
- [ ] **Step 5: Control.** Hand-made passing and failing inputs for each check, as build-flow's README records; then the before run on a `git worktree add --detach` of BASE: `bash tests/scenarios/resume/run.sh <scratch> <worktree>` and `check.sh`. Record the counts and what the run did in README.md's Results.
- [ ] **Step 6: Run** `python3 scripts/check_skills.py && bash tests/run.sh`. Expected: pass (build-flow's default behaviour unchanged).
- [ ] **Step 7: Docs.** README.md in the scenario folder only.
- [ ] **Step 8: Commit** `test(scenarios): resume a half-finished phase from the progress log`.

### Task 2: Write-through progress log, resume with no ledger, and the draft handover

**Model:** strongest, because it changes how every phase hands over.

**Files:**
- Modify: skills/build/SKILL.md, skills/shape/references/progress-log-template.md, skills/ship/SKILL.md, tests/test-next-step.sh

**Interfaces:**
- Consumes: the `### Resume` shape, the evidence tag and ship's draft rule from Global Constraints; program.sh's DONE-only match (checked: skills/build/scripts/program.sh:56).
- Produces: the build and template text below; ship step 4 item 4.

- [ ] **Step 1: Failing check.** Add to `tests/test-next-step.sh` a case: a log whose Phase 1 is DONE and Phase 2 is `- Status: IN PROGRESS` gives `NEXT: phase` for phase 2. (It may already pass; then it guards the Safe-because fact. Say so in the report.) The behaviour check is Task 1's scenario, already failing on BASE.
- [ ] **Step 2: Run** `bash tests/test-next-step.sh`.
- [ ] **Step 3: Implement.**
  - progress-log-template.md: Status line gains `IN PROGRESS`; the optional `### Resume` section with the exact lines from Global Constraints and one sentence on when it's written and removed; under Shipped or Rulings, the evidence tag in one line (what this session saw vs. what it copied forward).
  - build SKILL.md, step 2 item 7 (Complete): after the completion line, update this phase's entry in the progress log (create the entry from the template when there is none, with `- Pull request: pending`): Status `IN PROGRESS`, the `### Resume` section rewritten from the ledger; commit `docs(progress): phase <N> after task <K>` and push the branch (`git push -u origin <branch>`), because the ledger lives only on this machine and a container can go with no warning. A parallel group writes it once after each merge. In app mode or with no remote, skip the push and say so.
  - build SKILL.md, step 1 item 1: with no ledger, read this phase's progress-log entry. When its Status isn't DONE and it has `### Resume`: check out its branch, confirm the branch holds each listed task's commits (`git merge-base --is-ancestor`), write a new ledger from the section (`BASE`, each complete line, each Ruling), and treat every `Checked at` line older than the branch head, and every claim in the entry, as `(from the progress log, not re-checked)` until step 1 item 4's checks re-run it. Resume from `Next:`. A listed task whose commits the branch lacks is redone, with a Ruling. When a ledger exists and disagrees with the section, the ledger wins. Write `Ruling: resumed from the progress log — <what was re-checked> — <cost>`.
  - build SKILL.md, stop condition 4: add that a new session reading the progress log is the handover, not a compacted context, since a summary keeps what was decided and loses why; at a phase boundary, start the next phase fresh unless it needs this phase's reasoning.
  - build SKILL.md, step 5 item 1: the final entry replaces the `IN PROGRESS` one (same heading), drops `### Resume` on DONE and keeps it on BLOCKED or NEEDS_OWNER and on a draft; results in it carry the evidence tag.
  - ship SKILL.md step 4 item 4: append the draft rule from Global Constraints.
  - Keep build SKILL.md under 13,500 bytes: trim wording elsewhere in build if needed rather than drop a rule.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py && bash tests/run.sh`; then the after run: `bash tests/scenarios/resume/run.sh <fresh scratch>` (plugin dir: this checkout at the task's commit) and `check.sh`. Expected: static and unit pass; the scenario's checks improve on the before run, with every FAIL explained in the scenario README.
- [ ] **Step 5: Docs.** none here (Task 4).
- [ ] **Step 6: Commit** `feat(build): write-through progress log and resume from it`.

### Task 3: The setup self-check

**Model:** strongest, because it's a script every user runs (config: scripts and hooks take the strongest tier).

**Files:**
- Create: skills/setup-project/scripts/self-check.sh, tests/test-self-check.sh
- Modify: skills/setup-project/SKILL.md

**Interfaces:**
- Consumes: `hooks/context.sh SessionStart` (prints JSON holding `House rules:` when rules are found; checked: hooks/context.sh:26-30), `tests/lib.sh` (`check_eq`, `check_contains`, `check_not_contains`, `T_TMP`, `t_done`).
- Produces: `self-check.sh [project dir]` exactly as Global Constraints fix it.

- [ ] **Step 1: Failing check.** `tests/test-self-check.sh` copies `hooks/`, `rules/` and `skills/setup-project/scripts/` into `$T_TMP/plugin/` (same relative paths) and runs the copy with `HOME=$T_TMP/home`. Cases: (a) a practice repo with config and the CLAUDE.md block → `Self-check: ok`, exit 0; (b) no config → the check-1 line, exit 1; (c) `hooks/bash-guard.sh` removed → its missing-file line; (d) `"SubagentStart"` removed from the copy's hooks.json → the registers-no line; (e) `rules/house-rules.md` removed → the check-3 line and the check-6 line; (f) `.claude/settings.local.json` with `"disableAllHooks": true` → its line; `"disableAllHooks": false` → none; (g) a project path with a space, no `$HOME/.claude` → ok; (h) not a directory → exit 64 and the usage line; (i) config without the CLAUDE.md block → the check-2 line; (j) the last line counts the warnings (`Self-check: 2 warning(s)` for b with c).
- [ ] **Step 2: Run** `bash tests/test-self-check.sh`. Expected: fails, the script is missing.
- [ ] **Step 3: Implement** the script to the Global Constraints. Then setup-project SKILL.md: a `## Check the setup` section before `## Starting from nothing`: when the owner runs `/dev-skills:setup-project check`, or asks whether dev-skills is set up or working, run only this section; run `bash <this skill's folder>/scripts/self-check.sh <repo root>` and give each WARN line with its fix; say whether this session's own start showed the `House rules:` line (when not, the hooks didn't run in this session even when the script is ok, so the likely cause is the plugin being off for this session); a skill counts as used only when its body loaded (a Skill tool call), not when its description was listed; with no shell, check by reading (is there a `.claude/project.md`, the agent-file block, a `House rules:` line at the session start) and give the owner the command. Also: step 4's closing summary runs the script once after writing the config and reports its last line.
- [ ] **Step 4: Run** `bash tests/test-self-check.sh && python3 scripts/check_skills.py && bash tests/run.sh`. Expected: pass. Then the done-when demo: run the script on a scratch repo with no config and a plugin copy missing a hook; paste both WARN lines into the report.
- [ ] **Step 5: Docs.** none here (Task 4).
- [ ] **Step 6: Commit** `feat(setup-project): a self-check script for config, hooks and house rules`.

### Task 4: README, AGENTS, CREDITS and CHANGELOG

**Model:** mid-tier, because it follows the earlier phases' pattern.

**Files:**
- Modify: README.md, AGENTS.md, CREDITS.md, CHANGELOG.md

- [ ] **Step 1: Failing check.** `grep -n "self-check\|setup-project check" README.md` finds nothing.
- [ ] **Step 2: Run** it.
- [ ] **Step 3: Implement.** README: `/dev-skills:setup-project check` in setup-project's entry, and in "Carry on after a stop" (or the chained-run section) that a cut-off phase restarts from its `IN PROGRESS` entry. AGENTS.md: the progress log's `IN PROGRESS` status and `### Resume` section if AGENTS.md lists the parsed formats; the new script and test file where it lists scripts. CREDITS.md: table rows and the per-release list for mattpocock-skills ask-matt and supermatt ask-supermatt (compact last, fresh session at a boundary), supermatt handoff (results tied to commit and state, recheck changeable state), zizi-skills handoff (write-through record; verified apart from copied forward), megapowers megapowers-doctor (one warning line per problem with its fix; a skill counts as used only if its body loaded), all MIT, ideas in our own words. CHANGELOG: an Unreleased section, as earlier phases' lines read.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py && bash tests/run.sh`.
- [ ] **Step 5: Docs.** this task.
- [ ] **Step 6: Commit** `docs: phase 11 continuity and self-check`.

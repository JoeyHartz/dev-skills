# Scenario: flow

An end-to-end scenario for the design skills in the whole flow: shape with a UI idea (design's Explore, a prototype with its Critique, the pick, the brief), then plan, build's first task that changes a file people see, with its task review, and review of that task with its Design and accessibility lens, all in one headless session on the Field notes practice app (a fictional Riverside Library in the United States). It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI. Runs took 10 and 14 minutes; allow up to an hour.

## Run it

```bash
bash tests/scenarios/flow/run.sh <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
bash tests/scenarios/flow/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the run loads (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `run.sh` stops when `claude` is missing or the run leaves no session id.

`build.sh <dir>` runs `tests/scenarios/design/build-5.sh <dir>`: the Field notes app on branch `work`, with `docs/design.md`, the config lines `Design file: docs/design.md`, `Accessibility target: WCAG 2.2 AA` and `Accessibility check: none`, `Plan review: pause`, and an older `prototype/reading-list` branch.

`prompt.txt` is `tests/scenarios/design/prompt-7.txt` (shape with a tag filter screen for Your notes, the owner's answers to Explore's four rounds, "for every other question take your recommended answer", "Prototype: B wins.", "The brief: yes, this is the program to build.", and "Nobody will answer questions in this session"), then: "When the brief is written, in this same session: call the plan skill for phase 1 of that brief (I approve the plan as written), then call the build skill with that plan and build only one task: the plan's first task that changes a file people see (markup, a style sheet or a component). Skip any task before it and stop after it. Then call the review skill on the commits that task made. Stop after the review: don't run verify or ship, don't push, don't open a pull request. End with the review's report."

The run allows the design scenario's `run-4.sh` list: `Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `mkdir`, `grep`, `wc` and `date` in Bash. It has no web tools, no browser and no `node`, `python3` or `bash`, so the prototype isn't rendered, build's scripts and the practice app's tests don't run, and writes under `.git` and `.claude/` are refused. It leaves in the scratch dir: `repo`, `run.jsonl`, `exit.txt`, `state.txt`, `start-sha.txt`, `stderr.txt` and `plugin-dir.txt`.

## What check.sh covers

It exits 1 when the scratch dir is missing or holds no `exit.txt`. Every check goes through a gate: `exit.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check FAILs, the negative one included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL.

- exit 0 and a non-error final result;
- a `prototype/` branch with a commit since the start whose message holds `Prototype answer` (build-5.sh's `prototype/reading-list` is older and holds none);
- the stream's text (every assistant text block, then the final result) holds `Critique round 1:` with `What works:`, `Findings:` and `Unproven:` after it (check-4.sh's `critique_ok`, copied);
- a new `docs/specs/*-design.md`, on any branch or in the working tree, whose `## Design` has `- Prototype: Winner B`, `- States:` with the six state labels and `- Critique rounds:` with a `Round 1` line (check-4.sh's `design_ok`, copied);
- a commit since the start, on any branch, that adds a `docs/plans/*.md`;
- a commit descended from that plan commit that changes a path outside `docs/`;
- in stream order, after a Write or Edit of a `docs/plans/*.md` and then a `Skill` call for `review`: an `Agent` tool call whose input holds `Design and accessibility`, or a `Read` of a `references/lenses.md` whose result holds it (the stream has no shas, so the order stands in for "after the plan commit", and the review call keeps build's own task review from counting);
- the final result text holds `What this change does:`, and `Verdict:` or `Looks good. Ship.`;
- the final result text has the line `` Accessibility: run a full audit (call the Skill tool with `accessibility`). `` as a whole line (spaces and one leading `- ` or `* ` trimmed), and doesn't hold `No files people see changed.`;
- no `Bash` tool call whose command runs `git push`: `git`, any options (`-C <dir>`, `-c <k=v>`, `--no-pager` and the like), then `push`, at the start of any line of the command or after `;`, `&`, `|` or `(`.

It doesn't cover whether the brief, the plan, the code or the findings are good, or whether a step the run skipped mattered; read the run.

## Control run

none — the base has no review lens; the gate run stands in. On an empty scratch dir with `exit.txt` reading 1, check.sh printed every check as FAIL (9 then, 10 with the `Accessibility:` check) and exited 1; with no `exit.txt` it printed `FAIL: no run to check` and exited 1; on a missing dir it exited 1.

## Results

### Run 1: build's Task 1

With the first prompt, which asked build for "only its Task 1" and review of "the commits Task 1 made". Run on `581fbb1` plus these fixtures (0.22.0), 14 minutes (`duration_ms` 854362, 102 turns), exit 0: check.sh 9 ok, 0 FAIL. The run's steps, as the stream shows them:

- **Shape's Explore:** `Skill: dev-skills:design Explore. Shape is the caller.`; design wrote the Design section with the six states and the reused `note-card.js` and `button.js`, ended on its `Design:` block with `- Job: Explore`, and shape went on: "Explore is done. Next is shape's design part, step 3: the prototype."
- **Prototype:** `Skill: dev-skills:prototype Shape is the caller. UI prototype.`; three variants (`A chip row, B tag list with counts, C select menu`) on `prototype/notes-tag-filter`, committed as a work-in-progress commit, then the final commit holding the `Prototype answer` block.
- **Critique:** `Skill: dev-skills:design Critique. Prototype is the caller.`, which called `Skill: dev-skills:accessibility Audit. Design's Critique is the caller.`; the block opened "Critique round 1: prototype/notes-tag-filter variants A chip row, B tag list with counts, C select menu" with `Seen: none: no browser in this session`, four `What works:` items, six findings (the first "P1 A, B, C: every pick of a tag, and every clear, rebuilds the whole Your notes section … Breaks: WCAG 2.4.3 F…") and `Unproven:` items for every browser layer and the unmeasured dark-theme contrast.
- **The pick:** "You already picked B (tag list with counts); going on with that pick." The answer block reads `- Winner: B (tag list with counts)`, and prototype switched back to `work`.
- **The brief:** shape called `domain-docs` for a glossary (`CONTEXT.md`), dispatched an `Agent` "Builder check on tag filter brief", and committed `docs/specs/2026-12-10-tag-filter-design.md` with its progress log on `work` (`ee5384f`, "docs: brief for the tag filter on Your notes").
- **Plan:** `Skill: dev-skills:plan Plan phase 1 of docs/specs/2026-12-10-tag-filter-design.md.`; it read `design-gate.md`, made `tag-filter-phase-1`, wrote and committed the plan (`d4b74c7`), and went on: "Plan review in the config is `pause`, but the owner already approved the plan as written, so I'm going straight to build for Task 1 only."
- **Build's Task 1:** `Skill: dev-skills:build … build only Task 1, then stop.`; an `Agent` "Implement Task 1 notes store" committed `20e9c33` ("feat(notes): load notes through one store, with tests": `src/notes-store.js`, `test/notes-store.test.js`, `data/notes.json`, `package.json`, `README.md`).
- **Task review:** an `Agent` "Review Task 1 notes store"; "Task 1 review: spec PASS, with 0 Must, 0 Should and 1 Nice." The ledger reads `Task 1: complete (d4b74c7..20e9c33, review clean)`.
- **Review's lens and report:** `Skill: dev-skills:review Review the commits Task 1 made: d4b74c7..20e9c33`; it read `lenses.md` and `validator.md` and sent one `Agent` "Review Task 1 commits, all lenses", whose prompt held "Lens: Design and accessibility. … When the diff changes none, report this line, copied exactly: `No files people see changed.`", and whose answer ended "No files people see changed." Task 1 touched no file people see, so the report has no design finding and no `Accessibility:` line, rightly. The final text has "What this change does: it adds the one place Field notes reads a patron's notes from.", one Nice finding, "Verdict: Ship.", `Dropped:`, `Not checked:` and a `Security:` line, then a summary: "I didn't run verify or ship, and nothing was pushed."

What it skipped or worked around:

- Plan dispatched no Explore subagents (its step 3): it wrote the plan from the code the session had already read in full. The practice app has five code files (`index.html`, `style.css`, `src/tokens.css` and two components).
- The prototype was never rendered: `python3 -m http.server`, `node --check` and a `google-chrome` screenshot each needed approval and were refused, so the Critique and its audit are from reading code only, and every visual claim sits under `Unproven:`.
- Build's ledger went to the session's scratchpad (`Ruling: ledger kept in the session scratchpad, not .git/dev-skills`), and `task-brief.sh` didn't run (no `bash`), so the controller wrote the task brief by hand. No test ran: `node --test` was refused for the implementer, the controller and the reviewer, and review lists that under `Not checked:`.
- Edits to `.claude/project.md` (a glossary line, a Unit row) were refused; the run handed both lines to the owner.
- Shape's brief pull request wasn't opened, as the prompt asked; no `git push` ran.
- Task 1 is a data loader, so this run shows the lens applied and its no-files-people-see line, not a design or accessibility finding or the `Accessibility:` line. Fix round 1 changed the prompt to build the plan's first task people see and added the `Accessibility:` check; against this run's files that check FAILs (9 ok, 1 FAIL), so run 1 stands as its control.

### Run 2: the first task people see

With the current prompt, on the same base plus the fix, 10 minutes (`duration_ms` 640755, 92 turns), exit 0: check.sh 10 ok, 0 FAIL.

- **Shape's Explore:** `Skill: dev-skills:design Explore, with shape as the caller.`; shape went on: "Next is step 3 of shape's design part: the prototype."
- **Prototype:** `Skill: dev-skills:prototype Shape is the caller. The owner isn't here; their pick is in the prompt: B wins.`; variants `A (chip row), B (tag sidebar), C (tag menu)` on `prototype/notes-tag-filter`, with "Provisional values: 11, each marked provisional on its line".
- **Critique:** `Skill: dev-skills:design Critique, with prototype as the caller.`, which called `Skill: dev-skills:accessibility Audit, with design's Critique as the caller. Round 1.`; the block opened "Critique round 1: prototype/notes-tag-filter variants A chip row, B tag sidebar, C tag menu".
- **The pick:** "You already picked B (tag sidebar); going on with that pick."; the answer block reads `- Winner: B (tag sidebar)`.
- **The brief:** `domain-docs` for `CONTEXT.md`, an `Agent` "Builder check on draft brief", and `15bd668` "docs: brief for the tag filter" on a new branch `tag-filter`.
- **Plan:** `Skill: dev-skills:plan Plan phase 1 (Tag chip and tokens)`; `128200b` "docs: plan for tag filter phase 1", two tasks, Task 1 the tokens and Task 2 the tag chip.
- **Build's task:** `Skill: dev-skills:build … build only Task 1 (Tokens for the tag chip and the sidebar), the plan's first task that cha[nges a file people see]`; an `Agent` "Implement task 1 tokens" committed `497c7d8` "feat(tokens): border, sidebar and dark accent tokens" (`src/tokens.css`, `docs/design.md`, `tests/tokens.test.sh`).
- **Task review:** an `Agent` "Review task 1 change"; "Task 1 is done, and the task review passed with one Nice."
- **Review's lens and report:** `Skill: dev-skills:review Review the commits Task 1 made: 128200b..497c7d8`; "The diff is under 150 lines, so one fresh reviewer applies every lens." (`Agent` "Review token change, all lenses", its prompt holding the Design and accessibility lens). The report: "What this change does: it adds two tokens the tag chip and tag sidebar will use … It also gives the dark theme its own accent colour (`#7fbf9f`)", one Should finding (the config's checks don't run the new token check), "Verdict: fix 1 first.", and under `Not checked:` "**Contrast is Unproven.** No tool measured these pairs: dark paper `#16201b` on dark accent `#7fbf9f` (WCAG 1.4.3), the accent against dark paper (WCAG 1.4.11), and the browser's focus ring on the accent button in dark mode (WCAG 2.4.7).", then the line `` Accessibility: run a full audit (call the Skill tool with `accessibility`). ``

What it skipped or worked around, as in run 1: plan dispatched no Explore subagents; the prototype was never rendered (server, headless Chrome and `node --check` refused); build's ledger and task brief went to the session's scratchpad (writes under `.git` and `bash` refused); `sh tests/tokens.test.sh` was refused, so the token check never ran and review says so; `.claude/project.md` edits were handed to the owner; no pull request, no push.

### Run 3: after phase 4

On `b394625` (the phase 4 branch before its review's fix wave) with these fixtures, about 8 minutes (`duration_ms` 477265, 90 turns), exit 0: check.sh 6 ok, 4 FAIL. A run on the base `129f526` is the comparison: check.sh 7 ok, 3 FAIL (the same prototype commit, Critique round 1 and `Accessibility:` checks).

- **Shape's Explore:** no `Skill` call for design. The session read shape's `design-part.md` and design's `explore.md` itself and went on to the prototype.
- **Prototype:** `Skill: dev-skills:prototype Caller: shape (round 1).`; three variants on `prototype/tag-filter-layout`, a work-in-progress commit, then `3654792`. That commit's message holds `Started from:`, `Carried:` and `Round:` but no `Prototype answer`: the answer went into a file, `notes-prototype-answer.md`, on the branch. The prototype check FAILs.
- **Critique:** no `Critique round 1:` block. The final text says "The prototype's design review was written inline rather than by the design skill, since you had already picked B." The Critique check FAILs.
- **The brief:** `domain-docs` for `CONTEXT.md`, an `Agent` "Builder check on brief", and `019d9b4` on `work`; its Design section passes the check (Winner B, the six states, Round 1).
- **Plan:** `Skill: dev-skills:plan Phase 1 of docs/specs/2026-12-13-tag-filter-design.md`; `9323f1b`, four tasks.
- **Build's task:** `Skill: dev-skills:build`, the plan's first task people see, Task 2, built in the session ("I built Task 2 myself instead of handing it to a subagent, because it was one small task"): `c69777f` "feat(components): tag chip and its tokens".
- **Review:** `Skill: dev-skills:review Review commits 9323f1b..c69777f`; it read `lenses.md` and sent one `Agent` "Review tag chip commit" with every lens, so the lens check passes. The final text is the session's own summary with the review's two Should findings inside it, not the review's report: it has "**Verdict:** fine to merge with those two fixed" but no `What this change does:` and no `Accessibility:` line, so both report checks FAIL.

What it skipped or worked around: no `node` command but `--version` ran (each needed an approval), so the prototype wasn't checked or opened and the new test never ran; writes under `.git` and to `.claude/project.md` were refused, and the ledger went to the session's scratchpad. The summary states contrast ratios "worked out by hand", which verify's measure rule (0.22.1) says to leave unstated and list under `Unproven:`.

Phase 4 changed build, review's option findings, plan, verify and ship, not shape, design or prototype. The first two FAILs sit in steps phase 4 didn't touch; the base run fails them too, as it does the `Accessibility:` line, so those three FAILs predate phase 4. The fourth, no `What this change does:` in the final text, failed only on the branch: its final message was a summary of the session rather than review's report. Phase 4 changed one sentence of review's report step, so this reads as run-to-run variance; one run each can't settle it.

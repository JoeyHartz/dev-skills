# Scenario: flow

An end-to-end scenario for the design skills in the whole flow: shape with a UI idea (design's Explore, a prototype with its Critique, the pick, the brief), then plan, build's Task 1 with its task review, and review with its Design and accessibility lens, all in one headless session on the Field notes practice app (a fictional Riverside Library in the United States). It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI. One run took 14 minutes; allow up to an hour.

## Run it

```bash
bash tests/scenarios/flow/run.sh <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
bash tests/scenarios/flow/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the run loads (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `run.sh` stops when `claude` is missing or the run leaves no session id.

`build.sh <dir>` runs `tests/scenarios/design/build-5.sh <dir>`: the Field notes app on branch `work`, with `docs/design.md`, the config lines `Design file: docs/design.md`, `Accessibility target: WCAG 2.2 AA` and `Accessibility check: none`, `Plan review: pause`, and an older `prototype/reading-list` branch.

`prompt.txt` is `tests/scenarios/design/prompt-7.txt` (shape with a tag filter screen for Your notes, the owner's answers to Explore's four rounds, "for every other question take your recommended answer", "Prototype: B wins.", "The brief: yes, this is the program to build.", and "Nobody will answer questions in this session"), then: "When the brief is written, in this same session: call the plan skill for phase 1 of that brief (I approve the plan as written), then call the build skill with that plan and build only its Task 1, then call the review skill on the commits Task 1 made. Stop after the review: don't run verify or ship, don't push, don't open a pull request. End with the review's report."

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
- no `Bash` tool call whose command runs `git push` (`git push` or `git -C <dir> push`, at the start or after `;`, `&&`, `|` or `(`).

It doesn't cover whether the brief, the plan, the code or the findings are good, or whether a step the run skipped mattered; read the run.

## Control run

none — the base has no review lens; the gate run stands in. On an empty scratch dir with `exit.txt` reading 1, check.sh printed 9 FAIL and exited 1; with no `exit.txt` it printed `FAIL: no run to check` and exited 1; on a missing dir it exited 1.

## Results

Run on `581fbb1` plus these fixtures (0.22.0), 14 minutes (`duration_ms` 854362, 102 turns), exit 0: check.sh 9 ok, 0 FAIL. The run's steps, as the stream shows them:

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
- Task 1 is a data loader, so this run shows the lens applied and its no-files-people-see line, not a design or accessibility finding; the review scenario (`tests/scenarios/review/`) covers findings.

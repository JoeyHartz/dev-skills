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

## Phase 2: ship, with automatic versioning

- Date: 2026-12-08
- Pull request: #7 (https://github.com/JoeyHartz/dev-skills/pull/7)
- Status: DONE

### Shipped

- A `ship` skill turns a finished branch into a merged pull request:
  - It reads the merge rules from the base branch's config: Merge, Merge method, the always-wait list, fix rounds and required checks.
  - It fixes a failing verify check before the first push.
  - It bumps the version by the config's rules or feature map, naming the rule it matched. The level can be `none`, and a branch that already bumped is left alone.
  - It writes the description: Problem, Changes, Version, Not checked and Merge danger, then collapsed blocks for verify's report, fix rounds, rulings and parked items.
  - It opens or updates the pull request (a draft when the caller stopped early) and fills the caller's `Pull request:` line.
  - It watches the required checks at the exact head sha and fixes failures for the config's number of rounds.
  - It merges only through `merge-pr.sh`.
  - It stops for the owner on: `Merge: wait`; always-wait changes; CI configuration; branch protection; changes to the config's merge rules; commits this session didn't verify; and a base that released after the branch forked.
- `skills/ship/scripts/watch-checks.sh <pr> <check>...` follows the head and prints one line per check, then `CHECKS: PASS|FAIL|MISSING|PENDING sha=<sha>` (exit 0, 1, 2, 3) or `CHECKS: ERROR` (exit 4).
- `skills/ship/scripts/merge-pr.sh <pr> <sha> <check>...` re-checks at that sha and merges with `PUT pulls/<n>/merge -f sha=`. It prints `MERGED #<n> <sha>` or `NOT MERGED #<n>: <why>`.
- build's step 5 writes the progress entry and calls ship, then prints ship's status line. A resumed build picks ship up from the ledger's `Ship:` lines, and a `Ship: STATUS: DONE` line ends the session at once.
- New config field `Merge method`, default `merge`, in the template, both examples and this repo's config. This repo's config now says `Merge: auto`, which takes effect once this pull request merges.
- The gh test stub answers any `gh api` route from `gh.route-<METHOD>-<slug>` files, with several answers per route separated by `--8<--`.
- Version 0.5.0.

### Rulings

From the plan:

- Ruling: ship merges with the REST merge route after watching the checks, never with GitHub's auto-merge switch — Decision 13 settles it, overriding the phase text "GitHub auto-merge when the repo allows it" — slower merges where auto-merge would have worked.
- Ruling: ship reads the merge policy, the always-wait list, the fix rounds and the required checks from the base branch's config — a branch can't loosen its own merge rules, and this phase's pull request must not merge itself — a config change takes effect only once it merges, and a base with no config gets `Merge: wait`.
- Ruling: every merge goes through `merge-pr.sh`, which re-checks at the exact head sha and passes it to GitHub — it holds even without branch protection, and it gives phase 3's git hook one command to allow — one more API call per merge.
- Ruling: `watch-checks.sh` reads check runs only, not commit statuses (`shortcut:` in the script) — CI jobs on GitHub report as check runs — a required commit status shows as missing, and ship stops rather than merging.
- Ruling: `success`, `neutral` and `skipped` pass, and every other conclusion fails — branch protection does the same — a skipped required job counts as passing.
- Ruling: the watch ends at the first failing check — fixing starts sooner — a second failure shows only in the next round.
- Ruling: a CI re-run for an infrastructure failure counts as a fix round — the cap stays absolute — one fewer real fix attempt.
- Ruling: new config field `Merge method` (`merge`, `squash` or `rebase`), default `merge` — the REST merge needs a method — a repo that forbids merge commits must set it, or ship stops on GitHub's refusal.
- Ruling: the level can be `none` when nothing that ships changed — no release for a change no user gets — a misjudged `none` ships unbumped, which the description states.
- Ruling: when the branch already changed the version, ship leaves it and states both its level and the rules' level — the brief says bump only when the version doesn't already differ — an under-bump when they disagree, visible in the description.
- Ruling: no versioning script; the agent edits the version files — formats differ by language — an arithmetic slip, caught by review.
- Ruling: build writes the progress entry with `Status: DONE` before calling ship and doesn't change it after — the entry reaches the default branch only through the merge — an unmerged branch's log says DONE.
- Ruling: ship fills the caller's lines with the pull request number, commits and pushes before watching — nothing can be committed after the merge — one extra CI run per pull request.
- Ruling: the gh stub gains route answer files separated by `--8<--`, and `gh.pull-<N>` keeps its shape — phase 1's tests stay as they are — two answer shapes in one stub.
- Ruling: this session opens its pull request by following `skills/ship/SKILL.md` by hand and ends with `STATUS: DONE pr=<n>`, merge-ready and unmerged — the installed build skill predates ship, and Decisions 11 and 12 say Joey merges phase 2 — none.
- Ruling: the scenario fixtures stay in the session's scratch folder — as in phase 1 — re-running the scenario means building them again.
- Ruling: tasks run in order, with no parallel groups — each built on the one before — a slower session.
- Ruling: ship doesn't switch branches or pull after merging; the runner does — a person using ship alone stays on the merged branch.
- Ruling: this phase leaves `run-phases.sh` and its parked test gaps alone — no runner behavior changes here — the gaps wait for phase 3 or 4.

From the build:

- Ruling: `gh.pull-<N>` answers only GET calls, and an empty one falls through to the route file — the plan's GET rule — none.
- Ruling: watch-checks' "three failures in a row" counts failed polls, and a full poll resets it — one transient error shouldn't stop a merge — a one-shot check can take two poll intervals.
- Ruling: several check runs with one name count as the worst of them — the safe direction — a stale failing run from another app could block a merge.
- Ruling: merge-pr.sh takes the full sha exactly as the `CHECKS:` line prints it, so a short sha reads as a moved head — the safe direction — ship must copy the sha.
- Ruling: merge-pr.sh passes on watch-checks' usage (64) and missing-gh (66) exits — watch-checks already said why — none.
- Ruling: a version that isn't major.minor.patch, or a base that released after the branch forked, still gets its pull request (or draft) opened before ship stops with NEEDS_OWNER — the status line names the pull request — an unbumped pull request stays open.
- Ruling: when the base released after the branch forked, ship stops instead of bumping from the base's version — merging the base in is ruled out, so the branch can't get a clean changelog or version file — the owner brings the base in by hand; rare, since each phase starts from a fresh pull.
- Ruling: build hands ship the ledger path and the base branch — ship writes `Ship:` lines and must know the base — none.
- Ruling: gh fills `{owner}` anywhere in the endpoint, the query string included — gh api's help says so — if wrong, the open pull request isn't found and GitHub refuses the second one.
- Ruling: a rejected push or a head moved to someone else's commits stops ship with NEEDS_OWNER ("has commits this session didn't verify"), with no merging-in and no conflict path — unverified code never merges — a co-worker's harmless push needs the owner.
- Ruling: four status lines joined the plan's wording: the two "didn't verify" lines, "fails from <the outage or incident>, not from this change", and "is ready; it waits for the owner: <the item>" — the review found cases the plan missed — callers must expect them.
- Ruling: one resume rule — build resumes from the first task not complete, updates this phase's progress entry instead of appending one, stops at once on `Ship: STATUS: DONE`, and otherwise calls ship as resuming. Ship then runs steps 1 to 4 again (push, update the pull request, fill the lines) before watching — a resume never debugs a passing check, skips tasks or leaves local commits unpushed — one more push on every resume.
- Ruling: progress-log-template.md and run-phases.sh's header still say a phase "opens a pull request" — ship opens it inside the phase — none.
- Ruling: the scenario runs used fresh subagents that read `skills/ship/SKILL.md`, not `claude -p --plugin-dir .` — the session's permission check refused a nested headless session with broad tool access — the Skill tool's own loading of ship wasn't exercised.
- Ruling: the scenario's fake gh is stateful (pull request, head read from a bare origin, merge) and applies `--jq` with real jq — the shared stub can't model a pushed fix — fixtures stay in scratch.
- Ruling: a branch that changes the config's merge rules waits for the owner — the D2 run showed a branch could loosen them for every later pull request — a harmless tightening also waits.
- Ruling: the always-wait line names what changes as a noun phrase — the D1 run printed "it changes changing ..." — none.
- Ruling: a failing check in verify's report is fixed before the push and isn't a fix round, and one that can't be fixed stops with `STATUS: BLOCKED branch <branch>: <check> fails in verify` — three runs pushed a failure they already knew — none.
- Ruling: when the caller stopped early, a failing or unrun check doesn't stop ship; the draft carries verify's report as it is — build's early stops must reach their draft — none.
- Ruling: a ship resumed after its pull request already merged has no special rule — the runner skips a phase whose DONE entry reached main, and an empty diff gives level `none` and a pull request GitHub refuses — a session that dies between `MERGED` and its last ledger line can open a stray pull request the owner closes.
- Ruling: step 7's owner stop doesn't list the scripts a required check runs — ship merges only commits this session made and verified, and weakening a test is a hard limit review checks — a weakened check could auto-merge under `Merge: auto`.
- Ruling: under `Merge: wait` the runner stops on ship's NEEDS_OWNER instead of waiting for the merge — Decision 12 decides it — in a wait repo the owner restarts the runner after each merge.

### Parked or left over

- A draft opened on an early stop stays a draft: GitHub's REST API can't mark it ready, so its merge is refused and ship stops BLOCKED until the owner marks it ready. Phase 3 or a later retro.
- A pull request closed without merging, found on a resume, has no rule: ship would try to open a second one.
- A CI re-run (ship 6.2) writes no `Ship: round` line, so a resume counts one round too few. PATCHing the body each round can overwrite a person's edits.
- watch-checks: `per_page=100` without paging (past 100 check runs a required check reads as missing; stops safely); a check name with a backslash never matches; a pull request number like `03` passes validation.
- A push refused for another reason (a pre-receive rule, permissions) reads as "someone else pushed". On a host other than GitHub nothing says a person merges.
- A diff that hits several owner stops names only one. Ship's step 2 Done-when has no early-stop exception for static checks. The base-released check compares only the version files the branch's config lists.
- CHANGELOG 0.5.0 doesn't list the brief-template and setup-project wording changes.
- The design-job-board-feed example's required checks read "none yet; open question...", which ship stops on as NEEDS_OWNER.
- Phase 1's runner test gaps are still open (`--to`, missing-gh exit 66, pulling between phases, the last `STATUS:` line, the brief's own progress-log path).

### For the next phase

- Phase 3's git hook should allow a merge made by `skills/ship/scripts/merge-pr.sh` (a `PUT .../pulls/<n>/merge` with `-f sha=`), and nothing else that merges.
- Once this pull request merges, this repo's base config says `Merge: auto`, so later phases merge themselves when the `skills` check passes and nothing waits for the owner. A phase that touches `.github/workflows`, the merge fields or an always-wait item stops with NEEDS_OWNER, and the runner stops there.
- Ship's status lines are in `skills/ship/SKILL.md`, steps 1 to 8; the runner treats anything but `STATUS: DONE pr=` as a stop.
- To test a script that calls a new `gh api` route, add `$STUB_DIR/gh.route-<METHOD>-<slug>` files (see `tests/test-gh-stub.sh` for the slug rules). `tests/test-watch-checks.sh` and `tests/test-merge-pr.sh` are the patterns.
- The scenario fixtures (a stateful fake gh in Python, a bare origin per case, cases A, B, C2, D1, D2 and D3) were in this session's scratch folder and are gone. Rebuild them from the description in this phase's pull request if ship changes.
- `skills/ship/SKILL.md` is at about 11,990 bytes against a 12,000 cap. New detail goes in `references/`.
- `claude plugin validate .` passes, with one warning: there is no plugin icon.

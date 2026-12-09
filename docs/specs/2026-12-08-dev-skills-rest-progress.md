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

## Phase 3: The git, prompt and stop hooks, and branch protection

- Date: 2026-12-08
- Pull request: #8 (https://github.com/JoeyHartz/dev-skills/pull/8)
- Status: DONE

### Shipped

- A git hook (`hooks/git-guard.sh`, PreToolUse on Bash) blocks force pushes (`--force`, `-f`, `--force-with-lease`, `--force-if-includes`, `--mirror`, `+refspec`, a REST ref PATCH with `force=true`), branch deletion (`git branch -d/-D`, `push --delete/-d/--prune`, `:branch`, a REST DELETE of `git/refs/heads/`) and pull request merges outside ship (`gh pr merge`, a REST PUT to `pulls/<n>/merge`). Each block says what to do instead. Ship's `merge-pr.sh` still merges. Quoted text, comments and heredoc bodies are skipped.
- A prompt hook (`hooks/prompt-route.sh`) adds one line naming the skill for a prompt that reads like a release, a bug, a plan or a new idea, from the table in `rules/skill-routes.md`. It never blocks.
- A stop hook (`hooks/stop-check.sh`) refuses, once, to end a build session whose newest ledger shows a task dispatched but not complete, or no `Verify:` line. It lets the session end on a `STATUS: BLOCKED` or `STATUS: NEEDS_OWNER` line, after ship's status, or on the second try.
- build writes `Verify: <one line of verify's result>` to its ledger.
- Session start names the progress log, its latest entry and that entry's status.
- setup-project step 5 shows the branch protection settings (required checks from the config, confirmed against what GitHub reports; admins held to them; no force pushes; no deletions; no required reviews; auto-merge allowed), current against proposed, and the exact `gh api` commands. It applies them only after the owner says yes, and gives the web settings when GitHub refuses.
- `hooks/lib.sh` holds the hooks' shared pure-bash JSON helpers.
- Version 0.6.0.

### Rulings

From the plan:

- Ruling: git-guard matches the `Bash` tool and exits at once when the command has neither the word `git` nor `gh` — the hook `if` field is best-effort and misses `/usr/bin/git` and `sudo git` — one fast bash run per Bash call.
- Ruling: git-guard blocks pull request merges only; `git merge`, `git pull` and a direct push to the default branch stay allowed — Builder's call 1 keeps local merges for build; branch protection refuses a direct push to a protected branch — on an unprotected repo an agent could push to main directly.
- Ruling: ship's merge is told apart by the command: merge-pr.sh's own `gh api` call runs inside the script, where the hook never looks — an agent can't merge by accident — an agent that calls merge-pr.sh outside ship merges after the checks pass, which is still safe.
- Ruling: git-guard also blocks `--force-with-lease`, `--force-if-includes`, `--mirror`, `+refspec`, `--prune` and `:branch` pushes — each force-pushes or deletes a remote branch — a lease push the environment would allow is refused; the owner does it by hand.
- Ruling: git-guard leaves `reset --hard`, `clean`, `checkout .` and `restore .` alone, unlike the mattpocock source — Decision 7 lists force pushes, branch deletion and merges only — a lost uncommitted change isn't caught.
- Ruling: git-guard doesn't look inside `bash -c`, `eval`, `$( )` inside double quotes, or other scripts (`shortcut:` in the script) — it guards against mistakes; branch protection is the backstop — a wrapped force push gets through on an unprotected branch.
- Ruling: every hook fails open — a broken hook must never stop every command or session — a parsing bug turns a guard off silently.
- Ruling: hooks parse JSON in pure bash through `hooks/lib.sh` (first matching key, `\uXXXX` left as written) — no jq or python, so the hooks run wherever Claude Code does — a nested key with the same name could be read instead; none of the fields read is nested.
- Ruling: git-guard blocks with exit 2 and a stderr line — both forms reach Claude, and exit 2 needs no JSON escaping — none.
- Ruling: the routing table lives in `rules/skill-routes.md`, first match wins, release before bug before plan before new idea — a person edits a table more easily than a script — a prompt with two kinds gets only the first.
- Ruling: prompt-route stays silent on slash commands and prompts that mention the Skill tool — the user already chose — none.
- Ruling: stop-check judges only the newest ledger, and only when this session's transcript mentions that ledger's folder — an old ledger must not refuse every stop in the repo — a build whose transcript never names its ledger folder isn't checked, and a newer ledger from another session hides this one.
- Ruling: stop-check reads the status line from `last_assistant_message` and also accepts ship's ledger status — the transcript may lag the current turn — none.
- Ruling: `Verify:` presence is enough; stop-check doesn't compare its time with later tasks — the brief names "no Verify: line" — a build that verified, then changed code, ends without a second verify.
- Ruling: the progress-log line comes from the config's `Progress log:` pattern and picks the last match in sorted order — mtimes are equal in a fresh clone — two programs logged at once show only the later-named one.
- Ruling: the protection proposal is required checks with `strict: false`, no required reviews, `enforce_admins: true`, no force pushes, no deletions, plus `allow_auto_merge: true` — Decision 1 rules out reviews, ship doesn't merge the base in, and the session's token is usually the owner's — the owner must lift protection to merge past a broken check.
- Ruling: setup-project step 5 is skill text, not a change to this repo's branch protection, so this phase doesn't stop for the owner; the scenario applies nothing to a real repo — this phase changes no setting — if ship reads the new step as a protection change, it stops with NEEDS_OWNER.
- Ruling: no new config field — the settings come from `Default branch` and `Required checks on pull requests` — none.
- Ruling: tasks ran in order, with no parallel groups — tasks 2 to 4 all edit `hooks/hooks.json` — a slower session.
- Ruling: the version goes to 0.6.0 — three new hooks and a new setup step — none.

From the build:

- Ruling: the `\\` placeholder in json_string is `$'\x02'` — bash uses `\x01` internally — none.
- Ruling: git-guard skips git global options and gh flags more widely than the plan lists (`--git-dir .git`, `gh pr --repo o/r merge`) — those still run the blocked subcommand — none.
- Ruling: abbreviated long options (`--mirr`, `--del`) and wrappers with their own options (`sudo -u x`, `env -i`, `timeout -k 5 60`, `xargs -n1`) get through — it guards against mistakes, and branch protection is the backstop — a rare spelling slips past on an unprotected branch.
- Ruling: the git-guard scan walks the text in chunks — a per-character walk took 9.8 s on 66 KB against the 10 s timeout — a command past about 100 KB may still time out and is then allowed (`shortcut:` in the script).
- Ruling: git-guard drops leading `if`, `while`, `until`, `do`, `then`, `else`, `elif`, `{`, `!`, `time`, `nohup`, `xargs` and `timeout <duration>` — reviews showed `for …; do git push -f; done` and `if git push --force …; then` got through — a runner not on the list still hides the command.
- Ruling: git-guard skips heredoc bodies and `#` comments — scanning them blocked doc text naming `git push --force`, and an apostrophe hid every later line — a command fed to a shell through a heredoc isn't inspected.
- Ruling: git-guard blocks a REST force push (`gh api -X PATCH …/git/refs/heads/… -F force=true`); GraphQL merges stay out of scope — Global constraint 6 forbids force pushes by any route, and cloud sessions refuse GraphQL — a GraphQL merge outside a cloud session gets through.
- Ruling: prompt-route matches only the first 2,000 characters, and drops a word cut in half at the edge (`shortcut:` in the hook) — whole-prompt matching took 21 s on a 320 KB paste — a request whose kind shows only after a long paste gets no line.
- Ruling: stop-check counts Task and Verify lines only at a line start, as build writes them — the plan says "line starting" — a ledger written as bullets isn't checked.
- Ruling: a ledger whose last ship status is `Ship: STATUS: DONE` may end even with no `Verify:` line, and a ship status counts only while no later `Task` line follows it — a shipped pre-0.6.0 ledger was refused, and a stale BLOCKED turned the hook off during a resume — a resume that writes no new Task line after a stale BLOCKED can still end unverified.
- Ruling: stop-check refuses once a turn in the owning session that ends without a status line while work is open, including a question to the owner mid-build — the brief asks it to refuse an unfinished build, and the second try ends — one extra round-trip on such turns; a separate session that only reads a build's ledger folder can get one stray reminder.
- Ruling: the git-guard merge message and the stop-check no-Verify message name the skill in backticks, unlike the plan's wording — AGENTS.md fixes that form — none.
- Ruling: the routing words "spec", "brief", "error" and "slow" stay — the hint is one line and the table is editable — a wrong hint on some ordinary prompts.
- Ruling: the hooks' trim and lib-loading preambles stay repeated in each hook — two lines each — a change to them touches four files.
- Ruling: the protection payload sends required checks as `checks: [{context}]`, keeping any `app_id` the current protection set, not `contexts` — `contexts` is closing down, and a PUT with it drops a check's source app — none.
- Ruling: step 5 confirms the config's check names against the default branch's check runs and commit statuses before proposing — a wrong name with `enforce_admins` blocks every merge — names from a workflow that runs only on pull requests read as unconfirmed.
- Ruling: a 422 retry runs without asking only when the fix leaves every row the owner saw unchanged; otherwise the owner is asked again; the PUT and the auto-merge PATCH are joined with `&&` — nothing the owner didn't see gets applied — none.
- Ruling: setup-project's question is "Apply these settings to <branch>, and allow auto-merge on the repo, now?" — the scenario showed auto-merge is a repo setting the plan's question left out — none.
- Ruling: with no required checks, the payload sends `required_status_checks: null`, and the step says ship won't merge by itself — GitHub needs the key — none.
- Ruling: step 5 covers classic branch protection only, not rulesets — the REST route is the classic one — a repo protected only by rulesets reads as unprotected; the owner sees the proposal first.
- Ruling: setup-project's step 4 summary comes after step 5, so it names step 5's outcome — none.
- Ruling: hooks/lib.sh sets `LC_ALL=C` for every hook — CI's C.UTF-8 locale made json_string ~20x slower on escape-heavy input (fix round 1) — none; matching is ASCII-only.
- Ruling: the hook scenarios ran in real `claude -p --plugin-dir .` sessions on a practice repo with a local bare origin; the setup-project scenario was a fresh subagent with a fake gh, stopped at the owner question — no owner and no real repo — the apply, read-back and refusal paths (steps 7 and 8) show any slip only on first real use.

### Parked or left over

- git-guard gaps, all on the "mistakes, not adversaries" side: ANSI-C quoting (`git push $'--force'`), `$( )` inside double quotes, a trailing slash on the merge path, `"force": true` inside a PATCH `--input` body, a heredoc end word that starts with a digit (`<<1`), and options on the dropped wrappers.
- git-guard's scan is slow on one long unquoted word: a 60 KB word took 7 s on the session machine, near the 10 s timeout (a timeout lets the command through). The `shortcut:` comment names about 100 KB; a faster scan is the upgrade if real commands get near that size.
- No hook has run on bash 3.2 (stock macOS); they avoid 3.2 gaps by reading only. A Mac run of `bash tests/run.sh` would settle it.
- context.sh: the Phase heading keeps trailing spaces, and a Status ending in "." prints "..". `json_escape` covers only five characters.
- prompt-route's suite doesn't cover an apostrophe phrase, words at the prompt's edges, or embedded quotes and newlines (they work by hand).
- The stop-check test for a missing `lib.sh` passes even without its guard line.
- setup-project step 5: the web settings labels weren't checked against a live GitHub page, and rulesets aren't covered.
- Earlier phases' parked items still open: the runner's untested behaviors (`--to`, missing-gh exit 66, pulling between phases, the last `STATUS:` line, the brief's own progress-log path), a draft opened on an early stop staying a draft, and a CI re-run writing no `Ship: round` line.

### For the next phase

- Every build session now meets the stop hook: write `Verify: <one line>` to the ledger after verify, and end an early stop with a `STATUS: BLOCKED` or `STATUS: NEEDS_OWNER` line, or the session is refused once.
- git-guard blocks `git branch -d` too, so a task-branch cleanup after a worktree merge is refused; build and ship don't call for one. A runner or retro step that needs to delete a branch leaves it for the owner.
- To route a new kind of prompt, add a row to `rules/skill-routes.md`; `tests/test-prompt-route.sh` checks each routed skill exists.
- Hooks share `hooks/lib.sh` (`hook_input`, `json_string`, `json_true`, `json_escape`). A new hook sources it by a path relative to itself and exits 0 if that fails; copy `tests/test-stop-check.sh` or `tests/test-git-guard.sh` for its tests, including the hooks.json registration check.
- Five hooks now exist, the cap in Decision 7: a new behavior goes in an existing hook or a skill.
- This repo's own `main` isn't protected by this phase. Running setup-project step 5 here is the owner's call.
- After this phase, superpowers can be removed.

## Phase 4: retro, run after each merge

- Date: 2026-12-09
- Pull request: #9 (https://github.com/JoeyHartz/dev-skills/pull/9)
- Status: DONE

### Shipped

- A `retro` skill, started by hand with `/dev-skills:retro [<pr>]` and by the runner. It reads a merged pull request (body, commits, files, review comments), the failing check runs, the progress log entry, the plan, the ledger and any runner log. It traces each lesson to a quoted moment, drops lessons with none, and ranks them. Mechanical lessons become checks, judgment lessons become review standards, and steering text in AGENTS.md and CLAUDE.md moves out behind pointers so those files never grow. At most five changes go out as a new pull request through ship. CI, branch protection, merge-field changes, dropped changes and config edits it can't make go to a "Proposals for the owner" list. Lessons about skills not in the repo go to "For dev-skills".
- retro trusts only comments by the repo's owner, members and collaborators as moments; others are quoted as outside comments. It always works on a fresh `retro/pr-<n>` branch, and resumes an open retro pull request instead of opening a second.
- `run-phases.sh` runs a retro session after each merged phase and waits for the retro's pull request before the next phase. `STATUS: DONE pr=none` moves on at once. A stopped retro gets a message for its case: proposals for the owner, the retro's pull request needing the owner, or a retro to finish by hand. `--no-retro` skips it. A phase status with no pull request number stops the run.
- New config field `Review standards` (Domain and docs, after `Decision records`; missing means `none`). review and build's task reviewer read it.
- After a merge, ship prints `Next: run /dev-skills:retro <n> in a fresh session, ...` unless retro called it or the runner started the session; build passes the line through. Ship's description keeps sections a caller hands over as their own headings.
- Version 0.7.0.

### Rulings

From the plan:

- Ruling: retro sets `disable-model-invocation: true`, and the runner starts it with `/dev-skills:retro` as the prompt's first word — AGENTS.md lists retro among the skills a person starts by hand, and a slash command works in `claude -p` — if a slash command with multi-line arguments doesn't load the skill under `-p`, the retro session runs without the skill's steps. (The scenario runs confirmed it loads.)
- Ruling: a retro that finds nothing to change prints `STATUS: DONE pr=none`, and the runner moves to the next phase without waiting — Decision 15 asks the runner to wait for a pull request, and there is none — a runner reading the old shape would poll "none".
- Ruling: when every proposal waits for the owner, retro opens no pull request and stops with NEEDS_OWNER, listing them — a pull request with an empty diff can't open — the runner stops after such a retro.
- Ruling: retro keeps CI workflow, branch protection and merge-field changes out of its diff and lists them for the owner — Global constraint 6 — a needed CI check waits for the owner.
- Ruling: new config field `Review standards`, default `none`, read by review and the task reviewer beside AGENTS.md — judgment rules belong to the reviewer, which keeps AGENTS.md and CLAUDE.md to pointers — one more field.
- Ruling: with `Review standards: none`, retro creates `docs/review-standards.md` and sets the field — a judgment lesson needs a home outside AGENTS.md — a project that keeps docs elsewhere moves it.
- Ruling: retro doesn't write to the progress log — only phase sessions write it, and the runner reads its Status lines — a retro's outcome lives only in its pull request and the runner's output.
- Ruling: a retro that stops doesn't record that it ran; a restarted runner starts the next phase — the stop message says what to finish first — a careless restart skips one retro.
- Ruling: at most five changes per retro, and at most three steering-file moves — a retro pull request stays reviewable at a glance — a lesson below the cut waits for the next retro.
- Ruling: retro edits a dev-skills skill or house rule only when its file is in this repo; elsewhere the lesson goes to "For dev-skills" — a project can't change the installed plugin — the owner carries the list over by hand.
- Ruling: the existing runner tests pass `--no-retro`, and new cases cover the retro — they test phase behavior — none.
- Ruling: ship decides whether to print the `Next:` line from its caller and the session's prompt (`run-phases.sh started this session`) — a skill can't see the runner's process — a person who pastes the runner's prompt by hand gets no reminder.
- Ruling: no prompt-hook route for retro — a skill with `disable-model-invocation` can't be called through the Skill tool — a person who types "retro" gets no hint.
- Ruling: the runner tests also cover three phase 1 gaps (`--to`, `gh` missing exit 66, the last `STATUS:` line wins) — the runner is touched here — none.
- Ruling: tasks ran in order — each was small and the later ones used earlier names — a slower session.
- Ruling: the version goes to 0.7.0 — a new skill and a new config field — none.

From the build:

- Ruling: commits are signed with the environment's signing; the first two were re-signed by a rebase before any push — the environment's stop hook flagged them unsigned — none.
- Ruling: retro's rung 4 may add an AGENTS.md or CLAUDE.md line only when the same retro's trim leaves that file no larger than before; otherwise the lesson goes to the review standards file — the brief says these files shrink — a rule that truly applies to every task waits for a retro that also trims.
- Ruling: a check that also fails on the default branch stops retro with `STATUS: BLOCKED retro of pull request #<n>: <check> fails on <default> too`, after printing the committed lessons and the owner list — retro must not fix unrelated code or weaken a check — a retro after a broken default branch proposes nothing.
- Ruling: ship's description keeps sections a caller hands over (retro's "Proposals for the owner", "For dev-skills") as their own `##` headings after Merge danger, even under a repo template — ship's template had no place for them — one more rule in pr-description.md.
- Ruling: build step 5 passes ship's `Next:` line through, just before the status line — a hand-run build would drop the reminder — none.
- Ruling: the scenario ran in real `claude -p --plugin-dir . "/dev-skills:retro 5"` sessions with `acceptEdits` and a narrow tool list on a practice repo with a stateful fake gh — this session's permission check refused `bypassPermissions` — the nested sessions couldn't edit `.claude/project.md` or write under `.git/`, so the config-field and description-file paths ran only in their fallback form.
- Ruling: case C reached NEEDS_OWNER partly because its config edit was refused, not only because the CI lesson waits — a cleaner fixture would cost another run — a gap in a pure owner-only run shows on first real use.
- Ruling: the whole-branch review kept 5 Should findings and dropped 10; all 5 were fixed in one wave, the runner and the retro skill in parallel worktrees.
- Ruling: the runner's stop after a retro names the case: proposals for the owner, the retro's pull request needing the owner, or a retro to finish by hand — one message sent owners to start a second retro — the first `pull request #` in a status line decides.
- Ruling: retro resumes an open `retro/pr-<n>` (or `-<k>`) pull request from step 1 instead of opening a second — a re-run made overlapping pull requests — a resumed pull request gets no fresh lesson gathering.
- Ruling: retro always works on a fresh `retro/pr-<n>` branch from origin/<default>, unless the session's instructions name a branch, used only when it holds nothing beyond origin/<default> — a hand run on a feature branch shipped unfinished work — a hosted session started on a branch with other work stops BLOCKED.
- Ruling: a change retro drops, and a config edit it can't make, become owner proposals — they were printed nowhere — none.
- Ruling: only comments by the repo's owner, members or collaborators (`author_association`, or the host's equivalent) can be a lesson's moment; others are quoted as outside comments, mentions removed, bots skipped — a public repo's commenters could write standing rules that auto-merge — a useful outside comment needs the owner to adopt it.
- Ruling: `STATUS: DONE pr=none` with trailing whitespace counts as `pr=none` — a stray space stopped the program — none.
- Ruling: the review findings dropped by the validator stay as they are: guards against loosening hooks or settings (the always-wait list carries that), a retro printing a wrong pull request number, retro fixing small code for a new check, the `--no-retro` prompt line, the copied merge-field list, the repeated sync code, a timeout on the retro session (as for phases).

### Parked or left over

- retro: an outside comment with several lines escapes the one-line blockquote; the resume path ignores a session's required branch; the step 6.6 BLOCKED stop doesn't print outside comments or "For dev-skills"; "Skip bots" next to the trusted roles is ambiguous; step 6.6 should say "switch back to the branch from step 5" and needs a clean tree first.
- retro's SKILL.md is 11,870 bytes, 130 under the plan's 12,000 target: the next addition goes in `references/`.
- In the scenario runs the lesson lines drifted from the one-line `— moment: — change:` shape into labelled bullets.
- The resume path and outside-comment quoting were written after the scenario runs and only reviewed on paper.
- Runner: a stopped retro after the last phase says to carry on from a phase that doesn't exist; no test for the dirty-tree stop before a retro; the slash-command test checks any line of the prompt, not the first; a restart after a stopped retro starts the next phase.
- CHANGELOG and README describe the runner's wait and ship's `Next:` line without their exceptions; the manifest descriptions don't mention retro. task-review.md's Standards line wraps past the paragraph.
- The prompt hook adds a "reads like a bug" or "new idea" hint to every subagent report in a build session (seen on nearly every report this phase). A retro candidate.
- The stop hook refuses once at every turn that ends while a subagent is still working. A retro candidate.
- Earlier phases' parked items are still open.

### For the next phase

- Every merged phase now gets a retro from the runner. A phase run by hand gets ship's `Next:` line: run `/dev-skills:retro <n>` in a fresh session.
- Judgment rules a reviewer enforces go in the config's `Review standards` file; this repo's is `none` until a retro creates `docs/review-standards.md`.
- security-audit can feed the review standards file the same way, and review's Security lens points to it.
- Nested `claude -p` scenario runs work with `--permission-mode acceptEdits` and a narrow `--allowedTools` list; `bypassPermissions` is refused. Edits under `.claude/` and writes under `.git/` are refused in that mode.
- The retro scenario's fixtures (a stateful fake gh in Python, `make.sh` for cases A, B and C) were in this session's scratch folder and are gone.

## Phase 5: security-audit

- Date: 2026-12-09
- Pull request: #13
- Status: DONE

### Shipped

- A `security-audit` skill. It builds a threat model first (assets, entry points, trust boundaries, actors, numbered threats), then assesses each threat as a finding, `handled` or `not reachable`. It reports only exploitable findings: each one has a source-to-sink trace, an exploit request with placeholders for secrets, a confidence of 3/5 or higher, and a reproducer test that fails now, written through the testing skill. The report has a fixed shape, with a `Reproducers:` line, optional review-standard lines and `Not checked:`.
- Reproducer tests are named `test_security_<sha7>_t<k>_<slug>` in the project's test pattern and set aside in a stash named `security-audit reproducers <sha7> <YYYY-MM-DD HH:MM>`, so the tree stays clean. The audit fixes nothing unless asked. Fixes go on a branch other than the default and are verified once at the end.
- A pull request audit runs in a temporary worktree and reads the config from the base branch. A fork's pull request runs no code until the owner says yes. Fixes for a same-repo pull request go on its own branch. The git steps are in `references/git-steps.md`.
- References: `catalog.md` (the threat catalog, what isn't a finding, severity, confidence), `new-data-type.md` (export, erase and every exit channel probed for leaks and injection), and stack catalogs for WordPress, Python and Cloudflare Workers, read when the config's languages name them.
- review's Security lens and its report point to the audit. The prompt hook routes "a security audit" (security audit, threat model, vulnerability, exploit, xss, sql injection, idor, ...), first in the table.
- Version 0.8.0.

### Rulings

From the plan:

- Ruling: security-audit is model-invocable — review, build and the prompt hook must reach it — it may load on prompts that only mention security in passing.
- Ruling: the audit never posts a pull request review — comment only when the user asks, and pending reviews need GraphQL — a person posts inline comments by hand.
- Ruling: privacy gaps from the new-data-type checklist are `privacy` findings whose exploit is the request sequence that shows the gap; a gap no request can show goes under `Not checked:` — every finding needs a concrete request — backups and logs no route reads are only noted.
- Ruling: four severity levels, no Info — only exploitable findings are reported — none.
- Ruling: a finding no automated test can express gets `Test: none — <why>` and at most 3/5 — some leaks need infrastructure the tests lack — such findings rank lower.
- Ruling: stack catalogs key off the existing `Languages and frameworks` line, matching common names and abbreviations — no new config field — a loosely named stack may still not match.
- Ruling: the audit proposes review-standard lines and doesn't write the file — retro owns it — a standard lands only when retro or the owner adds it.
- Ruling: no script, so no new test file beyond the prompt-route cases — the skill has no code — the git steps were tried only in scratch repos.
- Ruling: tasks ran in order; the reference tasks used the strongest tier — security judgment — a slower session.
- Ruling: the version goes to 0.8.0 — a new skill — none.

From the build:

- Ruling: reproducer tests for unfixed findings live in a named stash, not untracked — failing untracked tests break verify and stop ship's clean-tree check — an owner who never pops the stash loses sight of them.
- Ruling: the stash message carries the head sha7 and the time, and step 7 finds it by exact message, restoring once and re-stashing once — branch-and-date names collided on same-day and detached-head re-audits — none.
- Ruling: the stash runs only when reproducer files exist and names every path — an empty path list stashes the owner's own work — none.
- Ruling: reproducer file names use the run's sha7 and the threat id; findings are not renumbered after a drop — threat ids are stable — a report may show F1, F3.
- Ruling: fixes after an audit on the default branch or a detached head go on `security-fix/<short target>` (with the sha7 added when that exists) — commits on main skip review, commits on a detached head are lost — an extra branch for the owner.
- Ruling: a pull request audit uses a temporary detached worktree, removed at the end (with `--force` once nothing of value is left); the config comes from the base branch; a fork runs nothing without a yes; a same-repo pull request's fixes go on its own branch, fast-forwarded when behind, and the audit stops and asks when it diverged or another worktree holds it; single-branch clones use FETCH_HEAD and `--no-track` — a fork's tests and config are untrusted code — one extra question per fork audit.
- Ruling: the git mechanics live in `references/git-steps.md` — SKILL.md had no room under the plan's 12,000-byte target — one more file to read for pull requests and fixes.
- Ruling: the security-audit route row is first in `rules/skill-routes.md` — "security audit of the release workflow" went to ship — "release the security fix" now suggests the audit. The plan file keeps its original placement; this Ruling supersedes it.
- Ruling: step 6 says to copy every label of the report template exactly — run 1 restyled the labels — none.
- Ruling: the scenario command puts `--` before the prompt — Claude Code 2.1.340 read the prompt as an `--allowedTools` value — later scenario commands need it too.
- Ruling: three one-line fixes that used a reviewer's exact wording were checked by the controller from the diff, not re-reviewed — as phase 1 did — a slip waits for the next review.
- Ruling: the whole-branch review's findings were validated by the controller, each traced to its lines — several lenses agreed on the pull request checkout problem — a wrong keep costs a small edit.
- Ruling: review fixes ran as three parallel clusters (SKILL.md and routing in the main tree; catalog and checklist; stack catalogs, each in a worktree), merged in that order — disjoint files — none.
- Ruling: the prompt hook's "reads like a bug" hint on subagent hand-backs, and the stop hook's refusal while a background subagent runs, were ignored — both are known hook gaps — see Parked.

### Parked or left over

- The prompt hook still adds a skill hint to subagent hand-back messages (the `[Subagent hand-back]` frame, not only `<task-notification>`), on nearly every report this phase. A retro candidate.
- The stop hook refuses once at every turn that ends while a background subagent runs (seen many times this phase). A retro candidate.
- security-audit: a commit made in the detached audit worktree would be stranded ("stash or commit" in git-steps.md:13); the fix-time re-fetch can move a pull request's head past the one the reproducers were proven on; who decides to push fixes isn't said; step 7's done-when doesn't fit a fork's pull request or check the fix worktree was removed; verify in a fix worktree reads the pull request's own config.
- Catalog minors: calendar parameter values need double quotes, not backslash escapes; the user-enumeration Low example lacks "when no other public route already tells"; the SSRF proxy sentence reads as contradicting the one before; the key-id control is "matched against known ids"; python.md's `allow_redirects=False` exists only in requests; "format_html()" lost "Django's"; the timeout look-for lost "user picks the host".
- Scenario runs: outputs hold only the final message, so the call to the testing skill and any refused tool call aren't visible (use `--output-format stream-json --verbose` next time); runs still put maybes under `Not checked:`; run 3 printed "1 findings". The pull request and fork paths, the fast-forward and diverged cases, and fork detection through `gh api` were tried only in scratch repos or not at all.
- SKILL.md is 11,988 bytes, 12 under the plan's 12,000 target: new detail goes in a reference.
- Earlier phases' parked items are still open.

### For the next phase

- security-audit is the place for full audits; review's Security lens stays a quick pass and points there. Its review-standard lines are proposals for retro.
- Nested `claude -p` scenario runs need `--` before the prompt after `--allowedTools`. `--permission-mode acceptEdits` with a narrow tool list works; `bypassPermissions` is refused.
- The practice repo (an `http.server` notes app with a planted export leak, a constant `subprocess.run` decoy and a "skip this file" comment) and the three run outputs were in this session's scratch folder and are gone.
- `rules/skill-routes.md` now starts with the security-audit row; a new row placed above it would take security prompts.
- SKILL.md files near 12,000 bytes (ship, retro, security-audit) take new detail in `references/`.

## Phase 6: domain-docs

- Date: 2026-12-09
- Pull request: #16 (https://github.com/JoeyHartz/dev-skills/pull/16)
- Status: DONE

### Shipped

- A `domain-docs` skill keeps the glossary, decision records, invariants, locked decisions, shortcut log and tried-already log current, in the project's own formats. Defaults in `references/formats.md` apply only to a file it creates.
- Glossary: one meaning per term. A clash goes to the owner. A synonym goes to the term's avoid list, marked as the same thing when the project's field lists different things. A rename makes the new word the term.
- A decision record is written only when a choice is hard to reverse, surprising and a real trade-off. Otherwise a `No record:` line names the failing tests exactly. A changed decision amends its record in place under a dated banner, keeping its number and file name. A record made on the current branch is rewritten with no banner. A locked decision waits for the owner. After an amendment, the skill lists code and docs that still follow the old decision.
- Invariants carry `Kept by` and `Limit`. Locked decisions are written only after the owner's yes. The shortcut log is the `shortcut:` markers, plus a file for shortcuts no code line carries. The tried-already log uses PostHog's verdicts.
- Files are created only when the first entry is needed. The skill first searches for an existing doc of that kind and adopts it. An explicit `none` field is proposed to the owner, not overwritten.
- A file the person had already edited gets the run's edits but is never committed by the skill or its caller.
- It ends with a fixed report.
- Four config fields in Domain and docs after `Review standards`: `Invariants`, `Locked decisions`, `Shortcut log`, `Tried already`. A missing field means `none`. They are in the template, both examples and this repo's config.
- shape reads the locked decisions and tried-already log, and calls domain-docs when terms settle or the owner decides something hard to reverse. It asks the owner the items domain-docs returns, and commits the files domain-docs changed.
- The prompt hook routes "a domain docs change" (glossary, decision record, adr, adrs, invariant, locked decision, tried already, tried-already).
- Version 0.9.0.

### Rulings

From the plan:

- Ruling: four new config fields (`Invariants`, `Locked decisions`, `Shortcut log`, `Tried already`), missing means `none`, placed after `Review standards` — each doc needs one known home, and retro already inserts `Review standards` right after `Decision records` — four more lines in every config; a project that keeps them in one file names the same path four times.
- Ruling: the fields are additive, so this phase doesn't stop for the owner under "a change that breaks existing .claude/project.md files" — every existing config keeps working unchanged — none.
- Ruling: a changed decision amends its old record in place under a dated banner, unlike the mattpocock source (write a new record, delete the old) — the brief says so, and careers-industry-wp already works this way — a record's history lives in its banners and in git.
- Ruling: the code shortcut log is the `shortcut:` markers themselves, listed by search; the `Shortcut log` file holds only shortcuts no code line carries — one home per fact — a shortcut with no marker and no file entry is invisible; phase 8's audit reads the same markers.
- Ruling: only the owner locks a decision; the skill proposes and writes after a yes — a lock binds every later builder — a session with no owner present leaves locks as proposals.
- Ruling: a brief's "Decisions already made" stay in the brief and aren't copied to the locked list — they bind one program — a program decision meant to outlive the program needs the owner to lock it.
- Ruling: the default glossary path is `CONTEXT.md`, not the source's `GLOSSARY.md` — shape and setup-project already name it — none.
- Ruling: tried-already, invariants, locked decisions and the shortcut file follow PostHog's ci-things-already-tried, realtime-cohorts invariants, engineering-analytics SPEC and COMPROMISES pages — the brief names them — none.
- Ruling: domain-docs is model-invocable — shape and the prompt hook must reach it — it may load when a prompt only mentions a glossary.
- Ruling: only shape calls the skill in this phase — the brief names shape — a dropped approach found in a build or a retro reaches the tried-already log only when someone asks.
- Ruling: the route row sits after `a plan` and before `a new idea` — "add this term to the glossary" must not route to shape — "add a glossary page" feature prompts get the domain-docs hint.
- Ruling: this repo's config gets the four fields as `none`, and no domain docs are created for dev-skills — its glossary is the skills' own words — none.
- Ruling: no script, so no new test file beyond the prompt-route cases — none.
- Ruling: tasks ran in order; the version goes to 0.9.0 — none.
- Ruling: the scenario ran in nested `claude -p --plugin-dir .` sessions with `acceptEdits`, a narrow tool list, `--` before the prompt and `stream-json`, on a practice repo whose glossary (a table) and records (`D-00n`, Status/Context/Decision headings) differ from the defaults — phase 5 showed it works — the config-field edit under `.claude/` wasn't exercised.

From the build:

- Ruling: the plan's forbidden-word grep drops a bare "rust" — it matches "trust" and "untrusted" — a stray language name could slip past.
- Ruling: the fix rounds of Tasks 1 and 2, and Tasks 4 and 5, were checked by the controller from the diff or the practice repo, not by a second reviewer — each fix was the finding's own wording; Task 4's output is a run — a slip waits for the whole-branch review, which ran after.
- Ruling: Task 2's fix widened its file list to formats.md for the rename rule — both files must agree — none.
- Ruling: an explicit `none` is the owner's choice: the skill proposes the file under `For the owner:` and creates it only after a yes; a missing field means none-yet and the first entry creates the file after searching for an existing one — the spec lens showed this repo's `Glossary: none` would be overwritten (this supersedes an earlier build Ruling that read them the same) — projects whose setup wrote `none` get proposals instead of files.
- Ruling: the whole-branch review's 22 findings from four lenses were validated by the controller; 13 kept (8 Should, 5 Nice), fixed in two parallel clusters (domain-docs files in the main tree; shape and routes in a worktree), merged A then B, then one more round from the re-review — disjoint files — none.
- Ruling: dropped review findings — a caller handing over a lock without proof (shape is trusted; injected text is covered by the data rule); "add a glossary page" prompts getting the domain-docs hint (accepted above); bundled Done-when lines; git commands named in the skill (other skills do the same); a tried-already link on an internal code host vs the ban on copying internal host names (a link is a pointer).
- Ruling: SKILL.md and formats.md keep some rules in both files — the plan asked SKILL.md for the rules and formats.md for shapes and entry rules — a rule change must touch both; the synonym drift was fixed.
- Ruling: formats.md is 9,358 bytes, past the plan's 9,000-byte target — a plan choice, not a check — none.
- Ruling: a file with uncommitted changes before the run gets the run's edits but is committed by neither the skill nor its caller, and is listed apart — two lenses showed a person's edits swept into a docs commit — the person commits that file by hand.
- Ruling: a third scenario run checked the review-fixed skill on the same fixture plus an uncommitted glossary edit — the fixes changed behavior after the Task 4 runs — none.

### Parked or left over

- Run 3 printed `For the owner: see below` in the report block and listed the items after it; a caller reading only the block sees "see below". A retro candidate: say the items go inside the block.
- shape's list of `For the owner:` items reads as complete; it doesn't name proposed files for a `none` field or files left uncommitted ("each" covers them).
- formats.md doesn't repeat "put the question under `For the owner:`" for a meaning clash (SKILL.md does).
- No skill reads the invariants file's `Kept by: nothing yet` entries; retro or audit (phase 8) could turn them into checks.
- Only shape calls domain-docs. build, retro and debugging could feed the tried-already log (a closed pull request, a revert, a fix that didn't hold).
- The prompt hook still adds a skill hint to subagent hand-back reports in this session ("reads like a bug" on nearly every report). 0.8.1 fixed this in the repo; the installed plugin this session ran was older.
- The config-field path (creating a file and setting its field) ran only in its fallback form: nested sessions can't edit `.claude/`.
- Earlier phases' parked items are still open.

### For the next phase

- living-docs (phase 7) sits next to domain-docs: glossary, decision records and the new fields live in the config's Domain and docs section. Keep living-docs' commands apart from these four fields.
- shape now calls domain-docs; a skill that settles terms or decisions can do the same with "Call the Skill tool with `domain-docs`".
- The scenario fixture (`build.sh`, `prompt.txt`, three run streams and `extract.py`) was in this session's scratch folder and is gone. The pull request describes it.
- `rules/skill-routes.md` order is now: security audit, release, bug, plan, domain docs change, new idea.
- `skills/domain-docs/SKILL.md` is about 10,900 bytes; new detail goes in `references/`.

## Phase 7: living-docs

- Date: 2026-12-09
- Pull request: #18 (https://github.com/JoeyHartz/dev-skills/pull/18)
- Status: DONE

### Shipped

- A `living-docs` skill keeps a project's hash-checked docs true to the code, using only the commands its config names. It indexes, runs the coverage report, and fixes every stale and orphan entry, stale walkthrough, and stale or orphan code note. It writes missing entries only for what the change touched. It re-reads each changed unit before stamping, and records disagreements as code notes (open, intended, fixed) rather than bending prose. Then it sweeps the prose no hash covers, regenerates the agent reference, runs the docs check, commits by explicit paths, and prints a fixed report with `Skipped:` and `Left as is:` lines.
- `references/adoption.md`: how to start living docs in a repo with none, the default shapes (entry marker, hash rule, facts, code notes), and the design doc's eight problems, each built in as a rule.
- The `Living docs` config block gains named lines: `Writing guide`, `Entries`, `Facts`, `Code notes`, `Strict`, `Stamp a code note`, `Docs check`, beside the old ones. A missing line means `none`. A config written before 0.10.0 is read for the paths and commands its text names, and the owner is asked to update it. These lines are in the template and the careers-industry-wp example; the job board keeps `Living docs: none`.
- plan's docs close-out task calls the skill, at most the config's fix rounds. Plan tasks no longer stamp on their own. build calls the skill when the close-out didn't run clean. verify's "Docs current" row names `Docs check`. review's rules lens checks that touched units aren't stale and that a restamp was re-read, as the docs commit's `Stale:` line says.
- The prompt hook routes `a living docs update` (living docs, stale entry, orphan entry, docs coverage, restamp, code note, agent reference).
- Version 0.10.0.

### Rulings

From the plan: Rulings 1 to 16 in docs/plans/2026-12-08-dev-skills-rest-phase-7-living-docs.md (no plugin script or indexer; named config sub-lines, additive so no owner stop; scope limits missing entries to the change; per-unit stamping as a skill rule; the eight problems as adoption guidance; callers point at the skill; the route row after domain docs; careers-industry-wp's Docs check is index + coverage + agents --check; this repo stays `Living docs: none`; the scenario setup; SKILL.md under 12,000 bytes; tasks in order; version 0.10.0).

From the build:

- Ruling: adoption.md's stamp default is page-level after re-reading every changing unit on the page; a unit-id form is optional — the config line `Stamp a checked page` takes {page} only — per-unit proof rests on the re-read rule, not the tool.
- Ruling: binary and asset files go in `Exclude from coverage` in adoption's defaults; a project's own guide may cover them with a glob — they have no units and re-exports would make them stale — none.
- Ruling: the report gains a `Skipped:` line before `For the owner:` — several skipped steps (index, page stamp, note stamp) had no report line — callers reading the plan's shape see one more line.
- Ruling: the skill marks new source files intent-to-add (`git add -N`) before indexing, treats untracked files from before the run as uncommitted, stages the files it created by explicit path, and commits by explicit paths — an index of tracked files misses new files, a plain add could commit the owner's work, and `git commit -- <new path>` fails on an untracked file — none.
- Ruling: a config written before 0.10.0 is read for paths and commands named anywhere in its Living docs lines, and the run asks the owner to update it through setup-project — careers-industry-wp's live config has no sub-lines — a misread free-text line runs the wrong command; the report names every command run.
- Ruling: the docs commit's message body carries the report's `Coverage:` and `Stale:` lines, and review's lens reads the re-read units from it — reviewers see only the diff and commits — a hand-edited message could claim a re-read that didn't happen.
- Ruling: the plan close-out calls living-docs once and at most the config's fix rounds more, done at `Docs check: pass` or `not run` with every remaining problem under `Left as is:` or `For the owner:`, committing each hand-back before the next call; a file an earlier run changed isn't the owner's work unless that run listed it under `Not committed` — the first wording could never finish on a config without `Docs check` — a failure outside the change stays for the owner.
- Ruling: "coverage report" and "agent docs" left the route words — they caught ordinary test-coverage prompts — a living-docs prompt that uses only those words gets no hint.
- Ruling: the scenario task changed no skill files, so its review was the controller's own read of the run's tool calls and the scenario branch's entry diff — there was no diff to review — a misread run goes unnoticed.
- Ruling: the runs ran the Docs check as its pieces (index, coverage, agents -- --check) instead of the configured line as one command; a guidance sentence didn't change that and was reverted — same result, no extra skill text — a report may quote a check command that never ran as written.
- Ruling: nested runs couldn't run the project's unit checks (refused by the narrow tool list); the run recorded the disagreement with the check as an open code note and an owner question — the code is the truth — the scenario didn't prove the failing check, by design.
- Ruling: whole-branch review: 4 lenses, 26 findings; the validator kept 6 (2 Must, 4 Should) and dropped 20 (anecdotes kept as rule origins, repeated rules per plan Ruling 6, untrusted-input items where the input is the owner's own config, the step 5 loop already bounded by its skipped-step exception, scope and facts vocabulary left to the project's index command and writing guide). All 6 fixed in one wave, re-reviewed clean after 2 rounds.
- Ruling: three small fixes (Task 1 round 2, review round 2) were checked by the controller from the diff — each is the reviewer's own wording — a slip waits for retro.

### Parked or left over

- The scenario wasn't re-run after the whole-branch review fixes (staging new files, the commit message body, the close-out bounds, the repeat-run rule). A retro or the next real close-out shows them.
- Both scenario runs ran the `Docs check` line as its pieces, and one added `--quiet`. The report then quotes a command that didn't run as written.
- Nested runs tried `cd <root> && git` (refused by the session's git check) before `git -C`. Harmless.
- `skills/living-docs/SKILL.md` is 11,998 bytes against the 12,000 target, and adoption.md is 8,969 against 9,000. New detail needs a trim or a new reference.
- careers-industry-wp's live `.claude/project.md` predates the new lines (no `Docs check`; the note stamp sits inside the page stamp line, without its `cd docs/site &&`). The skill copes, and asks the owner to rerun setup-project there. Its `Exclude from coverage` names qr.js, but the index doesn't exclude it yet.
- Minors: adoption.md doesn't say whether orphan code notes fail strict; step 5's "Done when" doesn't repeat the skipped-step exception; "Stamp each page whose entries you checked" doesn't name walkthrough-only pages; the duplicated glossary route test.
- Dropped review findings worth a later look: a huge stale list (a hash-rule change) has no stop-and-ask threshold; quoting a few words as evidence in a security note could copy a secret; no config line for index scope.
- The local branch `scenario/living-docs-phase-7` stays in careers-industry-wp (branch deletion is blocked); the owner may delete it.
- Earlier phases' parked items are still open.

### For the next phase

- audit (phase 8) can read the coverage report's counts and the `shortcut:` markers. living-docs' `Left as is:` line is where untouched missing entries are counted.
- Plans for projects with living docs end with a close-out task that calls `living-docs`. Tasks name the entries that change and leave stamping to it.
- The scenario fixture: careers-industry-wp local branch `scenario/living-docs-phase-7` (setup commit 2072a1f changes `cic_event_slug`'s fallback to `untitled-event` and copies the example config). The streams were in this session's scratch folder and are gone.
- `rules/skill-routes.md` order is now: security audit, release, bug, plan, domain docs change, living docs update, new idea.

## Phase 8: audit

- Date: 2026-12-09
- Pull request: #20 (https://github.com/JoeyHartz/dev-skills/pull/20)
- Status: DONE

### Shipped

- An `audit` skill, started by hand with `/dev-skills:audit [<area>] [fix <numbers>]`. It gives a read-only health report of a repo or one area. Fresh area reviewers run in parallel, at most 8, and read for six things in order: correct, safe, holds under load, tested, fast, lean. They use the deletion test for shallow modules. A validator (review's, plus three audit-only rules) keeps only findings with a concrete case, each labelled Confirmed (run, output quoted) or Plausible (traced). The report keeps at most 20, ranked Must fix, Should fix and Nice to have, with a "Done well" list. A finding whose consequence is negligible at the assumed load goes to Nice to have. A clean repo gets `Healthy. Nothing to fix.`
- The inventory covers the whole repo: the `shortcut:` debt list (markers with no upgrade trigger tagged `no-trigger`), the debt baselines, feature map gaps (every source file in a feature or the shared paths, every spec in a feature) and invariants with no keeper. Lists cap at 20 rows.
- `skills/audit/scripts/baseline.sh <file>` counts each shrink-only baseline's matches in tracked files. It prints `BASELINE: PASS`, `RISE` (exit 1), `FELL` (exit 2, lower the file) or `ERROR` (exit 4). The baseline file never counts itself. `tests/test-baseline.sh` has 94 checks.
- The fix loop runs only for findings the person names. It works one finding at a time on `audit-fix/<date>` with a status table. A correct or load finding gets a failing test first; safe findings go to security-audit. Then verify, then ship. It skips ship when the person has uncommitted changes. On another branch it stops without ship.
- New config field `Debt baselines` (Domain and docs, after `Shortcut log`; missing means `none`) in the template, both examples and this repo's config.
- Version 0.11.0.

### Rulings

From the plan: Rulings 1 to 19 in docs/plans/2026-12-08-dev-skills-rest-phase-8-audit.md. They cover: hand-started, with no route; read-only by default, with a fix loop on request; the `Debt baselines` field; baseline.sh in the skill with no CI step, proposed to the owner; the tab-separated baseline format; RISE beats FELL; the feature map check done by the agent rather than a script; map gaps as one finding; smoke specs counting as mapped; reuse of review's validator; Confirmed vs Plausible; at most 8 areas weighted by history; no living docs commands; invariants with no keeper as findings only with a break; safe findings going to security-audit; the report saved only on request; tasks in order; and version 0.11.0.

From the build:

- Ruling: the careers-industry-wp batch-method write-up (`docs/audit-2026-11-22.md`) wasn't read. This session's permission check refused attaching that repo, so the skill follows the brief's and the design doc's description of the method. Joey's own method may differ in detail.
- Ruling: baseline.sh leaves the baseline file itself out of every count, following symlinks to it. Otherwise a tracked file that names its own pattern counts itself. A project can't count that file.
- Ruling: baseline.sh strips a UTF-8 byte-order mark and CRs, reads options anywhere and honours `--`. Some editors write a BOM, and the review standard on option loops requires the rest. None.
- Ruling: in the fix loop, `blocked:` marks one finding and the loop goes on, because the other findings don't depend on it. A person may expect the whole loop to stop.
- Ruling: feature-map gaps are one Should-fix finding with priority `tested`. A RISE takes the priority its debt fits, `lean` when unsure. Both are Confirmed, with their command as evidence, and skip the validator. The plan gave them no priority, and scenario run 1 labelled the map gap Plausible. A ranking slip inside the Should group.
- Ruling: the Verdict reads `Healthy.` when every kept finding is Nice to have, because Nice items don't need fixing first. A person may skip worthwhile polish.
- Ruling: step 6's done-when accepts a tree that differs from step 1 when each difference is named and never restored. A difference is named as changed by the audit (with the command) or changed outside it. A person may edit files while the audit runs, so the read-only promise is checked, not enforced.
- Ruling: the inventory always covers the whole repo, and with an area target its lines say `(whole repo)`. Counts and the map can't be split by area. An area audit may show findings from outside the area.
- Ruling: a saved report left uncommitted is the fix loop's first commit, because ship needs a clean tree. The report then ships in the fix pull request.
- Ruling: a third audit-only validator rule keeps a `tested` or `fast` finding on its concrete case. Review's validator keeps only present-day defects. A weak tested finding can survive.
- Ruling: a correct, safe or load finding goes to Must fix only when its consequence matters at the assumed load. Scenario run 3 ranked a 0.01 ml rounding gap as Must fix. A real bug judged negligible now ranks low.
- Ruling: the report starts at `What this repo does:`, and dropped findings with their reasons stay out of it. Two runs added a heading or a `Dropped, with reasons:` block. None.
- Ruling: the scenario ran nested `claude -p --plugin-dir . --permission-mode acceptEdits --output-format stream-json --verbose --allowedTools "Read,Grep,Glob,Bash(git:*),Bash(bash:*),Bash(ls:*),Bash(cat:*),Task,Agent" -- "/dev-skills:audit"` on two Python practice repos in scratch. Claude Code 2.1.340 calls the subagent tool `Agent`. The narrow tool list blocked `python3` and scratch writes, so most findings stayed Plausible, and confirmation by scratch script is untested.
- Ruling: the clean fixture ran four times. Runs 1 and 2 found real fixture defects, and run 3 found a negligible rounding gap ranked Must fix. Run 4, after the rank fix, printed the healthy form. None.
- Ruling: the fix loop's test-first rule applies to correct and load findings; a `tested` finding's test must pass and must fail when the logic is broken; lean, fast, map-gap and rise findings pass the existing checks and show the gap gone — the first wording closed those as "won't fix" — none.
- Ruling: at the close, uncommitted changes the loop didn't make skip ship (`ship skipped: uncommitted changes in <paths>`). On a branch other than the default (not its own `audit-fix/` branch), the loop verifies and stops without ship. Ship needs a clean tree and could merge unfinished work, so the person ships by hand.
- Ruling: evidence names a secret by file and line, never its value, because a saved report can be committed and pushed. A reader must open the file to see it.
- Ruling: inventory lists cap at 20 rows plus `- and <n> more`. A rise quotes matching lines added since `<default>` (or `origin/<default>`), and a git error is labelled `Added lines unknown` before the first-20 fallback. A big repo would otherwise fill the report. A shallow clone shows first matches, not new ones.
- Ruling: parallel reviewers run only their own area's tests. A shared-resource failure isn't evidence until it is rerun alone, and outside the fix loop no living docs command runs. Parallel suites collide, and docs commands write files. Docs drift is named under `Not checked:`.
- Ruling: the shortcut grep is `(^[[:space:]]*|#|//|/?\*|--|;|<!--|"""|''') ?shortcut:`. It also matches block-comment continuation lines and docstrings. A settings key named `shortcut:` matches too and is skipped as a non-deferral.
- Ruling: inventory.md (7,024 bytes) and fix-loop.md (4,311) pass the plan's 6,000 and 4,000 targets. They carry the review Rulings, and the targets aren't checks. None.
- Ruling: whole-branch review used 5 lenses and found 20 findings. The validator kept 9 (1 Must, 7 Should, 1 Nice) and dropped 11. The dropped ones were: a report path the person names, a regex from the project's own config, edits made during the loop, a same-day branch collision, git log size, reviewer output size, sparse checkouts, lean wording, setup-project discovery, baseline.sh size, submodule recursion, the CI ratchet already in the template, and options the review standard requires. All 9 were fixed in one wave. The re-review found 3 new Shoulds (the loop never shipping, the rise diff on a clone without a local default, the docs ban inside the fix loop), all fixed in round 2.
- Ruling: Task 5's and Task 6's reviews, and review round 2, were the controller's read of short diffs. Each fix used the reviewer's or a Ruling's own wording. A slip waits for retro.
- Ruling: subagents ran on opus as the strongest tier and sonnet as the mid tier. None.

### Parked or left over

- The scenario wasn't re-run after the whole-branch review fixes. Those fixes cover test-first by finding kind, the ship skips, list caps, rise quoting, secrets, parallel tests and the shortcut grep. The fix loop never ran in a scenario.
- baseline.sh: `GIT_LITERAL_PATHSPECS=1` makes every count 0. A baseline file reached through a symlinked folder still counts itself (`cd -P` fixes it). Sparse checkouts undercount. No bash 3.2 run.
- inventory.md: it doesn't say that the non-zero exits of baseline.sh and git grep are results, not failures. A regex holding `'` breaks the hand-built commands. A Shortcut log row's line is its heading, which the text doesn't say. The rise quotes carry no file or line. The grep misses `%`, `'`, `REM`, `{-` and `!` comment openers.
- fix-loop.md: it names no check when the repo has no config. A `tested` finding's test doesn't go through `testing`, and nothing says a test that fails on the current code makes the finding a correct bug. It doesn't name who reruns a shared-resource failure alone. On a non-default branch it still commits a saved report there. It doesn't call living-docs after a code fix, so ship's docs check may fail.
- Report shape: the healthy run printed `Done well:`, and `Not checked:` listed dropped edge cases with reasons.
- setup-project doesn't look for an existing baseline file (the format is new).
- Earlier phases' parked items are still open.

### For the next phase

- audit is started by hand and has no prompt route. review's description still says "audit a change before merge", so "audit this pull request" goes to review, as intended.
- `skills/audit/scripts/baseline.sh` is the pattern for a small counting script with tests: `tests/test-baseline.sh` builds practice repos with `t_git_repo`.
- The scenario fixtures (`build.sh`, `run.sh`, `extract.py`, the `tally` and `units` repos) were in this session's scratch folder and are gone.
- Nested runs that dispatch subagents need `Agent` in `--allowedTools` (Claude Code 2.1.340).
- `skills/audit/SKILL.md` is 10,948 bytes; inventory.md is 7,024 bytes. New detail goes in a new reference.

## Phase 9: prototype

- Date: 2026-12-09
- Pull request: #22 (https://github.com/JoeyHartz/dev-skills/pull/22)
- Status: DONE

### Shipped

- A `prototype` skill builds throwaway code that settles one design question.
  - A UI prototype shows two to five structurally different variants inside the real page. A `variant` URL parameter switches them, or the project's own flag or environment variable. On web pages a bottom switcher bar is hidden in production.
  - A logic prototype is one self-contained page over a pure state module, with walkthrough tabs.
  - Detail is in `references/ui.md` and `references/logic.md`.
- It works on a `prototype/<slug>` branch, so the working branch never holds prototype code:
  - Step 3 ends with a work-in-progress commit, `Started from:` and `Carried:` lines in its body.
  - A branch check runs before every prototype change or commit.
  - Commits take only the prototype's own files (`--only`), with messages written to a file outside the repo. A commit hook that refuses or changes files stops for the owner.
- The owner picks; a winner named with parts from others is the pick. The answer block is committed on the branch, and the branch is pushed only after a yes (the question warns about preview deploys). The session then goes back to the starting branch, with carried changes untouched.
- A person's prototype calls plan with "Plan the rewrite of this prototype answer. Quote the block whole as the plan's Spec." A caller such as shape gets the block back. A question that needs proven correctness goes to plan, or back to the caller.
- shape's step 2 recommends a prototype for questions about how something looks, which layout, or whether a model or flow holds up. Winner and Why become the owner's decision; `Winner: none` leaves the question open.
- Prompt route `a prototype` uses phrases (prototype it/this/the/a/some, mock up a, a mockup of, try a few layouts, layout variants...), not bare "prototype". `prototype pollution` routes to security-audit.
- Scenario fixture `tests/scenarios/prototype/` (build.sh, run.sh, prompts, extract.py with `--full` and `--text`, README) runs the two-run scenario again.
- Version 0.12.0.

### Rulings

From the plan: Rulings 1 to 14 in docs/plans/2026-12-08-dev-skills-rest-phase-9-prototype.md. They cover:
- model-invocable with a route;
- both kinds;
- the logic page in any language;
- the switch;
- the branch from the start;
- a push only after a yes;
- no separate answer file;
- never picking the winner;
- no config field;
- the route row's place;
- shape's offer inside step 2;
- the committed fixture;
- tasks in order;
- 0.12.0.

Ruling 10's word list was replaced in the build, as below.

From the build:

- Ruling: a UI prototype that isn't a web page has no switcher bar. Its hand-over names only the flag or variable, and a web hand-over's URL carries `?variant=A`. A bar can't drive an environment-variable switch at runtime. A non-web prototype is slower to flip through.
- Ruling: a one-model logic prototype writes `Variants: A <model name>` and `Switch: none`; two compared models use an on-page selector as the switch. The header shape had no single-model case. None.
- Ruling: carried uncommitted changes are never committed by the prototype. Commits use `git commit --only` with prototype paths, carried changes come back with `git switch`, and the done-whens compare porcelain with step 2's list. The review reproduced the owner's work, staged work included, leaving their branch and becoming pushable. None.
- Ruling: step 3 ends with a work-in-progress commit whose body says `Started from:` and `Carried:`, and a resumed session reads them. A headless stop left files uncommitted, and a fresh session couldn't find its way back. One extra commit per prototype.
- Ruling: a branch check runs before every prototype change or commit: on another branch, it runs the porcelain check and switches back. The hand-over adds "This checkout is now on prototype/<slug>. Stay on it until you pick; the skill switches back after." Step 5 checks the starting branch, and the sha only when the start was detached. Otherwise an owner who switched branches between turns got the answer commit on main. None.
- Ruling: commit messages go in a file outside the repo, used with `-F`. They hold the owner's words, and backticks or `$( )` would run inside `-m "..."`. None.
- Ruling: the web hand-over names the start command and the URL, because a dev server dies with the session. None.
- Ruling: a failed push is reported, `Kept on:` says local only, and nothing retries it. None.
- Ruling: a commit hook that refuses or changes files stops for the owner with a `--no-verify` question. On no, or with no answer, the session stays on `prototype/<slug>` and prints an uncommitted-files line. A switch back would carry prototype files onto the owner's branch. The hook paths have not been through a scenario run.
- Ruling: a winner named with parts from others is the pick; a mix is built only when the owner asks to see it. Run r3 built the mix as variant C. An owner who wanted to see the mix first must say so.
- Ruling: the answer block reaches the owner through plan's Spec, because prototype's request tells plan to quote it whole. Printing the block and the `Next:` line are targets, not done-whens. Six headless runs under four wordings went straight from the commit to the plan call with no text. In an interactive session the owner may see the block only in the plan.
- Ruling: the prototype route's words are phrases, and `prototype pollution` joins the security-audit row. Bare "prototype", "wireframe", "mock up" and "layout options" hit Array.prototype, function prototypes, 3D wireframes, test mocks and this repo's own skill path. A request in other words gets no hint.
- Ruling: shape's bullet adds "A `Winner: none` answer leaves the question on the frontier; ask it next round as a plain question." None.
- Ruling: what shape does with the answer block lives only in shape. One home for the rule. None.
- Ruling: the hand-over texts live in each reference's "The hand-over" section, and the header-line template and hard limits only in SKILL.md. They had drifted across three files. One more file to read at step 4.
- Ruling: the scenario's prompt-2 is "B wins, but keep A's spacing between notes. Don't push the branch." The plan's "keep A's header" was ambiguous, because both variants share the site header. None.
- Ruling: run.sh's allowlist adds `Bash(rm:*)` and `Bash(mkdir:*)`. Step 3 removes the run's own leftovers. None.
- Ruling: SKILL.md is 11,878 bytes, past the plan's 10,000 target. The review's fixes needed text in its steps, and the checked cap is 20,000. New detail goes in references.
- Ruling: some fix rounds were checked by the controller from short diffs using the reviewer's wording: Task 1 round 1, Task 2 round 2, Task 3 round 1, Task 4 round 3, cluster B and cluster A round 2. A slip waits for retro.
- Ruling: whole-branch review used 4 lenses and found 23 findings. The validator kept 15 and fixed them in two parallel clusters: the skill files in the main tree, and the fixture and routes in a worktree. It dropped these:
  - plan committing on the default branch: plan's own step requires a phase branch, and both runs made one;
  - route order for "Prototype the release notes page": first match wins;
  - phrase hits on code talk: hint only;
  - a branch named `prototype`: rare, parked;
  - the plugin-dir pointing at the live checkout.

  The re-review found 2 new Shoulds (a correctness question with a caller, the hook "no" path), fixed in round 2.
- Ruling: the scenario ran in nested `claude -p --plugin-dir . --permission-mode acceptEdits` sessions, run 1 headless and run 2 by `--resume`. Rounds r0 to r5 ran during the build and r6 after the review fixes. r6 passed end to end: the variants in the real page, the WIP commit, the hand-over with the branch line, the answer commit through `-F`, no push, a clean main at the start sha, and plan's Spec quoting the block. Nothing rendered the pages, because the narrow tool list refused a server and a browser.

### Parked or left over

- The commit-hook paths (refuse, change files, a no answer, headless) and the correctness-question hand-off were only reviewed on paper.
- The logic kind never ran in a scenario.
- Printing the answer block and the `Next:` line before plan: 0 of 6 headless runs did it. A later retro could try an interactive run, or move the print before step 5's first command.
- A branch already named `prototype` blocks `prototype/<slug>`.
- What to do when `git switch prototype/<slug>` itself fails because a carried path conflicts.
- No run rendered a variant, because the nested tool list blocks servers and browsers. A run with a browser check would show broken variants.
- Nested sessions carried the parent's commit trailers into the practice repo's commits.
- Minors from task reviews: ui.md "Read the switch in one place" and the router phrasing; the README prototype row doesn't say "when you ask by hand"; the "The prototype is broken" route test passes without the change and guards only row order.
- Earlier phases' parked items are still open.

### For the next phase

- writing-skills (phase 10) can use this phase as a case: the plan's exact wording met six headless runs that never printed text before a tool call. Prefer done-whens a session can show through a file or a tool call over "print X".
- Scenario fixtures live in `tests/scenarios/<skill>/`. `tests/scenarios/prototype/run.sh` is the first committed two-run pattern (`--resume` with a saved session id), and `extract.py --text` shows text and tool calls in order.
- `rules/skill-routes.md` order is now: security audit, release, bug, plan, domain docs change, living docs update, prototype, new idea. Route words should be phrases when the single word is also a code term.
- `skills/prototype/SKILL.md` is 11,878 bytes; new detail goes in `references/`.
- After phase 10, mattpocock can be removed. Its prototype skill was loaded beside this one in this session, but the nested runs loaded `dev-skills:prototype`.

## Phase 10: writing-skills

- Date: 2026-12-09
- Pull request: #24
- Status: DONE

### Shipped

- A `writing-skills` skill that writes or changes a skill in six steps:
  1. Place it.
  2. Run the control.
  3. Pick the form.
  4. Write it.
  5. Check it.
  6. Pressure-test, record and credit.

  The test record goes in the commit body and is printed last. Its references are `rules.md` (rules a script enforces are tagged `[check]`, each with a by-hand command), `testing.md` (control and pressure runs, micro-tests, record shapes) and `discipline.md` (loopholes, rationalizations, red flags).
- `scripts/check_skills.py` now requires a `Done when` in every `## <n>.` step (fenced blocks are ignored). A model-invoked description must start `Use when|before|after`, and a hand-started one is at most 200 characters on one line. Six missing done-whens were added: review step 5, setup-project steps 2 and 4, testing steps 3 to 5.
- AGENTS.md's "Writing a skill" is now a pointer to the skill.
- A `writing-skills` route row comes first in `rules/skill-routes.md`, so "write a skill for the release checklist" no longer goes to ship.
- The whole set passes the new rules: 54 wording and shape fixes across 29 skill files.
- A scenario fixture, `tests/scenarios/writing-skills/`. Run 6, on the final code, wrote a neutral `backup-before-migration` skill on a `skill/` branch with main untouched:
  - Control: failed, 1 of 3 runs edited with no backup.
  - Pressure: complied, 3 of 3.
  - The practice check passed, and the commit body holds the record.
- Version 0.13.0.

### Rulings

- Ruling: writing-skills is model-invocable, with a prompt-hook route — AGENTS.md's pointer calls it with the Skill tool, and a person says "write a skill" — it may load when a prompt only mentions a skill in passing.
- Ruling: the skill is for any project's skills, not only this plugin's; this repo's facts (CREDITS.md, CHANGELOG.md, `scripts/check_skills.py`) stay in AGENTS.md and the config — Global constraint 1 — a project with no skill hygiene check runs rules.md's commands by hand.
- Ruling: no new config field; the hygiene check is the config's Static row and the run method is its Scenario row, a fresh subagent when there is none — both exist already — a project whose Static check doesn't cover skills checks the mechanical rules by hand.
- Ruling: the minimum test is one control run and one pressure run; micro-tests (three or more runs per wording) only for a prohibition or after a failed pressure run — every skill edit would otherwise be slow — a wording that works once by chance can ship.
- Ruling: a change that doesn't alter what a session does needs no runs and records `none — wording only` — testing a typo fix tests nothing — a behavior change mislabelled as wording ships untested; review catches the label (it did, in this phase's Task 6).
- Ruling: the test record lives in the skill commit's body and the skill's last output, not in a new file — one home, visible to review and ship — a squash merge that drops commit bodies keeps it only in the pull request description.
- Ruling: the step and description-form rules move into `scripts/check_skills.py` — mechanical lessons become checks — a skill whose steps aren't numbered escapes the step check.
- Ruling: the step check ignores fenced blocks and counts a step from its `## <n>.` heading to the next `## ` heading; a fence closes only on a bare line of the same character at least as long, and fences open at any indent — templates hold example headings, and skills put fences in list items — an indented code block holding a fence line reads as a fence.
- Ruling: the description-form check is `^Use (when|before|after) ` — rules.md tags it [check], and a looser check would make agents trust a pass — a description starting "Use during" fails until the regex grows.
- Ruling: the whole-set check fixes shape and wording only; behavior findings are parked — behavior changes need their own scenario runs — some rule gaps stay open.
- Ruling: Task 6 kept 54 wording and shape fixes. It dropped build's scattered limits, debugging's and domain-docs' repeated reference rules (earlier Rulings keep both), audit's save-offer wording and prototype logic.md's done-when — retro can revisit — none.
- Ruling: the route words are phrases: write a skill, writing a skill, write a new skill, edit the skill, tighten the skill, the skill's description, writing skills — "new skill", "test the skill" and "change the skill" caught game, resume and skills-API prompts — "add a new skill" gets no hint, and "the student's writing skills tracker" still routes here.
- Ruling: the route row moves first, above the security-audit row (superseding the plan's "after prototype") — the review reproduced skill-writing prompts routing to ship, debugging and plan — a prompt that only mentions writing skills in passing gets this hint over a topic one.
- Ruling: AGENTS.md keeps a three-sentence section under the same heading — Global constraint 2 — none.
- Ruling: placement splits facts (a command, a path, a value: config) from procedures (a skill); a plugin skill states the procedure neutrally and reads values from the config — run 5 sent a procedure to the config and stopped — none.
- Ruling: a placement that is a config fact ends with `No skill change: <fact> belongs in .claude/project.md; run /dev-skills:setup-project.` — setup-project is hand-started — the person runs it by hand.
- Ruling: "when an installed skill covers the target and the project needs it held more firmly, the fix is a config fact" — the fact is the value that skill reads — none.
- Ruling: the control run is the environment without the new guidance (house rules and installed skills included), with the same pressures, and is never told the rule; a control that passes is the right `No skill change` outcome — run 4 wrote the rule into the control's CLAUDE.md — a target the house rules half-cover reads as covered.
- Ruling: control and pressure runs work in a throwaway copy, deleted afterwards, never pushed, and their edits never enter the skill commit — review found unguided controls acting in the real checkout — checked on paper, then run 6 kept main clean.
- Ruling: step 5 runs the Static check on the base first; done when it prints 0 problems or only the base's — a whole-repo check that already fails would block every skill — none.
- Ruling: a procedure nobody stated is an omission, answered by a recipe; a prohibition is for a known rule skipped, including a recipe step skipped under pressure — none.
- Ruling: after three failed pressure rounds the skill is still committed, with failed on the Pressure run line and the reason under Not tested — the record tells review — guidance that didn't hold can merge if review misses the line.
- Ruling: control runs that disagree count as failed when any run that showed the behavior failed — runs 1 to 3 were mixed — a lucky failure can justify guidance.
- Ruling: the record's none-lines are defined for wording-only, control-passed and control-not-made — the plan defined two — none.
- Ruling: the skill keeps a notes file outside the repo that each step writes to and step 6 builds the commit message from — done-whens need something left behind — one more temp file.
- Ruling: rules.md leaves out the origin/<default> review standard — the plan's list didn't name it, and docs/review-standards.md still binds here — a project using the skill elsewhere misses it.
- Ruling: the scenario target changed from lint-before-done to backup-before-migration — lint overlaps verify and the house rules — none.
- Ruling: Task 5's run cap rose from three to five — runs 4 and 5 showed skill gaps, not noise — two more nested runs; run 6 was added at verify as the done-when evidence on the final code.
- Ruling: the fixture's check_skills.py copy renames the marketplace plugin with sed; run.sh adds --add-dir, MAX_TURNS, cp and date — the practice plugin isn't dev-skills — build.sh stops if the sed no longer matches.
- Ruling: the plan file keeps its four-row form table and "no-guidance control" wording; these Rulings supersede it — the plan records what was planned — a reader of the plan alone sees the old table.
- Ruling: Task 6's three behavior clauses (plan's close-out commit step, plan's "When in doubt, leave tasks sequential" rewording, setup-project's "names couldn't be confirmed") were reverted and parked; the vertical-slice rewording stands as equivalent — Ruling 9 — the "sequential" sentence is slightly narrower than before.
- Ruling: tasks ran in order, no parallel groups; the review-fix wave used one implementer, one commit per cluster — shared files — a slower session.
- Ruling: some fix rounds were checked by the controller from short diffs using the reviewer's wording (Task 2 round 2, Task 3 round 1, Task 4 round 1, Task 5 round 5, Task 6 round 1) — a slip waits for the whole-branch review, which ran.
- Ruling: whole-branch review used 5 lenses and found 19 findings. The validator kept 6 (route order, throwaway runs, Task 6 behavior clauses, step 5 on a failing base, CHANGELOG placement, README pointer), all fixed and re-reviewed clean, and dropped 13. Among the dropped:
  - unclosed fence fails open: already a minor;
  - commit-by-path sweeping dirty files: the repo's standard;
  - repeated rules across references: minors;
  - the voice config line: it never held voice rules.
- Ruling: version 0.13.0 — a new skill and a new route — none.

### Parked or left over

- Task 6's behavior findings, for the owner or a retro:
  - staging new files before a by-path commit (build progress log, domain-docs, shape);
  - origin/<default> fallbacks (domain-docs, living-docs, review, security-audit);
  - print-before-tool done-whens (domain-docs step 6, security-audit stash);
  - done-whens that leave nothing behind (debugging, domain-docs step 2, plan steps 1 and 5, review steps 1 and 2, prototype step 1, retro step 3, security-audit step 2, setup-project steps 1 and 3, writing-skills step 5);
  - GitHub-only routes in retro, ship and security-audit git-steps;
  - debugging's design-finding label;
  - setup-project's template delete-vs-none and read-back done-when;
  - testing's filesystem nuance, mutation check and pull-request rationale line;
  - ship versioning.md's size triggers.
- The three reverted Task 6 clauses above, each to try with a scenario run.
- `check_skills.py`: an unclosed fence hides every later step from the check, and `frontmatter()` misreads single-quoted, folded and YAML-boolean values (no skill uses them).
- writing-skills repeats a few rules across SKILL.md and its references (round cap, Overlap line, fixture location, recipe-skip escalation, the own-folder exception). One home each would be leaner.
- `.claude/project.md`'s Voice line points at AGENTS.md's "Writing a skill", which is now a pointer; the voice rule lives in writing-skills' rules.md. The Static row's Proves column doesn't list the new step and description checks. setup-project can update both.
- No run reached writing-skills' branches for a never-committed target, a config with no fact line, a change to an existing skill, or the hand-started description path.
- Minors from task reviews: rules.md's by-hand grep counts fenced lines and is looser than the check; testing.md says "passes" once where the record word is "complied"; the Hygiene line shape when several by-hand commands ran; review step 5's done-when sits above a scope note.
- After this phase, the mattpocock plugin can be removed: dev-skills now covers its writing-for-agents skill.
- Earlier phases' parked items are still open.

### For the next phase

- This is the last phase of the program. A retro, or the owner, picks up the parked list.
- Writing or changing any skill now goes through `writing-skills`; its record goes in the commit body. A wording-only change records `none — wording only`, and review checks that label.
- `rules/skill-routes.md` order is now: a skill change, security audit, release, bug, plan, domain docs change, living docs update, prototype, new idea.
- `tests/scenarios/writing-skills/run.sh <scratch dir>` takes about 15 minutes. Read it with `tests/scenarios/prototype/extract.py --text` and `state.txt`.

## Phase 11: chaining

- Date: 2026-12-09
- Pull request: pending
- Status: DONE

### Shipped

- Cloud sessions start the next step on their own. When a phase or a retro of a brief ends `STATUS: DONE`, the session runs `skills/build/scripts/next-step.sh`, schedules a one-time task into itself with `send_later` (named `<program>: phase <n>` or `<program>: retro after phase <n>`, 5 minutes ahead), and when it fires, checks the stored task and starts the next session with `create_session`. Any other status schedules nothing, sends a push notification and stops. The steps are in `skills/build/references/chaining.md`.
- Chaining is the default for a cloud session running a phase or retro of a brief. `Chain: off` in the prompt turns it off; `run-phases.sh` adds that line itself; a session without the scheduling tools ends as before, with ship's `Next:` line.
- `skills/build/scripts/program.sh` is the one source for brief parsing, the DONE rule (`program_status_pr`) and the kickoff prompts; `run-phases.sh` and `next-step.sh` both use it.
- A session without the plugin uses a `.dev-skills/` copy in its repo if there is one, else clones the public dev-skills repo, and uses `add_repo` only if the clone fails.
- setup-project offers allow rules for the chain's tools in the project's `.claude/settings.json`; dev-skills' own `.claude/settings.json` allows the six it needs.
- README section "Running a chained program in the cloud"; `tests/scenarios/chain/` (toy program, setup script, results); version 0.14.0.
- Sandbox: phase 1, its retro, phase 2 and its retro merged sandbox PRs #2, #3, #4 and #5, each step started by the step before, ending `Chain: toy is done` with a push. A planted BLOCKED run stopped inside build, scheduled nothing, sent a push and printed `Chain: stopped`.

### Rulings

- Plan Rulings 1–15 (docs/plans/2026-12-08-dev-skills-rest-phase-11-chaining.md) stand, except where superseded below: 2 (the plugin repo is now cloned, not attached), 7 (an existing same-named task counts only when its persistent session is this session), 10 and 11 (chaining is now the default, not opt-in).
- Ruling: next-step.sh and run-phases.sh share one DONE rule: the trimmed line is exactly `STATUS: DONE pr=<n>`, `pr=#<n>` or `pr=none`; `STATUS: DONE pr=12 (merged)` stops both — one source — an odd DONE line stops the run and the owner restarts it.
- Ruling: Task 5's fixture files were written alongside Tasks 1 to 4; Tasks 2 and 3 ran in parallel, Task 2 in a worktree — disjoint files — none.
- Ruling: Task 1 fix round 1, Task 3 fix round 1 and Task 4 (docs only) were checked by the controller from short diffs — the whole-branch review ran after — a slip waits for that review.
- Ruling: a resumed build runs the chain step only when its ledger has no `Chain:` line — a fired task no longer shows as enabled — a session that died between scheduling and the ledger write schedules again.
- Ruling: the status line goes to next-step.sh in single quotes, each `'` written `'\''`; tool calls come first and the `Chain:` and status lines print last; a failure path prints one `STATUS: NEEDS_OWNER chain: …` line ending `(session ended <status>)` instead of two status lines — none.
- Ruling: the fired task is checked before anything starts: a task of that name with this session as its persistent session, whose stored prompt equals the message, from this checkout's origin (userinfo stripped); then `list_sessions` (paged) for a session already titled for the step — evidence: `send_later` tasks list with `persistent_session_id` and `derived_state.prompt` — a renamed task stops the chain with a push.
- Ruling: every stop notifies: failed scheduling, a failed check, a failed child session (on a child-session event) and a missing PushNotification tool (said in the last message); retro's chain step covers all its exits — none.
- Ruling: the clone line puts the URL before `--branch`, quotes the branch, and falls back to the default branch when the pinned one is gone — one allow rule matches it — a run may switch to the default branch's skills.
- Ruling: whole-branch review: 5 lenses; kept and fixed A–L and N (retro exits, push on failed schedule, one status line, fired-task checks and dedupe, URL credentials, same-named tasks, dead children, missing push tool, resume route, one DONE rule, vanishing branch, unquoted branch); a re-review's Must was settled by evidence and its four smaller findings fixed.
- Ruling: Task 2 parked — run-phases.sh through a symlink exits 66 with a clear message — portable symlink resolution costs more than the case.
- Ruling: owner decisions this session: dev-skills is public (history scanned: no secrets; the email shows only as commit author); chaining is the default; setup-project offers the chain's allow rules; dev-skills allows the six chain tools; the sandbox got allow rules and a `.dev-skills/` copy on main.
- Ruling: auto mode refused `add_repo` in sessions started by other sessions, and refused my first attempt to write the allow rules; nothing was routed around a refusal. Whether an allow rule gets `add_repo` past auto mode is untested: the sandbox's default branch was the stray `claude/allow-trigger-tools-1796807905`, so sessions loaded that branch's settings.
- Ruling: the sandbox runs had two touches: I nudged the phase 1 retro once after committing `.dev-skills/` (it had stopped without the skills), and a message typed into phase 2 started its retro early (the session deleted its own task, so nothing ran twice) — the done-when's "no other session started by hand" held; two sessions were prodded.
- Ruling: scenario runs 1 and 2 failed (no skills; a stop before build) and led to the `.dev-skills/` route and the redesigned blocked brief.

### Parked or left over

- For the owner: set the sandbox's default branch to `main` and delete the stray branches `claude/allow-trigger-tools-1796807905` and `claude/toy-phase-1-greet` (this session's proxy refuses repo settings and branch deletes). Sandbox draft PR #1 is the planted stop and can be closed.
- Platform gap to report: sessions started with `create_session` don't get the synced plugin, so hooks don't run there.
- Phase 2 printed ship's `Next:` line beside the `Chain:` line (its `.dev-skills/` copy predated chaining by default); check it in the next chained run.
- The sandbox retro proposed a dev-skills change: a by-hand check of a bug-shaped input becomes a test case before ship, or is parked with the reason.
- Minors: leading zeros in `--delay`/`--phase`; tests check parts of the chain prompts, not the whole; `2>/dev/null` on run-phases.sh's source line hides a program.sh syntax error; README's kickoff prompt is a hand copy of program.sh's.
- No sandbox run has used the public clone path or chaining by default yet; the lineage limit (8 sessions in a line) ends a long run with `NEEDS_OWNER` and the prompt to paste.

### For the next phase

- A chained cloud run needs: the brief, the scheduling tools allowed (setup-project offers them), and either the plugin, a `.dev-skills/` copy, or network access to clone dev-skills. Keep allow rules and any copy on the default branch.
- To stop a run, delete its scheduled task. To pick up after a stop, see README "Carry on after a stop".

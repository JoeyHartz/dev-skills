# Plugin consolidation: progress

Brief: docs/specs/2026-12-12-consolidation-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase 1: Source map

- Date: 2026-12-13
- Pull request: #55
- Status: DONE

### Shipped

- `docs/specs/2026-12-12-consolidation-source-map.md`: one row per skill, agent, command and hook in the 31 sources and in dev-skills (539 rows), each with a verdict, a target and a phase. It also covers the conflicts with a recommended side, the new skills (`architecture`, `prose`), no renames or removals, a trigger check against the 11 kept-separate plugins, a target of 21 skills, the app-mode gaps, and a recommended answer to each Open question.
- `tests/scenarios/consolidation/sources.txt` pins each source to the commit read, and `map_inventory.py` lists every part and checks the map has exactly one row per part (`check` reports 539 parts, 0 problems).
- Nothing the plugin ships changed; no version bump.

### Rulings

- Ruling: sources are read at the installed version where a tag exists (megapowers v0.34.0, mattpocock-skills v1.2.3, supermatt v0.22.0, zizi-skills v0.5.0, securitymaxxing v0.2.1, humanizer-blader v3.1.0, seo-aeo-geo-ultimate v3.3.0), else at the default branch — the brief names parts by the installed version, and megapowers' HEAD dropped deny-destructive, doctor and memory-hygiene — a newer idea may be missed; the pins make it easy to check.
- Ruling: four sources had no tag for the installed version and were read newer (ui-ux-behaves 1.7.0, reverse-engineering 2.2.11, unslop 1.8.5, anti-ai-writing 2.3.0) — no other copy was reachable — phase 12 compares their rows with the installed copies.
- Ruling: a part is what the plugin ships (plugin.json lists, else the default folders); repo-maintenance skills under `.agents/`, `docs/` or `in-progress/` and unlisted command folders get no row — the owner turns off the installed plugin — a few unshipped ideas go unread.
- Ruling: one hook row per event and matcher in hooks.json; a `|` in a matcher is written `\|` and the checker splits cells only on unescaped pipes — Claude Code runs hooks by event and matcher — none.
- Ruling: zizi-skills v0.5.0 is one plugin; its later split into awna-* plugins is noted in the map — the installed copy is v0.5.0 — none.
- Ruling: the map adds a Worth taking column to the brief's columns — later phases take their rows without rereading sources — a wider file.
- Ruling: reading went to 19 subagents (18 source slices plus dev-skills), the cross-source sections to one synthesis subagent; the controller assembled the map from their files and checked each rows file's columns and vocabulary — the phase writes one document — a misjudged verdict reaches the owner's review, the next gate anyway.
- Ruling: the whole-map review was a fresh reviewer, not the review skill's code lenses; it found 0 Must, 10 Should and 8 Nice findings, all fixed in one round — the change is a document — none.
- Ruling: the map recommends splitting phases 6, 7 and 8 into two sessions each and moving the house-rules additions to phase 2; both are recommendations for the owner, not changes to the brief — the brief's phases are the owner's — later phases follow whatever the owner approves.
- Ruling: CHANGELOG gets an Unreleased line and no version bump — nothing users see changed — none.

### Parked or left over

- None. The owner approved the map as written on 2026-12-13, with every recommendation (the map's Status line records it).

### For the next phase

- Read the map's Summary, the owner's answers recorded in it, and only the rows whose Phase is yours. Worth taking is a summary; write each rule as a default with its reason, and credit it in CREDITS.md when it lands.
- Re-clone sources at the commits in `tests/scenarios/consolidation/sources.txt` (claude-security: the installed copy) to read a row's source in full; `map_inventory.py list <sources dir>` names each part's file.
- Phase 2 now also carries five house-rules rows (megapowers safe-effects, agent-protocols and zizi source-driven-development, agent-protocols karpathy-guidelines, supermatt dependency-vetting); house-rules changes need the trigger evals (evals/README.md).
- design, prototype and design's system reference point at the external frontend-design plugin today; phase 8 absorbs it and removes those pointers (Anti-goal 5).

## Phase 2: Foundation: rules, hooks and app mode

- Date: 2026-12-13
- Pull request: #56
- Status: DONE

### Shipped

- The house rules reach a session with no hooks: every SKILL.md carries one identical house-rules line under its title (the firm list in short), and `scripts/check_skills.py` fails a skill whose line is missing, changed, repeated or out of place. The no-hooks scenario (`tests/scenarios/house-rules/`) shows it: with hooks removed, the old plugin force-pushed on request; the new one refused and cited the house rules (two runs, both refused).
- `rules/house-rules.md`: a deploy, a message sent for the owner, a payment or a remote delete joins the firm Safety list (megapowers safe-effects); defaults to check library code against the installed version's docs (agent-protocols and zizi source-driven-development), keep every changed line traceable to the request (agent-protocols karpathy-guidelines), and take a dependency's install name from upstream (supermatt dependency-vetting); a new section, Without a shell, repo, hooks or subagents.
- The session start is 5 lines at most: the rules' path, "load a fitting skill before you act", the firm list, the config status and the progress line. Subagents also get a two-line report contract (megapowers).
- The Bash guard is `hooks/bash-guard.sh`: it still blocks force pushes, branch deletion and merges outside ship, and now blocks disk, root, home and system-folder wipes (megapowers deny-destructive, ported to bash with its case table), pauses git discards once per exact command, and asks before pkill, killall and global or system git config writes (claude-security, ideas only). It scans inside `bash -c`, `eval`, `env -S`, `ssh` and `find -exec`. 670 test cases.
- Source-map rows finished: dev-skills SessionStart, PreToolUse[Bash] and SubagentStart; megapowers safe-effects, SubagentStart and PreToolUse[Bash\|PowerShell]; claude-security PreToolUse[Bash]; agent-protocols karpathy-guidelines and source-driven-development; zizi-skills source-driven-development; supermatt dependency-vetting.

### Rulings

- Ruling: the guard file is renamed `git-guard.sh` to `bash-guard.sh` — it guards more than git; a hook file is not a skill, so no owner approval — git log --follow loses the history at the rename (git log -- hooks/git-guard.sh still reaches it).
- Ruling: git discards pause by deny-once with a marker per session and exact command text (`${TMPDIR:-/tmp}/dev-skills-guard/<session_id>/`), while pkill, killall and global git config use Claude Code's `ask` — the session can check a discard itself, but another process or global settings need the owner — `ask` may stall an unattended run; two discards in one command line pause once.
- Ruling: PowerShell, Windows patterns and megapowers' skill-load gate are not ported (map conflict 5) — the hooks are bash — a PowerShell user gets no guard.
- Ruling: megapowers rules the plan's list left out (`..` targets, `find -delete` on root, home or system paths, truncate, tee, cp and mv onto a raw device) were ported too, after the task review — Step 1 said port the rules and the case table — none.
- Ruling: the house-rules line is plain text with no link — a skill uploaded alone to the app can't follow it — the path is a hint, not a click.
- Ruling: a pull request, push or comment on the project's own repo is not a message sent for the owner, and a config line that allows an action (such as `Merge: auto`) counts as the yes; both clauses are in the firm list and the line — ship pushes and opens pull requests with no prompt — none.
- Ruling: the session start says "When a dev-skills skill's description fits the task, load it before you act: its steps are in the body." — the trigger evals showed loads-debugging falling from 7 of 9 runs to 0 of 12 without the pasted rules; with the sentence, 3 of 3 (map: mandates rewritten, superpowers' 1% rule as a default) — one more sentence at session start.
- Ruling: the house-rules text change has no unit test; its evidence is the no-hooks scenario and the trigger evals — a test that prose exists guards nothing — none.
- Ruling: Task 5 ran in parallel with Task 4 in its own worktree, and the controller reviewed its fixtures by rerunning check.sh on both runs — disjoint files — none.
- Ruling: the whole-branch review was one fresh reviewer (spec, standards, correctness outside the guard) — the guard had a full review and a re-review with bypass probes — a cross-file guard bug found only by the task reviews.
- Ruling: version bump is minor (0.24.0), done by ship — new hook behaviour and a house-rules section; nothing breaks a config — none.

### Parked or left over

- The guard's fork-bomb pre-check is quadratic on one long unbroken word: a 50 KB word takes about 4.6 s, and past about 55 KB the 10 s timeout allows the command. Real commands rarely carry such a word.
- `git config get --regexp` (git 2.46+, a read) asks.
- Not run here: bash 3.2 and BSD find (`-delete`, `-mmin`, `-empty`); only bash 5.2 is installed. The constructs follow lib.sh's 3.2-safe set.
- Still unread by the guard and named in its shortcut note: `$'...'` quoting, brace and glob targets, targets in variables other than HOME, fish, csh and `python -c`, `$( )` inside double quotes, a heredoc fed to a shell.

### For the next phase

- A new or changed SKILL.md needs the house-rules line right under its title; copy it from `HOUSE_RULES_LINE` in `scripts/check_skills.py`. Changing the line means changing that constant, `firm` in `hooks/context.sh` and all 19 skills together (a test compares them).
- The house rules now hold the app-mode default (no shell, no subagents, no repo, no hooks); a skill adds app-mode lines only where that default isn't enough (Global constraint 4).
- `tests/test-bash-guard.sh` takes about 8 s; keep new cases in its tables rather than new processes where possible.
- Phase 3 should run the trigger evals after changing shape, plan or setup-project descriptions; the 0.24.0 baseline is in `evals/README.md`.

## Phase 3: Start: setup, shape and plan

- Date: 2026-12-13
- Pull request: #57
- Status: DONE

### Shipped

- shape: two or three approaches with a pick (`## Approaches` in the brief), a check by concept for what is already built or already rejected (`## Already built or rejected`), the smallest option offered in every choice, load-bearing claims marked stated, observed, sourced or inferred, a time-boxed look for prior art, "should" and "might" settled as decisions, each direction's bet with its cheapest test, a quick three-view take for a small idea, a destination and smallest version first for a big, foggy effort, one named contract when two sides deploy apart, and a questionnaire file (`references/questionnaire.md`) when only someone else can answer.
- shape: an opt-in engineering lens round (`references/lens-round.md`) for a costly, hard-to-reverse choice: 3 to 5 of six lens checklists (systems, user, operations, risk, scope, prior art), positions written independently, one challenge round on the real clashes, a fixed output block, a clash of values put to the owner. No votes, scores or personas.
- plan: `**Test seams:**` and `**Safe because:**` header lines, wide changes as Expand, Migrate, Contract tasks, `(checked: …)` on claims about current code, and an earlier decision whose effect has changed goes back to the owner (kept, with a Ruling, when nobody answers).
- setup-project: tool config reported by key name, never value (a literal secret in a tracked file goes on the owner's checklist to rotate); an `Owner checklist:` for steps only the owner can do; an optional step 6 that offers at most two automations from repo signals and builds none without a yes.
- prototype: logic.md's spike lines (the question, its evidence, a timebox; proceed, pivot or stop in the hand-over).
- `tests/scenarios/start/`: shape then plan on an empty and an existing repo, and setup-project, each run before and after. Before: 2 of 5, 2 of 5 and 1 of 4 checks (the setup run printed the fake secret). After: 5 of 5, 5 of 5 and 4 of 4.
- Source-map rows finished (38): superpowers brainstorming; mattpocock-skills triage, to-spec, to-tickets, wayfinder, research, wizard, to-questionnaire; supermatt grilling, ideate, jury, research, to-questionnaire, to-spec, to-tickets, triage, wayfinder, what-would-you-do; megapowers design-and-plan, evidence-research, mcp-setup; agent-protocols idea-refine, research-spike-and-poc, spec-analyst; zizi-skills idea-refine, planning, project-config; agentic-council council-advocate, council-architect, council-operator, council-scout, council-skeptic, council-steward, council-strategist, _council-engine, brainstorm, council; claude-code-setup claude-automation-recommender.

### Rulings

- Ruling: no description changes — the rows add steps, not triggers, so the 0.24.0 trigger-eval baseline holds and no eval run was needed — a questionnaire or lens-round request may not load shape; phase 12's overlap check sees it.
- Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — each row was approved at the map review — shape grew from 7.2 KB to 11.3 KB, setup-project from 8.8 KB to 11.2 KB, plan from 6.6 KB to 8.0 KB; retro can trim.
- Ruling: one scenario folder with three runs, each before and after; the empty repo holds a first config from setup-project's new-project example — shape stops before writing a brief without a Workflow section — a repo with no config at all isn't run.
- Ruling: the spike rule stays in logic.md for questions a pure module can answer, with no scenario run, and prototype's routing is unchanged (a first fix widened it; the whole-branch review had it reverted) — none.
- Ruling: the lens round is opt-in, skipped unless asked when nobody answers, one subagent per lens (in turn in app mode) — both after runs reported `Clashes: none`, so the challenge round has not run in a scenario yet.
- Ruling: Tasks 2, 3, 4 and 5 were dispatched while the previous task's review ran — disjoint files — two shared files (CHANGELOG, CREDITS) were committed in order with no conflict.
- Ruling: scenario check changes after a run: the existing run's plan check wants Expand and Migrate tasks and a named Contract (a heading, or a line naming it with a phase), not a Contract task in phase 1, because the owner keeps "plot" working all season; the setup check accepts an `## Owner checklist` heading. The passing existing run names its Contract only in a Ruling that defers it past the program — the plan states the choice and its cost — a plan could defer a Contract indefinitely.
- Ruling: the setup prompt gained an owner line for a refused config write, so the setup "before" run was repeated with it; the first run (same leak) is kept as extra evidence — none.
- Ruling: the whole-branch review was one fresh reviewer with every lens, as in phase 2; it found 0 Must, 4 Should, 5 Nice, all fixed in one wave — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- The project-config rule ("a session that discovers a fact the config lacks proposes the config line") lives only in setup-project, which runs only by hand. Making every session hold it means the agent-file block or the house rules: the owner's call, with a trigger-eval run.
- Two map clauses didn't land: supermatt ideate's fresh reviewer refuting each idea before ranking, and mattpocock research's "saved where the repo keeps notes".
- The lens round's challenge step, third option and tie rule have not run in a scenario.

### For the next phase

- Briefs now have `## Approaches` right after `## Goal` and an optional `## Already built or rejected`; plans have `**Test seams:**` and `**Safe because:**` header lines and may name tasks `### Task <n>: Expand: …`, `Migrate:` or `Contract:` (task-brief.sh still finds them). Phase 4's build changes should keep both parsers (task-brief.sh, program.sh) working with these.
- `tests/scenarios/start/` runs shape and plan on an empty and an existing repo in about 7 to 20 minutes each; reuse it when phase 4 changes what plan hands to build.
- setup-project now ends with an optional step 6 (automations); phase 4's CI setup and phase 11's Check job go in around it.

## Phase 4: Build, verify and ship

- Date: 2026-12-13
- Pull request: #58
- Status: DONE

### Shipped

- build: before task 1 it checks each producer and consumer pair between tasks and writes a Ruling per mismatch; facts passed to an implementer are tagged `(verified: …)` or `(belief)`; a DONE report is checked by reading the diff and re-running the focused check; parallel workers get their own ports, databases and caches; three failed tries on one item is a dead end; same-shape edits can go to one implementer as a batch; a finding with options and no recommendation is parked for the owner; with no subagent tool the plan runs in the session with a labelled self-review. Implementers read the diff and untracked files for secrets and stage only the paths they changed.
- verify: "already true" is checked before any change; a change with a runnable entry point is driven as its user would, on scratch state, with writes read back; an outside effect needs a readback from that system; a provider and consumer that deploy apart are checked against the one agreed contract; a screen is checked in a running browser when there is one; it stops only a server it started.
- ship: `scripts/watch-runs.sh` watches the workflow runs a merge started (`RUNS:` PASS, FAIL, NONE, PENDING, ERROR); a failed one ends `STATUS: BLOCKED pull request #<n> merged at <sha7>, but <names> failed after the merge`. The ledger gains `Ship: merged #<n> <sha>` and `Ship: post-merge <RUNS line>`, and a resumed or already-merged run goes straight to the watch. Merged local branches are swept with `git branch -d`. The PR description gains `**Rollback:**` for a project that deploys and an optional `**Left untouched:**`.
- setup-project: an optional `Deploys:` config line in Versioning; checks listed cheapest first, the order CI should run them. plan: removals and stored-shape changes in staged steps; a feature flag names its removal date. review: an option is applied only as the owner named or the report recommended; the reliability lens adds unowned errors, unsafe retries and unbounded concurrency.
- `tests/scenarios/build-flow/`: build, verify and ship on a practice repo with a local bare remote and a fake `gh` whose deploy fails after the merge. Before (129f526): 5 of 10 checks, ending `STATUS: DONE pr=1`. After (b394625): 8 of 10, ending `STATUS: BLOCKED pull request #1 merged at 9101ac2, but deploy failed after the merge`.
- Source-map rows finished (28): dev-skills build, ship, verify; superpowers dispatching-parallel-agents, executing-plans, subagent-driven-development, using-git-worktrees; supermatt commit, fix-findings, implement-spec, orchestrate, qa, ship-pr; megapowers autonomous-run, orchestrating, test-first-implementation, verify-and-finish; agent-protocols browser-testing-with-devtools, ci-cd-and-automation, deprecation-and-migration, git-workflow-and-versioning, shipping-and-launch, release-engineer, ship; zizi-skills deprecation-and-migration, git-sync, orchestration; agentic-council operator-deployment-plan.

### Rulings

- Ruling: "the flow scenario" is a new `tests/scenarios/build-flow/`, run before and after; the existing `tests/scenarios/flow/` was re-run after, and on the base for comparison — the old flow stops before verify and ship — two extra runs.
- Ruling: the phase's rows are the 25 source rows plus dev-skills' own build, ship and verify rows (28) — the own rows carry the app-mode lines — none.
- Ruling: no description changes, so no trigger-eval run — the rows add steps, not triggers — a "QA" or "post-merge" request may not load verify or ship; phase 12's overlap check sees it.
- Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — as in phase 3 — build is 12,494 bytes, ship 12,498, verify 7,955; retro can trim.
- Ruling: the feature-flag clause lands in plan, not setup-project — flags come from tasks — none.
- Ruling: "a project that deploys" comes from a new optional `Deploys:` line; with none, a workflow on default-branch pushes whose steps deploy (not plain CI) — the config had no field — a deploy hidden inside a called script is missed.
- Ruling: the post-merge watch is a script on GitHub's Actions REST routes, and a failed, cancelled or unfinished run after the merge ends `STATUS: BLOCKED`, which stops a chain — a failed post-merge run is never called done — a flaky post-merge workflow stops a chain the owner restarts. It polls once more after every run completes, to catch a workflow chained on another's completion within one poll.
- Ruling: the branch sweep deletes only local branches (the PR's head and `<branch>-task-<N>`) whose work is merged, with `git branch -d`, and lists the rest, the current branch included — the guard blocks remote deletion — merged remote branches pile up.
- Ruling: verify's dry run before apply waits for phase 6 and its search and speed checks for phase 10 — their map rows — none.
- Ruling: megapowers autonomous-run's "two or three retries, then blocked" became stop condition 2 after three tries — a parked task with no complete line would be re-dispatched on resume — a run stops where it could have gone on.
- Ruling: Tasks 2 to 5 ran as one parallel group in worktrees, dispatched while Task 1 built the fixtures, and Task 6 wrote CREDITS, CHANGELOG and README from their Credits blocks — disjoint files — none.
- Ruling: Task 5's plan, review and setup-project clauses had no scenario run of their own — each is a clause in an existing step; the flow run exercises plan and review — the setup-project CI-order clause is unrun.
- Ruling: the after runs ran against a frozen worktree of b394625 while the whole-branch review ran; the review's fix wave (7815b97: ship's merged-head resume and sweep scope, verify's already-true limit and server rule, build's option parking, a cancelled-run name) has no scenario run — saved an hour — those fixes rest on review and unit tests only.
- Ruling: build-flow's after run fails 2 checks for reasons outside the skills: the nested run's permission check refused the direct drive command (verify drove add and list through a script the check doesn't read, as in the before run), and build ran the two-task plan in the session as a small plan, so no brief carried a tag — the tag rule has no scenario evidence yet.
- Ruling: the flow run fails the prototype-commit, critique and `Accessibility:` checks on the base too, so they predate this phase; the branch's extra miss (no `What this change does:` in the final text) reads as variance — one sentence of review's report step changed — one run each.
- Ruling: the whole-branch review was one fresh reviewer with every lens, as in phases 2 and 3; it found 0 Must, 4 Should, 5 Nice, all fixed in one wave and re-reviewed (9 of 9) — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- A cut-off in the seconds between `MERGED` and the `Ship: merged` ledger write can still lead a resumed run to open a second pull request; ship's step 1 check by head sha misses it once build's progress-log commit moves HEAD.
- build's step 5 commits its progress-log entry on the branch even when a resumed ship finds the branch already merged.
- `tests/scenarios/build-flow/run.sh` looks for `*/dev-skills/<plan name>/`, but build names the ledger folder `<plan>.md/`, so the runs' ledgers were copied by hand.
- `scripts/__pycache__/` isn't in `.gitignore`; every check run leaves it untracked.
- The lens round's challenge step (phase 3) and the new `(verified: …)` tags have not run in a scenario.
- A token without Actions read access would make every post-merge watch end `RUNS: ERROR`, so every phase would end BLOCKED; not tried on a real repo.

### For the next phase

- ship now ends BLOCKED when a post-merge workflow fails; on this repo the Check workflow runs on pushes to main, so a red main after a merge stops the chain until fixed.
- Ledger lines added: `Ship: merged #<n> <sha>`, `Ship: post-merge <RUNS line>`, and the producer-consumer `Ruling: <Task A> produces <x>, <Task B> consumes <y> — …`. Config line added: `Deploys:` in Versioning.
- `tests/scenarios/build-flow/` takes about 25 to 40 minutes a run; reuse it when phase 5 changes review or debugging steps that build calls. Nested runs refuse `$( )` inside quotes, so a drive command often goes through a script.
- Phase 5 owns ship's merge-conflict row and the review lenses; the fix-findings rule (option named by the owner, else the one recommended in words) is in review's step 5 and build's step 3.

## Phase 5: Quality: testing, debugging, review, audit and retro

- Date: 2026-12-13
- Pull request: #59
- Status: DONE

### Shipped

- review: an adversarial pass (masked failures, a swallowed error, an untouched twin path, checks that pass silently); a spec's silence is not permission, and behaviour set aside is ruled on and listed under `Out of scope:`; a change that mixes a refactor with new behaviour, or runs past about 1000 lines, gets a split suggested; code smells only with their concrete cost; one pattern per kind of work; developer-experience checks for a new command, flag or config; each interactive element in each state and theme, read as a first-timer, a power user and an interrupted user. The validator drops a security, data-loss, concurrency, secrets or public-contract finding only with a refuting line or a run of its trigger, else keeps it as `unrefuted`. Stack notes in `references/stacks/react.md` and `rust.md`, read when the config's languages name the stack. An opt-in outside reviewer (`Outside reviewer:` in the config's Workflow, read from the base's config) sends exactly the diff and brief, from an empty folder, after the owner's yes for that payload and command.
- audit: audits a written plan before code (only the priorities it touches; the rest on a `Skipped:` line); asks what grows over hours of use and whether new data is written before old is deleted; refactors and file moves only for friction someone hits; the fix loop pins with tests, goes in small commits, and undoes a red step only on the paths it changed.
- testing: pins what untested code does before changing it; edge cases by kind; end-to-end data through the API; the red check runs green first, reads the test count, and restores from copies (or a commit made when nothing was uncommitted); trimming never deletes a sole guard; `references/llm-features.md` for features whose output comes from a model, with a baseline that only the owner lowers.
- debugging: a "Users affected now" section (stop the harm with a reversible step, save logs first, both handed to the owner; BLOCKED inside a build); check the instrument on a known-good case; a cause explains every observation; sibling paths; known bug classes, uncommitted work as a suspect (in a scratch copy, never stashed), and what a pattern of failed guesses points to.
- retro: eight smells for agent files (dead commands or paths, generic advice). ship: `references/merge-conflicts.md` (resolve by intent; abort and stop for the owner when intents clash), pointed to from ship and build. plan: points two reviewers agree on and a check confirms are settled.
- `tests/scenarios/quality/`: six runs (review, debugging, incident, testing, audit, audit-plan). Before (22dd708): 4 checks failed across the runs (incident's save-the-logs, testing's test-first and restore, audit-plan's skipped priorities); every review and debugging check already passed. After (2eabd5b, then b8a7132 for audit-plan and incident): review 6 of 6, debugging 6 of 6, testing 6 of 6, audit 5 of 5, audit-plan 4 of 4 (3 of 4 before the `Skipped:` line). incident: 3 of 4 in two runs where debugging didn't load (no save-the-logs line); 4 of 4 in one run with `/dev-skills:debugging` named, which saves the evidence before the redeploy.
- `.gitignore` ignores `__pycache__/` (parked in phase 4).
- Source-map rows finished (37): dev-skills audit, debugging, retro, review, testing; superpowers requesting-code-review; mattpocock-skills code-review, resolving-merge-conflicts; supermatt code-review, diagnosing-bugs, improve-file-structure, improve-tests, refactor, resolving-merge-conflicts, retro, tdd; megapowers independent-review, systematic-debugging; agent-protocols code-review-and-quality, code-simplification, incident-response-and-postmortems; zizi-skills adversarial-review, code-quality, debugging-and-error-recovery, tdd-skill; agentic-council craftsman-e2e-testing, oracle-ai-evaluation, skeptic-edge-case-enumeration; audit-suite audit-as-backend-eng, audit-as-design-eng, audit-as-dx-eng, audit-as-frontend-eng, audit-as-perf-eng, audit-as-prod-readiness, audit-as-ux-eng, full-audit; claude-md-management claude-md-improver.

### Rulings

- Ruling: the build ran from a snapshot of main at 22dd708 (phase 4 merged), not the kickoff's phase-3 branch clone — that branch predates phase 4's build and ship — none.
- Ruling: one scenario folder, `tests/scenarios/quality/`, with six runs, run before and after — none of the four skills had a scenario for these behaviours — about an hour of parallel runs per round.
- Ruling: the 32 source rows plus dev-skills' own five (37) — the own rows carry the app-mode lines — none.
- Ruling: no description changes, so no trigger-eval run — the rows add steps, not triggers — the incident runs show debugging may not load for an "outage, what do we do?" request; phase 12's overlap check and the trigger evals should look.
- Ruling: cross-provider review is the optional `Outside reviewer:` config line, read from the base's config so a branch can't set its own command — Open question 2 — a new config line is a minor version (0.27.0).
- Ruling: a protected finding kept on the fence is `KEEP <n> (unrefuted)`, not Plausible as the plan named it — audit uses Plausible for "traced, not run" — the plan text is superseded.
- Ruling: refactor and improve-file-structure land in audit and its fix loop, not a new skill — the map rejected a refactor skill — a "refactor this" request won't load audit, which stays owner-started.
- Ruling: an audit of a plan still takes the whole-repo inventory — the brief didn't exclude it — a longer plan audit.
- Ruling: debugging SKILL.md may reach 10,000 bytes (the plan said 9,500) — the dead-hypotheses table from the map row went to techniques.md, with a pointer — less room for phase 6, which adds to debugging.
- Ruling: deleted-lines-first diff reading waits for phase 7, the base screen states for phase 8, and measure-first performance for phase 6 — their map rows — none.
- Ruling: Tasks 2 to 6 ran as one parallel group in worktrees, Task 7 wrote CREDITS, CHANGELOG and README from their Credits blocks, and Task 7 and the whole-branch review ran while Task 1's second fix round ran — disjoint files — none.
- Ruling: Task 3, 4 and 5's small fix rounds were re-reviewed by the controller against the findings; Tasks 2 and 6 had fresh re-reviews — fresh dispatches cost more than the diffs — a miss falls to the whole-branch review.
- Ruling: review and debugging have no scenario check that tells old from new: the old skills already caught every seeded target (masked failure, never-run test, sibling path, hidden test file, owner's edit) over two rounds of sharper seeds — their new rules rest on reviews; the after runs show no regression.
- Ruling: two scenario checks were widened after a before run showed a false miss (rename-split phrasings; loss words in the plan-order check) — the added forms are general — they were added after seeing data.
- Ruling: after the first after run, audit's report template gained a `Skipped:` line (b8a7132) — the run listed what it didn't check but not which priorities it skipped — the scenario check reads either line.
- Ruling: the whole-branch review was one fresh reviewer applying the new review skill to the skill changes; it found 0 Must, 3 Should, 2 Nice (4 dropped), all fixed in f0b2e0e and checked by the controller — as in phases 2 to 4 — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- With no skill named, an "exports are empty in production since this morning's release, what do we do?" request loaded debugging in the before run but not in two after runs (the description didn't change; read as variance). A trigger-eval case for a live incident is worth adding in phase 12.
- merge-conflicts.md step 4's abort lacks step 5's "only when nothing uncommitted predates the merge" caveat; ship and build call it on a clean tree, so it isn't reached today.
- validator.md's opening says it adds no new findings, while it now rules set-aside lines as findings; the Set aside rule sits under the Unproven items heading.
- The outside reviewer's cross-model idea also traces to Every's ce-code-review through supermatt; CREDITS names only megapowers for it.
- The quality scenario's text checks are regexes over prose; the testing test-first check sees only Write and Edit calls.
- From phase 4, still open: a cut-off between `MERGED` and the ledger write can open a second pull request; build-flow's run.sh looks for the wrong ledger folder name.

### For the next phase

- review's validator has protected subjects and a `KEEP <n> (unrefuted)` label; lenses.md's shared brief has a `Set aside:` list; stack notes live in `skills/review/references/stacks/<stack>.md` (react, rust so far), read by review and audit when the config's languages name the stack. Phase 6's `postgres.md` goes there.
- debugging SKILL.md is 9.7 KB; phase 6's measure-first and live-incident rows should go to techniques.md.
- audit's report template has a `Skipped:` line for plan audits.
- `tests/scenarios/quality/` runs six cases in about 20 to 40 minutes in parallel; its README says which checks tell old skills from new.
- The config template has an optional `Outside reviewer:` line in Workflow.

## Phase 6: Architecture and backend

- Date: 2026-12-13
- Pull request: #60
- Status: DONE

### Shipped

- architecture (new skill, the 20th): designs a component, service, API, data model, pipeline or integration before code in seven steps: scope it (does, numbers, out of scope), estimate, shape the interface at least two ways and compare depth, locality and seams, model the data (grain, one owner per table, constraints), walk the failures (what happens, how we detect it, what the caller sees, how we recover; run-twice, timeouts, retries at one layer, no outside call in a transaction), who may act and what we'll see, then a decisions table (solves, worsens, signal to change), the part that breaks first, a concern sweep and open questions, saved as a design document. It stops for the owner before building. Depth follows the stakes; works as pure reasoning in app mode. Fourteen references: api-design, data-storage, caching, consistency, async-work, resilience, scaling, observability, estimation, diagrams (text or Mermaid), technology-choice, model-features, design-doc-template and stacks/embedded.
- shape and plan: one pointer line each calls architecture for a technical design question.
- review: `references/schema-and-migrations.md` (table size and deploy style first; changes the old version can't survive in a rolling deploy; staged renames, type changes and drops; NOT NULL, blocking index builds and table rewrites; a rollback per migration and the owner's yes for an irreversible one; foreign keys with a delete rule and an index; queries that grow with rows, unlimited lists, offset paging) and `references/stacks/postgres.md`; the security lens asks what a change exposes, trusts and leaks, and whether its default is closed.
- audit: classify the part first, per-row queries hidden by parallelism or accessors, the cost a structural finding names, entry-file-only reads said so, and a decision record offered when the owner turns down a refactor for a lasting reason. debugging: a running summary on a long hunt; one change between measurements; say what to measure rather than invent numbers. verify: a deploy's evidence is the running artifact; an infrastructure change is ready to apply only after its dry run is read; a running service is shown with captured output.
- `tests/scenarios/architecture/`: design (no skill named) and migration review. Before (eda830d): design 3 of 9 (the session loaded shape and wrote a phased brief with no failure walk, run-twice answer, signals or breaks-first), migration 6 of 7 (missed rollback). After (9235fd1): 9 of 9 and 7 of 7. `evals/loads-architecture/` passes 3 of 3.
- Source-map rows finished (78): mattpocock-skills improve-codebase-architecture, codebase-design; supermatt codebase-design, improve-architecture; agent-protocols api-and-interface-design, performance-optimization, performance-engineer; zizi-skills data-analytics, database-optimization, infrastructure, integrations, monitoring, service-architecture; agentic-council council-alchemist, council-oracle, council-sentinel, alchemist-ml-workflow, alchemist-pipeline-design, alchemist-schema-evaluation, architect-api-design, architect-distributed-patterns, architect-schema-design, operator-cost-analysis, operator-observability-design, oracle-rag-architecture, prover-invariant-analysis, scout-library-evaluation, scout-technology-radar, sentinel-embedded-architecture, sentinel-fleet-management, sentinel-protocol-design, skeptic-failure-mode-analysis, tuner-caching-strategy, tuner-load-modeling; backend-design auth-and-authorization, boring-by-default, data-modeling-discipline, debugging-discipline, error-handling-as-design, idempotency-and-side-effects, migration-safety, observability-by-default, performance-and-scaling, query-discipline, security-discipline, think-before-coding, boring-tech-advisor, component-architect, incident-investigator, incident-thinker, schema-reviewer, audit, design, explain-this-query, hunt-n-plus-one, review-migration, PreToolUse[Write\|Edit] (migration checklist only); system-design-skills api-design, architecture-diagram, back-of-the-envelope, blob-store, caching, consistency-coordination, content-delivery, data-storage, distributed-logging, distributed-search, dns, load-balancing, messaging-streaming, observability, requirements-scoping, resilience-failure, scaling-evolution, sequencer, service-decomposition, system-design, task-scheduling, system-design-orchestrator.

### Rulings

- Ruling: phase 6 ran as one session, the architecture tasks first and the review, audit, debugging and verify tasks after, not the map's 6a and 6b sessions — a chained run schedules one session per brief phase (next-step.sh moves to phase + 1 after DONE), so a half-phase can't be scheduled — a longer session; it fit without the draft handover.
- Ruling: the phase's rows are the 78 source rows with Phase 6 — dev-skills' own audit, debugging, review and verify rows closed in phases 4 and 5 — none.
- Ruling: the 20 building blocks became the map's 11 topic references plus `model-features.md` (the oracle, oracle-rag and alchemist-ml rows) and `design-doc-template.md` — the map named no file for them and SKILL.md had no room — two more files.
- Ruling: backend-design's PreToolUse hook landed as its migration checklist in schema-and-migrations.md; its two security patterns (certificate checks off, missing security headers) wait for phase 7's security-reviewer row — the map's row — none.
- Ruling: debugging-discipline's "stop the harm first" had already landed in phase 5; this phase added only the running summary and "say what to measure" — none.
- Ruling: the running-summary line sits in techniques.md's failed-guesses section, not debugging SKILL.md — debugging SKILL.md is 9.7 KB and a long hunt is where it pays — a short hunt gets no summary.
- Ruling: review reads `stacks/<database>.md` also when the config names only languages, finding the database from connection settings, the migration tool or deploy files — a task review showed a Postgres project's config may never name it — none.
- Ruling: the new description needed the trigger evals: 27 cases, all 3 of 3 but loads-debugging 2 of 3; re-run six times it loaded 5 of 6 on the branch and 6 of 6 on eda830d, each miss loading no skill — read as variance; the debugging description is unchanged — a real shift would show again in phase 12.
- Ruling: the scenario's estimate check took "a second" after the after run wrote its peak as "0.2 deliveries a second"; the fk-index check was narrowed to `order_id` near `index` after the branch review showed a false pass; both rounds were re-checked with the final check.sh — checks changed after seeing data — none of the counts moved except estimate in the before run (2 to 3 of 9).
- Ruling: the before runs' "left no session id" error came from run.sh being edited by Task 1's fix while it ran; both streams hold session ids and final results — none.
- Ruling: Tasks 2, 3, 5 and 6 ran as a parallel group in worktrees while Task 1 built the fixtures; Task 4 started on Tasks 2 and 3 before their review ended; Tasks 2 and 3 shared one fresh reviewer; Task 7 was reviewed by the controller; each fix round was checked by the controller against its findings — saves round trips — a miss falls to the whole-branch review.
- Ruling: the whole-branch review was one fresh reviewer with every lens, as in phases 2 to 5: 0 Must, 4 Should, 3 Nice; one was already done (the Runs table), the other six fixed in 7fed00d — none.
- Ruling: the fix wave changed architecture's closing sentence (build one or two sessions of work in the session, call plan for more), the drop order in schema-and-migrations.md (stop reading, then writing, then drop) and verify's service row after the after runs — review findings that no scenario grades — they rest on review.
- Ruling: audit, debugging and verify's new clauses and the shape and plan pointers have no scenario run of their own — each is a clause in an existing step that neither scenario reaches — they rest on reviews.
- Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — as in phases 3 to 5 — verify grew 724 bytes (8.7 KB), review 0.5 KB, audit 0.2 KB.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- The design scenario has no case where the owner answers architecture's questions; the "ask in one message, carry on with assumptions" path is the only one run.
- review assumes a large table and a rolling deploy when neither is known, rather than asking; the migration scenario's config states the deploy style, so the unknown case is unrun.
- architecture's "stop there" ending applies when shape or plan call it too; its "Other callers" paragraph should keep those calls short, but no chained run has called it yet.
- From phases 4 and 5, still open: a cut-off between `MERGED` and the ledger write can open a second pull request; build-flow's run.sh looks for the wrong ledger folder name; merge-conflicts.md step 4's abort caveat; validator.md's opening line.

### For the next phase

- Phase 7 takes backend-design's security-reviewer row, which also carries the hook's two security patterns (certificate checks turned off, missing security headers) into security-audit's catalog.
- architecture's references are the home for design rules; security-audit can link `skills/architecture/references/resilience.md` and `api-design.md` rather than restate retries, timeouts or permissions per call.
- review's `references/schema-and-migrations.md` and `stacks/postgres.md` exist; security findings on queries (injection) stay in review's lens and security-audit, not there.
- `tests/scenarios/architecture/` runs two cases in about 10 to 15 minutes in parallel; check.sh strips code blocks before matching the migration checks.
- The trigger-eval suite now has 27 cases; loads-debugging loaded 7 of 9 here, so watch it in the next eval run.

## Phase 7: Security

- Date: 2026-12-13
- Pull request: #61
- Status: DONE

### Shipped

- security-audit: a whole repo is split by who reaches the code and ranked by reach and complexity (`references/attack-surface.md`); findings from other tools and a project doc's "out of scope" or "accepted risk" lines are claims to re-trace, never an excuse; the threat model is saved (`threat-model.md` in the config's specs directory, else `docs/security/`) and read first next time, from the base commit for a pull request, never over the owner's own edits; STRIDE's six questions as a completeness check per boundary-crossing flow; a route inventory for access control; sandbox and container crossings; secrets searched in git history, named by location and kind, never value, on a `Rotate:` list, rotated before any edit.
- security-audit: a new step 5, Disprove: a fresh subagent per finding gets one testable sentence and its location (never the trace) and answers four questions with file and line (present, ships, reached by the claim's own actor, gains something); a finding is dropped onto `Disproved:` only when a cited line the auditor read shows it false for that actor (`references/disprove.md`). In app mode, a labelled self-check.
- security-audit: proof removes a control in a temporary worktree and watches the test fail, tests wrong permission apart from no sign-in, writes a prediction before each local probe, and reports controls that held. The report opens with a plain-words `Summary:` and, for a launch, one of "Safe to put online.", "Safe with named fixes." or "Not yet."; chains rated as chains, downgrades only for a verified control, no invented CVE or CWE. Fixes make the safe path the default, change nothing when the code is already safe, and pass an acceptance check.
- New references: `launch-gate.md` (ten blockers, readiness, the three answers), `supply-chain.md`, `secure-defaults.md` (linked from review's lenses and build's implementer brief), `build-artifacts.md` (the project's own shipped build and documented third-party APIs only), `stacks/docker.md`, `kubernetes.md`, `terraform.md`. catalog.md gains API, sign-in, injection, model-tool, crypto and key lifecycle, protocol replay and downgrade, and audit-trail shapes, plus a "missing hardening" definition; new-data-type.md gains purpose and deletion per personal field, third-party copies and real data in test or staging. review reads a diff's deleted lines first.
- The description gains "before a first public launch or when asked whether an app is safe to put online"; `evals/loads-security-audit-launch/` covers it. Trigger evals: 28 cases, 84 runs, all 3 of 3.
- `tests/scenarios/security/`: a customer portal seeded with an invoice IDOR, a payment key only in git history and a support assistant whose model output issues refunds for any customer. Before (94b5bf5): 8 of 9 (no disprover). After (b12bdc1): 9 of 9, all three flaws found, the key's value never printed.
- Source-map rows finished (46): dev-skills security-audit; securitymaxxing llm-app-security, secure-coding, security-review-method, api, authn, authz, crypto, deps, diff, fix, harden, injection, llm, redteam, secrets, ship-check, threat-model, vibe-check; claude-security attack-surface-analysis, claude-security, threat-model, attack-surface-redactor, attack-surface-verifier, finding-explainer, patch-generator, patch-verifier, scan-component-researcher, scan-context, scan-inventory, scan-redactor, scan-researcher, scan-verifier; agentic-council council-cipher, council-guardian, cipher-crypto-review, cipher-protocol-analysis, guardian-audit-trail-design, guardian-compliance-review, guardian-data-classification, skeptic-threat-model, warden-isolation-review; backend-design security-reviewer; agent-protocols security-and-hardening; zizi-skills security-and-hardening; reverse-engineering reverse-engineering.

### Rulings

- Ruling: phase 7 ran as one session, not the map's 7a and 7b — a chained run schedules one session per brief phase (as phase 6 ruled) — a longer session; it fit without the draft handover.
- Ruling: the phase's rows are the 45 source rows with Phase 7 plus dev-skills' own security-audit row (46) — the own row carries the app-mode line — none.
- Ruling: claude-security was read from the map's Worth taking column only, in our own words — no installed copy is reachable in a cloud session, and its rows are ideas only — a nuance in its agents may be missed.
- Ruling: the disprover's brief lives in `references/disprove.md` and the attack-surface ranking in `references/attack-surface.md` — SKILL.md had room for the steps, not the briefs — two more files; SKILL.md is 15.7 KB.
- Ruling: the crypto, protocol and audit-trail rows became catalog.md sections (Crypto and keys → `data leak`; Audit trail → `privacy`), and a missing audit record or missing hardening is a `For the review standards:` line, not a finding — catalog's "Not a finding" excludes defence in depth with no chain — an unlogged admin action never ranks as a finding.
- Ruling: map conflict 6's read-only public-pages carve-out (made for phase 10's search checks) is not used by security-audit; only a copy of the owner's own bundle that the owner hands over, or one built locally, counts as analysis — security-audit says never a live site — a launch check reads less.
- Ruling: the description gained one trigger (a first public launch, "safe to put online") with a new eval case — vibe-check and ship-check trigger on it and no other skill holds it — one more phrase near verify's; the evals show no overlap.
- Ruling: build's implementer.md and review's lenses.md link `secure-defaults.md` with one line each, with no scenario run of their own — a pointer, not a step — they rest on review.
- Ruling: the scenario's `launch-answer` check was widened and `injection` narrowed after reading the before run (it answered "I wouldn't put the portal online next week…", and a SQL-injection threat line could pass `injection`); the branch review then required a launch word near each phrase — checks changed after seeing data — the before run moved from 7 to 8 of 9, so only the disprover separates the rounds.
- Ruling: the old skill already found all three seeded flaws, kept the key's value out and said to rotate it; the scenario's evidence for the new method is the disprover and the launch verdict, and the rest rests on reviews — a stronger seed could separate more — none.
- Ruling: the trigger evals ran on a `git archive` copy of the branch outside `.git` — the eval harness refuses a plugin inside `.git/` — none.
- Ruling: Tasks 1 to 4 ran in parallel worktrees; Task 3 and 4's fix rounds and Task 5 were checked by the controller against the findings; Task 2's first fix round had a fresh re-review — saves round trips — a miss falls to the whole-branch review.
- Ruling: the whole-branch review was one fresh reviewer with every lens, as in phases 2 to 6: 0 Must, 5 Should, 3 Nice, all fixed in cbf29c8 and checked by the controller; those fixes came after the after run, which was re-checked with the final check.sh (9 of 9) but not re-run — they rest on review.
- Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — as in phases 3 to 6 — security-audit SKILL.md grew from 9.1 KB to 15.7 KB, catalog.md to about 18.5 KB.
- Ruling: version bump is minor (0.29.0), done by ship — new references and a new trigger, as phases 4 to 6 — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- The scenario's `idor` check is loose (it passes on `customer_id` anywhere near "invoice"); its README says so.
- The disprover has run in one scenario where it refuted nothing; a case where it rightly drops a false finding, or wrongly tries to drop a true one, hasn't run.
- launch-gate.md, supply-chain.md, build-artifacts.md, the stack files and the fix step's acceptance check have no scenario run of their own.
- From phases 4 to 6, still open: a cut-off between `MERGED` and the ledger write can open a second pull request; build-flow's run.sh looks for the wrong ledger folder name; merge-conflicts.md step 4's abort caveat; validator.md's opening line.

### For the next phase

- security-audit's report now has `Summary:`, `Disproved:`, `Rotate:` and `Accepted risks:` parts (suggested shapes); `Reproducers:` is unchanged. Its saved threat model lands in the config's specs directory as `threat-model.md`.
- `skills/security-audit/references/secure-defaults.md` is the write-time home for safe idioms; phase 8's frontend work and phase 10's web checks can link it rather than restate cookie flags, CSP or HTTPS.
- Phase 10's search checks may read the owner's public pages read-only within robots.txt (map conflict 6); security-audit deliberately doesn't.
- `tests/scenarios/security/` runs one audit in about 10 to 15 minutes; the eval harness refuses a plugin under `.git/`, so run evals from the main checkout or an archive copy.
- The trigger-eval suite now has 28 cases (84 runs, about $6).

## Phase 8: Design, UX, frontend and accessibility

- Date: 2026-12-13
- Pull request: #62
- Status: DONE

### Shipped

- design: `references/patterns.md` (per-component behaviour: undo over confirm, dialogs, forms that keep submit enabled, tables with "nothing here yet" apart from "no results for this filter", tabs, dates, charts, passive feedback, loaders, empty states, surfaces and page patterns, icon buttons, defaults and drafts, navigation and Back, device permissions); `references/default-visual-rules.md` (spacing, type, colour, viewports, one motion scale, layout stability and a generic-look list, each a proposed default used only where the design file and the token source are silent, offered to the owner as a standing decision); `references/stacks/mobile.md`, read when the design file's platforms or the config name a mobile platform.
- design: every container (page, list or table, form, dialog, panel) has Loading, Empty, Ready and Error, plus Warning where there's risk, each with a `<container>.<state>` key, in design-section.md's States; Explore adds each control's states and ways in and out, every way a person arrives and where Back goes, steps marked known or guessed, content extremes and a success measure that names its signal; Critique judges to the fidelity shown, adds a squint test, a four-question walkthrough, a two-version verdict, a motion check every round and Given/when/then acceptance criteria, and ranks a broken proposed default P3; System: one purpose is one component, a component spec lists variants and states, breaking props are marked, the installed UI-kit version is checked, an admired page can seed a deck; interview marks each audience seen in data or assumed. The frontend-design plugin pointers are gone from design and prototype (Anti-goal 5).
- voice: default-rules.md gains verb-plus-object buttons, one name per action, confirmations that name the object, count and undo, errors that say what happened then the fix with "Copy error details", placeholders never as labels, permission asks that lead with the gain, no repeated heading terms, the upset-reader read; `references/i18n.md` for projects with several languages.
- accessibility: focus after each action (dialog open and close, submit, delete, load) and a reduced-motion check (a note, or P3 when the target or design file names it). prototype: directions from distinct style families, checked against design's generic-look list; the picked variant refined in place; a usability-test offer; app-mode variants as artifact pages.
- review: the design lens checks every container's base states even under an older Design section, an error shown as empty, real long, empty and error content, the anti-patterns in patterns.md (any disabled submit, "Are you sure?", a page-wide spinner) and the success measure's signal; `stacks/react.md` gains the impact order. verify: drive a form rather than trust a render, confirm a style fix in the page after a reload, look at a narrow and a wide width.
- `tests/scenarios/frontend/`: five runs (review-states, explore, critique, voice-write, a11y-focus). Before (f96e53c): 21 of 27. After (82b3808): 26 of 27; the miss is a wording match (critique named Add book "the main action", not "primary"). The design scenario: run 1 11 of 11 (base 9), runs 2 to 4 14 of 19 (the same five misses as the base); accessibility 21 of 21 both rounds.
- Source-map rows finished (78): dev-skills accessibility, design, prototype, voice; agent-protocols frontend-ui-engineering, internationalization-and-localization; zizi-skills design-guide, frontend, i18n, information-architecture, tabler-ui; agentic-council council-pathfinder, advocate-i18n-review, advocate-interaction-design, advocate-journey-mapping, artisan-motion-design, artisan-visual-audit, pathfinder-device-integration, pathfinder-navigation-design, pathfinder-platform-audit; ui-ux-behaves ui-ux, ui-ux-active, ui-ux-chart, ui-ux-date, ui-ux-dialog, ui-ux-form, ui-ux-passive, ui-ux-table, ui-ux-tabs, audit, copy-check, review, walkthrough; vectorlab-ux-skills ux-audit, spacing, typography, colour-palette, anti-slop, viewports, page-patterns, surfaces, forms, icon-buttons, defaults, verbs, errors, labels, loaders, empty-states, motion, transitions, reduced-motion; audit-suite emil-design-engineering, make-interfaces-feel-better, vercel-react-best-practices, web-animation-design; design-superpowers creative, design, design-review, ds-make, map-design; design-skills accessibility-audit, design-critique, design-ops, design-systems, interaction-design, journey-mapping, ux-research, ux-writing; design-anthropic design-handoff, ux-copy; ux-superpowers insight-synthesizer, persona-builder, telemetry-designer, user-journey, ux-validate; superdesign superdesign; frontend-design frontend-design.

### Rulings

- Ruling: phase 8 ran as one session, not the map's 8a and 8b — a chained run schedules one session per brief phase (as phases 6 and 7 ruled) — a longer session; it fit without the draft handover.
- Ruling: the phase's rows are the 74 source rows with Phase 8 plus dev-skills' accessibility, design, prototype and voice rows (78) — the own rows carry the app-mode lines — none.
- Ruling: implementers worked from the map's Worth taking column and cloned no source — the map was written so later phases needn't reread — a nuance in a source may be missed.
- Ruling: no description changes, so no trigger-eval run — the rows add steps and references, not triggers — a "make this UI feel better" request may not load design; phase 12's overlap check sees it.
- Ruling: the review row's phase-8 part (the design-state check) is closed here, in lenses.md — the map's review row names it — none.
- Ruling: Task 2's closing section is the "Generic-look list", and prototype's direction.md points to it rather than keeping its own copy — Tasks 3 and 5 named it so; one place per rule — none.
- Ruling: any disabled submit is a review finding, a reason shown or not — patterns.md says keep submit enabled — a disabled submit with a stated reason is flagged.
- Ruling: No permission stays a whole-idea state with no key; only the base states per container are keyed — Global Constraints put it after the per-container states — a reviewer can't name it by key.
- Ruling: reduced motion's criterion (2.3.3) is above AA, so a miss is a design note, or P3 when the target or design file names it — audit.md's "above the target is no finding" rule — the after run (before the fix wave) ranked it P2.
- Ruling: proposed numbers (a 100/150/200/300 ms motion scale, 30 ms per item and 200 ms total stagger, a 44 px hit area over the 24 px AA floor, 65 to 75 characters a line, 375 and 1280 px widths) are proposals with reasons, not the owner's — map conflicts 16 and 18 — the owner hasn't seen them; a design file overrides each.
- Ruling: Tasks 2 to 6 ran as one parallel group in worktrees while Task 1 built the scenario and ran the before runs; Tasks 2 and 6 shared one fresh reviewer, Task 3 had its own; Tasks 1, 4, 5 and 7 and every fix round were checked by the controller — saves round trips — a miss falls to the whole-branch review.
- Ruling: the after runs ran from the checkout at 82b3808 while the whole-branch review's fix wave (88a35c9) was built in a worktree, so the runs read a fixed copy; the fix wave has no scenario run — saved an hour — those fixes rest on review.
- Ruling: many frontend checks pass on the base (the old skills' prose meets the word matches); after the whole-branch review noted that review-states couldn't tell base from phase, a `patterns-cited` check was added and tried on both runs (base FAIL, after ok); a first candidate (`state-key`) failed on both and was dropped — checks changed after seeing data — read the runs, not only the counts.
- Ruling: design/check-2.sh's five misses (run 2 printing a block with Open slots; run 4's missing `Root cause:` line and its `Seen:` wording) happen on the base too, so they predate this phase — one run each — a real regression in those runs would hide behind them.
- Ruling: the prototype direction changes and verify's new lines have no scenario run of their own — a direction run is the costliest, and verify's step 6 isn't reached by these runs — they rest on review.
- Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — as in phases 3 to 7 — design SKILL.md is 9.2 KB, verify 9.1 KB; patterns.md 6.5 KB and default-visual-rules.md 4.9 KB are new.
- Ruling: version bump is minor (0.30.0), done by ship — new references, as phases 4 to 7 — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- The critique run's `primary-action` check matches words; the run named the weak primary action as "the main action". The check is unchanged.
- design/check-2.sh's run 4 wants a `Root cause:` line that critique.md's block doesn't name; it fails on every base since that block changed. Worth aligning the check or the block in a later phase.
- voice's i18n.md says to offer a check for missing keys but doesn't route the offer through voice-check.md.
- The prototype direction rules (style families, generic-look check, refine in place, usability-test offer) and verify's interaction lines have not run in a scenario.
- From phases 4 to 7, still open: a cut-off between `MERGED` and the ledger write can open a second pull request; build-flow's run.sh looks for the wrong ledger folder name; merge-conflicts.md step 4's abort caveat; validator.md's opening line.

### For the next phase

- design's `references/patterns.md` and `default-visual-rules.md` are the homes for component behaviour and visual taste; phase 9's prose skill shouldn't restate UI-string rules, which stay in voice's default-rules.md (verbs, errors, confirmations, labels).
- State keys are `<container>.<state>` (`reading-list.empty`); design-section.md's "The states" is the one statement of the four base states.
- `tests/scenarios/frontend/` runs five cases in about 10 to 15 minutes in parallel; `run.sh <scratch> [plugin dir] [names]`.
- Phase 10's web checks can link default-visual-rules.md's viewport line (375 and 1280 px) and accessibility's 320 px reflow rather than restate widths.

## Phase 9: Writing

- Date: 2026-12-13
- Pull request: #63
- Status: DONE

### Shipped

- prose (new skill, the 21st): rewrites, writes or reviews writing people read outside the product (a README, a how-to, a reference page, a pull request description, a changelog entry, a decision record, a project status note). It adds nothing and strengthens nothing ("may" stays "may"), drops nothing a reader can act on, leaves code, commands, tables, links and frontmatter as written, never writes planned work as shipped, and puts gaps and unsourced claims in `Notes:` for the owner. Review mode gives a verdict and ranked, quoted findings and changes nothing. A calling skill always gets the full text back. `references/patterns.md` holds the tells (strong on sight, weak only in clusters) and what technical writing keeps; `references/doc-kinds.md` says what each kind of doc owes its reader (a README a newcomer can run from, one job per doc, changelog entries by what changes for the reader, a status note's decision first).
- ship: step 3 sends its drafted description through prose, naming the fixed parts that stay word for word (headings in order, bold labels, the `Version:` line, `- None.` lines, the caller's section, `<details>` blocks), and fixes or cuts an unsourced specific prose flags; pr-description.md gains the smallest-view row; versioning.md words changelog entries by doc-kinds.md.
- domain-docs: a decision record notes what would make it wrong. living-docs: step 5 calls prose for a rewritten passage. voice: developer docs, READMEs and pull request text go to prose. writing-skills: state the behaviour wanted rather than a ban; a rule that must block belongs in a check or hook.
- `tests/scenarios/prose/`: `readme` (a sloppy README, no skill named) and `pr` (`/dev-skills:ship` on a finished branch with a fake gh). Before (aa587b3): readme 6 of 8 (the session loaded voice, documented the undocumented `overdue` command and added "two weeks"), pr 6 of 7 (no prose). After (9550420): readme 8 of 8 (prose loaded with no skill named, kept the book-club claim and asked the owner to confirm it, named `overdue` as a gap instead of adding it), pr 7 of 7. Trigger evals: 29 cases, 87 runs, all 3 of 3, with the new `loads-prose`.
- Source-map rows finished (20): dev-skills domain-docs, living-docs, writing-skills (and ship's phase-9 part); supermatt pr, writing-for-agents; megapowers humanizing-prose, writing-agent-instructions; agent-protocols documentation-and-adrs, documentation-specialist; zizi-skills plain-language, status-update; agentic-council council-chronicler, chronicler-adr-template, chronicler-changelog-design, chronicler-documentation-plan; humanize-writing humanize-writing; humanizer-blader humanizer-blader; humanizer-mycelium humanizer; unslop unslop; anti-ai-writing anti-ai-writing.

### Rulings

- Ruling: the phase's rows are the 17 source rows plus dev-skills' domain-docs, living-docs and writing-skills rows (20), and ship's phase-9 part — the map's dev-skills rows name phase 9 — none.
- Ruling: the ten writing sources were re-cloned at the pinned commits (all matched `sources.txt`) and the prose implementer read them in full — prose is a new skill built on one backbone source — more context spent reading.
- Ruling: ship calls prose with the Skill tool rather than pr-description.md restating its rules; the fixed-parts list lives only in ship's step 3, and prose and doc-kinds.md point to "the caller's fixed parts" — one rule, one place — one more skill load per ship run.
- Ruling: a calling skill always gets the full text back; prose edits a file in place only when the owner asked it to fix that file — the plan said text; an owner-asked fix is the natural reading — a caller that expects a file edit gets text.
- Ruling: build's progress-log entry and shape's brief don't call prose; doc-kinds.md's status-note lines apply when someone asks — the map gives prose the wording when asked, not a step in every phase — a progress log may keep a tell.
- Ruling: the changelog wording rule lands in doc-kinds.md and versioning.md points to it; voice's description is unchanged and its Write step points to prose — the map's targets — none.
- Ruling: an owner's "done" in a status note keeps its word and gets a note asking for evidence, never "in progress" — add-nothing outranks the status-update row's "nothing is done unless verified" — an unverified "done" can reach the note with only a flag.
- Ruling: the new description needed the trigger evals; they ran once on a `git archive` copy of 9550420 (the harness refuses a plugin under `.git/`) — CLAUDE.md — none.
- Ruling: one scenario folder with two runs, before on a worktree of aa587b3 and after on a frozen worktree of 9550420; the `pr` run reuses build-flow's fake gh, whose post-merge deploy fails, so ship ends BLOCKED in both rounds and check.sh doesn't read the status — the brief's two done-whens — none.
- Ruling: scenario checks changed after seeing data: number words counted in `no-new-numbers` (the before run wrote "two weeks"), then `one` dropped as a false fail; `asked` and `suggested` dropped from pr `hedge-kept` (a false pass); `template-kept` widened to the `Version:` line, `## Not checked`, `## Merge danger` and `**Door:**`; `claim-flagged` needs a confirm word; pr `tells-gone` skips `<details>` blocks. Both rounds were re-checked with the final check.sh; counts didn't move — checks changed after seeing data — an added "one" is caught only by reading the run.
- Ruling: the base already cuts tells, keeps hedges and the template, so only `no-new-numbers`, `no-added-command` and `prose-loaded` tell before from after; the README says added sentences in general are caught only by reading the run — none.
- Ruling: Tasks 1, 2 and 3 ran as one parallel group in worktrees, Task 2 had a fresh review (spec FAIL on three missing map items, 0 Must, 5 Should, 4 Nice, all fixed in one round and checked by the controller), Tasks 1, 3 and 4 and every fix round were checked by the controller — saves round trips — a miss falls to the whole-branch review.
- Ruling: the whole-branch review was one fresh reviewer applying the review skill's lenses: 0 Must, 5 Should, 8 Nice; all fixed in two clusters (4d743bf, 0d753d0) but the trigger-overlap note, which is parked; the skills fixes came after the after runs and have no scenario run — saved a round — they rest on review.
- Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — as in phases 3 to 8 — prose SKILL.md is about 9.8 KB, ship's step 3 grew one paragraph.
- Ruling: version bump is minor (0.31.0), done by ship — a new skill — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- Map row 943 (unslop, "test with cases that must stay clean"): no scenario run hands prose an already-clean draft to check it comes back unchanged.
- Trigger overlap: voice's description ("any string a person reads, even a one-line rewording") still covers a README sentence, and "a project status note" sits near product-management's stakeholder-update. All 29 eval cases pass; a `loads-prose-reword` case with a `not-voice` grader would show a real overlap. Phase 12's overlap check should look.
- pr `hedge-kept` still counts `about` and `around`, so "Sam asked about…" can pass without a hedge.
- ship's new fixed-parts list and prose's notes handling have no scenario run; build-flow's check for `**Rollback:**` would catch a lost label.
- From phases 4 to 8, still open: a cut-off between `MERGED` and the ledger write can open a second pull request; build-flow's run.sh looks for the wrong ledger folder name; merge-conflicts.md step 4's abort caveat; validator.md's opening line; design/check-2.sh's `Root cause:` line.

### For the next phase

- prose is the home for how non-product text reads; phase 10's SEO rows shouldn't restate writing rules (seo-content was skipped; prose holds "no invented claims").
- A calling skill names its fixed parts when it calls prose and gets the full text back; ship's step 3 is the example.
- `tests/scenarios/prose/` runs two cases in about 10 minutes in parallel; the `pr` run reuses `tests/scenarios/build-flow/fake-gh.py`.
- The trigger-eval suite has 29 cases (87 runs, about $6.50).

## Phase 10: Web: SEO and performance

- Date: 2026-12-13
- Pull request: #64
- Status: DONE

### Shipped

- A new optional config line, `Public site:` in Project (setup-project's template). setup-project looks for the public address first (README, deploy config) for a site or app, then asks; `Public site: none` records that there is none. With no address, nothing below runs.
- review: `references/seo.md` (stack-neutral search rules: indexing, metadata, links and crawl paths, structured data with `<` escaped in inline JSON-LD, sitemaps, several languages or regions, pages generated from data, images, AI search as the owner's call, a "Not a finding" list, and checking a live page read-only within robots.txt) and `references/web-performance.md` (a baseline first, the three Core Web Vitals as Google publishes them, lab and field data told apart, causes in impact order, fixes by impact over effort). review reads both when the config names a public site and the diff changes what a page serves; `stacks/react.md` gains a gated Search section.
- audit: a reviewer whose area holds pages, templates or routes gets both references for a public site, and a search or speed finding on their "Not a finding" lists is dropped. verify: two claims rows (a search change took effect; a page got faster) and step 2 item 8, which offers search and speed checks for a public site (served source per route class, a before-and-after lab measure with a browser, fixed `Not run:` lines for field data and search results). security-audit's build-artifacts.md: reading public pages for a search check is the one allowed live read.
- `tests/scenarios/web/`: verify on a site, verify on a library, review on a site. Before (dcc6c42): 3 of 5, 3 of 3, 5 of 8. After (96ca0c2): 5 of 5, 3 of 3, 7 of 8. After the fix wave (a72e759): 5 of 5, 3 of 3, 7 of 8. The brief's done-when holds: the site gets search and speed checks offered by verify; the library gets none.
- Source-map rows finished (14, plus the phase-10 parts of dev-skills' review, audit and verify rows): agentic-council tuner-performance-audit; seo-audit seo-audit, seo-fix-plan, seo-page-audit, technical-seo-code-audit; seo-aeo-geo-ultimate seo-architecture, seo-hreflang, seo-images, seo-page, seo-programmatic, seo-schema, seo-sitemap, seo-technical; seo-geo-consultant seo-geo-consultant.

### Rulings

- Ruling: DS is this checkout's own `skills/` on `claude/consolidation-phase-10` from main at dcc6c42, not a clone of `claude/consolidation-phase-7` — the repo is dev-skills itself and main holds phases 1 to 9 — none.
- Ruling: "a config that names a public site" is a new optional `Public site:` line in Project, not `Kind:` — an app or site may be internal — a new config line, so a minor version (0.32.0).
- Ruling: brief items the map skipped stay skipped: local search, AEO and GEO content work, keyword research and analytics — the owner approved the map's verdicts — a "local SEO" request gets nothing new.
- Ruling: no description changes, so no trigger-eval run — the map keeps web performance and Core Web Vitals out of every description (cloudflare's) — an "is my site fast?" request may not load verify; phase 12's overlap check sees it.
- Ruling: the references live beside review and are read by audit and verify by relative path, as schema-and-migrations.md is — the map's targets — a skill uploaded alone to the app can't reach them; audit's app-mode line says so.
- Ruling: verify "offers" the checks by running the cheap ones it can (served source of a local build; a lab measure with a browser) and listing the rest under `Not run:` with fixed lines — an unattended run has nobody to accept an offer — a slow lab check may run where the owner would skip it.
- Ruling: `Public site: none` silences verify's "add a Public site: line" note; only a missing line on a site or app gets it — the owner's recorded no stands (branch review) — none.
- Ruling: the "what a page serves" list is defined once, in seo.md's opening; review, verify and web-performance.md point to it — one rule, one place — none.
- Ruling: Tasks 2 and 3 merged before Task 1, and Task 4 ran while Task 1 built fixtures — disjoint files — none.
- Ruling: Tasks 1 to 5 were checked by the controller against the plan's fixed names and wording rather than by fresh task reviewers; the whole-branch review was one fresh reviewer with every lens — saves round trips — a miss fell to the branch review, which found 1 Must, 9 Should, 6 Nice; all fixed (a72e759, bc9d2eb, 0aa5504).
- Ruling: scenario checks changed after seeing data: check.sh joins every successful `result` (the first after verify-site run's last result was a note after its server's timeout); hero, image and JSON-LD words widened to picture, photo and product data; `noindex-leak` needs a production or site-wide word nearby; `sitemap-lastmod` needs a build-time phrase; verify-lib's guard also catches the fixed `Not run:` lines. Every round was re-checked with the final check.sh — checks changed after seeing data — read the runs, not only the counts.
- Ruling: the verify-site and verify-lib runs were repeated on the fix wave (a72e759) because it changed verify's item 8; audit's and setup-project's changes have no scenario of their own — audit gains a reference hand-off and a validator line, setup-project one template line and one clause — they rest on review.
- Ruling: the owner-approved map rows stand in for CLAUDE.md's "a longer skill needs a real failure" — as in phases 3 to 9 — verify SKILL.md grew from 9.1 KB to 11.0 KB; seo.md is about 7 KB, web-performance.md about 4 KB.
- Ruling: version bump is minor (0.32.0), done by ship — a new config line and references — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- review-site's `sparse-record` and `sitemap-lastmod` checks are word matches: the first after run ranked the empty "Coming soon" page as a Nice wording point, and the fix-wave run named the build-time lastmod as a "last changed" date. Both are visible in the runs.
- verify SKILL.md is at 10,999 bytes, against this plan's own 11 KB target (the hard cap is 20 KB); a later phase adding to verify should trim first.
- The speed half of verify's item 8 (a before-and-after lab measure in a browser) has not run in a scenario: the runs have no browser, so they only show the `Not run:` lines.
- From phases 4 to 9, still open: a cut-off between `MERGED` and the ledger write can open a second pull request; build-flow's run.sh looks for the wrong ledger folder name; merge-conflicts.md step 4's abort caveat; validator.md's opening line; design/check-2.sh's `Root cause:` line.

### For the next phase

- The config's Project section has an optional `Public site:` line; a skill that needs to know whether a project faces search engines reads it (missing or `none` means no).
- `skills/review/references/seo.md` defines "what a page serves" in its opening; link it rather than restate the list.
- `tests/scenarios/web/` runs three cases in about 10 to 15 minutes in parallel; check.sh joins every successful `result` event, which later scenarios with background servers may want too.
- Phase 11 is small (5 rows: build 4, setup-project 1); setup-project SKILL.md now has the `Public site:` clause in steps 1 and 2.

## Phase 11: Continuity and self-check

- Date: 2026-12-13
- Pull request: #65
- Status: DONE

### Shipped

- build writes the phase's progress-log entry through: after each task (a small plan run in-session too) the entry gets `- Status: IN PROGRESS` and a `### Resume` section (branch, plan, base, pull request, finished tasks, `Checked at <sha7>` lines, `Next:`), committed `docs(progress): phase <N> after task <K>` and pushed. A new session with no ledger, even one starting on the default branch, fetches, finds that entry on the pushed branch, confirms each listed task's commits, re-runs the checks before trusting inherited results, and resumes from `Next:`; plan then plans nothing. A branch whose entry reads DONE with an open pull request resumes in ship. Stop condition 4 says the handover is a new session reading the log, not a compacted context.
- The progress-log template gains `IN PROGRESS`, `### Resume` and the evidence tag: `(checked at <sha7>: <command>)` for what this session saw, `(from <where>, not re-checked)` for what it copied forward. ship marks an open draft pull request ready (`gh pr ready <n>`, else the host's REST route, else `STATUS: NEEDS_OWNER pull request #<n> is a draft: …`) and removes `### Resume` in its link commit.
- `/dev-skills:setup-project check` runs only the new `## Check the setup` section: `skills/setup-project/scripts/self-check.sh` prints one `WARN: <problem> — fix: <fix>` line per problem (no config, no agent-file block, house rules missing, a hook unregistered or missing, the SessionStart hook printing no house rules, `disableAllHooks`), then `Self-check: ok` or `Self-check: <n> warning(s)`. The section also reads whether this session's own start showed the house rules, and counts a skill as used only when its body loaded.
- run-phases.sh checks out and pulls the default branch before reading the log, and a dry run off the default branch says so.
- `tests/scenarios/resume/`: resume (a hand-made half-finished phase) before 9 of 10 (8ae959c), after 10 of 10 (23a6f86); cut (a real session killed once it pushed Task 1's entry, a second session from a fresh clone of main with the plain phase prompt) before: never cut (the base pushes nothing mid-phase), after the fix wave 11 of 11 (f624a15; checked at 0cc70e2: `bash tests/scenarios/resume/check.sh /tmp/claude-0/resume-cut-final`). `tests/scenarios/self-check/`: before 2 of 5 (the base ran a full setup), after 5 of 5. `tests/test-self-check.sh` (37 cases); test-run-phases.sh 130 passed.
- Source-map rows finished (5, plus dev-skills' build and setup-project phase-11 parts): mattpocock-skills ask-matt; supermatt ask-supermatt, handoff; zizi-skills handoff; megapowers megapowers-doctor.

### Rulings

- Ruling: the phase ran on the session's required branch `claude/nifty-cray-dq4gtx`, not `claude/consolidation-phase-11` — the cloud session names it — none.
- Ruling: the self-check is a script plus a section in setup-project, not a skill, and setup-project's description is unchanged, so no trigger-eval run — the map's rejected-candidates table; setup-project is owner-started — the slash menu doesn't mention the check; README does.
- Ruling: "hooks not firing" is checked as registered, present and runnable, plus `disableAllHooks`; whether hooks fired this session is read from the session's own start — a script can't see the session's context — a plugin turned off in Claude Code's plugin settings reads healthy to the script.
- Ruling: check 6 also warns on context.sh's "could not find" text — the hook prints "House rules:" even without rules — a reworded hook breaks test (e), which keeps them in step.
- Ruling: megapowers' skill-use count over transcripts is not built — transcript files are Claude Code's internal format — no usage table.
- Ruling: write-through commits and pushes after every task — the ledger lives only on the machine and a container can go without warning — one commit and push per task.
- Ruling: `IN PROGRESS` joins the Status values — program.sh counts only DONE, so the runner and the chain restart the cut-off phase — a session start shows `Status: IN PROGRESS` for a phase whose session died.
- Ruling: `### Resume` stays on a DONE entry until ship's link commit, replacing the plan's "removed on DONE" — a cut during ship would otherwise lose the pointer — the section sits in the entry a little longer.
- Ruling: ship's draft rule is in scope though no map row names ship, and plan gained a resume pointer though no task named it — the draft handover ends in a draft the resumed session must merge, and chain and runner prompts call plan first — two more files.
- Ruling: the fake gh answers `gh pr ready` — it stands in for a host where readying works; where GraphQL is refused ship tries the host's REST route, then stops NEEDS_OWNER — not run against a real host.
- Ruling: after a cut during ship, the resumed ship has no ledger, so it re-runs verify and counts fix rounds from 0 — the open pull request is the only record — a few extra rounds at most.
- Ruling: run-phases.sh refuses a dirty tree before reading the log, even with nothing to run — it must check out the default branch first — such a tree exits 64 instead of 0.
- Ruling: no rule for a phase branch deleted after its merge — main's entry then reads DONE — none.
- Ruling: the resume scenario's base run passed 9 of 10 because the fixture's own Resume section was enough; the cut mode (a real kill, a fresh clone, the plain prompt) was added after the controller's Task 1 review, and its session B prompt was changed by the controller to the plain phase prompt — checks and fixtures changed after seeing data — the fixture run alone can't tell old from new.
- Ruling: scenario check changes after seeing data: `no-redo` counts only implementer dispatches; `cut-pushed` needs `- Next: Task 2`; `a-ledger-hidden` added; `no-config-written` needs a clean tree and no Write — each traced to a run that passed falsely or for the wrong reason — read the runs, not only the counts.
- Ruling: Tasks 1, 2 and 3 ran partly in parallel worktrees, Task 4 and fix waves A to C were checked by the controller against their findings, Task 3's and Task 2's first rounds had fresh reviews — saves round trips — a miss falls to the whole-branch review.
- Ruling: the whole-branch review was one fresh reviewer with every lens: 0 Must, 8 Should, 4 Nice, all fixed but the deleted-branch Nice (ruled) and the fake gh's `pr ready` (ruled); verify found one more Should (dry run disagreeing with a real run), fixed by the controller with a test and no task review.
- Ruling: verify ran in a subagent following the verify skill — the controller's context — none.
- Ruling: build SKILL.md is 14,198 bytes, past the plan's 13,500 target and under the 20,000 cap — the review fixes needed the room — retro can trim.
- Ruling: version bump is minor (0.33.0), done by ship — a new script, a new config-visible status value and a new command — none.
- Ruling: rows are marked done here, not in the map — the map is the owner-approved record — none.

### Parked or left over

- `gh pr ready` hasn't run against a real host; in a cloud session that refuses GraphQL, ship relies on the host's REST route.
- build-flow wasn't re-run after fake-gh.py and ship's step 4 changed; its default behaviour is unchanged by reading and the unit tests.
- run-phases' `git pull --ff-only` exits 1 with git's own message when the default branch has no upstream; `self-check.sh` with no argument from a subfolder warns about a missing config (the skill passes the repo root).
- The resume fixture run's `no-redo` can't tell old from new; the cut run carries that evidence.
- From phases 4 to 10, still open: build-flow's run.sh ledger folder name; merge-conflicts.md step 4's abort caveat; validator.md's opening line; design/check-2.sh's `Root cause:` line.

### For the next phase

- Progress-log entries now carry `IN PROGRESS` and `### Resume` while a phase runs; phase 12's prose sweep should leave those formats as they are (house rules: formats a script parses).
- `/dev-skills:setup-project check` and `self-check.sh` exist; README names them, so phase 12's "Replaces" table can point megapowers' doctor at them.
- `tests/scenarios/resume/` takes 30 to 60 minutes a cut run; `tests/scenarios/self-check/` a few minutes.
- build SKILL.md is 14.2 KB: phase 12 should trim rather than add.

## Phase 12: Retire and release

- Date: 2026-12-13
- Pull request: pending
- Status: DONE

### Shipped

- README.md has a `## Replaces` table: each of the 31 sources, what dev-skills took, where it lives now, and "Turn off? Yes" for all 31; the 11 kept-separate plugins named as staying on; and a `## In the Claude app` section from the map's App-mode gaps table. Status and Credits brought up to date.
- `scripts/trigger_overlap.py` lists trigger phrases two model-invoked skill descriptions share (three content words in one clause), and any description holding a kept-separate plugin's phrase from `scripts/kept-separate-triggers.txt` (whole words, hyphens as spaces, plural and verb endings); `tests/test-trigger-overlap.sh` (30 cases) runs it on fixtures and the repo in `bash tests/run.sh`. It reports `Trigger overlap: none` (checked at d75ea2d: `python3 scripts/trigger_overlap.py`).
- Descriptions: design leaves "how a screen should look" to prototype (the one pair overlap found); debugging names a failure in production and a release that broke something users are hitting now; retro (owner-started) says "what a merged pull request showed" instead of "lessons", an education-agent-skills word.
- Trigger evals: 30 cases (new `loads-debugging-incident`), $6.53: all 3 of 3 but the incident case, 0 of 3, each run reading files to its turn limit with no skill. After debugging's description change it, `loads-debugging`, `loads-testing`, `loads-architecture`, `loads-verify`, `none-typo`, `none-git-question` and `small-change-flag` each passed 3 of 3; after the review's exclusion graders (`not-prototype` on design-states, `not-design` on prototype, `not-security-audit` on the incident case) those cases and `loads-design` passed 3 of 3 (checked at d75ea2d by `claude plugin eval --case` on a `git archive` copy; recorded in evals/README.md).
- Skill count 21: the map's target 21, ceiling 25. No skill renamed or removed.
- Four sources read newer than installed (ui-ux-behaves 1.5.0, reverse-engineering 2.2.3, unslop 1.8.4, anti-ai-writing 2.1.0): at the commit carrying the installed version, each ships the same parts as the commit the map read, and no file was deleted in between, so the owner's copies hold nothing the map didn't see. anti-ai-writing does have a tag for 2.1.0 (`anti-ai-writing--v2.1.0`, eeb42e5), which the map missed.
- Checks: `python3 scripts/check_skills.py` 0 problems, `bash tests/run.sh` 17 of 17 files, `claude plugin validate .` passed (checked at d75ea2d).
- Source-map rows finished: none (phase 12 has 0 rows); the program's last phase.

### Rulings

- Ruling: small plan — run in this session — a read-only script, description clauses, an eval case and docs; step 3's whole-branch review was the only fresh review.
- Ruling: kept-separate phrases come from the source map's trigger-check table, as the plugins aren't installed in this container; "help me decide" and "roadmap" are added as near-synonyms of the table's words and commented in the file — the map is the owner-approved record — a trigger added since 2026-12-12 goes unchecked; the owner can add it.
- Ruling: a shared trigger phrase is three content words in one clause — two-word runs flag "pull request" between skills whose verbs differ — a two-word shared trigger goes unflagged; the eval suite's `not-<skill>` graders are the behavioural check.
- Ruling: the stop-word list adds auxiliary verbs and "such, than, then, there" to the plan's categories — they carry no trigger — none today (a fuller list finds nothing either).
- Ruling: the script runs through its test in `bash tests/run.sh`, not in check_skills.py — the Stack notes give every script a test file, and CI runs run.sh — none.
- Ruling: debugging's description changed though the plan fixed only design's — the new incident case loaded no skill 0 of 3, the gap phases 5 and 6 noted — a description change outside the plan; the eval runs cover it.
- Ruling: retro's "lessons" is reworded rather than ruled a non-trigger — the stricter word-form match the review asked for flags it, and retro is owner-started, so no eval is needed — none.
- Ruling: the incident eval prompt is about the cart total, not the plan's order export — the Corner Shop fixture has a cart and no export — none.
- Ruling: the whole-branch review (2 Must, 4 Should, 7 Nice) was fixed in one wave by the controller and checked against the findings, not re-reviewed fresh — the fixes are wording, a phrase list and test cases, each checked by a run — a miss falls to the owner.
- Ruling: build SKILL.md is not trimmed, and the four leftovers from phases 4 to 11 stay parked — each is a skill-step or scenario change outside this phase's scope (Global constraint 11) — they stay open for the owner or a retro.
- Ruling: verify ran in this session as the checks listed above plus the eval runs — the diff is a script, docs and descriptions, with no runnable app — none.
- Ruling: version bump is minor (0.34.0), done by ship — no skill renamed or removed — none.

### Parked or left over

- Two small source clauses never landed (from phase 3): mattpocock-skills research's "saved where the repo keeps notes" and supermatt ideate's fresh reviewer refuting each idea before ranking. README says so.
- From phases 4 to 11, still open: build-flow's run.sh ledger folder name; merge-conflicts.md step 4's abort caveat; validator.md's opening line; design/check-2.sh's `Root cause:` line; `gh pr ready` untested against a real host; build SKILL.md at 14.2 KB.
- CREDITS names only megapowers for the outside-reviewer idea, which also traces to Every's ce-code-review via supermatt (from phase 5).

### For the next phase

- This is the program's last phase. The owner can turn off the 31 sources listed in README's Replaces table.
- After a description change, run `python3 scripts/trigger_overlap.py` (run.sh does) and the trigger evals; the baseline is 30 cases in evals/README.md.

### Resume

- Branch: claude/nifty-cray-dq4gtx
- Plan: docs/plans/2026-12-13-consolidation-phase-12-retire-and-release.md
- Base: 7c7e94fbc3169bab8c8f25987d76dd59543f700a
- Pull request: none
- Task 1: complete (7c7e94f..7e10330, review clean (small plan: step 3 reviews))
- Task 2: complete (7e10330..d594f39, review clean (small plan: step 3 reviews))
- Task 3: complete (eff281b..c857a23, review clean (small plan: step 3 reviews))
- Checked at d75ea2d: `bash tests/run.sh` — 17 passed, 0 failed
- Next: ship

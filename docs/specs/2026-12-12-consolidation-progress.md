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
- Pull request: pending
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

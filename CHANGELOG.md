# Changelog

dev-skills uses semantic versioning: major for a change that breaks existing `.claude/project.md` files or skill names, minor for new skills or config sections, patch for fixes.

## Unreleased

- Review standards: a rule a skill's reference holds is stated in full only there; SKILL.md and the skill's other references point to it.
- Review standards: a question template's recommended answer names each answer it can take, never a fixed one.
- Review standards: a done-when that reads the working tree checks only the paths its own step wrote or must not touch.
- Shape: an idea that changes what people see runs the design part before the brief, in order: design's Set up when there's no design file, Explore, then a required prototype whose rounds prototype critiques itself. Each critique question is a frontier question; a pick closes the round, and what's still unanswered is recorded `not answered`. With no one to answer and no pick, shape prints the open questions and writes no brief. When plan calls it, shape runs only the design part and returns the block under `Design section for plan; no brief written.` The brief template gains `## Design` right after `## Goal`, and design's `design-section.md` gives the `- Prototype:` and `- Critique rounds:` line forms shape fills. A new reference, `design-part.md`, holds the rules; a logic prototype stays a recommendation. With a copy deck or a token deck shape skips the design part and writes that deck's `none:` line (a new one for token decks), it passes prototype the next round's number and its uncommitted files as paths to carry, and step 5 adds the design config lines the owner said yes to.

## 0.19.0 (2026-12-09)

- Design: System runs (step 5). It picks its start (a prototype's provisional values, a system with gaps or drift, code with no system, or no code yet), reads the design file and the token source first, never switches branches, lists every colour, size, spacing, radius, shadow, font and motion value the tracked code writes out at its `path:line`, joins equal values and near-duplicate groups, sorts drift against the existing tokens, and writes a token deck at `<Specs and briefs>/<date>-tokens-<scope>.md` (never overwriting an earlier one) with Raw values, Roles, Component tokens and Drift tables and a To confirm list, each name, scale and near-duplicate group a question with a recommended answer. It proposes no value the project doesn't hold, changes no code, token source, component or design file, and calls shape on the deck, even with no one to answer. With no code yet, it asks whether to adopt an existing design system or build one. Three new references: `system.md` (the starts and steps), `inventory.md` (what counts, same value, near-duplicates, drift) and `token-deck.md` (the deck's path and template). The not-yet line is gone; the report gains `- Token deck:` and is now step 6, and it commits the deck as `docs: token deck <scope>` when started alone on a branch that isn't the default.
- Design: System's inventory counts a place as one value at a path and line, so a line with two values is two places, each on its own token's row; a prototype's places read `'<branch>':<path>:<line>`, and the winning variant's files are the ones the caller names or the prototype's commits changed. A value that matches a token in some themes only names those themes and asks what the other themes should use. The unused-token check skips docs and specs, so an earlier deck doesn't hide an unused token.
- Design: System's prototype start drops the switcher bar and the prototype's own scaffolding, keeps a shared host page's lines only where the winner uses them, diffs from the `Started from:` sha of the prototype's work-in-progress commit (else from the current branch when it isn't the prototype's, else it asks the owner), inventories only the winner's files, reading the current branch's token source for drift alone, and asks the owner which files are the winner's when nothing tells the variants apart, writing no deck until answered. A value inside a theme-only block matches a token by that theme alone. A token referenced only by another used token in the source counts as used. system.md's To confirm step points to token-deck.md's list.
- Shape: takes a token deck from design as it takes a copy deck from voice. The deck's To confirm items join the frontier, answers that change a token go into its tables, and the owner approves it before shape sets `Status: approved`; with no one to answer, shape prints every open question at once, the deck's To confirm items and the approval question among them, leaves the deck `draft` and writes no brief (copy decks too). The brief names the deck on a `Token deck: <path>` line: its first phase makes or extends the token source (with an adopted system, it adds the role tokens), later phases swap the hard-coded values, and the last points the design file at the source. Shape commits the deck and stops for design to finish, as it does for voice. The `Voice file: none (default rules)` question stays copy-deck only. design's token-deck.md points to shape's SKILL.md for these rules.
- Design: System's review fixes. Its done-when checks only that no file it wrote but the deck is changed, so the owner's uncommitted edits and shape's files don't count. The inventory counts every kind even when the request names only some. A media-query breakpoint is a place only when the token format works in a media query condition, so CSS custom properties leave breakpoints out. A near-duplicate group's recommended answer is yes or no from the facts: yes for the same property and purpose, no for distinct steps side by side, such as a scale or a border beside a focus ring. To confirm asks, in order, the naming scheme, each kind's scale, each near-duplicate group, each themes-only match and the token source's path. `<scope>` holds only lowercase letters, digits and hyphens. A listed `frontend-design` skill's aesthetic direction informs the recommended answers.
- Tests: the design scenario has a System fixture (`tests/scenarios/design/build-3.sh`, `build-4.sh`, `run-3.sh`, `check-3.sh`): a Shift board repo that hard-codes 25 colour and spacing places and a Field notes repo with drift, run with no one to answer. The control run on the base, where System only prints a not-yet line, fails every deck check.
- `scripts/check_skills.py` flags a skill's git command that puts a branch placeholder in double quotes, such as `git show "<branch>:<path>"`: git allows `$(...)` and backticks in a branch name, and double quotes still run them. The fix is single quotes, `'<branch>'`.
- Review standards: a shell command puts a value from the repo, the owner or another tool in single quotes, or passes it through a file or stdin.
- Review standards: a step that starts a server, a worktree or other leftover clears an earlier run's first and removes its own on every path.
- Review standards: a rule a skill's reference holds is stated in full only there; SKILL.md points to it.
- Config: Stack notes say cloud sessions have Chromium and Playwright, so a scenario can give a nested run a browser.

## 0.18.0 (2026-12-09)

- Design: Critique runs (step 4), and the report step is now step 5. It sets the context first (the user, the job, where in the flow), then looks: with a browser the session can drive, screenshots of each variant or the built screen at each viewport and in each theme the design file lists, saved in a scratch folder outside the repository, with a first-impression pass and a keyboard pass; with none, `- Seen: none: no browser in this session`. It never switches branches: a variant off the working tree is served from a detached worktree in the scratch folder, a prototype's variants are opened through its switch, and a worktree Critique adds is removed on every path. Its block, `Critique round <n>:`, holds Context, at least three things that work, findings ranked P0 to P3 (what's wrong, the rule it breaks as a design-file rule, a Nielsen heuristic or a WCAG 2.2 criterion with number and level, why it matters to that user, the fix), the root cause, an Unproven list for every visual or interaction claim no screenshot or run showed, and the questions for the owner, ending on `❓ Which variant wins? You can also take parts from several.` with a recommended answer; the owner picks. Wording goes to the voice skill's Audit. A new reference, `critique.md`, holds the rules and the block. Three new hard limits: no screenshot in the repository, no unseen claim as fact, never pick the winner.
- Design: Explore runs (step 3). It finds the facts first (the design file, the voice file's audience names, the code the idea touches, its components and the states it handles, an earlier brief), then grills the owner in four rounds, each question with a recommended answer: users and the problem (with a story question about the last time), bounds, flow and states, components. It prints the idea's Design section just above the report and writes no file, changes no code and commits nothing. With no one to answer and round 1 unanswered, it prints round 1's questions and `No Design section yet: round 1 of Explore is unanswered.` An idea with nothing to see gets a `none:` line. Two new references: `explore.md` (the facts, rounds and where each answer goes) and `design-section.md` (the block's labels in order, the six states and the three `none:` lines). The not-yet line is now for System only; the report step is step 5, and it commits only for Set up. With no design file, Explore puts a line under `For the owner:` to run Set up first. Round 1 counts as answered when the owner's answers (the prompt, a caller, or an earlier Design section for the idea) give any of round 1's answers; with no one to answer, an unclear nothing-to-see question goes under `For the owner:` and the rounds go on.
- Tests: a second design scenario for Explore and Critique (`tests/scenarios/design/`: `build-2.sh`, `run-2.sh`, `check-2.sh`, `prompt-2.txt`, `prompt-3.txt`, `prompt-4.txt`): a practice repo with a design file and a branch `prototype/reading-list` holding two variants, three runs (Explore with no one to answer, Explore with scripted answers, Critique under deadline pressure) and a check script that prints `ok:` or `FAIL:` per check. On the base, where Explore and Critique only print a not-yet line, it shows the control run.
- Design: Critique's look holds up on a rerun and on failure. Before `git worktree add` it removes a worktree a cut-off run left at the same path (`git worktree remove --force`, then `git worktree prune`); a failed add, a start command that fails or doesn't answer within two minutes, or a page that won't open goes on as with no browser, with `- Seen: none: <what failed>`; on every path it stops each server it started and removes its worktree, and step 4's Done when checks no such server is still running. The start command runs in the background, and a fresh worktree gets its dependencies installed first. When the start command needs secrets or points at production or staging data, Critique doesn't start it (`- Seen: none: the start command needs <what>`) and asks the owner, recommending a seeded or fixture data set. Screenshots are named `r<n>-<key>-<viewport>-<theme>.png`, so a later round doesn't overwrite an earlier one's, and the block cites their paths only. The slug in paths keeps only lowercase letters, digits and `-`, every path in a command is quoted, and a branch name goes in single quotes so nothing in it runs. A browser that is absent or whose calls are refused takes the no-browser `Seen:` line, stated once in critique.md.
- Design: Critique's questions sit under its block's `Questions for the owner:` and are always copied under the report's `For the owner:`, whoever is there; `Open:` is only for an empty slot (Explore's block, Critique's Context lines). With no design file, Critique's `- User:` comes from the voice file's audience names, else the request's or the owner's words.
- Design: Explore's round 1 answers are the audiences, a job, the last time, the motive or the trigger; the idea's own description in the request is not an answer. `- Last time:` keeps the owner's words with each real person's name replaced by their audience name, since the block goes into a committed brief. A repeated Explore copies an earlier Design section's `- Prototype:` and `- Critique rounds:` lines instead of resetting them. When a `frontend-design` skill is listed, Explore reads it before round 3 and lets its aesthetic direction inform the recommended answers about the flow and the states; it adds no rule to the design file.
- Design: SKILL.md's steps 3 and 4 point to explore.md and critique.md for their rules instead of restating them, so each rule lives in one place. Step 4 keeps what to do: a request to skip screenshots changes nothing (with no browser, or its calls refused, `Seen:` is the no-browser line), and no unseen look or behaviour is stated as fact, the prose above the block included. critique.md adds that a code fact joined by `so` to what the person sees or can do is a behaviour claim.
- Credits: the reuse-first "why it's not enough" line from anthropics/knowledge-work-plugins' design plugin, used in the Design section's Components slot and Explore's round 4.
- Tests: `check-2.sh` checks each run's exit file and that its final result event is a non-error with text, fails its negative checks when that run's final text is empty, and checks that run 4 made no commit on `prototype/reading-list` and left no worktree; `run-2.sh` stops with a named message when run 3 leaves a dirty tree. The practice variants' header reads `Switch: none; each variant is its own page.`

## 0.17.0 (2026-12-09)

- Setup-project: three new config fields in Domain and docs, right after `Voice check`: `Design file`, `Accessibility target` and `Accessibility check`. The template and both examples carry them; a config without them keeps working.
- Setup-project: step 1 finds the design facts (the design system's tokens, components and patterns and how tokens are named, platforms, viewports, themes, an existing design file, a stated accessibility target and an accessibility check). Step 2 offers the design skill's Set up when `Design file` is none or missing and the repo has screens people see, calls it as the caller with the draft's `Voice and tone`, `Design file`, `Accessibility target` and `Accessibility check` values, writes its config lines into the draft and asks its other `For the owner:` items. With no offer or a no, the draft still carries the three lines: `none` with no question when the repo has no screens people see, else, while the target is open, a question recommending the stated target or `WCAG 2.2 AA`. Step 5 commits the design file when design's report says `written` or `updated`, and leaves out its `Not committed:` files.
- Tests: a design scenario (`tests/scenarios/design/`: `build.sh`, `run.sh`, `check.sh`, `prompt-1.txt`, a voice file, README): a practice repo with tokens, two components and one breakpoint, a run of the design skill's Set up with scripted answers, and a check script that prints `ok:` or `FAIL:` per check. On the base, where the design skill doesn't exist, it shows the control run.
- Design: two references for the design skill's Set up, `design-file-template.md` (the nine sections of a project's design file, in order, each with a slot, and never a token value) and `example-design-file.md` (the Field notes file filled from the scenario's answers).
- Design: a new skill, `design`. Set up writes or updates the project's design file (default `docs/design.md`) through a four-round interview, each question with a recommended answer: its users under the voice file's audience names, platforms, viewports, themes, where the design system lives and its maturity, principles, standing decisions and open questions. It finds facts in the repo before asking, never copies a token value, writes no rule the owner didn't give, and changes no code. It never edits `.claude/project.md`: the `Design file`, `Accessibility target` (WCAG 2.2 AA unless the owner names another) and `Accessibility check` lines go under `For the owner:` in its `Design:` report. Explore, Critique and System say they arrive in phases 2 and 3.

## 0.16.0 (2026-12-09)

- Tests: the voice scenario gains an Audit scenario (`build-audit.sh`, `run-audit.sh`, prompts 3 and 4, a voice file): a big practice repo with 25 breaking strings on two screens and a small one with 5, and a check sequence that tests a built voice check against its baseline. It needs the Audit job of phase 2; on the base it shows the control run.
- Voice: two new references. `copy-deck.md` is the copy deck's shape: when Audit writes one (more than one screen or 20 strings), its path (`<Specs and briefs>/<date>-copy-<scope>.md`), the template with its fixed "How to read this deck" paragraph, To confirm, one section per screen with only the fields that change, and the `Draft:` link. `voice-check.md` is how to build the voice check: when to offer it, which voice file rules are mechanical, the rule ids, the `voice-check-baseline.txt` format that may only shrink, the three messages and exit codes, and the `Voice check` and `Static (voice)` config lines.
- Voice: a new job, **Audit** (step 4), for a request to review, check or revise existing copy. It lists the copy in scope by screen, compares each string with the voice file, and fixes up to 20 strings on one screen in place, keys unchanged; over that it changes no copy, writes a copy deck and calls shape with it. Set up and Audit offer a voice check when `Copy lives in` names files or one store and `Voice check` is `none` or missing. A deck names each screen by its current heading. The report gains `Copy deck:` and `Check built:` lines, and the report step is now step 5, with new commit messages `docs: copy deck <scope>` and `test: voice check`. Write's and Set up's "arrives in phase 2" lines now point to Audit, and anything printed besides the report goes above it.
- Shape: a copy deck from voice is the brief's spec. In step 2 the deck's `To confirm` items join the frontier, answers that change wording go into its Proposed cells, and the last question asks the owner to approve the deck; a deck turned down stays `draft` and is asked again. On yes, when the `Draft:` link's text differs from the file, shape asks which wins, then sets `Status: approved`; step 2 isn't done until it does. With no one to answer, shape prints its questions, leaves the deck `draft`, writes no brief and stops. Shape skips voice's no-voice-file Set up call for a deck and never calls voice's Audit itself; a deck on the default rules gets a To confirm question to run Set up, then Audit again. The brief names the deck on a `Copy deck: <path>` line under `Progress log:`, points at it for the words people read instead of copying them, its phases split the deck by screen, and step 5 commits the deck with the brief.
- Voice: an approved copy deck is approved wording for Write, so a build from it doesn't loop back to Audit. Audit writes a deck at any count after a change to the voice file's rules, and never overwrites a deck file (it writes `-2`, `-3`).
- Voice: `Check built:` reads `<command> (<script path>, <baseline path>)`; setup-project and shape commit those files. The check is committed only with the strings file it was baselined against (else it goes on `Not committed:`, which shape and setup-project leave out), and matches banned words literally.
- Voice, shape: voice commits only on the branch it started on; shape called by voice stops after its pull request, and voice relays its next step. A fix that needs a key change goes under `For the owner:`.

## 0.15.0 (2026-12-09)

- Hooks: the prompt hook routes copy requests (wording, reword, user-facing copy, microcopy, button labels) to the voice skill. The row sits between the release and bug rows, so "the error message wording" routes to voice but "the error message shows a stack trace" still routes to debugging.
- Voice: a new skill, `voice`. Set up writes or updates the project's voice file (default `docs/voice.md`) through a four-round interview, each question with a recommended answer. Write adds or changes up to 20 strings on one screen, following the voice file or, with none, the default copy rules, and quotes the rule each string follows. It never edits `.claude/project.md`: the `Voice and tone`, `Copy lives in` and `Voice check` lines go under `For the owner:` in its report. Audit says it arrives in phase 2.
- Voice: a request that names strings to fix and also asks for a voice file runs Set up, then Write, with one report whose `Job:` line reads `Set up, then Write`. Run with no one to answer, Set up never waits: it writes the file from what was answered and lists the rest under `For the owner:`.
- Voice: `skills/voice/references/` gains the voice file template, a filled example from another project, and the default copy rules used when a project has no voice file.
- Config: two new optional lines in Domain and docs, right after `Voice and tone`: `Copy lives in` (where the strings people read are defined and how each is keyed, or `scattered`) and `Voice check` (the command that checks copy against the voice file, or `none`). A config without them keeps working with every skill.
- Tests: the voice scenario scripts fail loudly: a missing `claude`, a run that left no session id, a config line the between-runs step couldn't change, a scratch dir inside the checkout or not empty each stop with a named message; each run's exit status goes in `exit-1.txt` and `exit-2.txt`; the config edit works with GNU and BSD `sed`.
- Setup-project: step 1 finds where copy lives and whether a voice check exists. When `Voice and tone` is none and the repo has strings people read, step 2 offers to run the voice skill's Set up, and on yes writes the config lines voice returns into the draft.
- Shape: in step 2, when the frontier has wording people read and the config has no voice file, or the idea adds an audience the voice file doesn't name, shape calls voice for Set up before writing the brief's wording; voice's `For the owner:` items become questions in the next round.

## 0.14.1 (2026-12-09)

- Verify: an input you checked by hand that the tests don't cover (a reported bug's input, a space, a leading dash, a `%`) becomes a case in the project's test command before the report, or is listed under `Not run:` as not locked by a test when the project has no test command that can hold it. A request for a small diff doesn't leave the case out.

## 0.14.0 (2026-12-09)

- Chained runs: a cloud session that ends DONE schedules the next phase or retro itself, so a program runs with no terminal. Chaining is the default for a cloud session running a program's phase or retro: the prompt line `Chain: off` turns it off for that session, and a session without `send_later`/`list_triggers` (a local terminal) doesn't chain and prints ship's `Next:` line as before. `Chain: on` is still accepted and changes nothing.
- `skills/build/scripts/next-step.sh` decides the next step from the status line: a retro after a phase with a pull request, the next phase after a retro, `done` after the last phase, `stop` on anything else. It prints the task name, the time and the kickoff prompt.
- `skills/build/scripts/program.sh` holds the brief, progress log and kickoff prompt functions; `run-phases.sh` now takes its prompts from it. Its runner-mode phase and retro prompts change by one line, `Chain: off`, since the runner starts each next session itself.
- `skills/build/references/chaining.md` is the chaining step. Build's step 5 and the top of retro call it.
- A chained session schedules a one-time task into itself with `send_later`, then starts the next session with `create_session`. A stop, the end and a refused start send a push notification. To stop a run, delete the pending task.
- A chained session has no dev-skills plugin: the prompt has it clone dev-skills and follow the skill files. Hooks don't run there.
- The platform's limit of 8 sessions in a line ends a run with `NEEDS_OWNER` and the prompt to paste.
- README: "Running a chained program in the cloud".
- Retro runs the chaining step before every status line it prints, its early stops and a resumed retro's merge included.
- A chain failure ends on one `STATUS: NEEDS_OWNER chain:` line that names the session's own status, so build and retro still print exactly one status line.
- A failed schedule now sends a push notification too; a session with no push notification tool says nobody was notified.
- The origin URL loses any `user:token@` before it goes into a scheduled task or a new session.
- A same-named scheduled task of another session stops the chain with `NEEDS_OWNER` and its id, instead of counting as scheduled.
- A fired task starts the next session only when `list_triggers` shows it was scheduled into this session and its repo is this one's origin; otherwise the owner is notified and given the prompt. A session already started for the task isn't started twice.
- setup-project step 4 (new): asks to allow a chained run's tools in the repo's `.claude/settings.json`; `add_repo`, the dev-skills clone and its reads only when the repo has no `.dev-skills/` copy. Write and branch protection are now steps 5 and 6.
- A fired task also checks that its message matches the stored task's prompt, and starts from the stored prompt. When the dev-skills folder is gone after a restart, it clones it again from the kickoff prompt, or stops with `NEEDS_OWNER` and the prompt.
- A started session that fails sends a push notification naming it and its task.
- README: "Carry on after a stop" restarts a chain with the prompt `next-step.sh` prints.
- Chaining in another repo uses a committed copy of dev-skills at `.dev-skills/`, which the prompt reads before trying to clone; auto mode refuses `add_repo` there. The copy is refreshed by hand.
- The chain scenario records its first two runs, and its blocked brief now stops inside build.
- dev-skills is public, so a chained session with no `.dev-skills/` copy clones it first and attaches it with `add_repo` only when the clone fails; auto mode refused `add_repo` in a session another session started. A `.dev-skills/` copy is now optional, pins the version, and is refreshed by hand.
- The chain scenario records runs 3 and 4 (both pass) and a setup step to make `main` the sandbox's default branch. README: a session started by `create_session` begins on the default branch, so keep the allow rules and any `.dev-skills/` copy there; whether an allow rule gets `add_repo` past auto mode is untested, not refused.

## 0.13.1 (2026-12-09)

- `scripts/check_skills.py` flags a fenced block that never closes, naming its line. Before, it hid every later step from the `Done when` check.
- AGENTS.md drops a sentence of history from "Writing a skill".
- `docs/review-standards.md`: a skill change labelled `none — wording only` must not change what a session does.
- This repo's `.claude/project.md` points its voice line at writing-skills' `rules.md` and lists the step, description and fence checks in the Static row.

## 0.13.0 (2026-12-09)

- writing-skills skill: write or change a skill by evidence. Six steps: place it (a new skill, a change to one of the repo's own skills or its references, or a config fact), run the control (a fresh agent without the new guidance, under the same pressures as the pressure run), pick the form, write it, check it, then pressure-test, record and credit. The four forms are prohibition, recipe (also for a step nobody stated), template slot and conditional. References: `rules.md`, `testing.md` and `discipline.md`.
- A skill commit carries a test record in its body, written with `-F` and printed last. A wording-only change records `none — wording only`. A control that already passes, a control that can't be made, a config fact, or an installed skill that covers the target each end with a `No skill change:` line or the matching record. A skill commit on the default branch goes on `skill/<name>` first.
- `scripts/check_skills.py` has two new rules. Every numbered step `## <n>.` needs a `Done when`. A model-invoked description starts `Use when`, `Use before` or `Use after`; a hand-started one is one line of at most 200 characters. The first run added done-whens to review step 5, setup-project steps 2 and 4, and testing steps 3, 4 and 5.
- Prompt hook route `a skill change`: write a skill, writing a skill, write a new skill, edit the skill, tighten the skill, the skill's description and writing skills point to `writing-skills`.
- The `a skill change` route sits above the other rows, so a release, bug or plan word in a prompt about writing or changing a skill doesn't win.
- writing-skills: every control and pressure run works in a throwaway copy outside the repository, never pushes, and is deleted afterwards; nothing a run wrote enters the skill commit. Step 5 runs the Static check on the base first, so problems that were already there don't block the change and aren't fixed by it.
- AGENTS.md's "Writing a skill" is now a three-sentence pointer to the skill.
- The set now follows the rules: 54 wording and shape fixes across the skills (labels copied exactly, done-whens written down, prohibitions paired, neutral examples, repeated rules removed). Findings that would change behavior were parked.
- A scenario fixture in `tests/scenarios/writing-skills/` re-runs the two-run scenario.
- No new config field.

## 0.12.1 (2026-12-09)

- audit's fix loop writes each fix commit's message to a file and commits with `-F`, so a finding's title with backticks or `$( )` no longer runs in the shell. Fixed values in audit's and security-audit's commit and stash messages are single-quoted.
- `scripts/check_skills.py` flags a skill command that puts a placeholder inside a double-quoted `-m` or `--message`.

## 0.12.0 (2026-12-09)

- prototype skill: builds throwaway code that answers one design question, on a `prototype/<slug>` branch, so the working branch never holds prototype code. A UI prototype shows two to five structurally different variants inside the real page, chosen by a `variant` URL parameter (or the project's own flag or environment variable), with a switcher bar at the bottom of web pages that is hidden in production. A logic prototype is one self-contained page over a pure state module, with walkthrough tabs.
- The owner picks; a winner named with parts from others is the pick. The answer block is committed on the branch and pushed only after a yes, and the session returns to the branch it started from with the owner's uncommitted changes untouched. A person's prototype hands the answer to plan for a proper rewrite with tests; a caller such as shape gets the block back.
- shape's step 2 recommends a prototype when a frontier question is about how something looks, which layout, or whether a state model or flow holds up.
- Prompt hook route `a prototype`: phrases like prototype it, prototype this, mock up a, a mockup of, try a few layouts and layout variants point to `prototype`. Bare "prototype" is left out, so Array.prototype and test mocks stay silent. "Prototype pollution" now routes to `security-audit`.
- A scenario fixture in `tests/scenarios/prototype/` re-runs the two-run scenario.
- No new config field.

## 0.11.1 (2026-12-09)

- audit's fix loop: a `tested` finding's new test is written through the testing skill, and when the project has living docs and a fix changed code, the loop calls living-docs before verify, as build does.

## 0.11.0 (2026-12-09)

- audit skill: started by hand with `/dev-skills:audit [<area>] [fix <numbers>]`. A read-only health report of a repo or one area: it changes no tracked file and makes no commit outside the fix loop. Fresh reviewers read each area, in parallel, for six things in order: correct, safe, holds under load, tested, fast, lean. A validator keeps only findings with a concrete case, each labelled Confirmed (a run, with its output) or Plausible (a traced path). The report keeps at most 20, ranked Must fix, Should fix and Nice to have; a finding whose consequence is negligible at the assumed load goes to Nice to have. It lists what is done well and ends with a verdict, the parts not checked and proposals for the owner. A clean audit says `Healthy. Nothing to fix.`
- The audit also takes an inventory of the whole repo: shortcut debt (markers with no upgrade trigger are flagged), debt baselines, feature map gaps and invariants with no keeper. A gap list is one finding; a baseline that rose is one finding per label.
- `fix <numbers>` in the arguments, or findings named after the report, starts a fix loop, only for findings the person names: one finding at a time on `audit-fix/<date>`, a failing test first (a pure delete needs none), a status table after each, then verify and ship. A safe finding goes to security-audit instead.
- `skills/audit/scripts/baseline.sh`: counts matches of each baseline's regex in tracked files and compares them with the file's maximum. It prints one row per baseline and a last line: `BASELINE: PASS`, `RISE` (exit 1), `FELL` (exit 2, lower the file) or `ERROR` (exit 4). The baseline file never counts itself. The audit proposes new baselines but never writes the file.
- One config field in Domain and docs, after `Shortcut log`: `Debt baselines`. A missing field means `none`, so existing configs keep working.

## 0.10.0 (2026-12-09)

- living-docs skill: keeps every doc entry true to the code it describes, and keeps the proof. Each entry carries the hash of its unit, so the coverage report lists what changed since. It fixes every stale and orphan entry, stale walkthrough, and stale or orphan code note; writes missing entries only for the units the change touched; and stamps a page only after each changed unit on it was re-read. The code is the truth: when code and docs disagree, the entry says what the code does and a code note records the disagreement. It ends with a prose sweep over the docs no hash covers, runs the docs check, and prints a fixed report with a `Skipped:` line. A project with no writing guide gets default shapes from `references/adoption.md`.
- Thirteen config lines under `Living docs`: `Writing guide`, `Entries`, `Facts`, `Code notes`, `Index units`, `Coverage report`, `Strict`, `Stamp a checked page`, `Stamp a code note`, `Regenerate agent docs`, `Docs check`, `Unit extractors`, `Exclude from coverage`. A missing line means `none`, and a config written before 0.10.0 is read for the paths and commands its `Living docs` text names.
- plan's docs close-out task, build's docs step, verify's `Docs current` row and review's rules lens now point to living-docs.
- Prompt hook route `a living docs update`: words like living docs, stale entry, orphan entry, docs coverage, restamp, code note and agent reference point to `living-docs`. "Coverage report" and "agent docs" are left out, so test-coverage and agent-file talk does not route there.

## 0.9.1 (2026-12-09)

- domain-docs: every `For the owner:` item goes on that report line or on indented lines right under it, inside the report block, so a caller that reads only the block sees them all.
- domain-docs formats: a glossary meaning clash puts its question under `For the owner:`, as SKILL.md already said.

## 0.9.0 (2026-12-09)

- domain-docs skill: keeps the glossary, decision records, invariants, locked decisions, shortcut log and tried-already log current, in the project's own formats. A glossary term has one meaning: a clash asks the owner, a synonym goes to the term's avoid list, a rename moves the old word there. A decision record is written only when the choice is hard to reverse, surprising and a real trade-off; otherwise a `No record:` line names the failing tests. A changed decision amends its record in place under a dated banner, and a locked one waits for the owner. Invariants carry `Kept by` and `Limit`. Locked decisions are written only after the owner's yes. The shortcut log is the `shortcut:` markers plus a file for shortcuts no code line carries. Files are created only when the first entry is needed, and the skill ends with a fixed report.
- Four config fields in Domain and docs, after `Review standards`: `Invariants`, `Locked decisions`, `Shortcut log`, `Tried already`. A missing field means `none`, so existing configs keep working.
- shape hands settled terms and hard-to-reverse decisions to domain-docs, and reads the locked decisions and tried-already log first.
- Prompt hook route `a domain docs change`: words like glossary, decision record, adr, invariant, locked decision and tried already point to `domain-docs`.

## 0.8.2 (2026-12-09)

- Stop hook: a build session can end its turn to wait for a background subagent. build writes `Background <label>: dispatched` to its ledger before a background dispatch and `Background <label>: returned` when the report arrives; while any label is still out, the hook doesn't refuse. Before, it refused once at every turn that ended while a background subagent ran.

## 0.8.1 (2026-12-09)

- Prompt hook: a subagent's `[Subagent hand-back]` report no longer gets a skill hint, as a `<task-notification>` report already didn't.

## 0.8.0 (2026-12-09)

- security-audit skill: builds a threat model first (assets, entry points, trust boundaries, actors), then assesses each threat. It reports only exploitable findings, each with a source-to-sink trace, an exploit request, a confidence of 3/5 or higher and a test that fails on the current code. Reproducer tests stay in a named stash until their fix is committed. A pull request audit uses a temporary worktree, reads the config from the base branch, and runs nothing from a fork without the owner's yes. It fixes only when asked, on a branch other than the default, and posts nothing to GitHub. Fixes for a pull request from this repo go on its own branch; a fork's pull request gets the report only.
- A new-data-type checklist runs when the target adds a kind of stored data. Stack catalogs for WordPress, Python and Cloudflare Workers load when the config's `Languages and frameworks` names them; other repos use the general catalog.
- review's Security lens and its report now point to the security-audit skill for a full audit.
- Prompt hook route `a security audit`: words like security audit, threat model, vulnerability, exploit, xss, sql injection and idor point to `security-audit`. The row is first in the table, so an audit prompt that also says release or bug still routes to the audit.

## 0.7.2 (2026-12-09)

- ship's `watch-checks.sh` and `merge-pr.sh` read options wherever they appear, also after the pull request and check names; after `--`, every word is a check name. Before, `watch-checks.sh 10 skills --max-wait 0` took `--max-wait` and `0` as check names and waited an hour, and a `--method` after the names fell back to `merge`.

## 0.7.1 (2026-12-09)

- `run-phases.sh`: a retro that stops after the last phase no longer says to carry on from a phase that doesn't exist; it says nothing is left to run.
- Prompt hook: a background subagent's report no longer gets a "reads like a bug" or "new idea" hint.
- retro: resuming an open retro pull request stops when the session must push to another named branch; the stop when a check also fails on the default branch prints the "For dev-skills" list and outside comments, and names the branch to return to; every line of a quoted outside comment stays in its quote; lesson lines keep their one-line shape.

## 0.7.0 (2026-12-08)

- retro skill (`/dev-skills:retro [<pr>]`, started by hand): reads a merged pull request's comments, review findings, ledger, progress log and fix rounds, and turns each lesson into the cheapest change that stops it happening again: a check, a review standard, a house rule, a skill step or a pointer. It makes at most five changes, proposes them as a new pull request through ship, and lists CI, branch protection and merge-rule proposals for the owner instead of changing them.
- `run-phases.sh` runs a retro session after each merged phase and waits for the retro's pull request to merge before the next phase. `--no-retro` skips it.
- `Review standards` config field (Domain and docs, after `Decision records`; a missing field means `none`): the file of judgment rules that review and build's task reviewer enforce.
- ship prints `Next: run /dev-skills:retro <n> in a fresh session, ...` after a merge, and places sections a caller hands over (retro's "Proposals for the owner" and "For dev-skills") in the pull request description.

## 0.6.0 (2026-12-08)

- Git hook (`hooks/git-guard.sh`, before a Bash command runs): blocks force pushes, branch deletion and pull request merges outside ship, and says what to do instead. It skips quoted text, comments and heredoc bodies, and ship's `merge-pr.sh` still works.
- Prompt hook (`hooks/prompt-route.sh`) and `rules/skill-routes.md`: a prompt that reads like a release, a bug, a plan or a new idea gets one line pointing to the matching skill. Edit the table to add routes.
- Stop hook (`hooks/stop-check.sh`): refuses to end a build session whose ledger shows a task dispatched but not complete, or no `Verify:` line, unless the session ends on a `STATUS: BLOCKED` or `STATUS: NEEDS_OWNER` line. A build whose ship finished (`Ship: STATUS: DONE`) may end, as may one with every task complete and a `Verify:` line. Build now writes a `Verify:` line to the ledger.
- Session start hook adds a progress line: the progress log's path, its latest entry and that entry's status.
- setup-project step 5: protects the default branch (required checks, admins included, no force pushes or deletions, auto-merge allowed) only after the owner says yes, and gives the web settings when GitHub refuses.

## 0.5.0 (2026-12-08)

- ship skill: turns a finished branch into a merged pull request. It bumps the version by the rule the config's rules or feature map match and names that rule, writes the description (the need from a source, evidence, what wasn't checked, the merge danger), watches the required checks at the exact head sha, fixes a failing check for the config's number of rounds, and merges through the REST API with `merge-pr.sh`, which re-checks at that sha. It reads the merge rules from the base branch's config, never turns on GitHub's auto-merge switch, and stops for the owner on always-wait changes, CI configuration, branch protection, a change to the config's merge rules, or commits the session didn't verify. It fixes a failing verify check before the first push, and stops for the owner when the base released after the branch forked, instead of repeating a release number.
- build's last step now calls ship, and a resumed build picks ship up mid-way from the ledger.
- `Merge method` config field (default `merge`). This repo's config now sets `Merge: auto`.
- The gh test stub answers any `gh api` route from files in `STUB_DIR`, with several answers per route.

## 0.4.0 (2026-12-08)

- debugging skill: no fix until one fast command reproduces the symptom; shrink it; three to five ranked hypotheses tested one at a time; after three failed fixes, question the design; a human-in-the-loop script for repros only a person can do; a fixed report for a failing CI check. Flaky tests go to the testing skill's reference.
- tests/run.sh runs every test in tests/ with stub claude and gh, and CI runs it. New tests cover the session start hook, run-phases.sh, task-brief.sh, review-package.sh and the human-in-the-loop script.

## 0.3.0 (2026-12-08)

- shape skill: grill the owner with the docs open (facts are the agent's job, decisions the owner's), a builder-check from a fresh subagent, and a phased brief with its progress log.
- plan skill: one plan per phase from the brief, the progress log and the code as built; fixed names, shapes and wording; model tier per task; parallel groups only with fixed interfaces and disjoint files; Review Focus and Rulings.
- build skill: one fresh implementer per task, a task review and fix loop, a ledger of Rulings in git's own folder, four stop conditions, parallel groups in worktrees, a whole-branch review, verify, the progress log entry, the pull request and a status line.
- `run-phases.sh`: runs a brief's phases one fresh `claude -p` session at a time, waiting for each pull request to merge.
- The hygiene check also syntax-checks skill scripts.

## 0.2.0 (2026-12-08)

- testing skill: the test value gate, honest outcomes, determinism rules, and a reference for flaky and slow tests.
- verify skill: claim-to-evidence table, cheapest-sufficient checks from the config, end-to-end specs picked from the feature map.
- review skill: independent lens reviewers, a validator that keeps only findings with a concrete trigger and consequence, and rules for acting on review comments.
- The hygiene check now fails when a skill calls a skill that does not exist.

## 0.1.0 (2026-12-08)

- House rules, loaded at session start and subagent start by a hook.
- setup-project skill, with the config template and two filled examples.
- Hygiene check and CI workflow.

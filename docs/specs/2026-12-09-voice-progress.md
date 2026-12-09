# dev-skills: the voice skill: progress

Brief: docs/specs/2026-12-09-voice-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase 1: Set up and Write

- Date: 2026-12-09
- Pull request: #30
- Status: DONE

### Shipped

- `skills/voice/`: the voice skill. **Set up** writes or updates a project's voice file through the four-round interview (references `interview.md`, `voice-file-template.md`, `default-rules.md`, `example-voice-file.md`). **Write** drafts or changes copy against the voice file, or against the default rules when there is none, and quotes the rule each string follows. **Audit** prints that it arrives in phase 2.
- Voice ends with a fixed `Voice:` report. Config lines it proposes (`Voice and tone`, `Copy lives in`, `Voice check`) go under `For the owner:`; voice never edits `.claude/project.md`.
- Config fields `Copy lives in` and `Voice check` in the project template and both examples. setup-project finds where copy lives and offers Set up when there's no voice file. shape calls Set up when its frontier has wording and there's no voice file, or a new audience. Both commit the voice file voice writes, and pass the owner's answers back to voice.
- The prompt hook routes copy requests (`a copy change`) to voice, above the bug row.
- `tests/scenarios/voice/` (practice app, two prompts, run script, Results). Version 0.15.0. CREDITS.md credits PostHog's writing-user-facing-copy.
- Scenario voice-p6 on the final text: run 1 wrote `docs/voice.md` in the template's shape and listed all three config lines under `For the owner:`; run 2 added the error string and quoted the rule it followed, word for word from the voice file.

### Rulings

- Plan Rulings 1–11 (docs/plans/2026-12-09-voice-phase-1-set-up-and-write.md) stand, except 3's default path now also adopts an existing copy guide at its own path (below).
- Ruling: the brief lived on the unmerged `brief-voice` branch; it was merged into the phase branch — the phase needs the brief, example and log in its tree — if `brief-voice` changes again, the PR carries an older copy.
- Ruling: a headless Set up with no answers reports `- Voice file: none (not written yet)`, a value the plan's report block lacked — the block had no honest value for "no file yet" — setup-project and shape read a third value.
- Ruling: Set up's report lists `Copy lives in` and `Voice check: none` whenever the config lacks them; `Voice and tone` only once the file exists — the config must never point at a missing file — none.
- Ruling: an existing guide to the words people read is updated at its own path, moved into the template's headings; a file found by name alone, or one with the owner's uncommitted edits, is adopted or rewritten only after the owner's yes; a code style guide never is — avoids two guides and mangled code-style files — a headless run with such a file writes no file.
- Ruling: step 1 notes `git status --short --untracked-files=all` minus this session's own edits; noted files and files holding the session's earlier edits stay out of voice's commit — the owner's between-turn edits and a task's feature work must not ride in a `copy:` commit — the session commits those itself.
- Ruling: a screen is one page or view seen at once (a section with its own nav link or route, a dialog, an email) — the scenario counted two sections as one — none.
- Ruling: Write with approved wording (a brief or plan the owner approved that writes out the strings) writes it as given at any size and lists rule breaks under `For the owner:` with a recommended fix — the owner approved the words — a break can ship until the owner answers.
- Ruling: a headless "Set up, then Write" with round 1 unanswered goes on to Write with the default rules; the combined run reports `Job: Set up, then Write` — Decision 6: a small Write never waits on the interview — none.
- Ruling: Set up searches for the organization's style guide whenever a web tool exists; an owner saying it isn't online is no reason to skip; an owner asking not to search counts as a refused search — a run skipped the search to protect the name — none.
- Ruling: shape writes each of voice's config lines the owner said yes to into `.claude/project.md`, unless domain-docs listed that file as not committed — shape's step 5 already commits config changes — a brief branch may carry config changes.
- Ruling: shape calls Set up once per run for the no-voice-file case and once more per audience the file doesn't name; setup-project and shape call voice again with the owner's answers — Decision 12 — none.
- Ruling: "voice file" was dropped from the route words (it also names audio files); bug-shaped prompts with "wording" or "button label" still route to voice — Builder's call 1 names those phrases; the hook only suggests — a wasted skill call.
- Ruling: the fallback line was paraphrased in some runs' prose ("couldn't" for "can't"); voice-p6 printed it exactly under `For the owner:`; the micro-test (3 runs per wording) was not made — three fix rounds on that wording already ran — it may drift.
- Ruling: Task 1, 3 (round 3), 4 (round 2), 5 (round 1), 6 and the branch fix round 2 were re-reviewed by the controller from short diffs; the whole-branch review (4 lenses, Security and Reliability merged) ran after Tasks 1-6 — none.
- Ruling: Task 4's records name a reading as the control for setup-project and shape; no fresh-agent run of either caller was made — no subagent could answer as owner — the callers are untested in a run.

### Parked or left over

- No scenario yet for: headless Set up with no answers, the over-limit line, the Audit line, Write with no voice file, an existing or noted guide, a commit on a non-default branch, setup-project and shape calling voice. Phase 2's scenario can add the over-limit and existing-guide cases.
- Route misses: "Update the copy on the pricing page", "Write the copy for the welcome email" are silent; "Make the error messages friendlier" goes to debugging. Code talk with "reword" ("rewording the commit message") routes to voice.
- Minors: a few rules are said in both SKILL.md and interview.md (Which file, Write only what was answered, "arrives in phase 2" in four places); setup-project doesn't compare its own Copy lives in / Voice check findings with voice's; the no-voice-file notice prints even on an over-limit Write; no default-branch fallback when neither config nor `origin/HEAD` names one; the scenario's `Bash(git:*)` allowlist is broad; the scenario README lists headings but not table shapes.
- For the owner: uninstall the PostHog writing-user-facing-copy plugin once this ships (Decision 2).

### For the next phase

- Phase 2 replaces every "arrives in phase 2 of the voice program" line: SKILL.md's Audit line, its over-limit line, Set up's existing-copy note, and interview.md's matching line.
- Voice's report block is what callers parse: `Voice:`, Job (`Set up`, `Write`, `Set up, then Write`), Voice file (`<path> (written|updated|read)`, `none (default rules)`, `none (not written yet)`), Changed, Rules followed, Not committed, For the owner.
- `bash tests/scenarios/voice/run.sh <fresh dir outside the checkout>` takes about 5-10 minutes; it refuses a non-empty dir or one inside the checkout. Read streams with `tests/scenarios/prototype/extract.py --text`. The practice app has 14 strings in `strings.json` across two screens (sign-up and notes) and 3 inline in `app.js`: phase 2's 25-string, two-screen case needs more strings.
- In nested runs, WebSearch is offered but refused, so Set up takes the fallback path.

## Phase 2: Audit, the copy deck and the voice check

- Date: 2026-12-09
- Pull request: pending
- Status: DONE

### Shipped

- **Audit** (voice step 4): lists the copy in scope by screen (from `Copy lives in`, or by search when scattered), compares each string with the voice file, and fixes up to 20 strings on one screen in place, keys unchanged. Over that, or after a change to the voice file's rules, it changes no copy, writes a copy deck and calls shape with it. The report step is now step 5, with `Copy deck:` and `Check built: <command> (<script>, <baseline>)` lines.
- `skills/voice/references/copy-deck.md`: the deck's shape (path `<specs>/<date>-copy-<scope>.md`, never overwritten; the fixed How to read paragraph; To confirm; one section per screen under its current heading; Field, Current, Proposed for changed fields only; a `Draft:` link when the session can make an editable doc).
- `skills/voice/references/voice-check.md`: the voice check Set up and Audit offer when copy lives in one place: mechanical rules only, written into a check in the project's own language, the `voice-check-baseline.txt` baseline that may only shrink, three fixed messages, and the `Voice check` and `Static (voice)` config lines.
- shape takes a copy deck from voice: its To confirm items join the frontier, answers go into the Proposed cells, the owner approves the deck last, the brief names it on `Copy deck:` and points at it for the wording; with no one to answer shape leaves it `draft` and hands back its questions. An approved deck is approved wording for Write. setup-project and shape commit the check files voice built.
- `tests/scenarios/voice/` audit scenario (`build-audit.sh`, `voice.md`, prompts 3 and 4, `run-audit.sh`). Version 0.16.0.
- Scenario on the final text: run 3 (25 breaking strings, two screens) wrote a 25-row deck under "Join today!" and "Your Entries" and called shape, `strings.json` unchanged; run 4 (5 on one screen) fixed the 5 strings in place with keys unchanged, wrote no deck, built a check; the check sequence (new banned word fails, fixed problem still in the baseline fails, shrunk baseline passes) printed `check sequence: pass`.

### Rulings

- Plan Rulings 1–11 (docs/plans/2026-12-09-voice-phase-2-audit.md) stand.
- Ruling: review Nice 3 (rule ids with a space) and 6 ("Simply Save note" may break sentence case too) are raised to Should — either can fail the check sequence for a reason that isn't the skill's — none
- Ruling: the check offer's question and the no-one-to-answer rule live in voice-check.md; Task 3's SKILL.md links them instead of copying — one copy can't drift — a session that skips the reference misses the offer; the scenario checks it
- Ruling: an audience's Never word goes in the check only for strings whose file or key marks that audience; otherwise it stays a review rule — a banned word for one audience is fine for another, and the baseline can't grow — a Never word in shared copy is caught only by review
- Ruling: a deck's screen section is named as people see the screen today (its current heading) — the owner finds it in the product as it is — a renamed screen reads under its old name until the brief ships
- Ruling: Task 3 review's two Nice findings (Set up's done-when, CHANGELOG offer condition) ride in the fix round — one-line fixes in files the round already touches — none
- Ruling: the progress log's phase 1 entry keeps "prints that it arrives in phase 2" — it records what phase 1 shipped — none
- Ruling: a deck the owner turns down stays `draft` and its open points stay on shape's frontier — step 2's normal flow — none
- Ruling: with a copy deck, the brief points at the deck for the words people read instead of copying them — one copy of the wording, the deck is the spec (Decision 8) — a builder reads two files
- Ruling: an owner's To confirm answer, or a "no" to the deck with what to change, is written into the deck's Proposed cells by shape before asking approval again — the deck is the spec and must match the owner's decisions — none
- Ruling: a shape run voice called with a deck skips the no-voice-file Set up call; a deck drafted from the default rules says so on its Voice file line, and "run Set up, then Audit again" is a To confirm question — avoids a deck checked against rules written after it — the owner may approve a deck on the default rules
- Ruling: Task 4's pressure run is verify's re-run of run-audit.sh, whose run 3 calls shape with no one to answer — a fresh nested run of shape alone needs a scripted owner and a deck — none
- Ruling: a yes to "run Set up, then Audit again" makes shape stop with no brief and tell the owner to run them — voice's Audit would call shape again — one more turn for the owner
- Ruling: Task 5 (version strings and one README sentence, 3 lines) was reviewed by the controller from its diff — mechanical — the whole-branch review reads it again
- Ruling: before copying a Draft link's text back, shape compares it with the deck file and asks which wins when they differ (plan said copy back) — the owner may have edited the file, which the deck's own How to read invites — one more question
- Ruling: voice alone on a non-default branch commits a draft deck — the branch isn't the default, so nothing ships; shape's commit later carries `approved` — a draft deck sits in the specs folder on that branch
- Ruling: with no `Copy lives in` line, the check is offered only after the owner adds the line voice proposes — voice reads the config, which it never edits — one more run to get the offer
- Ruling: an approved copy deck is approved wording for Write: Proposed cells as written at any size, `keep` cells unchanged — closes the Write → Audit → shape loop — none
- Ruling: an existing deck file is never overwritten: Audit writes the next free name (`-2`, `-3`) and names the older deck under For the owner — the owner's edits and approval survive a rerun — two decks for one scope until the owner deletes one
- Ruling: voice commits only on the branch it started on; when a nested shape left it on another branch, voice commits nothing and names its files — no commits land on the brief branch — the owner commits those files
- Ruling: shape called by voice ends after its pull request and doesn't call plan — voice still has steps to finish — the owner starts planning
- Ruling: `Check built:` names the command and the check's files, `<command> (<script>, <baseline>)`; setup-project and shape commit those files with the voice file — a check built for a caller was left untracked — none
- Ruling: a voice check is committed only with the strings file it was baselined against; when that file isn't committed by this run, neither is the check — the committed baseline would not match the committed copy — none
- Ruling: an Audit after a change to the voice file's rules always writes a deck, at any count — Decision 7 — a small rule change gets a brief
- Ruling: a deck written because the voice file's rules changed prints its own fixed line, not the over-limit line — the over-limit line would be false at a small count — none
- Ruling: the report's `Not committed:` label widens to `<files this run edited that step 1 noted, and the check files that wait for them, or none>`; a check whose strings file isn't committed goes on it whether that file was noted or the session's own — callers read only the block — none
- Ruling: Task 2 and 4 fix rounds, Task 3's first fix round, Task 5 and the branch fix wave's round 2 were re-reviewed by the controller from short diffs; the whole-branch review ran 4 lenses (Security and Reliability merged) and the controller validated its 21 findings, keeping 12 — none.
- Ruling: the Skill tool didn't list `writing-skills` in this session's subagents; each implementer read its SKILL.md, rules.md and testing.md and followed them, and said so in its record — a skill change's fresh-agent pressure run is the audit scenario, not a run per reference — copy-deck.md and voice-check.md are tested only through the scenario.

### Parked or left over

- Parked: `run-audit.sh`'s nested session isn't confined to the scratch dir (`Bash(bash:*)`, node, python3, git with the real HOME). A nested run needs the real HOME for auth.
- No scenario yet for: Set up's check offer and its "update its rules" line, Audit on scattered copy, Audit after a voice file rule change, a Claude Docs `Draft:` link, an owner who approves, edits or turns down a deck in shape, an existing deck at the path, commits on a non-default branch, setup-project or shape committing a check.
- Minors: run-audit.sh runs the `Check built:` text with `bash -c`, a failed grep can empty the baseline, its parser splits `<file> <key>` on the first space, it creates the scratch dir before the inside-checkout guard, and it exits 0 when the check sequence fails (`check.txt` is the signal); voice-check.md doesn't say how to flatten a multi-line failing text, or what the check does with a missing baseline or blank lines; "may only shrink" is enforced by the text alone; the voice check offer is split across SKILL.md and voice-check.md; Set up's and Audit's done-whens are long; the CHANGELOG 0.16.0 entry is long; the project template shows no `Static (voice)` row; run 4 once built the check before its fixes (its baseline still came from the fixed copy).

### For the next phase

- The program's phases are done; the retro is next. voice's SKILL.md is 17,958 bytes of the 20,000 cap: a later change moves detail into references.
- Voice's report block: `Voice:`, Job (`Set up`, `Write`, `Set up, then Write`, `Audit`), Voice file, Changed, Rules followed, Copy deck, Check built (`<command> (<script>, <baseline>)`), Not committed (noted files and the check files that wait for them), For the owner.
- `bash tests/scenarios/voice/run-audit.sh <fresh dir outside the checkout>` takes about 10 minutes; read `check.txt` and the streams with `tests/scenarios/prototype/extract.py --text`. In nested runs the `writing-skills` skill isn't listed, and shape, called headless, stops with its questions.

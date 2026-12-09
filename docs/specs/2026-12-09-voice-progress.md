# dev-skills: the voice skill: progress

Brief: docs/specs/2026-12-09-voice-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase 1: Set up and Write

- Date: 2026-12-09
- Pull request: pending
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

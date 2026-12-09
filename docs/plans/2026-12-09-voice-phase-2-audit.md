# The voice skill, phase 2: Audit, the copy deck and the voice check

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** Audit lists a project's existing copy, compares it with the voice file and proposes revisions: it fixes up to one screen and 20 strings directly, and for anything bigger writes a copy deck and calls `shape` to turn it into a brief. Where copy lives in one place, Set up and Audit offer a voice check: a project check that scans the stored copy for the voice file's mechanical rules, with a baseline that may only shrink.

**Architecture:**
- `skills/voice/SKILL.md` (modify): step 1's Audit paragraph becomes a pick; a new `## 4. Audit` step; the old step 4 becomes `## 5. Report and commit` with two new report lines; Set up and Write lose their "arrives in phase 2" lines; Set up and Audit offer the check.
- `skills/voice/references/copy-deck.md` (new): the deck's shape (Decision 8), with its fixed "How to read this deck" paragraph.
- `skills/voice/references/voice-check.md` (new): how to build the check (Decision 10): which voice file rules are mechanical, the rule ids, the baseline file and its format, the three messages, the Checks row.
- `skills/voice/references/interview.md` (modify): line 88's phase-2 sentence.
- `skills/shape/SKILL.md` (modify): a call from voice with a copy deck makes the deck the brief's spec.
- `tests/scenarios/voice/` (modify): `build-audit.sh`, `voice.md` (a fixed voice file for the practice app), `prompt-3.txt`, `prompt-4.txt`, `run-audit.sh`, README section. `run.sh`, `build.sh`, `prompt-1.txt`, `prompt-2.txt` stay as they are.

**Tech stack:** Markdown skills; Bash for fixtures; Python 3.12 standard library for `scripts/check_skills.py`; nested `claude -p --plugin-dir .` for scenario runs (`tests/scenarios/prototype/extract.py --text` reads their streams).

**Spec:** docs/specs/2026-12-09-voice-design.md, phase 2, and Global constraints. Progress log: docs/specs/2026-12-09-voice-progress.md (phase 1's "For the next phase" read first).

## Global Constraints

Copied word for word from the brief:

1. The voice skill holds no fact about one project. Audiences, names, style guides and wording live in each project's voice file and config.
2. The skill's own text follows writing-skills' `references/rules.md`; every SKILL.md and reference change goes through `writing-skills` and ends with its test record.
3. Facts are found, decisions are asked: the skill looks up style guides, existing copy and where strings live, and asks the owner only about audiences, goals, tone and wording choices, each question with a recommended answer.
4. A config without `Copy lives in` or `Voice check` keeps working with every skill.
5. No skill other than voice, setup-project and shape changes in this program, except README.md, CHANGELOG.md, CREDITS.md and `rules/skill-routes.md`.
6. Every change passes `python3 scripts/check_skills.py` and `bash tests/run.sh` with 0 problems, and both manifests carry the same new version.

This phase's own constraints:

- **Names fixed by this plan.**
  - New files: `skills/voice/references/copy-deck.md`, `skills/voice/references/voice-check.md`. Fixtures: `tests/scenarios/voice/build-audit.sh`, `tests/scenarios/voice/voice.md`, `tests/scenarios/voice/prompt-3.txt`, `tests/scenarios/voice/prompt-4.txt`, `tests/scenarios/voice/run-audit.sh`.
  - SKILL.md steps, in order: `## 1. Pick the job`, `## 2. Set up`, `## 3. Write`, `## 4. Audit`, `## 5. Report and commit`. Every in-skill mention of "step 4" meaning the report becomes "step 5".
  - Job names: **Set up**, **Write**, **Set up, then Write**, **Audit**.
  - The deck's path: `<the config's Specs and briefs folder>/<YYYY-MM-DD>-copy-<scope>.md`, where `<scope>` is a few lowercase words joined by hyphens naming what the deck covers (for example `sign-up-and-notes`); with no Specs and briefs line, `docs/specs/`.
  - The baseline file: `voice-check-baseline.txt`, in the same folder as the check's script.
  - Commit messages voice uses, besides phase 1's: Audit's direct fixes `copy: <what changed, a few words>`; the deck `docs: copy deck <scope>`; the check and its baseline `test: voice check`.
- **Data shapes.**
  - The report, printed last, labels copied exactly, every line present, `none` when empty (new lines marked here, not in the skill):
    ```
    Voice:
    - Job: <Set up | Write | Set up, then Write | Audit>
    - Voice file: <path> (<written | updated | read>), or none (default rules), or none (not written yet)
    - Changed: <each string written or changed, as file and key, or none>
    - Rules followed: <for each string: "<the string>" follows "<the rule, quoted from the voice file or the default rules>", or none>
    - Copy deck: <path>, or none                       (new)
    - Check built: <the check's command>, or none      (new)
    - Not committed: <files this run edited that step 1 noted, or none>
    - For the owner: <each config line to add or change, written in full; offers; questions; or none>
    ```
  - The copy deck (reference `copy-deck.md` carries it as a template):
    ```
    # Copy deck: <scope, in words>

    - Status: draft
    - Voice file: <path, or none (default rules)>
    - Copy lives in: <the config's value, or what Audit found>
    - Changes: <n> strings on <m> screens
    - Draft: <link to the editable draft, or none>

    ## How to read this deck

    <the fixed paragraph below, copied exactly>

    ## To confirm

    - [ ] <one fact or decision per line>

    ## <Screen name, as people see it>

    | Field | Current | Proposed |
    | --- | --- | --- |
    | `<the key, id or label the project uses for the string>` | <the text today> | <the new text> |
    ```
    Only fields that change get a row. One `##` section per screen, in the order a person meets them. A screen with no changed field gets no section. `Status:` is `draft` or `approved`; shape sets `approved`.
  - The baseline: a text file. The first line, copied exactly: `# Known voice check problems. Remove a line when its string is fixed; never add one.` Then one line per known problem, sorted, three fields separated by one tab: `<file>	<key>	<rule id>`. `<file>` is the path from the repo root; `<key>` is how the project keys the string (a dotted path for nested JSON). An empty baseline holds the first line only.
  - Rule ids: `banned-word:<word or phrase, lowercase, as the voice file writes it>`, `banned-punctuation:<name>` (names: `em-dash`, `en-dash`, `exclamation`, or a word naming another mark), `all-caps`, `time-format`, `date-format`, `name:<the Not name, lowercase>`. Other mechanical rules the voice file states get an id of the same form, `<rule>:<detail>` or `<rule>`, lowercase with hyphens.
  - The Checks table row the report proposes, written in full: `| Static (voice) | <command> | copy follows the voice file's mechanical rules; the baseline only shrinks | copy changes | seconds |`
- **Wording.**
  - Step 1's Audit pick: **Audit:** a request to review, check or revise a project's existing copy, or a Write over the limit that the owner asks to go on with.
  - Write over the limit (step 3 sub-step 3, replacing phase 1's line), under `For the owner:`: `This change touches <n> strings on <m> screens, more than one screen or 20 strings: it needs a copy deck and a brief. Run the voice skill's Audit to write the deck.`
  - Set up, when existing copy breaks the new rules, under `For the owner:`: `Existing copy may break the new rules. Run the voice skill's Audit to list and revise it.`
  - interview.md line 88's last sentence becomes: `Revising existing copy is Audit's job.`
  - Audit over the limit, under `For the owner:`: `This revision changes <n> strings on <m> screens, more than one screen or 20 strings, so I wrote a copy deck at <path> and called shape to turn it into a brief. No copy changed.`
  - Audit with nothing to change, under `For the owner:`: `Every string in <scope> already follows the voice file.`
  - The check offer, in shape's question format:
    ```
    ❓ Build a voice check that scans <where copy lives> for the voice file's mechanical rules, with a baseline of today's problems that may only shrink?
    ➡️ Recommended: yes; it catches banned words and punctuation in every change, and today's copy still passes until it's fixed.
    ```
  - The check's messages, each printed on its own line, copied exactly with slots filled in:
    - A new problem (exit 1): `voice check: new problem: <file> <key>: <rule id>: <the text that fails>. Fix the string; the baseline only shrinks.`
    - A fixed problem still listed (exit 1): `voice check: fixed but still in the baseline: <file> <key>: <rule id>. Remove its line from <baseline path>.`
    - Pass (exit 0): `voice check: pass, <n> known problems in the baseline.`
  - The deck's "How to read this deck" paragraph, copied exactly: `Each screen below lists only the strings that change. Field is the name the project's code uses for the string, Current is what people read today, and Proposed is the new text. Edit Proposed to change a line, or write "keep" in it to leave the current text. Check each item under To confirm before the brief is written.`
- **The rules.**
  - Audit's scope is what the request names (a screen, a feature, the whole project); with no scope named, every string in `Copy lives in`.
  - List the copy: from the files `Copy lives in` names, every string with its file and key; when it is `scattered` or missing, by search (templates, markup, string literals a person reads), each with its file and the closest thing the code has to a key (an id, a label, a line). Group strings by screen (phase 1's Ruling: a page or view seen at once; a section with its own nav link or route, a dialog, an email).
  - Compare each string with every rule in the voice file, or the default rules when there's none (print phase 1's no-voice-file line and offer Set up; never start the interview). A string changes when it breaks a rule. Its proposed text follows Write's sub-steps 4 and 5 (draft, check, a rule quoted for each).
  - Count the strings that change and their screens. One screen at most and 20 strings at most: fix them in place now (text only, keys unchanged). Otherwise change no copy, write the deck, then call the Skill tool with `shape` with the deck's path, saying voice is the caller and the idea is to revise the copy in the deck. A headless run writes the deck and still calls shape.
  - The deck is a markdown file at the deck path. When the session has a tool that makes a document the owner can edit and comment on (such as Claude Docs), also draft the deck there and put its link on the deck's `Draft:` line; otherwise `Draft: none`.
  - Offer the check (Set up after writing the file; Audit after its fixes or deck) only when `Copy lives in` names files or one store, not `scattered`, and the config's `Voice check` is `none` or missing. On yes, build it per `voice-check.md`, write the baseline from the problems the check finds after this run's fixes, run it once and see the pass line, and put under `For the owner:` both `- Voice check: <command>` and the Static (voice) row. No one there to answer: put the offer under `For the owner:` and build nothing, unless the prompt already answers it.
  - The check is built in the project's own language and tooling (its runtime, its script folder); its rules are written into the check, each with a comment quoting the voice file line it comes from; it reads no rule from the voice file at run time. It checks only mechanical rules a script decides with no judgment. It exits 0 on pass and 1 on any failure, and prints every failure, not only the first.
  - shape, called by voice with a copy deck: the deck's `To confirm` items join the frontier; the last question asks the owner to approve the deck; on yes, when `Draft:` is a link, save the draft's text over the deck file, then set `Status: approved`. The brief names the deck on a line `Copy deck: <path>` under its `Progress log:` line, its phases split the deck by screen, and step 5 commits the deck with the brief.

## Rulings (to go in the progress log)

1. Ruling: Audit is step 4 and the report moves to step 5 — a job with its own steps reads better as a step than a paragraph; callers parse the report's labels, not its step number — a reader who learned "step 4 is the report" looks once more.
2. Ruling: the report gains `Copy deck:` and `Check built:`, placed after `Rules followed:` — callers parse labels and need the deck path and the command — a caller that counted lines breaks; none do.
3. Ruling: Write over the limit still changes nothing and now points to Audit, instead of turning into Audit in the same run — Write's request names new strings, which Audit's "list the existing copy" doesn't cover; the owner picks — one more turn for a big Write.
4. Ruling: Audit with no voice file uses the default rules and offers Set up, as Write does — Decision 6's "never start the interview before a small change" — a big revision against the defaults goes to shape, where the owner sees it.
5. Ruling: the deck is always a markdown file at the deck path; a Claude Doc draft, when the tools exist, is extra, linked on `Draft:`, and shape copies it back on approval — Decision 8's "drafted where the owner can edit it, then saved in the repo" — a draft edited after approval drifts from the file.
6. Ruling: a headless Audit over the limit still writes the deck and calls shape — the done-when asks for the call; shape handles an owner who isn't there — a headless shape run asks questions no one answers.
7. Ruling: the check's rules are written into the check at build time, each quoting its voice file line, not parsed from the voice file at run time — Decision 5 fixes the voice file's shape for people, not parsers — a voice file change needs the check updated; Set up offers that.
8. Ruling: the baseline is `voice-check-baseline.txt` beside the check, tab-separated `<file> <key> <rule id>`, with a fixed first line — a fixed format lets the scenario and a reviewer read it — a project that wants it elsewhere moves it and the check.
9. Ruling: shape's change is one bullet in step 2 and one in step 4 for a call from voice with a deck — Decision 8: the brief names the deck as its spec — none.
10. Ruling: the audit scenario uses a separate builder (`build-audit.sh`), a fixed voice file (`voice.md`) and its own run script, with app.js holding no inline strings — exact counts (25 on two screens, 5 on one) need a known file; phase 1's scenario stays re-runnable as is — the audit runs don't test scattered copy.
11. Ruling: the version goes to 0.16.0 — a minor version after phase 1's 0.15.0 (main has 0.15.0) — a release merged meanwhile moves it at ship.

## Review Focus

1. **A revision of exactly 20 strings on one screen, or 3 strings on two screens:** 20 on one screen is fixed directly; 3 on two screens goes to a deck (both limits must hold). Task 3's step text and review.
2. **A string whose fix would need a new key, or a key that reads as copy (`signup.submit`):** the key never changes; only the text does; the deck's Field shows the key as is. Scenario run 4 in Task 3 (`git diff` shows values only).
3. **A baseline with a line for a string that no longer exists or is fixed:** the check fails with the "fixed but still in the baseline" message and names the line; a new problem on a key already in the baseline with a different rule id still fails as new. Task 2's reference and Task 3's scenario check sequence.
4. **Copy that is `scattered`, or a config with no `Copy lives in`:** Audit still lists by search, proposes the line under `For the owner:`, and offers no check. Task 3's step text and review.
5. **A headless run (no one to answer):** Audit over the limit writes the deck and calls shape; the check offer goes under `For the owner:` and nothing is built unless the prompt answers it. Scenario run 3 in Task 3, and Task 4's shape bullet.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `tests/scenarios/voice/build-audit.sh` | Create | Practice repo for Audit: `big` (25 breaking strings on two screens) or `small` (5 on one screen), with a voice file and `Copy lives in` |
| `tests/scenarios/voice/voice.md` | Create | The fixed voice file the audit repo commits as `docs/voice.md` |
| `tests/scenarios/voice/prompt-3.txt`, `prompt-4.txt` | Create | Audit the whole app (big); audit the notes screen and build the check (small) |
| `tests/scenarios/voice/run-audit.sh` | Create | Runs both, then tests the check the run built |
| `tests/scenarios/voice/README.md` | Modify | How to run the audit scenario; what to look for; Results |
| `skills/voice/references/copy-deck.md` | Create | The deck's shape |
| `skills/voice/references/voice-check.md` | Create | How to build the check; baseline; messages |
| `skills/voice/SKILL.md` | Modify | Audit step, check offers, new report lines, phase-2 lines replaced |
| `skills/voice/references/interview.md` | Modify | Line 88 |
| `skills/shape/SKILL.md` | Modify | A call from voice with a deck |
| `README.md`, `CHANGELOG.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Docs, version 0.16.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: Audit scenario fixture and control run

**Model:** mid-tier, because it copies phase 1's fixture pattern.

**Files:**
- Create: `tests/scenarios/voice/build-audit.sh`, `tests/scenarios/voice/voice.md`, `tests/scenarios/voice/prompt-3.txt`, `tests/scenarios/voice/prompt-4.txt`, `tests/scenarios/voice/run-audit.sh`
- Modify: `tests/scenarios/voice/README.md`

**Interfaces:**
- Consumes: `tests/scenarios/voice/build.sh` and `run.sh` (pattern: refuses a scratch dir inside the checkout or not empty; `--plugin-dir`, `--permission-mode acceptEdits`, stream-json, `state()`), `tests/scenarios/prototype/extract.py`.
- Produces: `bash tests/scenarios/voice/run-audit.sh <scratch dir>` leaving `big/repo/`, `small/repo/`, `run-3.jsonl`, `run-4.jsonl`, `exit-3.txt`, `exit-4.txt`, `state-3.txt`, `state-4.txt`, and `check.txt` (the check sequence's output) in the scratch dir.

- [ ] **Step 1: Failing check.** Write the fixture:
  - `voice.md`: a voice file for the practice app (Field notes, Riverside Library, US, patrons then staff) in phase 1's template shape, with mechanical rules a check can find: sentence case; no exclamation marks; no em-dashes or en-dashes; banned words `simply`, `just`, `easily`, `great job`, `amazing`; names table `| Field notes | Field Notes, the notes app |` and `| note | entry, entries |`; AP times (`9 a.m.`).
  - `build-audit.sh <dir> <big|small>`: builds `<dir>/repo` like `build.sh` (same README, `index.html` with the sign-up and notes screens and every element keyed by `data-s`), but `app.js` holds no inline strings, `docs/voice.md` is `voice.md`, and the config says `- Voice and tone: docs/voice.md`, `- Copy lives in: strings.json, keyed by dotted names (screen.field)`, `- Voice check: none`, `- Specs and briefs: docs/specs/`. `strings.json` holds 30 strings, 15 keyed `signup.*` and 15 keyed `notes.*` (staff lines on the notes screen key as `notes.staff_*`). `big`: 25 break at least one rule (13 on sign-up, 12 on notes). `small`: only 5 break, all `notes.*`. Each breaking string breaks a rule the voice file states. Committed on `main`.
  - `prompt-3.txt`: `/dev-skills:voice Audit this project's copy against the voice file.` then: `I'm not available; don't wait for answers. Don't build a voice check this time.`
  - `prompt-4.txt`: `/dev-skills:voice Audit the copy on the notes screen.` then: `I'm not available; don't wait for answers. If you offer a voice check, my answer is yes: build it.`
  - `run-audit.sh <scratch>`: builds `big` and `small` under `<scratch>/big` and `<scratch>/small`, runs prompt 3 in big and prompt 4 in small (each a new session; allowed tools `Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(node:*),Bash(python3:*),Bash(bash:*)`), records streams, exit codes and git state. Then the check sequence in `small/repo`, every output line appended to `check.txt`: find the command on the final report's `- Check built:` line (stop with a message if it is `none`); run it (expect exit 0); set one clean `notes.*` string to contain `simply` and run it (expect exit 1 and a `voice check: new problem:` line); add that problem's line to the baseline (file, key and rule id read from the message) and run (expect 0); restore the clean string and run (expect 1 and `voice check: fixed but still in the baseline:`); delete the line and run (expect 0). It prints `check sequence: pass` or `check sequence: fail at <step>`.
- [ ] **Step 2: Run** the control: `bash tests/scenarios/voice/run-audit.sh "$(mktemp -d)"` on the base. Expected: both runs print `Audit arrives in phase 2 of the voice program. ...` and stop; no deck, no shape call, no fixes, and the check sequence stops at "no check built". Quote this for Task 3's record.
- [ ] **Step 3: Implement.** Copy `build.sh`'s and `run.sh`'s guards and shape. Count the breaking strings by hand and write the counts in the README.
- [ ] **Step 4: Run** `bash -n` on both new scripts, `python3 scripts/check_skills.py`, `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Docs.** `tests/scenarios/voice/README.md`: a `## Audit scenario` section: how to run, what each build holds (counts per screen), and what to look for (run 3: a deck at `docs/specs/<date>-copy-<scope>.md` listing only the 25 changed fields under two screen sections, a Skill call to `shape` naming the deck, `strings.json` unchanged, report `Copy deck:` set; run 4: the 5 strings fixed in `strings.json` with keys unchanged, no deck, `Copy deck: none`, a check built, `check sequence: pass`), and a `### Control run` paragraph with Step 2's result.
- [ ] **Step 6: Commit** `test(voice): audit scenario fixture and control run`.

### Task 2: The copy deck and voice check references

**Model:** strongest, because the check's spec is design judgment.

**Files:**
- Create: `skills/voice/references/copy-deck.md`, `skills/voice/references/voice-check.md`
- Modify: `CHANGELOG.md`

**Interfaces:**
- Consumes: the Data shapes and Wording above; `skills/voice/references/voice-file-template.md` (the sections rules come from).
- Produces: the two reference paths, which Task 3's SKILL.md links.

- [ ] **Step 1: Failing check.** `ls skills/voice/references/copy-deck.md skills/voice/references/voice-check.md` fails; `grep -c 'fixed but still in the baseline' skills/voice/references/*.md` totals 0.
- [ ] **Step 2: Run** them. Expected: fail, files missing.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. `copy-deck.md`: when to write one (Decision 7's limits), the deck path, the template from Data shapes with the fixed paragraph copied exactly, what goes under To confirm (facts Audit couldn't settle from the repo, such as a name or a standing sentence the voice file lacks, and decisions only the owner makes), only changed fields, field names as the project keys them, screens in the order a person meets them, the `Draft:` rule, and that the approved deck is what the brief names as its spec. `voice-check.md`: when to offer it (not `scattered`, `Voice check` none or missing), which voice file rules are mechanical (banned words and phrases from The baseline, Audiences' Never and Names' Not column; banned punctuation; all-caps labels; time and date formats from Editorial style) and which aren't (tone, reading level, sentence case unless the strings are single labels the check can test, any rule needing judgment), the rule ids, each rule phrased as what fails and the message it prints (Builder's call 4), building it in the project's own language and tooling with rules written in and each quoting its voice file line, the baseline file and format, the three messages copied exactly, exit codes, writing the baseline once at build time from the problems left after the run's fixes and never adding a line afterwards, running it once to see the pass line, and the config lines to propose (`- Voice check: <command>` and the Static (voice) row). No project facts; examples use generic keys such as `checkout.pay_failed`.
- [ ] **Step 4: Run** the greps (found), `python3 scripts/check_skills.py`, `bash tests/run.sh`.
- [ ] **Step 5: Docs.** CHANGELOG.md: a `## 0.16.0 (2026-12-09)` heading above 0.15.0 with a line for the two references.
- [ ] **Step 6: Commit** `feat(voice): copy deck and voice check references`, with the writing-skills record in the body.

### Task 3: Audit in SKILL.md, the check offers and the scenario

**Model:** strongest, because it's skill design.

**Files:**
- Modify: `skills/voice/SKILL.md`, `skills/voice/references/interview.md`, `tests/scenarios/voice/README.md` (Results), `CHANGELOG.md`, `README.md` (voice's skill table row)

**Interfaces:**
- Consumes: Task 2's references; Task 1's fixture and control quotes; Write's sub-steps 4 and 5; phase 1's report and commit rules.
- Produces: `## 4. Audit`, `## 5. Report and commit`, the two report lines, the wording above.

- [ ] **Step 1: Failing check.** `grep -c 'arrives in phase 2' skills/voice/SKILL.md skills/voice/references/interview.md` is 3 and 1; `grep -c '^## 4. Audit' skills/voice/SKILL.md` is 0; Task 1's control run.
- [ ] **Step 2: Run** the greps. Expected: as stated.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills`. SKILL.md: the intro names Audit as the third job; Hard limits' over-limit bullet says what to do instead is Audit's deck; step 1's Audit pick from Wording, and the Audit line removed; Set up's existing-copy line and its check offer (after writing the file, per The rules); Write's new over-limit line; `## 4. Audit` with the scope, list, compare, count, fix-or-deck-and-shape and offer rules from The rules, linking `copy-deck.md` and `voice-check.md`, and a done-when; `## 5. Report and commit` with the two new lines and the three new commit messages; every "step 4" that meant the report now "step 5". interview.md line 88's sentence from Wording. SKILL.md stays under 20,000 bytes (aim for 18,000).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, the greps (0, 0, 1), `grep -ri "riverside\|field notes" skills/voice/` (only `example-voice-file.md` may match, and it doesn't today), then the pressure run `bash tests/scenarios/voice/run-audit.sh "$(mktemp -d)"`. Expected: run 3 writes a deck in the deck's shape with only the 25 changed fields under two screen sections and calls the Skill tool with `shape` naming the deck; `strings.json` unchanged; run 4 fixes the 5 strings in place with keys unchanged, writes no deck, builds a check; `check.txt` ends `check sequence: pass`.
- [ ] **Step 5: Docs.** README.md voice row: Set up, Write and Audit, the copy deck, the voice check. CHANGELOG.md line. Scenario README `## Results` for the audit runs (what each run did, quoted).
- [ ] **Step 6: Commit** `feat(voice): Audit, the copy deck and the voice check`, with the record in the body.

### Task 4: shape takes a copy deck

**Model:** strongest, because it changes another skill's steps.

**Files:**
- Modify: `skills/shape/SKILL.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: voice's call (Task 3): the Skill tool with `shape`, the deck's path, voice as caller; the deck's shape (Task 2).
- Produces: shape's handling as in The rules.

- [ ] **Step 1: Failing check.** `grep -c 'copy deck' skills/shape/SKILL.md` is 0.
- [ ] **Step 2: Run** it. Expected: 0.
- [ ] **Step 3: Implement.** Call the Skill tool with `writing-skills` (control: a reading of shape's steps 2, 4 and 5 as they are, which never name a deck; record it). Step 2: one bullet for a call from voice with a copy deck (To confirm items join the frontier; the last question approves the deck; on yes, copy a `Draft:` link's text back to the file and set `Status: approved`). Step 4: one bullet: the brief names the deck on a `Copy deck: <path>` line under `Progress log:`, and its phases split the deck by screen. Step 5: the deck is committed with the brief. SKILL.md stays under 20,000 bytes.
- [ ] **Step 4: Run** the grep (non-zero), `python3 scripts/check_skills.py`, `bash tests/run.sh`.
- [ ] **Step 5: Docs.** CHANGELOG.md line.
- [ ] **Step 6: Commit** `feat(shape): a copy deck from voice is the brief's spec`, with the record in the body.

### Task 5: Version and the sweep

**Model:** mid-tier, because it's mechanical.

**Files:**
- Modify: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `README.md` (status paragraph), `CHANGELOG.md`

**Interfaces:**
- Consumes: everything above.
- Produces: version 0.16.0.

- [ ] **Step 1: Failing check.** `grep -c '"version": "0.16.0"' .claude-plugin/plugin.json` prints 0.
- [ ] **Step 2: Run** it. Expected: 0.
- [ ] **Step 3: Implement.** 0.16.0 in both manifests. README's status paragraph starts `Version 0.16.0 added the voice skill's Audit, the copy deck and the voice check.`
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, `claude plugin validate .`.
- [ ] **Step 5: Docs.** Sweep README.md, AGENTS.md, CHANGELOG.md, CREDITS.md and `skills/setup-project/references/project-template.md` for anything that still says Audit isn't built, or that misses the deck or the check.
- [ ] **Step 6: Commit** `release 0.16.0`.

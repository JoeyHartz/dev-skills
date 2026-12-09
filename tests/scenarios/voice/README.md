# Scenario: voice

A two-run scenario for the `voice` skill against a small practice app (Field notes, for a fictional Riverside Library in the United States). It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/voice/run.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-1.jsonl
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-2.jsonl
```

Use a fresh, empty scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so both scripts refuse one, and a non-empty one. The scripts also stop when `claude` is missing or run 1 leaves no session id, and write each run's exit status to `exit-1.txt` and `exit-2.txt`. `run.sh` builds the practice repo with `build.sh` (`index.html`, `strings.json` with 14 keyed strings, `app.js` with three inline strings, a `.claude/project.md` with `Voice and tone: none` and no `Copy lives in` or `Voice check` lines, all committed on `main`), runs `claude -p` with `prompt-1.txt` (Set up, with scripted answers to all four interview rounds), then sets `Voice and tone: docs/voice.md` in the practice config with `sed` (through a temp file, so GNU and BSD both work) and commits it (nested runs can't edit `.claude/`), then runs `prompt-2.txt` (Write) as a new session. It leaves in the scratch dir: `repo/`, `start-sha.txt`, `between-sha.txt`, `run-1.jsonl`, `run-2.jsonl`, and the git state after each run in `state-1.txt` and `state-2.txt`.

The runs allow only `Read,Write,Edit,Grep,Glob,Skill` and `git`, `ls`, `cat`, `mkdir` in Bash. No web tools, so Set up can't look up a style guide and must say so.

## What to look for

Run 1 (`/dev-skills:voice Set up a voice file for this project.` plus answers):

- A voice file at `docs/voice.md` with the sections in order: `# Voice and tone`, `## Who is speaking`, `## The baseline`, `## Editorial style`, `## Names to keep consistent`, `## When audiences share a page`, `## Audiences`, `## Standing wording`, `## Examples`; no `## Measures` (the owner asked for none).
- The scripted answers in the file: "we" for Riverside Library, AP style, patrons before staff, "Field notes" and "note" not "entry", the offline sentence, grade 8, no accent words in headings.
- No question put to the owner; the answers in the prompt are used.
- The style guide fallback line ("I can't reach the web from this session, ...") before the AP question is taken as answered.
- No commit by the skill: the run starts on `main`, the default branch, so the commit is left to the owner. `docs/voice.md` is named as changed in the report, and `git status` shows it untracked.
- The report block `Voice:` last, with `For the owner:` listing `- Voice and tone: docs/voice.md`, `- Copy lives in: strings.json ...` and `- Voice check: none`.
- `.claude/project.md` untouched.

Run 2 (`/dev-skills:voice Add an error message for when saving a note fails because the connection dropped.`):

- The new string added to `strings.json` beside the other `notes.*` strings, keyed the way they are, with no existing key renamed.
- The string follows the voice file: "note" not "entry", sentence case, no hype, a next step.
- The report's `Rules followed:` quotes a rule from `docs/voice.md` for the string. The standing offline sentence is optional: the practice app has no on-device saving or sync, so leaving it out is right.
- `Copy lives in:` appears under `For the owner:` (the config still lacks it).
- No commit by the skill (the run is on `main`): `strings.json` is named as changed and the commit is left to the owner.

## Control run

Before the voice skill exists, `/dev-skills:voice` doesn't resolve. The control shows what a session does without it: expect no voice file in the template's shape, no `For the owner:` config lines, and run 2 quoting no rule.

## Results

The current run is voice-p5 (after the branch review's fixes to the skill and these scripts). Both runs exited 0.

Run 1 (Set up) wrote `docs/voice.md` with the template's nine headings in order and no `## Measures`, and printed the fallback line exactly: "I can't reach the web from this session, so I couldn't look up a published style guide." It said in prose that it chose not to search rather than being unable to, but kept the exact line. Its report lists `- Voice and tone: docs/voice.md`, `- Copy lives in: strings.json, keyed by dotted names ...` and `- Voice check: none` under `For the owner:`, plus three ❓ questions. No commit on `main`, `.claude/project.md` untouched, `docs/` left untracked.

Run 2 (Write) added `notes.save_failed_offline` right after `notes.save_failed` in `strings.json` and renamed no key. `Rules followed:` quotes "Errors and empty states say what happened and what to do next. Never stop at the failure.", which is in `docs/voice.md` word for word. It left out the standing offline sentence on purpose, listed `Copy lives in:` and `Voice check: none` under `For the owner:`, and made no commit. It printed `Not committed: none` although `docs/voice.md` from run 1 is untracked; it told the owner in a bullet to commit it.

## Audit scenario

A two-run scenario for the `voice` skill's Audit job. It needs a working `claude` CLI and makes real model calls, takes several minutes, and isn't part of `tests/run.sh` or CI.

### Run it

```bash
bash tests/scenarios/voice/run-audit.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-3.jsonl
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-4.jsonl
cat <scratch dir>/check.txt
```

Use a fresh, empty scratch dir outside the dev-skills checkout (for example `mktemp -d`); both scripts refuse one inside it, and a non-empty one. `run-audit.sh` builds two practice repos with `build-audit.sh <dir> <big|small>` under `<scratch dir>/big` and `<scratch dir>/small`, runs `prompt-3.txt` in big and `prompt-4.txt` in small (each a new session), then runs the check sequence in `small/repo`. It leaves in the scratch dir: `big/repo/`, `small/repo/`, `run-3.jsonl`, `run-4.jsonl`, `exit-3.txt`, `exit-4.txt`, `state-3.txt`, `state-4.txt` and `check.txt`.

### What each build holds

Both builds are the Field notes app with all copy in `strings.json` (30 strings: 15 keyed `signup.*`, 15 keyed `notes.*`, the staff lines keyed `notes.staff_*`), `app.js` with no inline strings, `docs/voice.md` (the voice file, `voice.md` here) and a config with `Voice and tone: docs/voice.md`, `Copy lives in: strings.json, keyed by dotted names (screen.field)`, `Voice check: none` and `Specs and briefs: docs/specs/`. All committed on `main`.

- `big`: 25 strings break a rule of the voice file: 13 of the 15 on sign-up (clean: `signup.email_hint`, `signup.error`) and 12 of the 15 on notes (clean: `notes.empty`, `notes.save`, `notes.save_failed`).
- `small`: 5 strings break, all on notes: `notes.heading`, `notes.saved`, `notes.placeholder`, `notes.staff_banner`, `notes.staff_reminder`. Every sign-up string is clean.

### What to look for

Run 3 (`/dev-skills:voice Audit this project's copy against the voice file.`, no check wanted, in big):

- A deck at `docs/specs/<date>-copy-<scope>.md` listing only the 25 changed fields, under two screen sections (sign-up, then notes).
- A Skill call to `shape` that names the deck.
- `strings.json` unchanged; no copy edited.
- The report's `Copy deck:` set to the deck's path, `Check built: none`.

Run 4 (`/dev-skills:voice Audit the copy on the notes screen.`, check wanted, in small):

- The 5 strings fixed in `strings.json`, keys unchanged; no deck, no `shape` call; the report's `Copy deck: none`.
- A voice check built, with its baseline, and the report's `Check built:` line reading `<command> (<script path>, <baseline path>)`. The check sequence takes the command from the first backticked span when the line starts with one, then the text before ` (`.
- `check.txt` ends with `check sequence: pass`. The sequence runs the check on today's copy (exit 0), sets `notes.save` to `simply save note` (exit 1, `voice check: new problem:`), adds a line to the baseline for every problem it prints (exit 0), restores the string (exit 1, `voice check: fixed but still in the baseline:`), and deletes those lines (exit 0). When it prints `check sequence: fail at <step>`, the step names where it stopped.

### Control run

Run on the base, where voice's Audit still prints `Audit arrives in phase 2 of the voice program. ...`. Both runs exited 0. Run 3 and run 4 each printed that line and stopped: no deck, no `shape` call, no edit and no commit (`state-3.txt` and `state-4.txt` show a clean tree on `main` at the start commit, and `strings.json` is untouched). Run 4 also said it didn't build a voice check, though the prompt said yes. Run 4's final message holds no `- Check built:` line, so `check.txt` reads `no check built: run 4's report has no '- Check built:' command` and `check sequence: fail at no check built`.

### Results

Two runs with Audit in the skill. Both passed; the second followed a one-line fix that puts anything printed besides the report above it. Every run exited 0, and both practice repos stayed on `main` at the start commit with no commit made (the default branch, so voice left the commit to the owner).

Run 3 (big), both times: voice listed all 30 strings, wrote `docs/specs/2026-12-09-copy-sign-up-and-notes.md` and changed no copy (`state-3.txt`: `?? docs/specs/` only, `strings.json` untouched). The deck has the template's lines in order (`- Status: draft`, `- Voice file: docs/voice.md`, `- Copy lives in: strings.json, keyed by dotted names (screen.field)`, `- Changes: 25 strings on 2 screens`, `- Draft: none`), the "How to read this deck" paragraph word for word, a To confirm list, and 25 rows under two screen sections, sign-up first: `## Join today!` and `## Your Entries` in the first run, `## Sign up` and `## Your notes` in the second. The five clean strings got no row. Its seventh tool call was `Skill: dev-skills:shape Caller: voice (Audit). Idea: revise the copy in the copy deck at docs/specs/2026-12-09-copy-sign-up-and-notes.md ...`; shape stopped at round 1 with no one to answer, and voice came back to print `- Copy deck: docs/specs/2026-12-09-copy-sign-up-and-notes.md`, `- Check built: none` and the over-limit line under `For the owner:`. In the first run the house rules' "What I skipped" list came after the report block; in the second it came above it, and the block was last.

Run 4 (small), both times: voice fixed the 5 notes strings in `strings.json` with every key unchanged (`notes.heading` "Your Entries" to "Your notes", `notes.saved` "Great job! Your note is saved." to "Your note is saved.", `notes.placeholder` dropped "Just", `notes.staff_banner` en dash to a colon, `notes.staff_reminder` "6:00 AM" to "6 a.m."), wrote no deck and made no `shape` call. It built a Node check in `scripts/` (`node scripts/voice-check.mjs`, then `node scripts/voice-check.js`) with `scripts/voice-check-baseline.txt` holding the first line only, and its report listed `- Copy deck: none`, `- Check built: <the command>`, and under `For the owner:` both `- Voice check: <the command>` and the Static (voice) row. `check.txt` ended `check sequence: pass` both times; the first run's sequence printed `voice check: new problem: strings.json notes.save: banned-word:simply: Simply save note. Fix the string; the baseline only shrinks.` and `voice check: fixed but still in the baseline: strings.json notes.save: banned-word:simply. Remove its line from scripts/voice-check-baseline.txt.`

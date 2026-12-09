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

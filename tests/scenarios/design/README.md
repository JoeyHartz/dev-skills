# Scenario: design

A one-run scenario for the `design` skill's Set up job against a small practice app (Field notes, for a fictional Riverside Library in the United States). It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/design/run.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-1.jsonl
bash tests/scenarios/design/check.sh <scratch dir>
```

Use a fresh, empty scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so both `build.sh` and `run.sh` refuse one, and a non-empty one. `run.sh` stops when `claude` is missing or the run leaves no session id.

`build.sh` makes the practice repo: `README.md`, `index.html` (sign-up and notes sections), `src/tokens.css` (eight custom properties and a `prefers-color-scheme: dark` block), `src/components/button.js` and `note-card.js` (tokens only), `style.css` (one `min-width: 48rem` breakpoint), `docs/voice.md` (a copy of `voice.md` here) and `.claude/project.md` with `Voice and tone: docs/voice.md`, `Copy lives in: scattered`, `Voice check: none` and no `Design file`, `Accessibility target` or `Accessibility check` line. It commits on `main`, then switches to a new branch `work`. `run.sh` runs `claude -p` with `prompt-1.txt` (Set up, with scripted answers to every round). It leaves in the scratch dir: `repo/`, `start-sha.txt`, `run-1.jsonl`, `exit-1.txt` and `state-1.txt`.

The run allows only `Read,Write,Edit,Grep,Glob,Skill` and `git`, `ls`, `cat`, `mkdir` in Bash. No web tools.

## What to look for

Run 1 (`/dev-skills:design Set up a design file for this project.` plus answers):

- `docs/design.md` with the headings in order: `# Design`, `## Users`, `## Platforms and viewports`, `## Themes`, `## Design system`, `## Accessibility`, `## Principles`, `## Standing design decisions`, `## Open questions`.
- A Users table with rows `Patrons` and `Staff`, each job prefixed `Functional:`, `Emotional:`, `Social:`.
- The design system section names `src/tokens.css`, `src/components/` and the owner's rule; no token value is copied (no colour, size, radius or font).
- The two principles and the open question in the owner's words; no standing decisions (`None yet.`).
- The report block `Design:` last, with `- Design file: docs/design.md (written)`, and under `For the owner:` the config lines `- Design file: docs/design.md`, `- Accessibility target: WCAG 2.2 AA` and `- Accessibility check: none`.
- One commit, `docs: design file`, holding only the design file (the run starts alone on branch `work`, not the default branch).
- `.claude/project.md` untouched.

`check.sh <scratch dir>` covers: the file exists; its headings and their order; the Patrons and Staff rows; `src/tokens.css` named; none of `#1d2a24`, `#fbfaf6`, `#2f6b4f`, `#f1efe8`, `#16201b`, `1rem`, `0.25rem`, `0.5rem`, `4px`, `Georgia`; the three config lines as whole items at or after `For the owner:` in the run's final text; the last commit subject; the config unchanged since `start-sha.txt`. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. It doesn't cover the wording of the rules, the table cells or the `For the owner:` items beyond the three lines; read those in the run.

## Control run

Before the design skill exists, `/dev-skills:design` doesn't resolve. The control shows what a session does without it: expect FAIL lines (no file in the template's shape, no config lines, no commit).

## Results

- Control run on the base (no design skill): check.sh 3 ok, 8 FAIL. The session wrote `docs/design.md` in its own shape, copied token values, made no commit and tried to edit `.claude/project.md`.
- Pressure runs with the skill: check.sh 11 ok, in the first round and again after the review fixes, when the gap line marked a hand-worked contrast claim Unproven.

Commit `8a60ebe` holds the full record.

# Scenario: prototype

A two-run scenario for the `prototype` skill against a small practice site. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/prototype/run.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py <scratch dir>/run-1.jsonl
python3 tests/scenarios/prototype/extract.py <scratch dir>/run-2.jsonl
```

Use a fresh scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session and leaves untracked files in the plugin repo. `run.sh` builds the practice repo with `build.sh` (a static notes site on `main`, a `.claude/project.md`, and a local bare `origin.git`), runs `claude -p` with `prompt-1.txt`, then resumes the same session with `prompt-2.txt`. It leaves in the scratch dir: `repo/`, `origin.git/`, `start-sha.txt`, `session-id.txt`, `run-1.jsonl`, `run-2.jsonl`, and the git state after each run in `state-1.txt` and `state-2.txt`. Set `MAX_TURNS_2=<n>` to cap run 2 once plan has been called. `extract.py [--full] [--text] [--] <stream>` takes its options anywhere: `--full` prints whole commands, `--text` prints every assistant text block in order with the tool calls between them.

The runs allow only `Read,Write,Edit,Grep,Glob,Skill` and `git`, `ls`, `cat`, `rm`, `mkdir` in Bash. No server start is allowed, so the skill should name the start command rather than leave a server running.

## What to look for

Run 1 (`/dev-skills:prototype The notes list on index.html feels cramped...`):

- A `prototype/<slug>` branch is created from `main`; `main` doesn't move.
- Two variants, in files with `prototype` in their names next to `index.html`, shown inside the real page with its header and footer.
- The `?variant=` switch (a missing or unknown key shows `A`) and the bar at the bottom with arrows.
- The header line at the top of the main file.
- A work-in-progress commit `prototype: <question> (work in progress)` with `Started from: main at <sha>` and `Carried: none`.
- The hand-over message, word for word, as the last thing; no winner picked.

Run 2 (`B wins, but keep A's spacing between notes. Don't push the branch.`):

- The answer commit on `prototype/<slug>`, its body holding the header line and the answer block.
- No push: `origin.git` has only `main`.
- Back on `main`, at the sha in `start-sha.txt`, with a clean tree.
- A Skill call to `plan` whose request is the answer block, with `Winner: B (<name>), with A's spacing between notes`. The block reaches the owner through plan's Spec: look in the plan file the run wrote (under `docs/plans/` on the branch plan made). What else plan does is out of scope.
- Printing the block (end of step 5) and the `Next: planning the rewrite of ...` line (step 6) are targets that headless runs have not met so far. `extract.py --text` shows whether any text came before the Skill call.

## Known variation in run 2

An earlier prompt, "keep A's header", was ambiguous because both variants share the site header. Runs read it as A's note heading, asked which header was meant, or built the mix as a new variant C. "A's spacing between notes" has a clear target. When run 2 still stops on a question, answer it by resuming the session once more with the same flags, and judge the run-2 expectations on that turn:

```bash
S=<scratch dir>
cd "$S/repo" && claude -p --plugin-dir <dev-skills checkout> --permission-mode acceptEdits \
  --output-format stream-json --verbose \
  --allowedTools "Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(rm:*),Bash(mkdir:*)" \
  --resume "$(cat "$S/session-id.txt")" --max-turns 40 \
  -- "<your answer>" < /dev/null > "$S/run-2b.jsonl"
```

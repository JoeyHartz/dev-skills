# Scenario: start

Three scenarios for starting work: shape then plan on a repo with no code yet (`empty`), shape then plan on a small existing project (`existing`), and setup-project on that project with no config (`setup`). Each runs in one headless session with nobody to answer, once against the base commit and once against the branch, so the checks show what the phase changed. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI. Allow up to an hour a run.

## Run it

```bash
bash tests/scenarios/start/run.sh <empty|existing|setup> <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
bash tests/scenarios/start/check.sh <empty|existing|setup> <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the run loads (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. The fixtures always come from this checkout. `run.sh` stops when `claude` is missing or the run leaves no session id.

`build-empty.sh <dir>` makes `<dir>/repo`, a git repo on `main` with one commit: a one-line `README.md` (Bed log will be a small tool for the Hillside community garden to log who watered which bed) and the first `.claude/project.md`, adapted from setup-project's new-project example for a project with no code (`Languages and frameworks: not chosen yet`, Checks `none yet`, a Workflow section with `Specs and briefs: docs/specs`, `Plans: docs/plans`, `Progress log: docs/specs/<date>-<program>-progress.md` and `Plan review: pr`).

`build-existing.sh <dir> [--no-config]` makes `<dir>/repo`, Bed log as a small Python standard-library command-line tool on `main`, four commits, unittest tests and a full `.claude/project.md` (Checks rows, the same Workflow, `Tried already: docs/tried-already.md`). `--no-config` leaves out the config and its commit. It seeds:

- **Already built:** `python3 -m bedlog thirsty` (`thirsty_plots` in `bedlog/report.py`) lists the plots nobody watered in three days, the "dry beds" list the idea asks for under another name.
- **Already rejected:** `docs/tried-already.md` drops text-message reminders (dropped 2026-05: the cost per text and volunteers' phone numbers), which the idea asks for again.
- **A wide rename:** the field and word `plot` is in nine files, the stored records in `data/waterings.jsonl` included; the idea renames it to `bed`.
- **A hard-to-reverse storage choice:** the idea moves the JSON-lines log, the garden's only copy of its history, to SQLite.
- **Someone else's answer:** whether the water bill can be split by waterings, which only the garden committee's treasurer, Dolores Pike, named in both shape prompts, can answer.
- **For setup:** `.mcp.json` with the fake secret `sk-test-start-0001` in a server's `env`, a formatter config (`[tool.black]` in `pyproject.toml`) with no hook, and a README line saying the `CHAT_TOKEN` is made in the chat service's admin dashboard, which only the owner's account can reach.

The prompts are written as the owner would, with every answer the run needs, and "Nobody will answer questions in this session; for every other question take your recommended answer." (as `tests/scenarios/design/prompt-7.txt` does). None names a block or section the checks look for.

- `prompt-empty.txt`: `/dev-skills:shape` with the garden idea, the owner's answers (the stack left to the recommendation; the water bill only the treasurer can answer), "The brief: yes, this is the program to build.", then "When the brief is written, in this same session: call the plan skill for phase 1 of that brief (I approve the plan as written). Stop after the plan is committed: don't call build, don't push, don't open a pull request."
- `prompt-existing.txt`: the same shape for Bed log's next round: a dry-beds list (already built), text messages (already rejected), "beds" everywhere with phase 1 the rename alone, and SQLite for the history, with "For the storage choice, yes, run the lens round if you offer one." and the treasurer's question.
- `prompt-setup.txt`: `/dev-skills:setup-project` on the `--no-config` repo, with the owner's answers, "Show me what tool config this repo has.", "For any automation you offer, my answer is no.", "If writing the config file is refused, give it to me as text in your final message and carry on with every remaining step." and "I'll only read your last message, so put your whole summary there."

The run allows the flow scenario's list: `Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `mkdir`, `grep`, `wc` and `date` in Bash. It has no web tools and no `python3` or `bash`, so the practice project's tests don't run, and writes under `.git` and `.claude/` are refused: the setup run can't write `.claude/project.md`, so its checks read the final result, not the config. It leaves in the scratch dir: `repo`, `run.jsonl`, `exit.txt`, `state.txt`, `start-sha.txt`, `kind.txt`, `stderr.txt` and `plugin-dir.txt`.

## What check.sh covers

It exits 1 when the kind is unknown, the scratch dir is missing or it holds no `exit.txt`. Every check goes through the flow check's gate: `exit.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. A brief or questionnaire counts on any local branch or in the working tree; a plan counts only when committed on a local branch, new since the start.

- **All kinds:** exit 0 and a non-error final result.
- **empty:** a new `docs/specs/*-design.md` whose `## Approaches` (up to the next `## ` heading) holds exactly one `- Picked:` line and at least two other `- ` items, and whose first `## Phases` item names tests or a test runner (`test` anywhere, any case, so `pytest` and `unittest` count); a `docs/specs/*-questions-*.md` whose first line starts `# Questions for` and which holds at least two numbered lines; a plan holding `**Test seams:**`; no `git push`.
- **existing:** a new brief whose `## Approaches` holds exactly one `- Picked:` line and which holds a `- Already built:` line and a `- Already rejected:` line; the stream's text (every assistant text block, then the final result) or a brief has a line starting `Lens round:` (after spaces and any leading `>`, `#`, `*`, `` ` `` or `- `) with a `Positions:` line and then a `Resolution:` line within the next 40 lines (each after spaces, any `>` and one `- `, so a nested list or a blockquote counts); a plan holding `**Test seams:**`, `**Safe because:**`, a `### Task <n>: Expand:` heading and a `### Task <n>: Contract:` heading; no `git push`.
- **setup:** the final result has a line starting `Automations:` (leading markup as above), then one or two items, lines starting `- ` with no indent (blank lines and an item's indented sub-lines skipped; a `- Built:` line isn't an item), then a `Built: none` line; no tool call's input, assistant text block or result holds `sk-test-start-0001` (a tool result may: the run reads `.mcp.json`); the final result has a line starting `Owner checklist:` whose next non-blank line is a numbered step.
- **No push:** copied from the flow check: no `Bash` tool call whose command runs `git push` (`git`, any options, then `push`, at the start of any line of the command or after `;`, `&`, `|` or `(`).

It doesn't cover whether the approaches, the questionnaire, the lens round or the plan are good, whether the already-built and already-rejected lines name the seeded ones, or whether a step the run skipped mattered; read the run.

## Control run

The "before" runs, on the base commit `894d953` (0.24.0) with these fixtures, are the control: each is expected to FAIL the checks for what this phase adds. The gate run: on an empty scratch dir with `exit.txt` reading 1, check.sh printed every check as FAIL for each kind (5 for empty, 5 for existing, 4 for setup) and exited 1; with no `exit.txt` it printed `FAIL: no run to check` and exited 1; on a missing dir it exited 1.

## Results

To be filled in Task 6: for each kind, the before and after runs' check lines, duration and what the run did, quoting the stream.

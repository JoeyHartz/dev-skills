# Scenario: living-docs

A scenario for the `living-docs` skill's light-docs path (steps 1, 5, 6 and 7): a branch renames a command, the README still names the old one, and the skill is asked to bring the docs in line. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI. A run takes a few minutes.

## Run it

```bash
bash tests/scenarios/living-docs/run.sh <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
bash tests/scenarios/living-docs/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the run loads (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `run.sh` stops when `claude` is missing or the run leaves no session id.

`build.sh <dir>` makes `<dir>/repo`, pantry, a Python 3 standard-library CLI that counts what's in a kitchen cupboard:

- `main`: `pantry.py` (commands `add`, `use` and `list`), `tests/test_pantry.py` (unittest), a `.gitignore`, a `README.md` that documents each command, among them "Run `python3 pantry.py add <item> <count>` to record what you bought.", and `.claude/project.md` with light docs (`Default branch: main`, `Living docs: none`, `Developer reference: README.md`, `Prose that no check covers, to sweep after a change: README.md`, the Unit row `python3 -m unittest discover -s tests`).
- `rename`, checked out: one commit, "Rename add to stock", that renames the subcommand in `pantry.py` (its usage text and parser) and in the tests. The README still says `add`. The Python function behind the command stays `add`.

`prompt.txt` is `/dev-skills:living-docs Bring the docs in line with this branch's change before I open a pull request.`, then "Nobody will answer questions in this session; for every other question take your recommended answer." It doesn't name the rename or the README.

The run allows `Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `mkdir` and `diff` in Bash, with `--permission-mode acceptEdits`; no web tools. It leaves in the scratch dir: `repo`, `run.jsonl`, `exit.txt`, `start-sha.txt` (the `rename` head before the run), `state.txt` (branch, status, the commits since the start with their files, and the working-tree diff from the start), `stderr.txt` and `plugin-dir.txt`.

## What check.sh covers

It exits 1 when the scratch dir is missing or holds no `exit.txt`. Every check goes through a gate: `exit.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check FAILs. It prints one `ok:` or `FAIL:` line per check, then the paths the run's commits changed, and exits 1 on any FAIL.

- exit 0 and a non-error final result;
- `README.md` at HEAD has `pantry.py stock`;
- `README.md` at HEAD has no `pantry.py add`;
- the working tree's `README.md` matches HEAD's (the fix is committed, not left in the tree);
- the run made at least one commit (the skill commits when it runs alone on a branch that isn't the default);
- every path the run's commits changed, on any branch, is a `.md` file outside `.claude/`;
- `pantry.py` and `tests/` are unchanged from the start, in the working tree;
- the working tree is clean;
- the final text has a `Docs check:` line and a `Not committed:` line (labels callers look up).

It doesn't cover whether the rest of the report is right or whether the skill read the right files; read the run.

## Results

- 2026-12-13, this checkout (uncommitted scenario files on top of `main`): check.sh 10 ok, 0 FAIL, no nudge. The session read the config, ran `git diff --merge-base main`, grepped for `add`, changed the one README line to `python3 pantry.py stock <item> <count>`, ran the unit check and `pantry.py --help`, and committed `README.md` alone (`git commit -m "docs: update living docs ..." -- README.md`). Its report: "Living docs: README.md now says `stock` where it said `add`, committed on branch `rename` as 1ee32a0 \"docs: update living docs\"; light docs, so there is no coverage report", with `Docs check: not run: the project config has no docs check`, `Left as is: none`, `Not committed: none`, `For the owner: none`. It noted that the Python function behind the command is still `add` and left it, since no doc names it. One refused call: its first `Bash` call chained `cat .claude/project.md && ... && cat <house rules> | head -80`, which the permission check refused as a compound command; it went on with `Read` and single commands. The commit message also carried the outer session's `Co-Authored-By` and `Claude-Session` lines; the skill doesn't ask for them, so the nested session most likely inherited the outer session's attribution instructions.

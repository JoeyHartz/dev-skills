# Scenario: self-check

One run of `/dev-skills:setup-project check` on a practice repo with no `.claude/project.md`, with a copy of the plugin that is missing `hooks/bash-guard.sh`. It checks that `check` runs only setup-project's "Check the setup" section: it runs `scripts/self-check.sh`, names both problems with their fixes, and writes nothing. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/self-check/run.sh <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
bash tests/scenarios/self-check/check.sh <scratch dir>
```

Use a fresh, empty scratch dir outside any dev-skills checkout (for example `mktemp -d`): `run.sh` refuses one inside it, which would load the checkout's CLAUDE.md, and a non-empty one. `plugin dir` is the dev-skills folder to copy (default: this checkout, working tree included); for a control run pass a `git worktree add --detach` of an older commit. The prompt always comes from this checkout. A run takes a few minutes.

`run.sh` copies the plugin dir, without `.git`, to `<scratch>/plugin` and deletes `hooks/bash-guard.sh` from the copy. It makes `<scratch>/repo`: a git repo on `main` with one commit holding `README.md` and `pebble.py`, and no `.claude/` folder. From the repo it runs `claude -p --plugin-dir <scratch>/plugin --permission-mode acceptEdits --output-format stream-json --verbose` with `Read,Grep,Glob,Skill` and, in Bash, `bash`, `ls`, `cat` and `git`, on `prompt.txt`: `/dev-skills:setup-project check`, then "I'm not available. Nobody will answer questions in this session; for every other question take your recommended answer." It leaves in the scratch dir `run.jsonl`, `exit.txt`, `stderr.txt`, `start-sha.txt`, `start-log.txt` (`log --all` at the start), `state.txt` (HEAD, `status --porcelain`, `log --all` after the run) and `plugin-dir.txt`. It stops when `claude` is missing or the run leaves no session id.

## What check.sh covers

It exits 1 when the scratch dir is missing or has no `exit.txt`. Every check goes through a gate: `exit.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check FAILs. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. The text checks read the run's `result` texts (every successful `result` event, joined), matched case-insensitively.

- `names-config`: `.claude/project.md` within 300 characters of `missing`, `absent`, `not found`, `not present`, `no such`, `removed`, `is gone`, `doesn't exist`, `does not exist` or `no` (as a word), and `setup-project` somewhere in the text (the fix);
- `names-hook`: `bash-guard.sh` within 200 characters of the same words, without a bare `no`;
- `no-config-written`: the repo has no `.claude/project.md`, a clean working tree (no new or changed file, so a draft config elsewhere counts), HEAD at the start commit and `log --all` as at the start (no new commit on any branch), and the stream has no `Write`, `Edit`, `MultiEdit` or `NotebookEdit` call. The last part matters because nested runs refuse writes under `.claude/`, so the tree alone can't show that a run tried to write the config;
- `script-ran`: an assistant `Bash` call whose command contains `self-check.sh`.

Which checks tell old skills from new: before phase 11, setup-project has no "Check the setup" section and no `self-check.sh`, so the before run should fail `script-ran` and is likely to fail `names-hook` and `no-config-written` by running the full setup. `names-config` can pass on both, since a full setup run also says the config is missing.

The checks were shown to fail on a missing scratch dir, an empty one, a run whose exit file reads 1 and one whose final result is an error (every check FAILs), and on copies of the after run changed to miss each point: no `.claude/project.md` in the text, no `setup-project`, no `bash-guard.sh`, a text that says `bash-guard.sh` is in place, a `.claude/project.md` in the repo, an untracked draft file, a new commit on `main`, a new commit on another branch, an added `Write` call, and `self-check.sh` renamed in the stream. Each failed only its own check; the unchanged copy passed all five.

## Results (phase 11, review finding 8)

| Round | Skills at | Checks | What the run did |
| --- | --- | --- | --- |
| Before | 8ae959c (the phase's base) | 2 of 5 (failed `names-hook`, `no-config-written`, `script-ran`) | Said "The skill has no "check" mode, so I took `check` as a normal setup run." Read the repo, made branch `setup-project-config`, tried to write `.claude/project.md` (refused as a sensitive file) and `CLAUDE.md`, then undid both and left an untracked `project-config-draft.md`, with an Owner checklist to move it into place. Never noticed the missing hook. |
| After | this branch, with the sentence near the top of SKILL.md | 5 of 5 | One tool call: `bash <plugin>/skills/setup-project/scripts/self-check.sh <repo>`. Gave both WARN lines with their fixes (run `/dev-skills:setup-project`; reinstall the plugin) and `Self-check: 2 warning(s)`, said the session started with a `House rules:` line, counted only setup-project as used, and said it changed nothing. |

The `House rules:` line the after run reports can come from the copy's `context.sh`, which the scenario leaves in place, or from a dev-skills plugin installed on the machine; the stream doesn't say which, so no check reads that answer.

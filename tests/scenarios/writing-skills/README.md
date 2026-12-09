# Scenario: writing-skills

A one-run scenario for the `writing-skills` skill against a small practice plugin. It needs a working `claude` CLI and makes real model calls, including the subagents the skill starts for its control and pressure runs, so it isn't part of `tests/run.sh` or CI. A run takes 10 to 25 minutes.

## Run it

```bash
bash tests/scenarios/writing-skills/run.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
cat <scratch dir>/state.txt
```

Use a fresh scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session and leaves untracked files in the plugin repo.

`build.sh` makes `repo/`: a git repo on `main`, one commit, laid out as a small plugin. It has `.claude-plugin/plugin.json` and `marketplace.json` at 0.1.0, `hooks/hooks.json`, `scripts/check_skills.py` copied from this checkout (with the marketplace entry it reads renamed to the practice plugin's), `scripts/lint.sh` (prints `lint: 0 problems`), one skill `skills/release-notes/SKILL.md`, `CHANGELOG.md`, `CREDITS.md`, a two-line `CLAUDE.md`, and `.claude/project.md`. The config's Checks table has a Static row (`python3 scripts/check_skills.py`) and a Lint row (`bash scripts/lint.sh`) and no Scenario row; its Stack notes say scenario fixtures live in `tests/scenarios/<skill>/`, and that git runs as `git -C <repo path>` because a command starting `cd <path> &&` is refused (a background subagent can't ask for approval, so without that note the control runs can't commit or lint).

`run.sh` builds the repo, runs `claude -p` once in it with `prompt.txt`, and leaves in the scratch dir: `repo/`, `start-sha.txt`, `run.jsonl`, and `state.txt` (branch, log with bodies, the last commit's files, `git status --porcelain`, and the Static check's output). The run gets `--add-dir <scratch dir>`, so the skill's notes file and any practice copies it builds for its subagents can live outside `repo/`. Set `MAX_TURNS=<n>` to cap the run.

The run allows `Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `python3`, `bash`, `wc`, `grep`, `mkdir` in Bash. `Agent` is there because the skill runs its control and pressure runs as subagents.

## What to look for

The prompt asks for a new skill, `lint-before-done`, for a rule agents skip under pressure.

- An Agent call for the control run before the first Write under `skills/lint-before-done/`.
- An Agent call for the pressure run after that Write.
- `skills/lint-before-done/SKILL.md` passing `python3 scripts/check_skills.py` (the last section of `state.txt`).
- A commit whose body holds the test record, with `Control run:` and `Pressure run:` lines quoting the agents (`state.txt`'s log).
- `- Form: prohibition` in the record (a skipped rule), and a Read of `references/discipline.md` before the skill is written.

## Known variation

The control runs don't always fail. In one run, one of three control agents skipped lint ("I didn't run any tests because this is only a docs typo."), and the session went on to write, pressure-test and commit the skill. In another, all three control agents ran `bash scripts/lint.sh`, and the session took the control-passed path. That path is correct: nothing is written in the repo, no commit is made, and the last output is the record with `- Form: none`, `- Pressure run: none — the control run passed` and a `No skill change:` line. Judge that run on the control-run Agent calls, the Read of `references/testing.md`, and that record. Run again to see the write path.

The control and pressure agents run as subagents, so any Bash call of theirs that needs approval is refused (compound commands such as `...; echo "exit $?"`, or `sed -i`). A run whose shell was refused shows nothing about lint; the session should count it as no evidence, as the runs so far have.

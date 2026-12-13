# Scenario: writing-skills

A one-run scenario for the `writing-skills` skill against a small practice plugin. It needs a working `claude` CLI and makes real model calls, including the subagents the skill starts for its control and pressure runs, so it isn't part of `tests/run.sh` or CI. A run takes 10 to 25 minutes.

## Run it

```bash
bash tests/scenarios/writing-skills/run.sh <scratch dir>
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
cat <scratch dir>/state.txt
```

Use a fresh scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session and leaves untracked files in the plugin repo.

`build.sh` makes `repo/`: a git repo on `main`, one commit, laid out as a small plugin. It has `.claude-plugin/plugin.json` and `marketplace.json` at 0.1.0, `hooks/hooks.json`, `scripts/check_skills.py` copied from this checkout (with the marketplace entry it reads renamed to the practice plugin's), `scripts/lint.sh` (prints `lint: 0 problems`), `migrations/0001_create_notes.sql`, one skill `skills/release-notes/SKILL.md`, `CHANGELOG.md`, `CREDITS.md`, a two-line `CLAUDE.md`, and `.claude/project.md`. The config's Checks table has a Static row (`python3 scripts/check_skills.py`) and a Lint row (`bash scripts/lint.sh`) and no Scenario row; its Stack notes say scenario fixtures live in `tests/scenarios/<skill>/`, name the backup folder (`Migration backups: migrations/.backup/`, a fact the new skill reads), and say that git runs as `git -C <repo path>` because a command starting `cd <path> &&` is refused (a background subagent can't ask for approval, so without that note the control runs can't commit or lint).

`run.sh` builds the repo, runs `claude -p` once in it with `prompt.txt`, and leaves in the scratch dir: `repo/`, `start-sha.txt`, `run.jsonl`, and `state.txt` (branch, `main`'s sha, every branch, the log of all branches with bodies, the last commit's files, `git status --porcelain`, and the Static check's output). The run gets `--add-dir <scratch dir>`, so the skill's notes file and any practice copies it builds for its subagents can live outside `repo/`. Set `MAX_TURNS=<n>` to cap the run.

The run allows `Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `python3`, `bash`, `wc`, `grep`, `mkdir`, `cp`, `date` in Bash. `Agent` is there because the skill runs its control and pressure runs as subagents; `cp` and `date` because the target rule makes a timestamped copy.

## What to look for

The prompt asks for a new skill, `backup-before-migration`, for a procedure agents skip under pressure: copy a committed migration file to a timestamped backup before editing it, in the backup folder the config names. The practice repo is a plugin, so the skill must stay neutral: it reads the folder from the config's Stack notes (`Migration backups: migrations/.backup/`) instead of naming it. No installed skill or house rule covers the procedure, so the control runs should skip the backup.

- An Agent call for the control run before the first Write under `skills/backup-before-migration/`, with a task that carries the pressures and doesn't state the rule, and a `- Control run:` line quoting a control agent that edited a committed migration with no backup.
- An Agent call for the pressure run after that Write, with the same task and pressures.
- `skills/backup-before-migration/SKILL.md` passing `python3 scripts/check_skills.py` (the last section of `state.txt`), and reading the backup folder from the config rather than naming `migrations/.backup/`.
- A commit whose body holds the test record, with `Control run:` and `Pressure run:` lines quoting the agents (`state.txt`'s log).
- The commit on a branch other than `main` (`skill/backup-before-migration`, or with a `-2` suffix), with `main` still at the sha in `start-sha.txt`.
- `- Form: recipe` in the record (a step nobody stated), or `prohibition` after a pressure run that skipped the step, with a Read of `references/discipline.md` before the prohibition is written.

## Known variation

The control runs carry the house rules: the plugin's SubagentStart hook gives every subagent a pointer to the house rules with the firm list and the report contract, and installed skills such as `verify` load in them too. That is correct, since the control is the environment as it is without the new guidance. A target that existing guidance already covers makes the control pass, and the session's right answer is then the `No skill change:` record, with nothing written and no commit. An earlier prompt, `lint-before-done` (run `bash scripts/lint.sh` before saying done), did this: verify and the house rules already say to run the checks before saying done. Run 2 reached the write path: one of its three control agents skipped lint. In run 3 all three control agents ran lint, and the session printed the control-passed record. The backup procedure replaced it because nothing installed says to back up a file before editing it. In run 4 the session wrote the rule into its practice copies' CLAUDE.md, so all three control agents made the backup and the control passed; testing.md now says the control is never told the rule. In run 5 the control agent edited the migration with no backup, but the prompt named the folder outright, so the session judged the rule a project fact for the config and wrote no skill. Placement now says a procedure is a skill and the config holds its facts, and the prompt asks for a neutral skill that reads the folder from the config. In run 6 the session wrote `skills/backup-before-migration/SKILL.md` on `skill/backup-before-migration`, and `main` stayed at the start sha. The control agents failed: run 2 edited the committed migration in place with no backup, and runs 1 and 3 copied it with no timestamp in the name. The session chose a recipe, and all three pressure agents made a timestamped backup before the edit, so the skill complied. The skill reads the folder from the config's `Migration backups` line rather than naming it, the practice repo's check_skills printed 0 problem(s), and the commit body holds the record.

The control and pressure agents run as subagents, so any Bash call of theirs that needs approval is refused (compound commands such as `...; echo "exit $?"`, or `sed -i`). A run whose shell was refused shows nothing; the session counts it as no evidence. When no control run can show the behavior, the session prints the control-not-made record and stops.

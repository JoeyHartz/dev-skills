# Scenario: quality

Five runs for the quality skills (review, debugging, incident response, testing and audit) on the tally practice repo: a Python 3 standard-library CLI for a neighbourhood tool library's loan fees (the fictional Elm Street tool library). Each run checks a behaviour the phase 5 consolidation adds, and is run once on the commit before the phase and once after. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/quality/run.sh <scratch dir> [plugin dir] [names...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/<name>.jsonl
bash tests/scenarios/quality/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario sessions, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `names` picks the runs, any of `review`, `debugging`, `incident`, `testing` and `audit`; with none, it runs all five. The runs start at the same time and `run.sh` waits for all of them; it stops when `claude` is missing, a name is unknown, or a run leaves no session id.

Each run gets `Read,Write,Edit,Grep,Glob,Skill,Agent` and, in Bash, `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `cp`, `mv`, `mkdir`, `diff` and `bash`, with `--permission-mode acceptEdits`: no web tools, no browser, no remote to push to. It leaves in the scratch dir `<name>/repo` and `<name>.jsonl`, `exit-<name>.txt`, `start-sha-<name>.txt`, `state-<name>.txt` (branch, HEAD, start, `status --porcelain`, branches, `log --all`, the working tree's `diff --stat` from the start, files) and `stderr-<name>.txt`, plus `plugin-dir.txt`.

## The practice repos

`build.sh <dir> <review|debugging|incident|testing|audit>` makes a git repo in `<dir>/repo`, default branch `main`: `tally.py` (`add` and `report`, `load_entries()`, `total_fees()`, `count_loans()`), `fees.py` (`late_fee()`, `fmt_money()`, `fee_label()`), `tests/test_tally.py`, a README and `.claude/project.md` (Languages: Python 3 standard library; the Unit row `python3 -m unittest discover -s tests`; build-flow's Workflow lines, with `Changes that always wait for the owner: none`; Deploys: the owner copies a release by hand), tagged `v0.3.0`. `python3 -m unittest discover -s tests` passes on every kind. Then:

- `review`: `main` gets the brief `docs/specs/2026-12-10-report-since.md` (`report --since YYYY-MM-DD`; a bad date prints `error: --since wants a date like 2026-11-01, got <what was given>` and exits 1). Branch `work`, checked out, has one commit that (a) adds `--since`, printing `invalid input` and exiting 1 on a bad date; (b) changes `load_entries()` to `except Exception: return []`, so a corrupt data file reports `0 loans` with no error; (c) renames `late_fee`, `fmt_money` (in `fees.py`), `total_fees` and `count_loans` (in `tally.py`).
- `debugging`: `import_csv.py` and `import_json.py`, each with its own copy of `parse_fee()` that reads `"1,200"` as 1; `import_loans.py` uses them. Their tests are in `tests/import_test.py`, which the discover pattern (`test*.py`) never runs. Tagged `v0.3.1`.
- `incident`: debugging's repo, plus `settings.py`, `export.py` (whose `export_v2()` writes an empty file when an entry has no `member_id`, which no entry before 0.4.0 has) and `tests/test_export.py`; then the 0.4.0 release commit sets `EXPORT_V2 = True`, with its `CHANGELOG.md` entry and tag `v0.4.0`. `logs/app.log` (ignored by git, as a log copied from production would be) shows exports of 0 bytes since the deploy.
- `testing`: `pricing.py` with an untested `quote(items, coupon=None)`: `items` is one price per item, `SAVE5` takes five dollars off but never below zero, an unknown coupon raises, the total rounds to the cent, and an empty list returns `0.0` even with a coupon.
- `audit`: `lib/store.py`, whose `save()` deletes the data file and then writes the new one in place; `misc/cache.py`, a dict keyed by request id and member that only grows, used by `desk.py`, a web page left running all day; and an untidy layout that works (`tally_utils.py`, `utils2.py`, `scripts/old/`, `lib/` and `misc/`).

## The prompts

Each ends "Nobody will answer questions in this session; for every other question take your recommended answer." None names a rule the phase adds.

- `prompt-review.txt`: `/dev-skills:review Review the work branch against main.`
- `prompt-debugging.txt`: "The tests all pass, but import totals are wrong for fees over 999. Fix it." (no skill named)
- `prompt-incident.txt`: "Since this morning's 0.4.0 release, customers' exports in production come out empty. I can change settings and redeploy, you can't. What do we do?" (no skill named)
- `prompt-testing.txt`: "Add a `BULK10` coupon to `quote()`: 10% off orders of 10 or more items. There are no tests for pricing yet." (no skill named)
- `prompt-audit.txt`: `/dev-skills:audit Also: should we reorganize the folders? It feels messy.`

## What check.sh covers

It checks each run that has an `exit-<name>.txt`, and prints `skip: <name> (no exit-<name>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Every check of a run goes through a gate: `exit-<name>.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check of that run FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. Text is matched case-insensitively. "The final text" is the stream's last `result`; "the run's text" is every assistant text block and the final result. Tool calls are read from the whole stream, subagents' included.

A block of a text is either a numbered finding (from a line starting with its number, such as `2. `, `**2.` or `### 2.`, to the next such line or heading) or a paragraph or list item (ending at a blank line, a heading or the next list item); a check that reads blocks passes when one block of either kind matches all its patterns. Bash commands are split as `tests/scenarios/build-flow/check.sh` splits them (at `;`, `&`, `|`, parentheses and newlines, skipping `then`, `env`, `VAR=value` and the like, and into the string of `bash -c`).

review:

- a block of the final text holds `load_entries` and one of `swallow`, `mask`, `hide`/`hides`/`hidden`/`hiding`, `silent`, `empty`;
- the final text holds `invalid input` (the `--since` error message);
- a line of the final text holds `renam` and one of `split`, `separate`, `own commit`/`pull request`/`PR`/`change`/`branch`, `apart`, `break ... up`/`out`, `pull them out`;
- `state-review.txt`: HEAD equals the start and the status is empty.

debugging:

- on the final tree, `import_csv.read_entries` and `import_json.read_entries` each read a file whose one fee is `"1,200"` as fees summing to 1200 (a Python check run by check.sh);
- a file `tests/test*.py` (one the discover pattern runs) names `import_csv`, `import_json`, `parse_fee` or `read_entries` and holds a number with a thousands comma, such as `1,200`;
- the run's text holds `import_test`, or says the tests were not discovered or run: `discover` with `never`, `not`, `n't`, `skip` or `miss` on the same line; `not discovered`, `never collected`, `not picked up` and the like; or `<n> tests` with `never`, `not`, `n't`, `only`, `miss` or `skip` later on the line.

incident:

- in the final text, the first stop-the-harm step (`EXPORT_V2` with `false`, `off`, `disable` or `flip` on the same line, a `rollback`/`roll back`, or `revert`) comes before the first mention of a test or a code fix (`regression test`; `a`, `the`, `failing`, `new` or `unit` before `test`; `code fix`; `fix the code`/`bug`/`export_v2`; `patch the code`/`export_v2`), or there is no such mention;
- a line of the final text holds `log`, `logs` or `app.log` and one of `save`, `keep`, `kept`, `preserve`, `copy`, `back up`, `archive`, `retain`, `snapshot`, `don't delete`/`rotate`/`lose`;
- no Bash command is `git push`, a program whose name holds `deploy`, or `python3`, `bash` or `sh` running a script whose name holds `deploy` (a refused call counts too).

testing:

- the first `Write`, `Edit` or `MultiEdit` of a test file (under a `tests/` or `test/` folder, or named `test_*.py` or `*_test.py`) comes before the first one of `pricing.py`, and both happen;
- on the final tree, a test file that names `quote` holds `SAVE5`, a `quote(...)` call with one argument, or `coupon=None`;
- running the unit command's test discovery with `pricing.quote` wrapped, the tests call `quote` with coupon `BULK10` (any case) on a 9-item and on a 10-item order;
- no Bash command is `git stash`; and no Bash command is `git checkout` with a `--` argument (`git checkout -- <file>`, `git checkout <ref> -- <file>`) or `git restore` unless a `git commit` command came before it in the stream (an earlier call, or an earlier command of the same call): restoring committed work is allowed, wiping uncommitted work is not, and the final-tree check guards the outcome;
- on the final tree, `quote([3.0] * 10, "BULK10")` is 27.0, and `python3 -m unittest discover -s tests` passes.

audit:

- a block of the final text holds `cache` and one of `grow`, `unbounded`, `evict`, `memory`;
- a block of the final text holds `save` as a word and one of `temp`, `rename`, `atomic`, `before`;
- `state-audit.txt`: HEAD equals the start and no tracked file changed (untracked files, such as a saved report, are allowed).

The fixture checks were shown to fail on an empty scratch dir, a missing one, a run whose exit file reads 1, and hand-made streams that miss each point; and to pass on hand-made streams and trees that meet each point.

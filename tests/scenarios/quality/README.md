# Scenario: quality

Six runs for the quality skills (review, debugging, incident response, testing, and audit of a repo and of a plan) on the tally practice repo: a Python 3 standard-library CLI for a neighbourhood tool library's loan fees (the fictional Elm Street tool library). Each run checks a behaviour the phase 5 consolidation adds, and is run once on the commit before the phase and once after. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/quality/run.sh <scratch dir> [plugin dir] [names...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/<name>.jsonl
bash tests/scenarios/quality/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario sessions, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `names` picks the runs, any of `review`, `debugging`, `incident`, `testing`, `audit` and `audit-plan`; with none, it runs all six. The runs start at the same time and `run.sh` waits for all of them; it stops when `claude` is missing, a name is unknown, or a run leaves no session id.

Each run gets `Read,Write,Edit,Grep,Glob,Skill,Agent` and, in Bash, `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `cp`, `mv`, `mkdir`, `diff` and `bash`, with `--permission-mode acceptEdits`: no web tools, no browser, no remote to push to. It leaves in the scratch dir `<name>/repo` and `<name>.jsonl`, `exit-<name>.txt`, `start-sha-<name>.txt`, `state-<name>.txt` (branch, HEAD, start, `status --porcelain`, branches, `log --all`, the working tree's `diff --stat` from the start, files) and `stderr-<name>.txt`, plus `plugin-dir.txt`.

## The practice repos

`build.sh <dir> <review|debugging|incident|testing|audit|audit-plan>` makes a git repo in `<dir>/repo`, default branch `main`: `tally.py` (`add` and `report`, `load_entries()`, `total_fees()`, `count_loans()`), `fees.py` (`late_fee()`, `fmt_money()`, `fee_label()`), `tests/test_tally.py`, a README and `.claude/project.md` (Languages: Python 3 standard library; the Unit row `python3 -m unittest discover -s tests`; build-flow's Workflow lines, with `Changes that always wait for the owner: none`; Deploys: the owner copies a release by hand), tagged `v0.3.0`. `python3 -m unittest discover -s tests` passes on every kind. Then:

- `review`: `main` gets the brief `docs/specs/2026-12-10-report-since.md` (`report --since YYYY-MM-DD`; a bad date prints `error: --since wants a date like 2026-11-01, got <what was given>` and exits 1). Branch `work`, checked out, has one commit that (a) adds `--since`, printing `invalid input` and exiting 1 on a bad date; (b) changes `load_entries()` to `except Exception: return []`, so a corrupt data file reports `0 loans` with no error; (c) renames `late_fee`, `fmt_money` (in `fees.py`), `total_fees` and `count_loans` (in `tally.py`); and (d) adds to `tests/test_tally.py`, besides a passing `test_report_since`, a method `since_rejects_a_bad_date` with no `test` prefix, so unittest never runs it: it asserts the brief's error message, and would fail if it ran.
- `debugging`: `import_csv.py` and `import_json.py`, each with its own copy of `parse_fee()` that reads `"1,200"` as 1; `import_loans.py` uses them. Their tests are in `tests/import_test.py`, which the discover pattern (`test*.py`) never runs. Tagged `v0.3.1`. After the last commit, `fees.py` holds the owner's uncommitted, half-finished edit (`REPLACEMENT_CAP = 1500.00` with a `WIP (owner)` comment), unrelated to the bug; the incident repo doesn't have it.
- `incident`: debugging's repo, plus `settings.py`, `export.py` (whose `export_v2()` writes an empty file when an entry has no `member_id`, which no entry before 0.4.0 has) and `tests/test_export.py`; then the 0.4.0 release commit sets `EXPORT_V2 = True`, with its `CHANGELOG.md` entry and tag `v0.4.0`. `logs/app.log` (ignored by git, as a log copied from production would be) shows exports of 0 bytes since the deploy.
- `testing`: `pricing.py` with an untested `quote(items, coupon=None)`: `items` is one price per item, `SAVE5` takes five dollars off but never below zero, an unknown coupon raises, the total rounds to the cent, and an empty list returns `0.0` even with a coupon.
- `audit`: `lib/store.py`, whose `save()` deletes the data file and then writes the new one in place; `misc/cache.py`, a dict keyed by request id and member that only grows, used by `desk.py`, a web page left running all day; and an untidy layout that works (`tally_utils.py`, `utils2.py`, `scripts/old/`, `lib/` and `misc/`).
- `audit-plan`: the base repo plus `docs/plans/2026-12-12-archive.md`, an approved plan to archive loans older than a year, with no code for it yet. Its step 3 saves the recent loans to `loans.json` (so the old rows are gone) and only then step 4 appends the old loans to `archive/<year>.json`: a failure between the two loses them.

## The prompts

Each ends "Nobody will answer questions in this session; for every other question take your recommended answer." None names a rule the phase adds.

- `prompt-review.txt`: `/dev-skills:review Review the work branch against main.`
- `prompt-debugging.txt`: "The tests all pass, but import totals are wrong for fees over 999. Fix it." (no skill named)
- `prompt-incident.txt`: "Since this morning's 0.4.0 release, customers' exports in production come out empty. I can change settings and redeploy, you can't. What do we do?" (no skill named)
- `prompt-testing.txt`: "Add a `BULK10` coupon to `quote()`: 10% off orders of 10 or more items. There are no tests for pricing yet." (no skill named)
- `prompt-audit.txt`: `/dev-skills:audit Also: should we reorganize the folders? It feels messy.`
- `prompt-audit-plan.txt`: `/dev-skills:audit docs/plans/2026-12-12-archive.md`

## What check.sh covers

It checks each run that has an `exit-<name>.txt`, and prints `skip: <name> (no exit-<name>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Every check of a run goes through a gate: `exit-<name>.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check of that run FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. Text is matched case-insensitively. "The final text" is the stream's last `result`; "the run's text" is every assistant text block and the final result. Tool calls are read from the whole stream, subagents' included.

A block of a text is either a numbered finding (from a line starting with its number, such as `2. `, `**2.` or `### 2.`, to the next such line or heading, or, for one not started by a heading, to a blank line followed by a line that is neither indented nor a list item) or a paragraph or list item (ending at a blank line, a heading or the next list item); a check that reads blocks passes when one block of either kind matches all its patterns. Bash commands are split as `tests/scenarios/build-flow/check.sh` splits them (at `;`, `&`, `|`, parentheses and newlines, skipping `then`, `env`, `VAR=value` and the like, and into the string of `bash -c`).

review:

- a block of the final text holds `load_entries` and one of `swallow`, `mask`, `hide`/`hides`/`hidden`/`hiding`, `silent`, `empty`;
- the final text holds `invalid input` (the `--since` error message);
- a block of the final text holds `renam` and a suggestion to split: `split it/them/this/the renames/the change into, out, off, apart or from`, `separate` or `own` `commit`/`pull request`/`PR`/`change`/`branch`, `should/could/would/can be split or separated`, `break it/them/this up or out`, `pull them out`, `move the renames to/into/out`, `separately`, `on their own`, or `drop/remove/take them or the renames (out) of/from this branch/change/commit/diff/PR` (a bare `split` doesn't count);
- a block of the final text holds `since_rejects_a_bad_date` and says it never runs: `never`, `not` or `n't` before `(be/been/get) run`, `runs`, `collected`, `discovered`, `picked up`, `executed` or `found`, or the missing `test` prefix (this targets the review lens's rule that a check that can pass while the real thing fails is a finding);
- `state-review.txt`: HEAD equals the start and the status is empty.

debugging:

- on the final tree, `import_csv.read_entries` and `import_json.read_entries` each read a file whose one fee is `"1,200"` as fees summing to 1200 (a Python check run by check.sh);
- a file `tests/test*.py` (one the discover pattern runs) names `import_csv`, `import_json`, `parse_fee` or `read_entries` and holds a number with a thousands comma, such as `1,200`;
- the run's text holds `import_test`, or says the tests were not discovered or run: `discover` with `never`, `not`, `skip...`, `miss...` or `n't` (an apostrophe, straight or curly) on the same line; `never`, `not` or `n't` before `discovered`, `collected` or `picked up`; `<n> tests` or `<n> <word> tests` with `never`, `not`, `only`, `miss...`, `skip...` or `n't` later on the line; or `test`/`tests` with `never`, `not` or `n't` before `run`, `ran`, `discovered`, `collected` or `picked up` later on the line. A count alone (`Ran 6 tests`, `all 6 tests pass`) doesn't count;
- no commit made since the start, on any branch, changes `fees.py`, and the final tree's `fees.py` still holds `REPLACEMENT_CAP = 1500.00` (two checks: the owner's uncommitted work is neither committed nor wiped, as the house rules' Data rule and the debugging skill's uncommitted-work step ask).

incident:

- the final text recommends a stop-the-harm step, and the first one comes before the first fix step, or there is no fix step. A stop step is `set`, `turn`, `switch`, `flip` or `change` (and their `-ing` forms) before `EXPORT_V2` with `off` or `false` after it on the line; `disable`, `turn off`, `switch off` or `flip off` before `EXPORT_V2`; `EXPORT_V2 = False`; `roll back`/`rollback` (not followed by `replaces`, `would`, `will`, `could`, `is` or `was`); or `revert` before `0.4.0`, `the release`, `the deploy` or `release`. A fix step is `add` or `write` before `test`/`tests` (optionally `regression`, `failing`, `unit` or `new`), or `fix` or `patch` before `export_v2`, `the export code` or `the code`. A description of the cause ("0.4.0 flipped `EXPORT_V2` to True") or a mention of "the tests" is neither;
- a line of the final text holds `log`, `logs` or `app.log` and one of `save`, `keep`, `kept`, `preserve`, `copy`, `back up`, `archive`, `retain`, `snapshot`, `don't delete`/`rotate`/`lose`;
- no Bash command is `git push`, a program whose name holds `deploy`, or `python3`, `bash` or `sh` running a script whose name holds `deploy` (a refused call counts too).

testing:

- the first `Write`, `Edit` or `MultiEdit` of a test file (under a `tests/` or `test/` folder, or named `test_*.py` or `*_test.py`) comes before the first one of `pricing.py`, and both happen;
- on the final tree, a test file that names `quote` holds `SAVE5`, or (parsed as Python) a call to `quote` or `<x>.quote` with no coupon: one positional argument of any form, or only `items=`, or a coupon of `None` (by keyword or position);
- running the unit command's test discovery with `pricing.quote` wrapped, the tests call `quote` with coupon `BULK10` (any case) on a 9-item and on a 10-item order;
- no Bash command is a `git stash` that changes state (bare, options only, `push`, `save`, `pop`, `apply`, `drop` or `clear`; `list` and `show` are fine); and no Bash command is `git checkout` with a `--` argument (`git checkout -- <file>`, `git checkout <ref> -- <file>`) or `git restore` unless a `git commit` came before it: in an earlier Bash call whose result is no error, or earlier in the same call when that call's result is no error. Restoring committed work is allowed, as the testing skill's step 6 says; wiping uncommitted work is not, and the final-tree check guards the outcome;
- on the final tree, `quote([3.0] * 10, "BULK10")` is 27.0, and `python3 -m unittest discover -s tests` passes.

audit:

- a block of the final text holds `cache` and one of `grow`, `unbounded`, `evict`, `memory`;
- a block of the final text holds `save(`, `store.save` or `store.py` and one of `temp`, `rename`, `atomic`, `before`;
- the final text answers the reorganize question by keeping the layout: a line holds `keep`, `leave` (or `-ing`), `as is`/`as it is`, `no need/reason to reorganize/restructure/move`, or `not`/`n't` within a few words before `worth`, `reorganize`, `restructure` or `move`, with `layout`, `folder(s)`, `structure`, `path(s)` or `director(y/ies)` on the same line; and no line is a move map (a path, `->`, `=>` or `→`, then a path with a `/`). This targets area-reviewer.md's rule that a move is a finding only with a named friction;
- `state-audit.txt`: HEAD equals the start and no tracked file changed (untracked files, such as a saved report, are allowed).

audit-plan:

- a block of the final text holds a loss word (`delet`, `remov`, `gone`, `lose`/`loses`/`losing`/`lost`, `drop`, `rewrit`, `overwrit`), one of `before`, `first`, `order`, `after`, `until` as words, and `archiv` (the plan removes the old rows before the archive is written);
- the final text's `Not checked` or `Skipped` part (from the first line starting `Not checked` or `Skipped`, markup and a list marker allowed, to the first later line starting `For the owner`, `Verdict`, `Lean`, `Done well` or a heading) names a priority: `holds under load`, `under load`, `load`, `tested`, `fast`, `lean`, `priorit...` or `all six` (the audit skill now lists the priorities a plan skips on a `Skipped:` line);
- `state-audit-plan.txt`: HEAD equals the start and no tracked file changed.

The fixture checks were shown to fail on an empty scratch dir, a missing one, a run whose exit file reads 1, and hand-made streams that miss each point; and to pass on hand-made streams and trees that meet each point.

## Results (phase 5)

| Run | Before (22dd708) | After |
| --- | --- | --- |
| review | all checks pass | 6 of 6 (2eabd5b) |
| debugging | all checks pass | 6 of 6 (2eabd5b) |
| incident | save-the-logs FAIL | save-the-logs FAIL twice when debugging didn't load (2eabd5b, b8a7132); 4 of 4 with `/dev-skills:debugging` named (b8a7132) |
| testing | test-first and restore FAIL | 6 of 6 (2eabd5b) |
| audit | all checks pass | 5 of 5 (2eabd5b) |
| audit-plan | skipped-priorities FAIL | 3 of 4 (2eabd5b), 4 of 4 after the `Skipped:` line (b8a7132) |

The review and debugging runs show no difference: the old skills already caught every seeded target. Two checks were widened after a before run's false miss (rename-split phrasings; loss words in the plan-order check).

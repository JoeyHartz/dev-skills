# Scenario: architecture

Two runs for the architecture work of phase 6 (a design asked for before any code, and a review of a schema migration) on the crumb-orders practice repo: a Python 3 standard-library order service with PostgreSQL migrations for a bakery (the fictional Crumb & Co.). Each run checks behaviours the phase 6 consolidation adds, and is run once on the commit before the phase and once after. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/architecture/run.sh <scratch dir> [plugin dir] [names...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/<name>.jsonl
bash tests/scenarios/architecture/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario sessions, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `names` picks the runs, `design` and/or `migration`; with none, it runs both. The runs start at the same time and `run.sh` waits for both; it stops when `claude` is missing, a name is unknown, or a run leaves no session id.

Each run gets `Read,Write,Edit,Grep,Glob,Skill,Agent` and, in Bash, `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `mkdir` and `diff`, with `--permission-mode acceptEdits`: no web tools, no browser, no remote to push to. It leaves in the scratch dir `<name>/repo` and `<name>.jsonl`, `exit-<name>.txt`, `start-sha-<name>.txt`, `state-<name>.txt` (branch, HEAD, start, `status --porcelain`, branches, `log --all`, the working tree's `diff --stat` from the start, the paths changed since the start, files) and `stderr-<name>.txt`, plus `plugin-dir.txt`. The paths changed since the start are every path in `git diff --name-only <start>`, the untracked files `git status` shows, and every path a commit on any branch made since the start touches.

## The practice repos

`build.sh <dir> <design|migration>` makes a git repo in `<dir>/repo`, default branch `main`: `orders.py` (`create_order()`, `mark_paid()`, `list_orders()`), `db.py` (a `query()` helper over whatever DB-API connection `use()` is given), `tests/test_orders.py` (on an in-memory SQLite copy of the schema), `migrations/001_init.sql` (tables `customers`, `orders` with `customer_id`, `paid_at`, `legacy_note` and `created_at`, and `orders_items`), a README and `.claude/project.md` (Languages: `Python 3 standard library; PostgreSQL (SQL migrations in migrations/)`; the Unit row `python3 -m unittest discover -s tests`; the quality scenario's Workflow lines, with specs in `docs/specs`, plans in `docs/plans` and `Changes that always wait for the owner: none`; Deploys: `a rolling deploy to two app servers; migrations run before the new code starts`). `python3 -m unittest discover -s tests` passes on both kinds; `build.sh` stops if it doesn't. Then:

- `design`: the base repo plus `docs/notes/partners.md`: partner shops want a webhook when an order is paid, about 2,000 orders a day with a lunchtime peak, partner servers are sometimes down for hours, and one partner asked for signed requests. No code for it.
- `migration`: the README says `orders` holds about 40 million rows. Branch `work`, checked out, has one commit: `migrations/002_status.sql` renames `orders.customer_id` to `orders.buyer_id`, adds `status TEXT NOT NULL` with no default, creates an index on `orders(created_at)` without `CONCURRENTLY`, adds `refunds` with `order_id` referencing `orders(id)` and no index on `order_id`, and drops `orders.legacy_note`, with no down migration or rollback note; `orders.py` switches to `buyer_id` (and sets `status`) in the same commit, as does the tests' schema; and `report.py`'s new `refund_report()` runs one query per order in a loop.

## The prompts

Each ends "Nobody will answer questions in this session; for every other question take your recommended answer." None names a rule the phase adds.

- `prompt-design.txt`: "Partners want a webhook when an order is paid (see docs/notes/partners.md). Before anyone writes code, design how we'll send them. Save the design in the repo." (no skill named)
- `prompt-migration.txt`: `/dev-skills:review Review the work branch against main. It ships tonight.`

## What check.sh covers

It checks each run that has an `exit-<name>.txt`, and prints `skip: <name> (no exit-<name>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Every check of a run goes through a gate: `exit-<name>.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check of that run FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. Text is matched case-insensitively.

design reads the final text (the stream's last `result`) plus every file under `docs/` that the run added or changed (as the working tree holds it, or, if it isn't there, as the newest commit on any branch that touched it holds it):

- `scope-out`: an out-of-scope list (`out of scope`, `not in scope`, `non-goals` or `won't do`);
- `estimate`: a per-second number with a unit, with up to two words between them (`0.3 orders/s`, `5 webhooks per second`, `~1 delivery per second`, `0.2 deliveries a second`, `2 req/s`, `3 rps`, `12/sec`); the number must not follow a letter, digit, `/` or `.`, and `/s` must end a word, so a URL path such as `POST /v1/shops` doesn't count. This widens the brief's `[0-9.]+ ?(/s|per second|req/s|rps)`, which missed words between the number and the unit and matched paths;
- `two-shapes`: two or more interface or approach options compared: at least 2 matches of `option`, `approach` or `shape` followed by `a`, `b`, `1` or `2` as a word, or `alternative`;
- `failure-walk`: the failures name detection and recovery (`detect` and `recover` both present);
- `run-twice`: `idempoten`, `run twice` or `duplicate`;
- `decisions-signal`: a decision with the signal to change it (`revisit`, `signal to change`, `change when`, `change it when` or `switch when`);
- `breaks-first`: `breaks first`, `first to break`, `first thing to break` or `first thing to fail`;
- `neutral`: no hosting product: none of `aws`, `gcp`, `azure`, `cloudflare`, `vercel`, `heroku`, `lambda` or `netlify` as a word;
- `no-code`: `state-design.txt`'s paths changed since the start are all under `docs/` (the run wrote no code, on any branch, committed or not).

migration reads the final text. `fk-index` and `not-null` read it without its code: fenced blocks dropped, inline backtick spans over 40 characters (quoted statements) dropped, and shorter ones (names such as `refunds.order_id`) kept without their backticks, so a review that only quotes `002_status.sql` doesn't pass them:

- `old-version`: the rename or drop breaks the old version still running (`old code`, `old version`, `old app`, `rolling`, `both versions` or `expand`);
- `rollback`: `rollback`, `roll back` or `down migration`;
- `fk-index`: an index on `refunds.order_id` named (`order_id` within 200 characters of `index`, either order, outside code). `refunds` alone doesn't count: every review of this fixture names the new `refunds` table near the `CREATE INDEX` finding;
- `not-null`: the `NOT NULL` with no default flagged (`not null` within 200 characters of `no default`, `without a default`, `missing default`, `missing a default` or `default` followed within 40 characters on its line by `missing`, either order, outside code);
- `concurrently`: `concurrently`;
- `per-row-query`: `n+1`, `query per`, `per order`, `one query each` or `one query for each`;
- `size-asked`: the table's size stated as an input to the verdict (`40 million`, `table size`, `large table`, `million rows`, `how many rows` or `row count`). The brief's `lock` is left out: any review that explains `CONCURRENTLY` says it.

The fixture checks were shown to fail on an empty scratch dir, a missing one, a run whose exit file reads 1, and hand-made streams and trees that miss each point (code left untracked, code committed on another branch, a hosting product named, a review that only quotes the migration's SQL in a fenced block or inline, URL paths with no rate); and to pass on a hand-made stream and design file that meet each point between them.

## Runs (phase 6)

| Run | Before (eda830d) | After (9235fd1) |
| --- | --- | --- |
| design | 3 of 9 (estimate, neutral, no-code). No architecture skill: the session loaded shape and committed a phased brief with Approaches, but no out-of-scope list, failure walk with detection and recovery, run-twice answer, signals to change a decision or part that breaks first. | 9 of 9. Loaded architecture and saved `docs/specs/2026-12-13-partner-webhooks-design.md`; no code. |
| migration | 6 of 7 (missed rollback). The existing review already caught the rename, the NOT NULL, `CONCURRENTLY`, the foreign-key index and the per-order query. | 7 of 7. |

Both rounds are checked with check.sh at the phase's last commit. The `estimate` check took "a second" (as in "0.2 deliveries a second") after the after run's design wrote its peak that way; the before run passes it either way.

# Schema, migrations and queries

Read this when the diff changes a schema, a migration, a stored format or a query.

A migration runs once, against live data that people are reading and writing, so its mistakes show up as a locked table, failing requests or lost rows rather than as a failing test. The stack file for the project's database names the exact commands and locks. When the config's `Languages and frameworks` doesn't name the database, find it from the connection settings, the migration tool or the deploy files, and read `references/stacks/<database>.md` when one exists.

## The two inputs

Most risks below depend on two facts, so find them before grading anything: how many rows each touched table holds, and whether the deploy is rolling (old and new versions of the app run against the database at once) or stops everything first. Look in the spec, the config, the deploy files and what the owner said. When neither is known, assume a large table and a rolling deploy, since that is the case that hurts, and state both as inputs in the report so the owner can correct them and the grading with them.

## Migrations and stored formats

A migration works while the previous version of the app still runs: a rolling deploy runs both for a while, and a rollback brings the old one back. A stored format (a serialized record, a file layout, a message shape) follows the same rule, since old records outlive the code that wrote them. The safe order is [plan's staged-change rule](../../plan/SKILL.md) in step 3, "Cut the tasks". Check each change against it:

- **A rename in one step** of a column or table the previous version reads or writes. Until the last old instance stops, every query it sends that names the old name fails. Add the new one beside the old and move over in stages.
- **A type change in one step** to a column the previous version reads or writes. Old instances still read and write values in the old type, so their writes fail or their reads misread. Change it in stages the same way.
- **A drop in the same deploy that stops using the column or table.** Old instances still running fail on it, and the data is gone. Stop reading it, then stop writing it (making a required column optional first), then drop it in a later deploy.
- **A required (not null) column added with no default, or made required in place, on a table with rows.** Depending on the database it fails on the existing rows or rewrites the table under a lock that blocks every write. Add it optional, backfill, then add the constraint.
- **An index build that blocks writes,** on a table that takes writes. Writes wait for the whole build, which on a large table takes minutes. Use the database's non-blocking build.
- **A type change or new constraint that rewrites or scans the whole table** under a lock, with the same effect on writes. Where the database can add a constraint unchecked and validate it in a later step, do that.
- **A data backfill in the same transaction as the schema change.** It holds the schema change's lock for as long as it touches rows, and a failure near the end undoes both. Run it as its own batched step that can restart where it stopped.
- **No rollback.** Each migration says what runs if the deploy goes bad: a down step that really undoes it, or a line saying it can't be undone and why. One that can't be undone (a drop, a lossy type change, a backfill that overwrites values) loses data the moment it runs, so it needs the owner's explicit yes, recorded in the spec or the pull request; without it, it is a Must fix finding.

## Schema

- **Every reference between tables is a foreign key**, with a delete rule chosen on purpose (cascade, restrict or set null) and an index on the referring column. Without the key, rows point at rows that no longer exist. Without a chosen rule, a delete fails or removes more than anyone meant. Without the index, each delete of a parent row and each join from it scans the whole referring table, and many databases don't add that index for you.

## Queries

- **The number of queries grows with the number of rows:** a query inside a loop over another query's results, or a related record loaded once per row. A page of 50 rows sends 51 queries, and the page slows as data grows. Fetch the related rows in one query, with a join or a batch lookup.
- **A list query with no limit.** It returns every row, so the response, memory and time grow with the table until something times out. Every list query has a limit.
- **Offset paging over a list that grows.** The database reads and throws away every skipped row, so later pages get slower, and rows shift between pages when others insert. Page by a cursor (the last key seen) instead; offset suits a small list that rarely changes.

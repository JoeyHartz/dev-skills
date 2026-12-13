# Postgres review notes

Read this when the config's `Languages and frameworks` names Postgres; it adds the gotchas specific to Postgres to every lens.

Some gotchas below depend on the server version: find it in the config, the database image tag or the deploy files, and when it's unknown, assume the older behaviour.

- **`CREATE INDEX` without `CONCURRENTLY`** on a table that takes writes: it blocks every write to the table until the build ends. Use `CREATE INDEX CONCURRENTLY`. It can't run inside a transaction, so the migration must turn off its tool's wrapping transaction, and a build that fails leaves an invalid index to drop before retrying.
- **A foreign key with no index on the referencing column:** Postgres indexes the referenced key but never the referencing column. Each delete or key update on the parent scans the child table, so deletes slow as the child table grows.
- **A foreign key or `CHECK` constraint added in one step** to a large table: it scans every row while holding its lock. Add it `NOT VALID`, then run `VALIDATE CONSTRAINT` in a later step, which takes a lighter lock and lets writes continue.
- **`SET NOT NULL` on an existing column:** it scans the whole table under an `ACCESS EXCLUSIVE` lock, which blocks reads too. From version 12, a validated `CHECK (<column> IS NOT NULL)` constraint lets it skip the scan.
- **`ADD COLUMN ... NOT NULL` with no default** on a table with rows fails outright, so the deploy stops halfway. With a volatile default (`random()`, `clock_timestamp()`, a generated UUID), or with any default before version 11, it rewrites every row under an `ACCESS EXCLUSIVE` lock.
- **`ALTER COLUMN ... TYPE`:** most type changes rewrite the table and rebuild its indexes under an `ACCESS EXCLUSIVE` lock. Widening a `varchar` or changing it to `text` doesn't; check the pair before calling it safe.
- **A migration with no `lock_timeout`:** schema changes wait for their lock behind any long-running query, and every query that arrives after them waits too, so a change that takes a millisecond can stall the whole table. Set a short `lock_timeout` in the migration and retry on failure.
- **A predicted query plan:** a plan read from the query and the schema is a guess. Label it as one, and give the command that shows the real plan, `EXPLAIN (ANALYZE, BUFFERS) <query>`, run on realistic data. `ANALYZE` executes the query, so wrap a write in a transaction that rolls back. A finding that rests on a predicted plan is Unproven.
- **A `LIKE` or `ILIKE` filter with a leading wildcard** (`'%x%'`): an ordinary index can't serve it, so every search scans the table. Add a trigram index (`pg_trgm`); a full-text index serves it only if the query is rewritten as a full-text search.
- **A job table polled with `SELECT ... FOR UPDATE` and no `SKIP LOCKED`:** workers wait on each other's locked rows, so adding workers adds no throughput. Add `SKIP LOCKED`.

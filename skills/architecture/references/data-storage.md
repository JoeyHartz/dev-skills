# Data storage

Read this when the design chooses where and how data is stored: models, keys, indexes, files and blobs, search, IDs.

## The model

- **Start from the queries.** List each read and write the feature makes, and write the key and index that serve each one before drawing a store. The access pattern decides the store, and a wrong key is the hardest thing to change later.
- **State each table's grain in one sentence,** such as "one row is one order line", before adding columns. A grain nobody wrote down turns into double counts and rows the table can't hold.
- **Normalize by default.** Record each copy kept for speed with what keeps it in step, because an unrecorded copy drifts.
- **One owner writes each table.** Other parts ask the owner or read a view of it, because two writers on one table is how data diverges.
- **Keep each rule the data must hold in a database constraint where one exists:** not-null by default, unique, check, and foreign keys with a chosen delete behaviour. Checks in application code drift, and scripts and other services bypass them.
- **Write the rollback with the migration, and say what it can't undo.** A rollback that re-adds a constraint fails once rows that break it exist.
- **Run a new query against a real database before calling it done, and write migrations for the version that is deployed.** A mocked query runs nothing, and syntax from a newer version passes locally and fails on deploy.

## Growing

- **Scale in cheap-first order: index, cache, read replicas, then splitting the data across nodes.** Stop at the first that meets the number, because each step adds work to run and splitting breaks joins and transactions.
- **Read your own writes from the primary.** Replicas lag, so a user who reads one right after a change may not see it.

## Files, search and IDs

- **Keep file bytes in an object store and only the key and metadata in the database.** Large blobs in rows bloat the working set and slow every query on the table.
- **Hand out short-lived signed links scoped to one object, and expire abandoned uploads automatically.** A leaked link works until it expires, and unfinished uploads cost storage nobody sees.
- **Use the database's own text search until a number says otherwise.** A separate search index is a copy rebuilt from the database, never the source of truth.
- **Use the database's auto-increment while one node takes the writes; use time-sortable random IDs once several nodes create records.** Fully random IDs scatter inserts across the index. Keep guessable IDs out of public URLs, because a counter reveals volume and invites guessing.

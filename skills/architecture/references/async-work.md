# Async work

Read this when the design has queues, streams, background jobs or schedules.

## Sync or async

- **Settle sync or async before naming a broker.** Stay synchronous when the caller needs the result to go on; go async when the work is slow, spiky or fans out. A queue adds latency, a system to run, and a place for work to wait unseen.
- **Pick the shape from the consumers:** a work queue when one worker handles each job, publish-subscribe when several consumers each need every event, a retained log when consumers need order per key or replay.

## Delivery

- **Assume at-least-once delivery, and make each consumer ignore duplicates** by the message's ID or business key. Brokers redeliver, and exactly-once across systems is built, never given.
- **Ask of every step what happens if it runs twice on the same input, and make the answer "the same as once":** upsert rather than insert, set rather than increment. Reruns and backfills are then safe.
- **Order per key, not globally.** Global order limits the whole flow to one consumer.
- **Bound each queue, push back on producers when it is full, and alert on the oldest message's age.** An unbounded queue hides a backlog until it can no longer drain.
- **Cap retries, then move the message to a dead-letter queue someone reads.** A message that always fails otherwise blocks the line and keeps loading a struggling dependency.
- **Give every message an ID, a schema version and a key,** so consumers can drop duplicates, read old shapes and keep per-key order.

## Side effects

- **Send no email or outside call inside a database transaction.** A rollback can't unsend it, and a slow call holds the transaction's locks.
- **When one operation must both change the database and send an event or call out, use an outbox.** Write the event row in the same transaction as the change; a separate sender delivers it, using the row's ID as the idempotency key. Every crash point then ends in at least one delivery, and in one effect where the receiver drops repeated keys.

## Jobs and schedules

- **Set a job's lease above its slowest normal run, and extend it while a long job works.** An expired lease hands the job to a second worker while the first is still running.
- **Key each recurring run by the job's name and its scheduled time,** so a retried tick or a second scheduler enqueues it only once.
- **Jitter scheduled times.** Jobs all set for the top of the hour hit their dependencies at once.

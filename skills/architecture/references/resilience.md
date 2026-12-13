# Resilience

Read this when the design calls anything that can fail or be slow: another service, an outside API, a database, a queue.

## Walk each dependency

- **For each dependency, write what happens when it fails or slows, how we find out and how long that takes, what the caller sees, and how we recover.** A failure nobody walked becomes an outage, and one nobody can see lasts longest.
- **Follow the cascade:** if this fails, what else fails with it, and is it one point shared by many. Shared dependencies decide how far one failure spreads.
- **Say what state a failure leaves** (a half-written record, a sent message, a held lock) and what cleans it up.

## Calls

- **Give every remote call a timeout** set from the dependency's normal slow case and the time the caller has left. A call with no timeout holds its thread until the pool runs out, and the caller then looks down to its own callers.
- **Retry at one layer only.** Three attempts at the call, three in the job and three in the schedule make 27 calls per operation and turn a flaky dependency into an overloaded one.
- **Retry only calls that are safe to repeat, with backoff, jitter and a cap of a few attempts.** Treat a timeout on a write as unknown, not failed: it may have landed, so retry with the same idempotency key.
- **Stop calling a dependency that keeps failing, and give each dependency its own connection pool,** so one struggling dependency can't use up capacity the others share. This is for calls across a network, not in-process calls.

## Degrading

- **Prefer a marked degraded answer to an error:** a stale value labelled stale, a partial result, a hidden feature. Users keep working, and the label keeps the answer honest.
- **Decide on purpose whether each guard fails open or closed.** A rate limiter whose store is down may allow traffic; an access check always refuses.
- **Let a recovered dependency take load gradually.** Every waiting client returning at once knocks it over again.

## Outside services

- **Prove the sign-in path you will ship with one real call before building on it.** A session that works interactively doesn't prove the token a deployed job will use is allowed.
- **Make outside writes idempotent with a stored target ID.** Record the ID the service returned and update that record on a rerun instead of creating another; use the service's own idempotency key where it has one.
- **Read the result back separately.** A success reply shows the request was accepted, not that the record holds what you meant.

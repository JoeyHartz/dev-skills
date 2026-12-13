# Consistency

Read this when two copies, two writers or two steps must agree.

## Name the promises

- **List what the design promises, including what it promises without saying, and the assumption each rests on:** "a payment is charged once", "stock never goes below zero", "messages arrive in order". The unstated promise is the one nobody checks.
- **Give each promise the cheapest keeper that holds it:** a database constraint, a test, a property test or a runtime assertion. A promise with no keeper breaks silently.
- **Ask what breaks if a read is stale, then set the guarantee per operation.** Strong only where a promise needs it (balances, stock, uniqueness), read-your-own-writes where a user must see their change, eventual everywhere else. Strong consistency costs latency and availability wherever it is used.

## Two copies, two writers

- **Name one source of truth for each piece of data.** Every other copy (cache, search index, read model, replica) says how it catches up and how stale it may be, because two sources of truth disagree with no rule for who wins.
- **When two writers can change the same record, choose how a conflict resolves:** a version check that rejects the second write, a merge, or last-writer-wins chosen on purpose. Without one, a write is lost silently.
- **Say what happens when the network splits:** which side refuses writes, or how the sides reconcile afterwards. No design keeps both full availability and agreement through a split.

## Two steps

- **Keep steps that must agree in one database transaction where you can.** It is the only all-or-nothing that comes free.
- **Across services, give each step a compensating undo and a timeout budget, and make each step safe to run twice.** A later step can fail after an earlier one has committed, and the undo is the only way back.
- **Justify any distributed lock or two-phase commit, or replace it.** A lock holder can stall past its lease while another takes the lock, and a coordinator that dies mid-commit leaves locks held. A lock you keep carries a fencing token the store checks.

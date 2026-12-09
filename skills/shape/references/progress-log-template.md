# Progress log template

The progress log is the record that lasts between phase sessions. One file per program, beside its brief: `<specs directory>/<date>-<program>-progress.md`. Each phase session appends one entry when it opens its pull request; nothing else writes to it. The phase runner finds the next phase from these entries: the next phase is the one after the highest `## Phase <N>` whose Status is DONE. Keep the heading and Status line in exactly this shape. A chained run reads the same Status lines.

````markdown
# <Program name>: progress

Brief: <path to the brief>

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase <N>: <name>

- Date: <YYYY-MM-DD>
- Pull request: <link or number>
- Status: <DONE | BLOCKED | NEEDS_OWNER> <one line of why, when not DONE>

### Shipped

- <What a person can now do or see, in the brief's words. One line each.>

### Rulings

Every call the session made that the brief or plan didn't settle.

- Ruling: <what> — <why> — <cost if wrong>

### Parked or left over

- <Anything deferred, with where it should land (a later phase, an issue).>

### For the next phase

- <What the next session must know: a name that changed, a helper to reuse, a trap in the code, a test that is slow.>
````

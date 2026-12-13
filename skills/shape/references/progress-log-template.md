# Progress log template

The progress log is the record that lasts between phase sessions. One file per program, beside its brief: `<specs directory>/<date>-<program>-progress.md`. Each phase session keeps one entry: build writes it after each finished task and completes it when it opens its pull request; ship fills its pull request lines, and plan's design gate may add a NEEDS_OWNER entry. The phase runner finds the next phase from these entries: the next phase is the one after the highest `## Phase <N>` whose Status is DONE. Keep the heading and Status line in exactly this shape. A chained run reads the same Status lines.

````markdown
# <Program name>: progress

Brief: <path to the brief>

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase <N>: <name>

- Date: <YYYY-MM-DD>
- Pull request: <link or number>
- Status: <DONE | IN PROGRESS | BLOCKED | NEEDS_OWNER> <one line of why, for BLOCKED or NEEDS_OWNER>

### Shipped

- <What a person can now do or see, in the brief's words. One line each.>

### Rulings

Every call the session made that the brief or plan didn't settle.

- Ruling: <what> — <why> — <cost if wrong>

### Parked or left over

- <Anything deferred, with where it should land (a later phase, an issue).>

### For the next phase

- <What the next session must know: a name that changed, a helper to reuse, a trap in the code, a test that is slow.>

### Resume

- Branch: <branch>
- Plan: <plan path>
- Base: <full sha of BASE>
- Pull request: <#<n> (draft) | none>
- Task <N>: complete (<sha7>..<sha7>, review clean | <K> parked)
- Checked at <sha7>: `<command>` — <result>
- Next: Task <N> | the whole-branch review | verify | ship
````

Build writes `### Resume` after each finished task, while the Status is `IN PROGRESS`, so a new session can pick the phase up with no ledger: one `- Task <N>: complete` line per finished task in plan order, and zero or more `- Checked at` lines. On `DONE` it reads `- Next: ship` until ship removes it as it links the pull request; on `BLOCKED`, `NEEDS_OWNER` or a draft pull request it stays.

A result this session saw is written `(checked at <sha7>: <command>)`; a claim copied from an earlier entry, another session's ledger or a report is written `(from <where>, not re-checked)`.

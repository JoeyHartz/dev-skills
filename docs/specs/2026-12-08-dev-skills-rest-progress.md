# dev-skills, the rest of the set: progress

Brief: docs/specs/2026-12-08-dev-skills-rest-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Before phase 1

What the 0.3.0 work left for this program, from its two end-to-end test runs:

- A build session once skipped the per-task reviews and the verify call when tasks were small. build now gates each task on its own review; watch for it anyway.
- In cloud sessions GitHub refuses GraphQL (`gh pr view`, `gh pr create`, `gh pr checks`) and branch deletion. Use `gh api` REST routes; branch deletion stays with Joey.
- The runner's stub tests were run by hand from a scratch folder, not kept. Phase 1 writes them into `tests/`.
- A build session stopped with NEEDS_OWNER rather than force-pushing over a leftover remote branch. Keep that behavior.
- Joey runs every phase in a Claude Code cloud session, started by hand. Scenario tests can still use `claude -p --plugin-dir .` inside the session; that worked for the 0.3.0 runs.

# Chain scenario

This scenario proves phase 11's done-when: a two-phase chained run in which no session is started by hand after phase 1, and a planted BLOCKED status that stops the chain.

`files/` is a toy repo with two briefs. `docs/specs/2026-12-09-toy-design.md` has two phases (greet, shout). `docs/specs/2026-12-09-toy-blocked-design.md` has one phase that ends the session with `STATUS: BLOCKED planted stop for the chain test`.

## Run it again

1. Make an empty GitHub repo for the sandbox and clone it.
2. Run `bash tests/scenarios/chain/setup.sh <sandbox checkout>`. It copies `files/` in, commits, and pushes `main`. It does nothing if `main` already exists.
3. Start phase 1 by pasting the output of `source skills/build/scripts/program.sh; program_phase_prompt chain <brief> <log> 1 greet` into a new cloud session with the sandbox attached. Use the brief and log paths from the chosen brief (for the blocked run, phase 1 is `planted stop`).
4. Watch the scheduled tasks list and the sandbox's pull requests. Start nothing by hand.

## Results

Filled in by the phase 11 run.

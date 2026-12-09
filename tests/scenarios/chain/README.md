# Chain scenario

This scenario proves phase 11's done-when: a two-phase chained run in which no session is started by hand after phase 1, and a planted BLOCKED status that stops the chain.

`files/` is a toy repo with two briefs. `docs/specs/2026-12-09-toy-design.md` has two phases (greet, shout). `docs/specs/2026-12-09-toy-blocked-design.md` has one phase whose only task needs a file planted missing, so its implementer reports BLOCKED inside build, and build's step 5 and the chain step run on that stop.

## Run it again

1. Make an empty GitHub repo for the sandbox and clone it.
2. Run `bash tests/scenarios/chain/setup.sh <sandbox checkout>`. It copies `files/` in, commits, and pushes `main`. It does nothing if `main` already exists.
3. Optional, to pin the version: commit a copy of dev-skills at `.dev-skills/` in the sandbox and push it: `git clone --depth 1 <dev-skills url> .dev-skills && rm -rf .dev-skills/.git`. Without it the session clones the public repo, and uses `add_repo` only if that clone fails.
4. Start phase 1 by pasting the output of `source skills/build/scripts/program.sh; program_phase_prompt chain <brief> <log> 1 greet` into a new cloud session with the sandbox attached. Use the brief and log paths from the chosen brief (for the blocked run, phase 1 is `missing names`).
5. Watch the scheduled tasks list and the sandbox's pull requests. Start nothing by hand.

## Results

- **Probe:** a one-time `send_later` fired into its own session. Sessions started with `create_session` get the repo, push access and the scheduling tools, but no plugin. Scheduled tasks that start a fresh session get no repo, no plugin and no GitHub access.
- **Run 1** (toy, session_01585vKNKLYTxKUAsVFwxQQL): auto mode refused `add_repo` for dev-skills. The session built phase 1 by hand on branch `claude/toy-phase-1-greet`, opened no pull request and scheduled nothing. Not a pass.
- **Run 2** (toy-blocked, session_01585vKN5bntTqFYM6bv124p): ended `STATUS: BLOCKED planted stop for the chain test` before plan, so build's chain step never ran and no `Chain:` line or push notification was seen. Not a pass.
- **Next run:** dev-skills is now public, so the session clones it without `add_repo`; step 3 is optional.

# Chain scenario

This scenario proves phase 11's done-when: a two-phase chained run in which no session is started by hand after phase 1, and a planted BLOCKED status that stops the chain.

`files/` is a toy repo with two briefs. `docs/specs/2026-12-09-toy-design.md` has two phases (greet, shout). `docs/specs/2026-12-09-toy-blocked-design.md` has one phase whose only task needs a file planted missing, so its implementer reports BLOCKED inside build, and build's step 5 and the chain step run on that stop.

## Run it again

1. Make an empty GitHub repo for the sandbox and clone it.
2. Run `bash tests/scenarios/chain/setup.sh <sandbox checkout>`. It copies `files/` in, commits, and pushes `main`. It does nothing if `main` already exists.
   Make sure the sandbox's default branch is `main`: sessions start on the default branch and read its settings.
3. Optional, to pin the version: commit a copy of dev-skills at `.dev-skills/` in the sandbox and push it: `git clone --depth 1 <dev-skills url> .dev-skills && rm -rf .dev-skills/.git`. Without it the session clones the public repo, and uses `add_repo` only if that clone fails.
4. Start phase 1 by pasting the output of `source skills/build/scripts/program.sh; program_phase_prompt chain <brief> <log> 1 greet` into a new cloud session with the sandbox attached. Use the brief and log paths from the chosen brief (for the blocked run, phase 1 is `missing names`).
5. Watch the scheduled tasks list and the sandbox's pull requests. Start nothing by hand.

## Results

- **Probe:** a one-time `send_later` fired into its own session. Sessions started with `create_session` get the repo, push access and the scheduling tools, but no plugin. Scheduled tasks that start a fresh session get no repo, no plugin and no GitHub access.
- **Run 1** (toy, session_01585vKNKLYTxKUAsVFwxQQL): auto mode refused `add_repo` for dev-skills. The session built phase 1 by hand on branch `claude/toy-phase-1-greet`, opened no pull request and scheduled nothing. Not a pass.
- **Run 2** (toy-blocked, session_01585vKN5bntTqFYM6bv124p): ended `STATUS: BLOCKED planted stop for the chain test` before plan, so build's chain step never ran and no `Chain:` line or push notification was seen. Not a pass.
- **Run 3** (toy, two phases): phase 1 (session_01585vKLNpqDoq83FGNFQKpN) merged sandbox PR #2, scheduled its retro with `send_later`; the task fired into the same session, passed the stored-prompt, origin and dedupe checks, and `create_session` started the retro. The retro couldn't load dev-skills (`add_repo` refused, private clone failed) and stopped; after a `.dev-skills/` copy was committed it was nudged once by hand, merged PR #3 and scheduled phase 2. Phase 2 merged PR #4 and scheduled its retro; a message typed into phase 2 started the retro a few minutes early, and the session deleted its own scheduled task so nothing ran twice. The retro merged PR #5, sent the push "toy: done after phase 2" and printed "Chain: toy is done; nothing more is scheduled." Pass, with those two touches.
- **Run 4** (toy-blocked): stopped inside build on the planted missing file, opened draft PR #1, sent the push, printed "Chain: stopped; nothing is scheduled." and ended `STATUS: BLOCKED`. Pass.
- **Caveat:** the sandbox's default branch was the stray `claude/allow-trigger-tools-1796807905`, so sessions started on it and loaded its settings, not main's allow rules. Whether an allow rule gets `add_repo` past auto mode is not shown either way. dev-skills is now public, so sessions clone it without `add_repo`.
- Phase 2 printed ship's `Next:` line beside the `Chain:` line; its `.dev-skills/` copy predates chaining by default.

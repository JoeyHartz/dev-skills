---
name: debugging
description: Use when something is broken, failing, throwing, wrong or slow, in development or in production; when a release broke something users are hitting now, before reading any code; when a test, build or CI check fails; when asked to debug, diagnose, investigate or fix a bug; and when a fix didn't work.
---

# Debugging

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

A bug is found by a command that shows it, not by reading code. Build that command first; every later step runs it. A theory formed before the command exists is a guess, and guessed fixes pile up. The project's commands come from the Checks section of `.claude/project.md`.

## Users affected now

When a live system is hurting users now (an outage, errors, lost or wrong data), stop the harm before looking for the cause: every minute of diagnosis is more damage.

1. Pick the smallest reversible step that stops it: roll back to the last good release, or turn off the flag or setting that turned the change on. A forward fix written under pressure is a second unknown.
2. Save the logs, errors and state (the version running, its config, when it started) before they rotate or the rollback replaces them: the cause is found from them.
3. A deploy, rollback or production change is the owner's to run unless a config line allows it (house rules). Hand them both steps, the save first (also when you can't reach production), with how to tell each worked, and read back the result. Inside a build no one can run them: report BLOCKED at once with both steps.
4. Then find the cause with the steps below, on a local reproduction.

## 1. Read the symptom

- Read the whole error, the whole stack and every warning near it. Note the files, lines and codes they name.
- Write down the exact steps that trigger it, and whether it happens every time.
- Check what changed recently, uncommitted work first ([references/techniques.md](references/techniques.md) rules it out without touching it): `git log` on the files involved, and the diff since the last time it worked. Look at new dependencies, config and environment too.
- When a sandbox, permission layer or harness could explain the failure, check outside it (or ask the owner to) before calling a dependency broken.

## 2. Reproduce it with one command

This is the step that finds the bug, so spend the effort here. Ways to build it, best first:

1. A failing test at the nearest seam that reaches the bug.
2. A request against the running app.
3. The command line with a fixture input, compared against known-good output.
4. A browser script that drives the page and checks what it shows.
5. A captured payload (a request, event or log) replayed through the code path alone.
6. A minimal harness: the smallest part of the system that runs the bug's code path.
7. A loop over many random inputs, for "sometimes wrong output".
8. A bisect script, when the bug appeared between a known good and a known bad state.
9. An old-versus-new diff: the same input through both versions, outputs compared.
10. The human-in-the-loop script, last, when only a person can trigger it: copy [scripts/hitl-loop.sh](scripts/hitl-loop.sh) to a scratch folder and edit its steps. It reads answers from a terminal, so the person runs it in their own and pastes back the `--- Captured ---` block.

Then tighten it. Make it run in seconds. Make it deterministic: pin the clock, seed randomness, keep the network out. Make it assert this symptom, not "it didn't crash", so it can fail on this bug and pass once it's fixed.

Check the instrument, not only the system. See the command pass on a known-good case (an input, commit or state without the bug), and read how many tests ran, not just the exit code: a runner that collected nothing exits 0, and a search with a broken pattern finds nothing. The tool that reported the bug gets the same check.

**Sometimes fails.** Raise the rate until it fails often enough to debug: loop it many times, run copies in parallel, add load. When a test passes and fails on the same code, follow [flaky-and-slow.md](../testing/references/flaky-and-slow.md).

Redact secrets in what you show (`<REDACTED>`), and read credentials from the environment rather than typing them into the command.

Done when the command has run in this session and shows the symptom twice (for the human-in-the-loop script, when you have read the person's captured block).

## 3. Shrink it

Cut inputs, steps, callers, data and config one at a time, re-running the command after each cut. Keep only what the failure needs. A smaller case leaves fewer suspects and becomes the regression test later.

## 4. Rank hypotheses

Write three to five possible causes, most likely first, each in this form:

> If <cause>, then <change> makes the symptom go away (or worse).

A cause with no change that would test it is a hunch: sharpen it or drop it. Keep a cause only while it explains every observation, the awkward ones too; one that explains some is how a session settles on the wrong one. A symptom that matches a known bug class in [references/techniques.md](references/techniques.md) is a cheap first hypothesis. Show the list to the user, since they may know one is already ruled out, and carry on without waiting.

## 5. Test them one at a time

Take the hypotheses in order, one change per probe, and run the command after each.

- A debugger or an interactive session beats logs: one breakpoint shows more than ten print lines.
- When you add logs, put them at the boundaries that split one hypothesis from another, and tag each one `[debug-<4 letters or digits>]`, for example `[debug-a4f2]`, so cleanup is one search.
- When a bad value shows up deep in the code, trace it back to where it starts and fix it there, not where it surfaced.
- Compare with similar code that works. List every difference, however small.
- Undo each probe's change before the next, the confirming one too. Step 6 makes the fix after the regression test has failed.

When a probe doesn't narrow the cause, read [references/techniques.md](references/techniques.md).

## 6. Fix it once

1. Write the regression test (the testing skill has the guidance). Put it at a seam where the real bug pattern runs, the way the failing caller runs it. Turn the shrunk case from step 3 into that test.
2. Watch it fail for the named cause.
3. Fix the cause with one change, often the confirming probe's change made again. Leave unrelated improvements for later.
4. Watch the test pass, then re-run the step 2 command on the original, unshrunk case.
5. Test the sibling paths that share the cause (other callers relying on the same assumption, copies of the same logic), named in the bug report or not, since it names only the path someone hit. One that fails gets its own test and fix.

If no honest seam exists (a test there would pass while the real bug still happens), say so. That is a finding about the design: name it in the report.

When a fix attempt fails, go back to step 4 with what it showed. After three, question the design (see Defaults).

## 7. Clean up and report

- Remove every tagged log: search the code for `[debug-`.
- Delete throwaway harnesses and scratch scripts.
- Put the root cause, the hypothesis that held, in the commit message, so the next person to debug this learns it.

## A failing CI check

When a check failed on a pull request or the default branch, read [references/ci-failures.md](references/ci-failures.md). It finds the first real error, classifies it, brings you back to step 3 with a local command, and has an example report.

## Defaults

- **Reproduce before you fix.** A command that shows the symptom proves the fix worked and keeps a guess from shipping. When the cause is plain in the code and a test will prove the fix, that test is the reproduction. When no command can be built, say what was tried and what is needed: access to an environment that shows it, a captured artifact (a log, a recording, a request dump), or permission to add temporary logging where it happens. Inside a build there is no person to ask: report BLOCKED with what was tried and what is needed.
- **Without a shell** (the Claude app), hand the owner one probe at a time and read its output before choosing the next, since each result decides the next probe. The fix comes as a patch or a file with its path.
- **After three failed fixes, question the design.** Three misses usually mean the picture of the problem is wrong. A fix attempt is any change in step 6 to make the symptom go away, kept or undone; step 5's probes don't count. Write what each attempt showed and which assumption of the design keeps breaking, and take it to the owner (inside a build, report BLOCKED with it). [references/techniques.md](references/techniques.md) says what the pattern of misses points to.

## Hard limits

The house rules' Tests rule holds: fix the code rather than edit, skip or weaken a test, snapshot or check, and change a test or snapshot only when the intended behavior changed. A CI re-run is fine only for an infrastructure failure that ci-failures.md's base rate shows is transient, and the report says so.

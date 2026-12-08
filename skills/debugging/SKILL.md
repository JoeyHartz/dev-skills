---
name: debugging
description: Use when something is broken, failing, throwing, wrong or slow; when a test, build or CI check fails; when asked to debug, diagnose, investigate or fix a bug; and when a fix didn't work.
---

# Debugging

A bug is found by a command that shows it, not by reading code. Build that command first; every later step runs it. Reading code to form a theory before the command exists is guessing, and guessed fixes pile up. This skill applies to any language and codebase; the project's commands come from the Checks section of `.claude/project.md`.

## 1. Read the symptom

- Read the whole error, the whole stack and every warning near it. Note the files, lines and codes they name.
- Write down the exact steps that trigger it, and whether it happens every time.
- Check what changed recently: `git log` on the files involved, and the diff since the last time it worked. Look at new dependencies, config and environment too.
- Read the config's Checks, so you know the commands that run each layer.

Done when the symptom is one sentence in the user's or the log's exact words.

## 2. Reproduce it with one command

This is the step that finds the bug. Every later step only uses the command it produces, so spend the effort here.

Ways to build it, best first:

1. A failing test at the nearest seam that reaches the bug.
2. A request against the running app.
3. The command line with a fixture input, compared against known-good output.
4. A browser script that drives the page and checks what it shows.
5. A captured payload (a request, event or log) replayed through the code path alone.
6. A minimal harness: the smallest part of the system that runs the bug's code path.
7. A loop over many random inputs, for "sometimes wrong output".
8. A bisect script, when the bug appeared between a known good and a known bad state.
9. An old-versus-new diff: the same input through both versions, outputs compared.
10. The human-in-the-loop script, last: when only a person can trigger it, copy [scripts/hitl-loop.sh](scripts/hitl-loop.sh) to a scratch folder and edit its steps. The person runs it, not you: it reads their answers from a terminal, and your own shell has none, so it stops at the first prompt. Ask them to run it in a terminal of their own and paste back the `--- Captured ---` block, then read it.

Then tighten it. Make it run in seconds. Make it deterministic: pin the clock, seed randomness, keep the network out. Make it assert this symptom, not "it didn't crash", so it can fail on this bug and pass once it's fixed.

**Sometimes fails.** Raise the rate until it fails often enough to debug: loop it many times, run copies in parallel, add load. When a test passes and fails on the same code, follow [flaky-and-slow.md](../testing/references/flaky-and-slow.md).

**Hard limit:** no change to production code until one command reproduces the symptom and has been run in this session with its output read. Build that command first. When no command can be built, stop and say what was tried and what is needed: access to an environment that shows it, a captured artifact (a log, a recording, a request dump), or permission to add temporary logging where it happens. Inside a build there is no person to ask: report BLOCKED with what was tried and what is needed, including when only a person could run the reproduction.

Redact secrets in every command, output and artifact you show: write `<REDACTED>` in their place, and read credentials from the environment rather than typing them into the command.

Done when the command has run in this session, its output shows the symptom, and a second run shows it again. For the human-in-the-loop script, a run by the person counts when you have read its captured block.

## 3. Shrink it

Cut inputs, steps, callers, data and config one at a time, re-running the command after each cut. Keep only what the failure needs. A smaller case leaves fewer suspects and becomes the regression test later.

Done when removing any remaining part makes the command pass.

## 4. Rank hypotheses

Write three to five possible causes, most likely first, each in this form:

> If <cause>, then <change> makes the symptom go away (or worse).

A cause with no change that would test it is a hunch: sharpen it or drop it. Show the list to the user, since they may know one is already ruled out, and carry on without waiting.

Done when each has a prediction a probe can check.

## 5. Test them one at a time

Take the hypotheses in order, one change per probe, and run the command after each.

- A debugger or an interactive session beats logs: one breakpoint shows more than ten print lines.
- When you add logs, put them at the boundaries that split one hypothesis from another, and tag each one `[debug-<4 letters or digits>]`, for example `[debug-a4f2]`, so cleanup is one search.
- When a bad value shows up deep in the code, trace it back to where it starts and fix it there, not where it surfaced.
- Compare with similar code that works. List every difference, however small.
- Undo each probe's change before the next, the confirming one too. Step 6 makes that change again as the fix, after the regression test has failed.

When a probe doesn't narrow the cause, read [references/techniques.md](references/techniques.md).

Done when one hypothesis's prediction came true and the cause is a line or a value you can name.

## 6. Fix it once

1. Call the Skill tool with `testing` for the regression test. Put it at a seam where the real bug pattern runs, the way the failing caller runs it. Turn the shrunk case from step 3 into that test.
2. Watch it fail for the named cause.
3. Fix the cause with one change: the confirming probe's change, made again. Leave unrelated improvements for later.
4. Watch the test pass, then re-run the step 2 command on the original, unshrunk case.

If no honest seam exists (a test there would pass while the real bug still happens), say so. That is a finding about the design: name it in the report.

Each change made in this step to make the symptom go away counts as a fix attempt, whether it was kept or tried and undone. Probes in step 5 don't count, the confirming one included, since every probe was undone. When one fails, go back to step 4 with what it showed. After the third fails, stop fixing: write what each attempt showed and which assumption of the design keeps breaking, and take that to the owner. Inside a build, report BLOCKED with it.

Done when the reproducing command passes, the regression test failed before the fix and passes after it, and the config's checks for the changed files pass.

## 7. Clean up and report

- Remove every tagged log: search the code for `[debug-`.
- Delete throwaway harnesses and scratch scripts.
- Put the root cause, the hypothesis that held, in the commit message, so the next person to debug this learns it.

Done when the search finds no tag and the commit message names the cause.

## A failing CI check

When a check failed on a pull request or the default branch, read [references/ci-failures.md](references/ci-failures.md). It finds the first real error, classifies it, and brings you back to step 3 with a local command. Report in this shape:

```
Check: <check name> (<run or job link>)
First real error: <the first log line that explains the failure>
  <up to 20 lines of the log around it>
Cause: <one sentence: the root cause, or "infrastructure" and the evidence for it>
Fix: <the change, or "none" and why>
Evidence: <the reproducing command, and its result before and after the fix>
```

## Hard limits

- **No fix before the reproducing command.** Build the command first (step 2); when none can be built, say what was tried and what is needed.
- **No editing, skipping or re-running a test, snapshot or check to make it pass.** Fix the code, or report the bug with the failing test as evidence. A test or snapshot changes only when the intended behavior changed. A CI re-run is allowed only for a failure classified as infrastructure, and the report says so.
- **After three failed fixes, stop and question the design.** Write what each attempt showed and take it to the owner (step 6).

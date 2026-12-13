# Flaky and slow tests

Read this when a test fails sometimes and passes on rerun, or when the suite takes too long. Both problems are fixed at the root cause, proven by measurement, never hidden.

## Flaky tests

### 1. Measure the failure rate

Get the test's recent history from CI: how many runs, how many failures, on which branches and runners. Read the timeline:

| Pattern | Likely meaning |
| --- | --- |
| Failures mixed with passes on the same code | flaky |
| Every run red since one commit | a real regression, not a flake: find that commit |
| Fails on one runner or environment only | an environment race or missing dependency |
| Fails only with other tests in the same run | shared state between tests |

"Flaky" is a claim about frequency. Name the rate (for example 3 failures in 40 runs) before calling a test flaky.

### 2. Reproduce before changing anything

Climb this ladder until it fails locally:

1. Run it once.
2. Run it in a loop, judging each run by exit code, for enough runs that CI's rate would have shown a few failures.
3. Run it with CI's settings: the same parallel workers, retries off, the same time zone.
4. Run it with the tests that ran before it in the failing CI shard, in the same order.
5. Run it while the machine is busy (other processes, a slow network).

If nothing reproduces it, keep the CI evidence and name what you tried. Do not guess a fix.

### 3. Find the cause

| Symptom | Usual cause |
| --- | --- |
| Element or row not found yet | waiting on time instead of state |
| Passes alone, fails in a run | state left behind by another test |
| Fails near midnight, month end, or in CI only | real clock or time zone |
| Wrong order of results | ordering assumed where none is guaranteed |
| Timeout under load | a production time budget inherited by the test |
| Different data each run | randomness or a live outside service |

### 4. Fix the cause, never mask it

| Tempting move | Do instead |
| --- | --- |
| Add a sleep or a longer pause | wait for the state that proves the work finished |
| Raise the timeout | find what is slow, or pass a budget that cannot bind |
| Add retries | remove the race; retries hide it until it fails in production |
| Skip the test | fix it, or delete it with a coverage argument (below) |
| Loosen the assertion | assert the exact outcome, once the result is deterministic |

### 5. Decide the outcome

Pick one of three endings:

- **Fix the root cause.**
- **Move it to a cheaper layer:** a flake that comes from the level the test runs at (a browser test for pure logic) is fixed by testing the logic lower down and keeping one wiring check.
- **Delete it:** when you cannot name the break it catches (see the gate in SKILL.md), deleting it is correct, within [Before deleting a test](#before-deleting-a-test). The pull request says what it covered and why nothing is lost.

### 6. Prove the fix

Run the test in a loop about three times as many runs as one failure took (3k runs for a rate of 1 in k): if the flake were still there, all of them passing would be about a 1 in 20 chance. Every run must pass. Report the before and after rates in the pull request.

## Slow tests

### 1. Measure first

Time the suite and find the cost centers: the slowest tests, the slowest setup, and the waits. Compare warm runs with warm runs and cold with cold.

### 2. Pick the smallest safe fix

In this order:

1. **Remove real waiting.** Replace fixed pauses with waiting on state, flushing a queue, or advancing a controlled clock.
2. **Run only what a change can affect.** Use the feature map in `.claude/project.md`: the verify skill runs the specs of touched features plus the smoke set.
3. **Move a test to a cheaper layer** and keep one wiring check at the slow layer.
4. **Share setup that never changes** (a seeded database snapshot, a built asset). Never share state a test writes.
5. **Remove expired coverage** only with the reason in the pull request, within [Before deleting a test](#before-deleting-a-test), and delete it rather than leaving it skipped.

### 3. Report honestly

State the target, the cost center, the change, the time before and after, and how you proved correctness and isolation still hold. Watch for false wins: work that moved into setup, a cold run compared with a warm one, or a test that got faster because it stopped checking something.

## Before deleting a test

A test that has never failed may still be the only guard of a rare break, so trimming keeps these defaults:

- **Never delete the only guard of a behavior.** Name the test that still covers its claim, or say why the claim isn't ours (library behavior, trivial code).
- **Keep regression tests tied to a bug, contract tests at a service boundary, and tests on money, auth and permission paths** unless the owner says otherwise: breaks there cost the most and come back.
- **Test our data, not the library.** Where code hands work to a library (a renderer, an email sender, an HTTP client), assert the data we hand it in a fast test, and keep one smoke test that the real library accepts it. A slow test that runs the library to check our data is the one to replace.

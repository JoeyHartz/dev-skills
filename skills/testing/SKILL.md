---
name: testing
description: Use before writing or changing any test, even one regression test for a small bug; when deciding whether a change needs a test, adding a mock, fixture or test helper, working test-first, setting up a test runner in a project without one, or when a test is flaky or slow.
---

# Testing

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

A test earns its place by catching a real break that no other test catches, and by failing when that break happens. This skill decides whether a test should exist, where it goes, and how to make it honest. The project's commands and test layout come from `.claude/project.md`.

## 1. Orient

Read the Checks and Features sections of `.claude/project.md`, then find the existing tests nearest to the code you are changing. Read two or three: their helpers, fixtures and naming are the house style.

**No test runner yet** (a new project): choose one as the first task. Take the platform's standard runner, or the one the framework's docs use, set it up with one passing test, and add its command to the config's Checks.

**A feature whose output comes from a model** (a summary, a classification, a drafted reply): one example per test can't show whether it got better or worse, so read [references/llm-features.md](references/llm-features.md) for how to test it.

## 2. Pass the gate

Answer these in a sentence each before writing the test. If you can't answer them, the test probably shouldn't exist.

1. **What break does it catch?** Name the production change that would make it fail, and the input that exposes it: "if the capacity check drops the `>=`, the 31st sign-up succeeds." Walk the kinds of edge case, since the happy path hides them: input limits (empty, the maximum and one past it, odd characters), empty or stale data, double submits and two tabs, time zones and expiry, a role that changes mid-session. The break should be a bug, not a decision. A test that fails only when someone intentionally changes a constant, a message or private structure is a change detector: test the behavior that depends on the decision instead.
2. **Why can't it be a case in the nearest test?** Extend the nearest test with a new case, or a row in a table of cases, when yours is a variation of behavior it already covers. Write a standalone test only when the setup differs, the behavior belongs to a different unit, or no relevant test exists.

When a new test fails because the production code is wrong, that failing test is a bug report. Fix the code when the task includes it; otherwise report the bug with the test as evidence.

## 3. Write it honestly

- **Drive input through the public interface and assert an outcome a caller can observe:** a return value, a response, a stored record read back through the interface, the message or request a fake recorded at a system boundary. A call to your own helper, its arguments or call count, is not an outcome.
- **Derive expected values independently:** a literal, a worked example, the spec. An expected value computed by the code under test passes by construction.
- **Mock only at system boundaries:** outside services, email, payment, time, randomness, and sometimes the filesystem or database. Keep your own code real. A fake returns the real response shape in full.
- **Choose the cheapest layer where the behavior is visible.** Pure logic belongs in a fast unit test. When behavior is tangled with a framework, database or page, extract the decision into a pure function, test it there, and keep one slower test as a wiring check. Use an end-to-end test only for what only a running system can prove. Sign it in and seed its data through the API or a seed script, not the screen, and drive only the journey under test, so each one stays quick and independent of the others.
- **Work test-first by default:** a test you watched fail for the right reason has shown it can catch the break. One slice at a time: write one failing test, watch it fail for that reason, write only enough code to pass it, then the next slice. The interfaces a brief or plan names count as agreed places to test; don't stop to confirm them.
- **Before changing code no test covers, pin what it does now.** Call it with a realistic input, assert a value you know is wrong, run it, and copy the actual value from the failure into the assertion; repeat for each branch, errors included. Here the expected value comes from the code, because the test claims only that behavior stays the same, not that it is right. During a refactor, a pinned value that is wrong stays pinned with a comment saying so, and is fixed in its own change, since callers may rely on it; when the task is to fix that bug, the fix is that change. Then break the code you are about to change and watch a pinned test go red (step 6).
- **Cleanup only tests need lives in test helpers,** not as a method on production code.

## 4. Make it deterministic

A test should pass or fail the same way on every run, in any order, on any machine.

- **Wait on state, not on time.** Wait for the element, row, message or status that exists only after the work finishes. To test elapsed time, control the clock and advance it.
- **Pin the clock for every absolute date.** Ask of each date: what does this assert a year from now?
- **Keep the network out:** fake outside services at the boundary, including DNS for any hostname the code resolves.
- **Set up the state each test reads,** and clean up what it writes, so tests pass alone and in any order.
- **Pass time budgets explicitly,** large enough that they cannot bind. Assert outcomes at scale, not wall-clock durations.
- **A skipped test carries a reason and a linked issue.** Commit no focus marker such as `.only`: it turns the suite green on a sliver.

## 5. Recognize tests that guard nothing

Each of these is better deleted, folded into the nearest test, or rewritten around an outcome:

- **Framework behavior:** getters, setters, constants, that a library does what its docs say.
- **Change detectors:** assertions on which private methods ran, in what order, with mocks wired to match today's code.
- **Mirror assertions:** setup and assertion share the same builder, so equality is guaranteed.
- **Mock checks:** the assertion passes when the mock exists and fails when it is removed.
- **Redundant cases:** several tests running the same path with different data; make them one table of cases.
- **Coverage-chasing:** a line covered only because a report showed it uncovered. It may be dead code to delete.
- **Source scraping:** reading another file's text to check what it contains. Run the code and check its effect.

## 6. Finish

1. Run the nearest test file, then the specs for the features you touched (verify's layer choice helps pick them).
2. **For a bug fix or new logic, check it goes red.** First run the test green and read how many tests ran, because a run that never ran (a filter that matches nothing, a file that fails to load) fails too. Before the break, copy every file it touches to a scratch folder outside the source tree, or, when no file it touches had uncommitted work before your run, commit first. Break the line the test guards (drop the condition, flip the branch, return early; for a bug fix, revert the fix), run the test, and watch it fail for the reason you named in step 2. Then restore: from the copies (and delete them), or, after committing first, with `git checkout -- <file>`. Without that commit, `git checkout` restores the last commit and wipes uncommitted work in the file. A test that stays green guards nothing: rewrite it or delete it. A trivial test (a new table row for covered behavior) can skip this.

## Flaky or slow tests

When a test fails sometimes and passes on rerun, or the suite is too slow, read [references/flaky-and-slow.md](references/flaky-and-slow.md) before changing anything.

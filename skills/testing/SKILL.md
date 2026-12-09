---
name: testing
description: Use when writing, changing or deleting a test, adding a mock, fixture or test helper, deciding whether a change needs a test, writing a regression test for a bug, working test-first, or when a test is flaky or slow.
---

# Testing

A test earns its place by catching a real break that no other test catches, and by failing when that break happens. This skill decides whether a test should exist, where it goes, and how to make it honest. It applies to any language and framework; the project's commands and test layout come from `.claude/project.md`.

## 1. Orient

Read the Checks and Features sections of `.claude/project.md`, then find the existing tests nearest to the code you are changing. Read two or three of them: their helpers, fixtures and naming are the house style.

Done when you have written the nearest test's path and the command that runs it.

## 2. Pass the gate

Answer these three in one sentence each. Answer the first two before writing the test; answer the third once step 3 has written it. A question you cannot answer stops the test.

1. **What break does it catch?** Name the production change that would make it fail, and the input that exposes it: "if the capacity check drops the `>=`, the 31st sign-up succeeds." The break must be a bug, not a decision. A test that fails only when someone intentionally changes a constant, a message or private structure is a change detector: test the behavior that depends on the decision instead.
2. **Why can't it be a case in the nearest test?** Extend the nearest test with a new case, or a new row in a table of cases, when your case is a variation of behavior it already covers. Write a standalone test only when the setup differs, the behavior belongs to a different unit, or no relevant test exists.
3. **Does it go red?** After writing it, break the line it guards (drop the condition, flip the branch, return early), run the test, and watch it fail for the reason you named in question 1. Then restore the line. For a bug fix, the code before the fix is the broken line. A test that stays green guards nothing: rewrite it or delete it.

When a new test fails because the production code is wrong, that failing test is a bug report. Fix the code only when the task includes fixing it; otherwise report the bug with the failing test as evidence.

Done when the answers to questions 1 and 2 are written down.

## 3. Write it honestly

- **Drive input through the public interface and assert an outcome a caller can observe:** a return value, a response, a stored record read back through the interface, the message or request a fake recorded at a system boundary. A call to your own helper, its arguments or call count, is not an outcome.
- **Derive expected values independently:** a literal, a worked example, the spec. An expected value computed by the code under test, or by its helpers, passes by construction.
- **Mock only at system boundaries:** outside services, email, payment, time, randomness, and sometimes the filesystem or database. Keep your own code real. Before replacing something, list what it really does and keep the parts the test depends on. A fake returns the real response shape in full.
- **Choose the cheapest layer where the behavior is visible.** Pure logic belongs in a fast unit test. When behavior is hard to test cheaply because it is tangled with a framework, database or page, extract the decision into a pure function, test it there, and keep one slower test as a wiring check. Use an end-to-end test only for what only a running system can prove.
- **Working test-first:** one slice at a time. Write one failing test, watch it fail for the right reason, write only enough code to pass it, then the next slice.
- **Cleanup only tests need lives in test helpers,** never as a method on production code.

Done when the test file is written, and each new or changed test in it drives the public interface, asserts an outcome a caller can observe against an independently derived value, and fakes only system boundaries; and question 3 has been run, not reasoned about, with its answer written down.

## 4. Make it deterministic

A test must pass or fail the same way on every run, in any order, on any machine.

- **Wait on state, never on time.** Wait for the element, row, message or status that exists only after the work finishes. A fixed pause measures the machine, not the code. To test elapsed-time behavior, control the clock and advance it.
- **Pin the clock for every absolute date.** Ask of each date in a test: what does this assert a year from now? Write dates relative to a pinned "now", or pin the clock to the date the fixture describes.
- **Keep the network out:** fake outside services at the boundary, including DNS for any hostname the code resolves.
- **Set up the state each test reads,** and clean up what it writes, so tests pass alone and in any order.
- **Pass time budgets explicitly,** large enough that they cannot bind, rather than inheriting production timeouts. Assert outcomes at scale, never wall-clock durations.
- **Every skipped test carries a reason and a linked issue.** Commit only full runs: a focus marker such as `.only` turns the suite green on a sliver.

Done when the new or changed tests hold no fixed pause, no unpinned absolute date, no call to a real outside service, no skip without a reason and a linked issue, and no focus marker.

## 5. Recognize tests that guard nothing

Each of these is better deleted, folded into the nearest test, or rewritten around an outcome:

- **Framework behavior:** getters, setters, constants, that a record saved, that a library does what its docs say.
- **Change detectors:** assertions on which private methods ran, in what order, with mocks wired to match today's code.
- **Mirror assertions:** setup and assertion share the same builder, so equality is guaranteed.
- **Mock checks:** the assertion passes when the mock exists and fails when it is removed.
- **Redundant cases:** several tests running the same path with different data; make them one table of cases.
- **Coverage-chasing:** a line covered only because a report showed it uncovered. An uncovered line may be dead code to delete.
- **Source scraping:** reading another file's text to check what it contains. Run the code and check its effect.

Done when no new or changed test in the diff matches a pattern above: each one that did is deleted, folded into the nearest test, or rewritten around an outcome.

## 6. Finish

1. Run the nearest test file, then the specs for the features you touched (call the Skill tool with `verify` to pick the layers).
2. Do the mutation check: picture each realistic break (wrong constant, wrong branch, missing side effect, empty return, missing validation for empty, zero, unauthorized or malformed input). At least one test fails for each.
3. In the pull request, write one line per new or changed test: the break it guards, and why no existing test could be extended.

Done when every new or changed test has gone red for its named reason, the affected specs pass, and the pull request carries the one-line rationale for each.

## Flaky or slow tests

When a test fails sometimes and passes on rerun, or the suite is too slow, read [references/flaky-and-slow.md](references/flaky-and-slow.md) before changing anything.

---
name: verify
description: Use before saying work is done, fixed, passing or ready; before committing, pushing or opening a pull request; before reporting a subagent's result; and when deciding which checks or end-to-end specs a change needs.
---

# Verify

Every claim about the state of the work rests on fresh evidence from this session: command output you just read, an exit code, a diff. This skill picks the cheapest checks that are enough for the change, runs them, and reports exactly what ran.

## 1. Name the claims

Write down each claim you are about to make: "the tests pass", "the bug is fixed", "the subagent finished task 3", "the build works". Each one needs its own evidence.

| Claim | Evidence that proves it | Not enough |
| --- | --- | --- |
| Tests pass | The test command's output, read in full: 0 failures, and the count of tests that ran | An earlier run; "should pass" |
| Lint or types clean | That tool's output: 0 errors | A different tool passing |
| Build works | The build command exits 0 | Lint passing |
| Bug fixed | The original symptom, reproduced the original way, now behaves correctly | The code changed |
| Regression test works | It failed with the fix reverted and passes with the fix restored | It passes once |
| Config change took effect | The specific value that should differ, observed in output (the setting's value, the model name in a response) | A 200 status; no errors |
| A subagent finished | Its diff shows the change, and its tests ran | Its report says so |
| Requirements met | Each requirement in the plan or spec, checked one by one | Tests passing |
| No new accessibility problems the check can see | The config's `Accessibility check` command exits 0, its output read in full | A page that looks right; a lint rule passing |
| Docs current | The config's `Docs check` passes, or its coverage report shows no stale, orphan or missing entry for the units the change touched (when the config lists living docs) | The prose was edited |

Done when each claim is written down with the evidence that will prove it.

## 2. Choose the checks

Read the Checks and Features sections of `.claude/project.md`, and the `Accessibility check` line in its Domain and docs section.

1. **Classify each changed file** by the kind of change: copy or comments, pure logic, a feature's behavior, shared code, test setup, configuration or CI.
2. **Take the cheapest layer that can see each change.** Copy and comments need the static layer. Pure logic needs the unit layer. A feature's behavior needs that feature's specs. A diff that mixes kinds needs the highest layer among them, and only for the files of that kind.
3. **Pick end-to-end specs from the feature map:** the specs of every feature whose source paths the diff touches, plus the smoke specs. When the diff touches a shared path or test setup, run the full suite.
4. **Releases run the full suite,** whatever the diff.
5. **A diff that changes files people see runs the config's `Accessibility check`.** [design-gate.md](../plan/references/design-gate.md)'s section "1. Is it a UI phase?" says which files those are. It is a feature-behavior check: run it after the static and unit layers. A pass proves only the claims table's row for it, no new accessibility problems the check can see; never report it as meeting the accessibility target. The target as a whole takes the accessibility skill's Audit. When that line is `none` or missing, it can't run: list it under `Not run:` with this line, copied exactly:

   `- accessibility check: none in the config; the accessibility skill's Check job builds one`

When the project has no feature map yet, run the full suite and say that a feature map would make it faster.

Done when you have a list of commands, each tied to the files that need it, and, for a diff that changes files people see, either the `Accessibility check` command on that list or, with that line `none` or missing, the `Not run:` line above.

## 3. Run and read

Run each command fresh, cheapest first, so a cheap failure stops you early. Read the whole output, the exit code and the failure count. Warnings or errors in a passing run are findings too: name them.

When a check cannot run here (Docker, a secret or a service is missing), it has not run. Say so, say what it needs, and leave it for CI.

When you ran the code by hand on an input the tests don't cover (a reported bug's input, or an edge case such as a space, a leading dash or a `%`), add that input as a case in the test command the project already runs, then run that command again. Call the Skill tool with `testing` to write it. The case is part of the fix, so a request for a small diff doesn't leave it out. Only when the project has no test command that can hold it, list it under `Not run:` as `not locked by a test: <input>`, with why.

Done when every command has either run with its output read, or is listed as not run with the reason, and every input you checked by hand is a test case that ran or is listed as not locked by a test.

## 4. Report

State results as observed facts with numbers. Copy the labels `Verified:`, `Stopped at:` and `Not run:` exactly; write `Not run: none` when everything ran.

```
Verified:
- <command>: <n> checks, 0 failures
- Feature specs (<features>) + smoke: <n> passed, 0 failed, 0 skipped
Stopped at: feature layer. The diff touches only <features> paths, so the full suite is left for CI and release.
Not run: none
```

A claim without evidence is reported as unverified, with what would verify it. A measure of the product (a contrast ratio, a size, a timing) is evidence only from a command's output you read: never state one worked out by hand or by reading. Name what to measure as `Unproven:`, with the tool that would measure it. When results disagree with what you expected, report the actual state first, then find the cause before changing any code.

Done when the report lists what ran with its counts, where you stopped and why, and anything not run.

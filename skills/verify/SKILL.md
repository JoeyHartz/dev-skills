---
name: verify
description: Use when deciding which checks or end-to-end specs a change needs, before opening a pull request, and when build or ship hand work over for verification.
---

# Verify

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

A claim about the state of the work rests on fresh evidence from this session (house rules, Evidence). This skill picks the cheapest checks that are enough for the change, runs them, and reports what ran.

## 1. Name the claims

Write down each claim you are about to make. Each one needs its own evidence.

| Claim | Evidence that proves it | Not enough |
| --- | --- | --- |
| Tests pass | The test command's output, read in full: 0 failures, and the count of tests that ran | An earlier run; "should pass" |
| Lint or types clean | That tool's output: 0 errors | A different tool passing |
| Build works | The build command exits 0 | Lint passing |
| Bug fixed | The original symptom, reproduced the original way, now behaves correctly | The code changed |
| Regression test works | It failed with the fix reverted and passes with the fix restored | It passes once |
| Config change took effect | The specific value that should differ, observed in output | A 200 status; no errors |
| A subagent finished | Its diff shows the change, and its tests ran | Its report says so |
| Requirements met | Each requirement in the plan or spec, checked one by one | Tests passing |
| No new accessibility problems the check can see | The config's `Accessibility check` exits 0, its output read in full | A page that looks right; a lint rule passing |
| Docs current | The config's `Docs check` passes, or its coverage report shows nothing stale, orphan or missing for the units the change touched | The prose was edited |

## 2. Choose the checks

Read the Checks and Features sections of `.claude/project.md`, and the `Accessibility check` line in its Domain and docs section.

1. **Classify each changed file:** copy or comments, pure logic, a feature's behavior, shared code, test setup, configuration or CI.
2. **Take the cheapest layer that can see each change.** Copy and comments need the static layer. Pure logic needs the unit layer. A feature's behavior needs that feature's specs. A mixed diff needs the highest layer among them, only for the files of that kind.
3. **Pick end-to-end specs from the feature map:** the specs of every feature whose source paths the diff touches, plus the smoke specs. A diff that touches a shared path or test setup runs the full suite. With no feature map yet, run the full suite and say a map would make it faster.
4. **Releases run the full suite,** whatever the diff.
5. **Files people see** (markup, templates, style sheets, components, screens, and the images and fonts they load) run the config's `Accessibility check` after the static and unit layers. A pass proves only that table row; meeting the accessibility target as a whole takes the accessibility skill's Audit. With that line `none` or missing, list under `Not run:` `- accessibility check: none in the config; the accessibility skill's Check job builds one`.

In a project with no checks yet, set up the first check as part of this change (the testing skill helps choose a runner), or report plainly that none exist.

## 3. Run and read

Run each command fresh, cheapest first, so a cheap failure stops you early. Read the whole output, the exit code and the failure count. Warnings or errors in a passing run are findings too.

A check that cannot run here (Docker, a secret or a service is missing) has not run: say what it needs and leave it for CI.

When you ran the code by hand on an input the tests don't cover (a reported bug's input, an edge case), prefer to lock it in as a case in the project's tests, so the fix stays fixed. When you don't, list it under `Not run:` as `not locked by a test: <input>`, with why.

## 4. Report

State results as observed facts with numbers. Keep the labels `Verified:` and `Not run:`, which build and ship look for; a suggested shape:

```
Verified:
- <command>: <n> checks, 0 failures
- Feature specs (<features>) + smoke: <n> passed, 0 failed, 0 skipped
Stopped at: feature layer. The diff touches only <features> paths, so the full suite is left for CI and release.
Not run: none
```

A claim without evidence is reported as unverified, with what would verify it. A measure of the product (a contrast ratio, a size, a timing) counts only from a command's output you read; name one you couldn't measure as `Unproven:`, with the tool that would. When results disagree with what you expected, report the actual state first, then find the cause before changing code.

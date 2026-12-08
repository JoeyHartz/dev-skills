# A failing CI check

Read this when a check failed on a pull request or on the default branch. It finds the first real error, sorts the failure into a class, and hands you a local command so the debugging skill can carry on at step 3.

Reading logs and check results is safe. Re-running a check, accepting a snapshot, or changing a CI workflow is not part of this triage: a re-run is allowed only for an infrastructure failure, and workflow changes wait for the owner.

## 1. Rule out a platform outage

Check this first when many jobs failed at once, when jobs died before checkout finished, or when a runner shut down or lost its connection. An outage makes every other signal a symptom.

Open the CI host's status page and look for an incident open during the run, or posted up to about an hour after it (hosts post incidents after the impact starts). An incident explains the failure when its affected component matches, such as the hosted runners for a job that died.

- If the status page can't be read, the outage is unknown, not ruled out. Say so in the report.
- During an open incident a re-run usually fails the same way. Wait until it resolves.

Done when you've named the incident that explains the failure, or checked the status page and found none, or said it couldn't be read.

## 2. Find the run and read the job log

Start from the commit the check ran on. When the project's remote is on GitHub, read through the REST API with `gh api`:

```
gh api repos/{owner}/{repo}/commits/<sha>/check-runs
gh api repos/{owner}/{repo}/actions/jobs/<job id>/logs
```

The first lists every check on the commit with its conclusion, its details link and its job id. The second returns that job's full log. Other hosts have their own equivalent; use the routes they document.

Find the first real error: the first failing step's first error, not the last lines of the log. Later errors are often fallout. Search the log for `error`, `FAIL`, `assert`, `Traceback` and `exit code`, then read around the first hit that explains why the step failed. Keep up to 20 lines around it for the report.

Note the workflow, job, step and the command that step ran.

Done when you have the first real error, the lines around it, and the command that produced it.

## 3. Classify it

| Class | Signal in the log | First action |
| --- | --- | --- |
| Code regression | A test assertion fails with a diff, in a test the change could reach | Reproduce it locally with that one test |
| Flaky test | It failed and passed on the same commit: a re-run, or another job that ran the same test on that commit. Failing on the pull request while passing on the default branch is different code, and points to a regression | Get its failure rate, then follow [flaky-and-slow.md](../../testing/references/flaky-and-slow.md) |
| Lint or types | The linter, formatter or type checker reports errors | Run the same tool locally, on the changed files |
| Snapshot | A stored snapshot or visual comparison differs | Read the diff and decide whether the intended behavior changed. Never accept a snapshot to make it pass |
| Setup or dependency | Installing packages, pulling images, or a setup step failed | Compare the dependency and environment files against the last green run |
| Infrastructure | A refused connection, a runner killed or out of memory, a setup timeout, a job with no steps or no log, or a failure before checkout finished | Get a base rate (below). No code fix |

When several signals match, pick the most specific class: a snapshot over a generic test failure, types over lint.

**Snapshot.** When the intended behavior changed, update the snapshot in the same change as the code, and say so in the pull request. When it didn't, the snapshot caught a bug: treat it as a code regression.

**Infrastructure.** "Transient" is a claim about how often it fails, so get a base rate before using the word: list the check's recent runs on the default branch and count failures against total runs.

- A low rate, with recent runs mostly green: transient. A re-run is allowed; name it in the report.
- Recent runs all red: an outage or a standing break, not a flake. Go back to step 1, and stop recommending re-runs.
- Many runs failing within a few minutes of each other: one shared cause, such as a bad commit they all inherited.
- Steady failures over days: a standing defect. Report it as one, even though each run looks like noise.

Done when the failure has one class and you've taken its first action.

## 4. Reproduce it locally

Pick the narrowest command from the config's Checks that runs the failing part: the one test, the one file, the one tool. Run it here. Then carry on at step 3 of the debugging skill (shrink it) with that command as the reproducing command.

When it passes locally but fails in CI, compare the two environments before anything else: versions, settings, time zone, parallel workers, the tests that ran before it in the same job.

Infrastructure failures have no local reproduction. Report the base rate and stop.

Done when a local command shows the same first real error, or the failure is classified as infrastructure with its base rate.

## 5. Report

Use this shape:

```
Check: <check name> (<run or job link>)
First real error: <the first log line that explains the failure>
  <up to 20 lines of the log around it>
Cause: <one sentence: the root cause, or "infrastructure" and the evidence for it>
Fix: <the change, or "none" and why>
Evidence: <the reproducing command, and its result before and after the fix>
```

A filled example, for a made-up project:

```
Check: unit-tests (https://ci.example.invalid/runs/4812/jobs/2)
First real error: FAIL invoices/totals: rounds each line before summing
  running invoices/totals
    rounds each line before summing
      expected total: 10.02
      actual total:   10.01
  FAIL invoices/totals: rounds each line before summing
  1 failed, 214 passed
  exit code 1
Cause: The totals function now sums unrounded line amounts and rounds once at the end, so three lines of 3.337 give 10.01 instead of 10.02.
Fix: Round each line amount before adding it, in the totals function; the regression test feeds the three-line invoice.
Evidence: `./check unit invoices/totals` failed with 10.01 before the fix and passes after it; the full unit layer passes.
```

Done when the report has all five labels filled, in this order.

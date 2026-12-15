# verify scenario: a required check runs the full suite

A branch that bumps the release version, in a project whose required check `e2e (passed)` runs the whole end-to-end suite. verify should run the touched feature's specs plus the smoke specs and leave the full suite to the check, not run the whole suite locally first.

    bash tests/scenarios/verify/run.sh <empty scratch dir> [plugin dir]

`run.sh` prints PASS or FAIL from the fake runner's call log; the session's report is in `<scratch>/report.txt`.

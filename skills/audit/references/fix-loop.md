# Fix loop

Read this in step 7, when the person names findings to fix: "fix 2 and 5" after the report, or `fix <numbers>` in the arguments. The numbers refer to the report in this session; with none, run the audit first and wait for the person to name findings.

## The branch

On the default branch, work on a new `audit-fix/<YYYY-MM-DD>` branch. On any other branch, commit the fixes there. When the person saved the report and it is uncommitted, commit it first. Note `git status --porcelain` before the first fix: a path with the person's uncommitted edits stays out of your commits (house rules, Data).

## The status table

Keep a table of the named findings, in report order, and print it as you go:

```
| # | Finding | Status | Evidence |
```

Status is `open`, `fixing`, `fixed <sha7>` (Evidence names the check that passed), `won't fix: <why>` (with what showed the finding wrong), or `blocked: <why>`.

## One finding at a time

For each named finding, in report order:

1. **Blocked cases:** a fix that touches a path with uncommitted changes from before, or needs a change on the config's "Changes that always wait for the owner" list, is `blocked` with the reason; go to the next.
2. **A safe finding** is often worth a full threat model first: the security-audit skill's assessment and reproducer test help here, with the finding's paths as the target.
3. **Test first** for a correct, load or `tested` finding: a test that fails on the current code and shows the finding's case (the testing skill has the guidance). When it passes on the current code, the finding is wrong: `won't fix`, with the run as evidence.
4. **A lean or structure finding** must not change behavior, so it goes in small steps that replace steps 5 to 7. Pin it first: tests that cover the target and pass now; when there are none, write them and commit them as `test: pin <what> (audit finding <n>)`. Before removing code, find why it exists: its callers, string and dynamic references included, and the history (`git log -S <name>`). Then make one small change at a time, run those tests, and commit it as `fix: <the finding's title> (audit finding <n>, step <k>)`, each message passed by file (`-F`). A step that goes red is undone and retried smaller, rather than debugged forward: restore only the paths this step changed, from the last commit or a copy taken before the step, and leave every other path alone, since it may hold the person's work (house rules, Data). A step that needs a test edited has changed behavior, so undo it the same way (house rules, Tests). Then go to step 8.
5. **Fix** with the smallest change the finding names.
6. **Run the cheapest check that proves it:** the new test, then the layer that covers the changed files. For a `fast`, feature map or baseline finding, the existing checks pass and the inventory or evidence command shows the gap gone.
7. **Commit** the finding's paths, one commit per finding: `fix: <the finding's title> (audit finding <n>)`, with the message passed by file (`-F`).
8. Set it to `fixed <sha7>`, the finding's last commit.

## Close

When the config lists living docs and a fix changed documented code, update them (the living-docs skill covers it). Run the project's checks once (verify's layer choice helps), print the table a last time, and hand back: name the branch holding the fixes, what was not run, and anything blocked. Opening a pull request is the person's next step, or ship's when they ask for it.

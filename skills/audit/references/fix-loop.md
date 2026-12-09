# Fix loop

Read this in step 7, when the person names findings to fix: "fix 2 and 5" after the report, or `fix <numbers>` in the arguments. The numbers refer to the report already in this session. With no report in the session, run the audit first, show it, and wait for the person to name findings again.

## The branch

On the default branch, work on `audit-fix/<YYYY-MM-DD>`, made from it. On any other branch, commit the fixes there; the close then runs verify and stops without ship: ship could merge the person's unfinished work. The config's `Default branch` names the default; when it's missing, use the remote's default.

Committing a path commits all of its working-tree content, so a person's uncommitted edits in that path would land in the fix commit. When the person saved this audit's report and it is still uncommitted, commit it first on this branch, because ship needs a clean tree: `git add -- <report path>`, then `git commit -m 'docs: audit report <YYYY-MM-DD>' -- <report path>`. Then run `git status --porcelain` before the first fix and keep its list of changed paths.

Done when the branch is checked out, a saved report is committed on it (when there is one), and the changed paths are recorded (none when the tree is clean).

## The status table

Print this table before the first fix, after each finding and at the end:

```
| # | Finding | Status | Evidence |
```

One row per named finding, in report order. Status is one of:

- `open`: not started.
- `fixing`: in progress.
- `fixed <sha7>`: committed; Evidence names the check that passed.
- `won't fix: <why>`: the finding turned out wrong. Evidence holds what showed it: the command and its output, or the code that already handles the case.
- `blocked: <why>`: it can't be fixed here.

## One finding at a time

Take the named findings in report order. For each:

1. Set it to `fixing`.
2. **A safe finding** isn't fixed here. Call the Skill tool with `security-audit`, with the finding's paths as the target, and set it to `blocked: sent to security-audit`.
3. **A fix that touches a path with uncommitted changes** from the list above stops: set it to `blocked: uncommitted changes in <path>` and go to the next finding.
4. **A fix that needs a change on the config's `Changes that always wait for the owner` list** stops: set it to `blocked: needs the owner, <the list item>` and go to the next finding. When the list is `none` or missing, no fix stops here.
5. **Write the test first** for a correct or load finding. Call the Skill tool with `testing` for a test that fails on the current code and shows the finding's case. When the test passes on the current code, the finding is wrong: set it to `won't fix: <why>` with the test run as evidence.
6. **Fix** with the smallest change the finding names.
7. **Run the cheapest check that proves it**, from the config's Checks:
   - A correct or load finding: the new test, then the layer that covers the changed files.
   - A `tested` finding: the new test is the fix; call the Skill tool with `testing` to write it. It must pass, and it must fail when the logic it guards is broken on purpose; then restore that logic.
   - A lean, `fast`, feature map gap or baseline rise finding: the existing checks pass, and the inventory command or the finding's evidence command shows the gap gone.
8. **Commit** by path: `git add -- <path>` for each new file, then write the message `fix: <the finding's title> (audit finding <n>)` to a file outside the repo and run `git commit -F <message file> -- <paths>`: a title can hold backticks or `$( )`, which run inside `-m "..."`. One commit per finding.
9. Set it to `fixed <sha7>` and print the table.

Done when every named finding is `fixed`, `won't fix` or `blocked`.

## Close

When no finding is `fixed`, skip verify and ship. Otherwise, when the config lists living docs and a fix changed code, call the Skill tool with `living-docs` and commit what it writes. Then call the Skill tool with `verify`, then:

- When the loop started on a branch other than the default (not its own `audit-fix/` branch), stop without ship and say: "The fixes are on <branch>; ship it when the branch is ready."
- When `git status --porcelain` still shows changes the loop didn't make, skip ship and print `ship skipped: uncommitted changes in <paths>`. Never stash or commit them.
- Otherwise call the Skill tool with `ship`.

Print the table a last time, with ship's status line or the reason it didn't run under it.

Done when the final table is printed with ship's status line or the reason ship didn't run, and every `fixed` row's commit is on the branch.

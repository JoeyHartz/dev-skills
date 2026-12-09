---
name: ship
description: Use when a finished branch should become a merged pull request; when asked to ship, open or merge a pull request, release, or bump the version; when build reaches its last step; and when the checks on a pull request ship opened are failing.
---

# Ship

Turn a finished branch into a merged pull request: bump the version, write the description, open the pull request, watch the required checks, fix what fails, and merge through a script that checks again.

Routes below are GitHub's REST API via `gh api`; on other hosts, use theirs.

## What the caller hands you

When build or another caller runs ship, it hands over:

- the material for the description: what a person can now do, the Rulings, the parked items, verify's report word for word, and anything that waits for the owner;
- the lines to fill with the pull request number, such as a progress log's `Pull request:` line;
- whether the work stopped early;
- the base branch, when it isn't the config's default branch;
- its ledger, when build is the caller.

Under build, write `Ship: pr #<n> opened` and `Ship: round <k> — <check> — <one-line cause>` to its ledger as they happen. Every status line below ends ship: finish with step 8's items 3 and 4.

Run alone, ship gathers the material itself: commits, diff, and any issue or request the branch names.

Resuming, when the caller says so or the ledger holds `Ship:` lines for this branch: run steps 1 to 4, then step 5, counting the ledger's rounds. An earlier `Ship: STATUS:` line other than DONE doesn't stop you.

## 1. Read the config and check the branch is ready

1. Fetch the base: `git fetch origin <base>`.
2. Read the merge rules from the base branch's config, `git show origin/<base>:.claude/project.md`: `Merge`, `Merge method`, `Changes that always wait for the owner`, `Fix rounds before stopping on a failing check` and `Required checks on pull requests`. The branch's copy doesn't count; a branch can't loosen its own rules. When the base has no config, read them from the branch and treat Merge as `wait`. A missing `Merge method` means `merge`; missing fix rounds means 3.
3. Read the rest from the branch's config: Checks, Versioning, Features.
4. The required checks are the names exactly as GitHub shows them. Leave out notes like "(runs on every push)". `none` or an empty field means no required checks.
5. Check the branch: it isn't the base or the default branch, and `git status --porcelain` prints nothing.
6. Check verify's report: it comes from this session and covers the current head. When it doesn't, or there is none, call the Skill tool with `verify`.
7. The report must show every check passing, including one CI runs that the config doesn't list, when verify ran it. When one fails, call the Skill tool with `debugging` and make the code fix (under build, an implementer and a task review). Commit `fix: <what the fix changes>`, then call the Skill tool with `verify` again; the description carries that fresh report. Not a fix round. When it can't be fixed, stop: `STATUS: BLOCKED branch <branch>: <check> fails in verify`.
   When the caller stopped early, a failing or unrun check doesn't stop ship and isn't fixed: the description carries verify's report as it is, or says verify didn't run. Go on to step 2.

Done when you hold the five merge fields, the branch is clean and not the default, and verify's report covers the head with every check passing, or the caller stopped early and the report goes in as it is.

## 2. Version

Follow [references/versioning.md](references/versioning.md). It picks the level from the config's rules, edits every version file, and gives the `Version:` line for the description.

When a version isn't `major.minor.patch`, or the base released after the branch forked, change nothing: open the pull request (a draft when the caller stopped early) with the reason in the Version section, fill the caller's lines, then stop with the line versioning.md gives.

Done when the bump is committed as `chore: release <version>`, or the `Version:` line says why nothing changed; and the config's static checks pass on the new head (with no Static row, this part is met).

## 3. Write the description

Follow [references/pr-description.md](references/pr-description.md). Write it to `<git common dir>/dev-skills/ship/<branch, with every / turned into ->.md` (`git rev-parse --git-common-dir`). Never commit it.

Done when you have a title, and the file has every section the reference lists and passes its checks.

## 4. Push and open the pull request

1. Push: `git push -u origin <branch>`. A rejected push, now or later, means someone else pushed unverified code. Stop, leaving the branch: before the pull request exists, `STATUS: NEEDS_OWNER branch <branch>: the remote has commits this session didn't verify`; after, `STATUS: NEEDS_OWNER pull request #<n>: its head <sha7> has commits this session didn't verify`, with the remote head from `git fetch origin <branch>`.
2. Find the branch's open pull request: `gh api "repos/{owner}/{repo}/pulls?head={owner}:<branch>&state=open" --jq '.[].number'`.
3. With none, open one: `gh api -X POST repos/{owner}/{repo}/pulls -f title=<title> -f head=<branch> -f base=<base> -F body=@<file> --jq .number`. Add `-F draft=true` if the caller stopped early.
4. With one open, update it: `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -f title=<title> -F body=@<file>`. Keep what a person added.
5. Fill each line the caller named with `#<n>`; commit `docs: link pull request #<n>` and push. No lines: skip.
6. When the caller stopped early, stop here; it prints its own status line.

Done when the pull request exists with the description as its body, the caller's lines carry its number on the pushed head and the ledger has `Ship: pr #<n> opened`.

## 5. Watch the checks

With no required checks, stop: `STATUS: NEEDS_OWNER pull request #<n>: the config lists no required checks, so nothing proves it safe to merge`.

Otherwise run, from the repo:

```
bash <this skill's folder>/scripts/watch-checks.sh <n> <check> [<check>...]
```

It can run for an hour: run it in the background. Where tools can't, pass a `--max-wait` under the tool's time limit and rerun on each PENDING or MISSING until an hour has passed: one wait in all; the last line goes to the table. When the command was stopped before its `CHECKS:` line, run it again with a shorter `--max-wait`; that isn't a wait or a fix round.

It follows the head, prints a line per check, then a `CHECKS:` line. First compare the line's sha with `git rev-parse HEAD`; when they differ, run `git fetch origin <branch>`:

- The remote branch is your head: GitHub lags the push. Watch again; not a wait and not a fix round.
- The remote branch is behind your head: push, then watch again; not a fix round.
- The remote branch has commits your head lacks: someone else pushed code this session didn't verify. Stop: `STATUS: NEEDS_OWNER pull request #<n>: its head <sha7> has commits this session didn't verify`.

When the shas match, act on the last line:

| Last line | Next |
| --- | --- |
| `CHECKS: PASS sha=<sha>` | Step 7, with that sha copied exactly |
| `CHECKS: FAIL sha=<sha> <names>` | Step 6 |
| `CHECKS: MISSING sha=<sha> <names>` | `STATUS: NEEDS_OWNER pull request #<n>: required check <name> never reported; check the name in the config` |
| `CHECKS: PENDING sha=<sha> <names>` | Watch once more. Pending again: `STATUS: BLOCKED pull request #<n>: the checks are still running after two waits` |
| `CHECKS: ERROR <reason>` | `STATUS: BLOCKED pull request #<n>: gh api failed: <reason>` |

Exit 64: fix your call from the usage it prints. Exit 66, `gh` missing: BLOCKED with `gh api failed: gh isn't on PATH`.

Done when the watch ended in PASS, or in a status line from the table.

## 6. Fix a failing check

A fix round is one pushed fix, or one CI re-run, followed by one watch. Count the rounds from 1. Watching again after the head moved or a PENDING stop isn't a round.

First count: when the config's fix rounds are used up and a check still fails, stop before debugging: `STATUS: BLOCKED pull request #<n>: <check> still fails after <k> fix rounds`. Otherwise:

1. Call the Skill tool with `debugging`, starting at its "A failing CI check" section. Its report names the cause and the fix.
2. Infrastructure, low base rate: re-run the failed jobs, with the run id from the check's details link: `gh api -X POST repos/{owner}/{repo}/actions/runs/<run id>/rerun-failed-jobs`. This counts as a round. Note the check's details link first: the sha stays, so the old failure shows until the link changes. Poll `watch-checks.sh --max-wait 0` every half minute (up to an hour) until it does, then watch as usual.
3. Infrastructure with a high base rate, or a CI host incident: stop with `STATUS: BLOCKED pull request #<n>: <check> fails from <the outage or incident>, not from this change`.
4. Anything else needs a code fix: under build, an implementer makes it and a fresh reviewer reviews it, as build's step 2 does; you write no code. Run alone, make it as debugging says.
5. Run the config's checks for the changed files; commit `fix: <what the fix changes>` and push.
6. Add a line to the description's Fix rounds block: check, cause, fix. PATCH the body.
7. Write `Ship: round <k> — <check> — <one-line cause>` to the ledger, then go back to step 5.

Done when the next watch passes, or a BLOCKED line is printed.

## 7. Merge

In order:

1. The base config says `Merge: wait`: `STATUS: NEEDS_OWNER pull request #<n> is ready; the config says a person merges (Merge: wait)`.
2. The caller named something that waits for the owner: `STATUS: NEEDS_OWNER pull request #<n> is ready; it waits for the owner: <the item>`.
3. The diff against the base (`git diff origin/<base>...HEAD`, at the sha the watch passed on) touches an item on the always-wait list, any CI configuration file (in the GitHub case, `.github/workflows/`), branch protection, or the five merge fields in `.claude/project.md` (they govern every later merge): `STATUS: NEEDS_OWNER pull request #<n> is ready; it changes <what the diff changes>`. Write it as a noun phrase: from the item (such as "the columns of data.csv"), or "CI configuration", "branch protection" or "the config's merge rules". This holds under any merge policy.
4. Otherwise merge, with the sha from the last `CHECKS: PASS` line:

```
bash <this skill's folder>/scripts/merge-pr.sh --method <method> <n> <sha> <check> [<check>...]
```

| Result | Next |
| --- | --- |
| `MERGED #<n> <sha>` | Step 8 |
| `NOT MERGED #<n>: the head moved ...` | Step 5 again; not a fix round |
| `NOT MERGED #<n>: the required checks are not all passing (...)` | Step 5 again |
| `NOT MERGED #<n>: GitHub refused the merge: <reason>` | `STATUS: BLOCKED pull request #<n>: GitHub refused the merge: <reason>` |

Done when the script printed `MERGED`, or a status line from this step is printed.

## 8. Clean up and report

1. Remove the worktree (`git rev-parse --show-toplevel`) only when it sits under `<git common dir>/dev-skills/wt/`: run `git worktree remove <path>` from outside it. When git refuses, it holds files that exist nowhere else: leave it and name them. Leave any other worktree.
2. Leave the branch and stay where you are; switching branches and pulling are the caller's job.
3. Under build, write `Ship: <the status line>` to the ledger first.
4. End your final message with the status line, alone on the last line. After a merge it is `STATUS: DONE pr=<n>`; only then, just before that line and unless the caller is retro, the session's prompt says `run-phases.sh started this session`, or this session is a chained run (by build's [chaining.md](../build/references/chaining.md), "When it runs"), write: `Next: run /dev-skills:retro <n> in a fresh session, to turn this merge's lessons into checks and standards.`

Done when, under build, the ledger holds that line, and the status line ends the message.

## Hard limits

- **Never force-push.** On a rejected push, stop as step 4 says.
- **Never delete a branch.** Leave it for the owner or the host.
- **Never edit, skip or weaken a test, snapshot or check to make it pass.** Fix the code, or stop with BLOCKED and the failing check.
- **Merge only through `merge-pr.sh`, never GitHub's auto-merge.** It checks again at the exact sha; follow its result in step 7.

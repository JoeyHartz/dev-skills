---
name: ship
description: Use when a finished branch should become a merged pull request; when asked to ship, open or merge a pull request, release, or bump the version; when build reaches its last step; and when the checks on a pull request ship opened are failing.
---

# Ship

Turn a finished branch into a merged pull request: bump the version, write the description, open the pull request, watch the required checks, fix what fails, and merge through a script that checks again right before merging. The project's commands and policies come from `.claude/project.md`.

Routes below are GitHub's, read through the REST API with `gh api`. On other hosts, use the routes they document.

## What the caller hands you

When build or another caller runs ship, it hands over:

- the material for the description: what a person can now do, the Rulings, the parked items, verify's report word for word, and anything that waits for the owner;
- the lines to fill with the pull request number, such as a progress log's `Pull request:` line;
- whether the work stopped early;
- the base branch, when it isn't the config's default branch;
- its ledger, when build is the caller.

When build called you, write these lines to its ledger as they happen: `Ship: pr #<n> opened`, `Ship: round <k> — <check> — <one-line cause>`, and `Ship: <the status line>`.

Every status line below ends ship, wherever it comes: write `Ship: <the status line>` to the ledger, then print the line alone, last, as step 8 does.

Run alone, ship gathers the material itself: the commits, the diff, and any issue or request the branch names.

Resuming, when the caller says so or the ledger holds `Ship:` lines for this branch: run steps 1 to 4 as usual, then step 5, counting the rounds the ledger holds. An earlier `Ship: STATUS:` line other than DONE doesn't stop you.

## 1. Read the config and check the branch is ready

1. Fetch the base: `git fetch origin <base>`.
2. Read the merge rules from the base branch's config, `git show origin/<base>:.claude/project.md`: `Merge`, `Merge method`, `Changes that always wait for the owner`, `Fix rounds before stopping on a failing check` and `Required checks on pull requests`. A branch can't loosen its own merge rules, so the branch's copy of these fields doesn't count. When the base has no config, read them from the branch and treat Merge as `wait`. A missing `Merge method` means `merge`; missing fix rounds means 3.
3. Read everything else from the branch's config: Checks, Versioning, Features.
4. The required checks are the names exactly as GitHub shows them. Leave out notes such as "(runs on every push)". `none` or an empty field means no required checks.
5. Check the branch: it isn't the base or the default branch, and `git status --porcelain` prints nothing.
6. Check verify's report: it comes from this session and covers the current head. When it doesn't, or there is none, call the Skill tool with `verify`.

Done when you hold the five merge fields from the base, the branch is clean and not the default, and verify's report covers the head.

## 2. Version

Follow [references/versioning.md](references/versioning.md). It picks the level from the config's rules, edits every version file, and gives the `Version:` line for the description.

When a version isn't `major.minor.patch`, change nothing. Carry on to open the pull request with the reason in the Version section, fill the caller's lines, then stop with `STATUS: NEEDS_OWNER pull request #<n>: the version <version> in <file> isn't major.minor.patch`.

Done when the bump is committed as `chore: release <version>`, or the `Version:` line says why nothing changed; and the config's static checks pass on the new head.

## 3. Write the description

Follow [references/pr-description.md](references/pr-description.md). Write it to `<git common dir>/dev-skills/ship/<branch, with every / turned into ->.md`, where `git rev-parse --git-common-dir` gives the common dir. It's never committed.

Done when you have a title, and the file has every section the reference lists and passes its checks.

## 4. Push and open the pull request

1. Push: `git push -u origin <branch>`. A rejected push, here or at any later push, means someone else pushed code this session didn't verify. Leave the branch as it is and stop: before the pull request exists, `STATUS: NEEDS_OWNER branch <branch>: the remote has commits this session didn't verify`; after, `STATUS: NEEDS_OWNER pull request #<n>: its head <sha7> has commits this session didn't verify`, with the remote head from `git fetch origin <branch>`.
2. Look for an open pull request for this branch: `gh api "repos/{owner}/{repo}/pulls?head={owner}:<branch>&state=open" --jq '.[].number'`.
3. With none, open one: `gh api -X POST repos/{owner}/{repo}/pulls -f title=<title> -f head=<branch> -f base=<base> -F body=@<file> --jq .number`. Add `-F draft=true` when the caller stopped early.
4. With one open, update it: `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -f title=<title> -F body=@<file>`. Keep what a person added to its body, as the reference says.
5. Fill each line the caller named with `#<n>`. Commit `docs: link pull request #<n>` and push. Skip this when there are no lines.
6. When the caller stopped early, stop here. The caller prints its own status line.

Done when the pull request exists with the description as its body, the caller's lines carry its number on the pushed head, and the ledger has `Ship: pr #<n> opened`.

## 5. Watch the checks

With no required checks, stop: `STATUS: NEEDS_OWNER pull request #<n>: the config lists no required checks, so nothing proves it safe to merge`.

Otherwise run, from the repo:

```
bash <this skill's folder>/scripts/watch-checks.sh <n> <check> [<check>...]
```

It can run for an hour. Run it in the background where your tools allow. Where they don't, pass a `--max-wait` under the tool's time limit and run it again on each PENDING or MISSING until an hour has passed; together those runs count as one wait, and the last run's line goes to the table. When the command was stopped before it printed a `CHECKS:` line, run it again with a shorter `--max-wait`; that is neither a wait nor a fix round.

It follows the head and prints one line per check, then a `CHECKS:` line. First compare the line's sha with `git rev-parse HEAD`. When they differ, run `git fetch origin <branch>`:

- The remote branch is your head: GitHub hadn't caught up with the push. Watch again; not a wait and not a fix round.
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

Exit 64: fix your call from the usage it prints. Exit 66 means `gh` is missing: BLOCKED with `gh api failed: gh isn't on PATH`.

Done when the watch ended in PASS, or in a status line from the table.

## 6. Fix a failing check

A fix round is one pushed fix, or one CI re-run, followed by one watch. Count the rounds from 1. Watching again after the head moved, or after a PENDING stop, isn't a round.

First count: when the config's fix rounds are used up and a check still fails, stop before debugging: `STATUS: BLOCKED pull request #<n>: <check> still fails after <k> fix rounds`. Otherwise:

1. Call the Skill tool with `debugging`, starting at its "A failing CI check" section. Its report names the cause and the fix.
2. Infrastructure, with a low base rate: re-run the failed jobs, with the run id from the check's details link: `gh api -X POST repos/{owner}/{repo}/actions/runs/<run id>/rerun-failed-jobs`. This counts as a round. Note the check's details link first: the sha stays the same, so the old failure can still show, but a re-run gets a new link. Run `watch-checks.sh --max-wait 0` every half minute until the link changes, for up to an hour, then watch as usual.
3. Infrastructure with a high base rate, or an open incident on the CI host: a fix here can't help. Stop: `STATUS: BLOCKED pull request #<n>: <check> fails from <the outage or incident>, not from this change`.
4. Anything else needs a code fix. Under build, an implementer makes it and a fresh reviewer reviews it, as build's step 2 does; you write no code. Run alone, make the fix as debugging says.
5. Run the config's checks for the changed files on this tree. Commit `fix: <what the fix changes>` and push.
6. When the fix changes what was or wasn't checked, update the description's Not checked section and PATCH the body.
7. Write `Ship: round <k> — <check> — <one-line cause>` to the ledger, then go back to step 5.

Done when the next watch passes, or a BLOCKED line is printed.

## 7. Merge

Check, in this order:

1. The base config says `Merge: wait`: `STATUS: NEEDS_OWNER pull request #<n> is ready; the config says a person merges (Merge: wait)`.
2. The caller named anything that waits for the owner: `STATUS: NEEDS_OWNER pull request #<n> is ready; it waits for the owner: <the item>`.
3. The diff against the base (`git diff origin/<base>...HEAD`; step 5 made sure HEAD is the sha the watch passed on) touches an item on the always-wait list, any CI configuration file (in the GitHub case, `.github/workflows/`), or branch protection: `STATUS: NEEDS_OWNER pull request #<n> is ready; it changes <the item, or "CI configuration" or "branch protection">`. This holds whatever the merge policy says.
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

1. Find the worktree: `git rev-parse --show-toplevel`. Remove it only when it sits under `<git common dir>/dev-skills/wt/`: run `git worktree remove <path>` from outside it. When git refuses, the worktree holds files that exist nowhere else: leave it and name them in the report. Any other worktree belongs to someone else; leave it.
2. Leave the branch, and stay where you are: switching branches and pulling the base is the caller's job.
3. Write `Ship: <the status line>` to the ledger.
4. End your final message with the status line, alone on the last line. After a merge it is `STATUS: DONE pr=<n>`.

Done when the status line is the last line of the message.

## Hard limits

- **Never force-push.** A rejected push means someone else pushed: stop with NEEDS_OWNER, as step 4 says.
- **Never delete a branch.** Leave it after the merge; the owner or the host cleans up.
- **Never edit, skip or weaken a test, snapshot or check to make it pass.** Fix the code through a fix round, or stop with BLOCKED and the failing check as evidence.
- **Merge only through `merge-pr.sh`.** It checks again at the exact sha. When it won't merge, follow its result in step 7.
- **Never turn on GitHub's auto-merge.** Watch with `watch-checks.sh` and merge with `merge-pr.sh`.

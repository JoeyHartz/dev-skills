---
name: ship
description: Use when a finished branch should become a merged pull request; when asked to ship, open or merge a pull request, release, or bump the version; when build reaches its last step; and when the checks on a pull request ship opened are failing.
---

# Ship

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Turn a finished branch into a merged pull request: bump the version, describe it, open it, watch and fix the required checks, and merge through a script that checks again.

Routes below are GitHub's REST API via `gh api`; on other hosts, use theirs. Without a shell or `gh`, give the owner the version level, the pull request text, and the push and pull request commands; the watch and the merge are theirs. The `STATUS:` lines below are parsed by the phase runner: write them exactly, slots filled in.

## What the caller hands you

A caller such as build hands over: the description material (what a person can now do, the Rulings, the parked items, verify's report word for word, anything that waits for the owner); the lines to fill with the pull request number, such as a progress log's `Pull request:` line; whether the work stopped early; the base branch when it isn't the default; and its ledger, if it keeps one. Write `Ship: pr #<n> opened`, `Ship: round <k> — <check> — <cause>`, `Ship: merged #<n> <full sha>`, `Ship: post-merge <RUNS line>` and, last, `Ship: <the status line>` to that ledger as they happen.

Run alone, ship gathers the material itself: commits, diff, and any issue or request the branch names.

Resuming (the caller says so, or the ledger holds `Ship:` lines for this branch): a `Ship: merged` or `Ship: post-merge` line, or a `merged at` status, means the pull request is merged and steps 1 to 4 would open a second one. Go straight to step 8, with the full sha from that line, else from step 1's item 6. Otherwise run steps 1 to 4, then step 5, counting the ledger's rounds; an earlier `Ship: STATUS:` other than DONE doesn't stop you.

## 1. Read the config and check the branch

1. `git fetch origin <base>`.
2. Read the merge rules from the base's config, `git show origin/<base>:.claude/project.md`, so a branch can't loosen its own rules: `Merge`, `Merge method`, `Changes that always wait for the owner`, `Fix rounds before stopping on a failing check` and `Required checks on pull requests`. With no config on the base, read them from the branch and treat Merge as `wait`. Defaults: method `merge`, 3 fix rounds.
3. Read Checks, Versioning (with its `Deploys:` line) and Features from the branch's config.
4. The required checks are the names as GitHub shows them, without notes like "(runs on every push)". `none` or empty means none.
5. The branch isn't the base or the default branch, and `git status --porcelain --untracked-files=no` is empty. Untracked files may be the owner's: leave them out of every commit and name them in the report. An uncommitted change to a tracked file: `STATUS: BLOCKED branch <branch>: uncommitted changes to <files>`.
6. Check this head isn't merged already, as a cut-off run may have merged it: `gh api "repos/{owner}/{repo}/pulls?head={owner}:<branch>&state=closed" --jq '.[] | select(.merged_at and .head.sha == "<head sha>") | "\(.number) \(.merge_commit_sha)"'`. A line means it is: go to step 8 with that number and sha.
7. Verify's report comes from this session and covers the current head, or a head whose later commits change only the progress log; otherwise call the Skill tool with `verify`.
8. When a check in the report fails, find the cause (the debugging skill's method helps) and fix it as the caller's workflow does; commit `fix: <what it changes>` and verify again. That isn't a fix round. When it can't be fixed: `STATUS: BLOCKED branch <branch>: <check> fails in verify`. When the caller stopped early, carry the report as it is and go on.

## 2. Version

Follow [references/versioning.md](references/versioning.md): it picks the level, edits every version file, and gives the `Version:` line. When a version isn't `major.minor.patch`, or the base released after the branch forked, change nothing: open the pull request (a draft when the caller stopped early) with the reason in the Version section, fill the caller's lines and remove any section it named (as step 4 item 5 does), then stop with the line versioning.md gives. After a bump, the config's static checks pass on the new head. When the config's `Release trigger` makes this merge a release and verify's report neither ran the full suite nor left it to a required check, call the Skill tool with `verify`, saying the change is a release.

## 3. Write the description

Follow [references/pr-description.md](references/pr-description.md). Write it to `<git common dir>/dev-skills/ship/<branch, with / turned into ->.md`, outside the commits. After drafting, call the Skill tool with `prose` on it, as the caller, and name its fixed parts, which stay word for word: the `##` headings in their order, the bold labels (`**Door:**`, `**Blast radius:**`, `**Rollback:**`, `**Before:**`, `**After:**`, `**Left untouched:**`), the `Version:` line, the `- None.` lines, the caller's section and the collapsed `<details>` blocks. Write back the text it returns. Of its notes, fix a specific with no source from the caller's material, or cut it; a gap it names stays out of the body. Without the skill, read pr-description.md's Shape list as the check.

Merge danger gets a `**Rollback:**` line when the project deploys: `Deploys:` names something other than `none`, or, with no `Deploys:` line, a workflow run on pushes to the default branch (`.github/workflows/` on GitHub) deploys.

## 4. Push and open the pull request

When a session merges the base into the branch (the owner asks, or a fix round needs it) and that conflicts, follow [references/merge-conflicts.md](references/merge-conflicts.md).

1. `git push -u origin <branch>`. A rejected push, now or later, means someone else pushed code this session didn't verify. Leave the branch and stop: before the pull request exists, `STATUS: NEEDS_OWNER branch <branch>: the remote has commits this session didn't verify`; after, `STATUS: NEEDS_OWNER pull request #<n>: its head <sha7> has commits this session didn't verify`, with the remote head from `git fetch origin <branch>`.
2. Find an open pull request: `gh api "repos/{owner}/{repo}/pulls?head={owner}:<branch>&state=open" --jq '.[].number'`.
3. None: `gh api -X POST repos/{owner}/{repo}/pulls -f title=<title> -f head=<branch> -f base=<base> -F body=@<file> --jq .number`, adding `-F draft=true` when the caller stopped early.
4. One open: `gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -f title=<title> -F body=@<file> --jq .draft`, keeping what a person added. When it prints `true` (a draft) and the caller didn't stop early, mark it ready for review before step 5: `gh pr ready <n>`; where that is refused (a session that refuses GraphQL), the route the refusal or the session's instructions name for it, else the host's own REST route when it documents one. When neither works, stop with `STATUS: NEEDS_OWNER pull request #<n> is a draft: mark it ready for review, then run ship again`.
5. Fill each line the caller named with `#<n>`, or in the form it gave, and remove any section it named; commit `docs: link pull request #<n>` and push.
6. When the caller stopped early, stop here: it prints its own status line.

## 5. Watch the checks

With no required checks: `STATUS: NEEDS_OWNER pull request #<n>: the config lists no required checks, so nothing proves it safe to merge`.

Otherwise run, in the background since it can take an hour:

```
bash <this skill's folder>/scripts/watch-checks.sh <n> <check> [<check>...]
```

Where background runs aren't possible, pass a `--max-wait` under the tool's time limit and rerun on PENDING or MISSING until an hour has passed; that counts as one wait. A run stopped before its `CHECKS:` line is rerun with a shorter `--max-wait`, not counted.

Compare the `CHECKS:` line's sha with `git rev-parse HEAD`. When they differ, `git fetch origin <branch>`: the remote is your head (GitHub lags), watch again; the remote is behind, push and watch again; the remote has commits you lack, stop with step 4's "head has commits this session didn't verify" line. None of these is a fix round.

When the shas match:

| Last line | Next |
| --- | --- |
| `CHECKS: PASS sha=<sha>` | Step 7, with that sha |
| `CHECKS: FAIL sha=<sha> <names>` | Step 6 |
| `CHECKS: MISSING sha=<sha> <names>` | `STATUS: NEEDS_OWNER pull request #<n>: required check <name> never reported; check the name in the config` |
| `CHECKS: PENDING sha=<sha> <names>` | Watch once more; pending again: `STATUS: BLOCKED pull request #<n>: the checks are still running after two waits` |
| `CHECKS: ERROR <reason>` | `STATUS: BLOCKED pull request #<n>: gh api failed: <reason>` |

Exit 64: fix the call from its usage line. Exit 66: `STATUS: BLOCKED pull request #<n>: gh api failed: gh isn't on PATH`.

## 6. Fix a failing check

A fix round is one pushed fix or one CI re-run, then one watch. When the config's rounds are used up and a check still fails: `STATUS: BLOCKED pull request #<n>: <check> still fails after <k> fix rounds`. Otherwise:

1. Find the cause; the debugging skill's "A failing CI check" section is a good start.
2. Infrastructure with a low base rate: re-run the failed jobs (`gh api -X POST repos/{owner}/{repo}/actions/runs/<run id>/rerun-failed-jobs`, the run id from the check's details link). Note that link first: the sha stays the same, so poll `watch-checks.sh --max-wait 0` every half minute (up to an hour) until it changes, then watch as usual.
3. A frequent infrastructure failure or a CI host incident: `STATUS: BLOCKED pull request #<n>: <check> fails from <the outage or incident>, not from this change`.
4. Anything else: make the code fix as the caller's workflow does, run the config's checks for the changed files, commit `fix: <what it changes>` and push.
5. Add a line (check, cause, fix) to the description's Fix rounds block and PATCH the body; write the ledger line; go back to step 5.

## 7. Merge

In order:

1. The base config says `Merge: wait`: `STATUS: NEEDS_OWNER pull request #<n> is ready; the config says a person merges (Merge: wait)`.
2. The caller named something that waits for the owner: `STATUS: NEEDS_OWNER pull request #<n> is ready; it waits for the owner: <the item>`.
3. The diff against the base (`git diff origin/<base>...HEAD`, at the passing sha) touches an always-wait item, CI configuration (`.github/workflows/` on GitHub), branch protection, or the five merge fields: `STATUS: NEEDS_OWNER pull request #<n> is ready; it changes <what the diff changes>`, as a noun phrase such as "CI configuration".
4. Otherwise merge with the sha from the last `CHECKS: PASS` line, only through this script, which checks again at that exact sha (not GitHub's auto-merge):

```
bash <this skill's folder>/scripts/merge-pr.sh --method <method> <n> <sha> <check> [<check>...]
```

| Result | Next |
| --- | --- |
| `MERGED #<n> <sha>` | Write `Ship: merged #<n> <sha>`, then step 8 |
| `NOT MERGED #<n>: the head moved ...` | Step 5 again; not a fix round |
| `NOT MERGED #<n>: the required checks are not all passing (...)` | Step 5 again |
| `NOT MERGED #<n>: GitHub refused the merge: <reason>` | `STATUS: BLOCKED pull request #<n>: GitHub refused the merge: <reason>` |

## 8. Watch the merge, clean up and report

1. Watch the workflow runs the merge started, at its exact commit: a failure there reaches the default branch and whatever deploys from it. Run it as step 5 runs its watch, with 30 minutes in place of an hour, then write `Ship: post-merge <RUNS line>`:

```
bash <this skill's folder>/scripts/watch-runs.sh <merge sha>
```

2. Remove the worktree (`git rev-parse --show-toplevel`) only when it sits under `<git common dir>/dev-skills/wt/`, with `git worktree remove <path>` from outside it. When git refuses, it holds files that exist nowhere else: leave it and name them.
3. Sweep the branches, so merged work doesn't pile up: `git fetch origin <base>`; of the pull request's head branch and the `<branch>-task-<N>` branch of each ledger task, for each that `git merge-base --is-ancestor <branch> <merge sha>` says the merge holds, `git branch -d <branch>` (it refuses unmerged work). List the rest for the owner: the branch you're on (stay there; switching and pulling are the caller's job), remote branches, branches a squash or rebase merge left unheld, and any branch git refused.
4. Write `Ship: <the status line>`, then end on it, alone on the last line. A failed run is reported, not fixed: after the merge, a revert or a follow-up is the owner's call.

| RUNS line | Status line |
| --- | --- |
| `RUNS: PASS` or `RUNS: NONE` | `STATUS: DONE pr=<n>` |
| `RUNS: FAIL sha=<sha> <names>` | `STATUS: BLOCKED pull request #<n> merged at <sha7>, but <names> failed after the merge` |
| `RUNS: PENDING sha=<sha> <names>` | `STATUS: BLOCKED pull request #<n> merged at <sha7>; <names> still running after <m> minutes` |
| `RUNS: ERROR <reason>` | `STATUS: BLOCKED pull request #<n> merged at <sha7>; gh api failed: <reason>` |
| Exit 64 | Fix the call from its usage line |
| Exit 66 | `STATUS: BLOCKED pull request #<n> merged at <sha7>; gh api failed: gh isn't on PATH` |

## Firm limits

From the house rules: no force push (see step 4), no deleting a branch with unmerged work or a remote branch (step 8 lists them), no editing, skipping or weakening a test, snapshot or check to make it pass, and no merge except through `merge-pr.sh`.

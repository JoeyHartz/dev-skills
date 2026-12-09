# Git steps for a security audit

Read the first section when the target is a pull request, the second when step 5 sets reproducers aside, and the third before step 7. A pull request is audited and fixed in temporary worktrees, so the owner's own checkout stays untouched. For any other target, the stash and the fixes happen in the owner's checkout.

## A pull request target

1. Read the pull request through `gh api` (the REST API) only: `gh api repos/{owner}/{repo}/pulls/<n>` gives `.base.ref`, `.head.ref`, `.head.sha`, `.head.repo.full_name` and `.base.repo.full_name`; `gh api repos/{owner}/{repo}/pulls/<n>/files` gives its files.
2. It is a fork when `.head.repo.full_name` differs from `.base.repo.full_name`, or is null (the fork was deleted).
3. Read the config from the base branch, never from the pull request: `git fetch origin <base ref>`, note `git rev-parse FETCH_HEAD` as `<base commit>`, then `git show <base commit>:.claude/project.md`. Its `Checks` commands are the ones you run. Use `<base commit>` rather than `origin/<base ref>`: in a single-branch clone the fetch makes no `origin/<base ref>`.
4. Check the pull request out in a temporary detached worktree, outside the owner's checkout: `git fetch origin pull/<n>/head`, then `git worktree add --detach <dir> FETCH_HEAD`, with `<dir>` a new empty directory (for example from `mktemp -d`). Work only in `<dir>` from here on. The diff is `git diff --merge-base <base commit>` there.
5. For a fork, run nothing from the pull request (no tests, no install, no build, no setup command) until the owner says yes to running the fork's code. Without that yes, trace each probe in the code, write `- Test: none — the owner didn't approve running the fork's code` for each finding, cap its confidence at 3/5, and say so under `Not checked:`.
6. For a pull request from this repo, or a fork the owner approved, run the config's `Set up the test environment` command in `<dir>` when the tests need it.
7. At the end of the run, after the reproducers made in `<dir>` are stashed (below), run `git status --porcelain` in `<dir>`. When it lists no reproducer and no other work, only files a test run left, remove the worktree with `git worktree remove --force <dir>`. When it lists work, stash or commit that first. A stash is shared by every worktree of the repo, so it survives the removal.

Done when the audit ran in `<dir>`, the owner's checkout shows no change in `git status`, and `git worktree list` no longer shows `<dir>` once the run ends.

## Set reproducers aside

Run this at the end of step 5, in the tree where the reproducers were made, only when there are reproducer files:

```
git stash push --include-untracked -m 'security-audit reproducers <head sha7> <YYYY-MM-DD HH:MM>' -- <each reproducer path>
```

- Name every path. An empty path list takes the owner's own uncommitted work too.
- The time in the message keeps each run's message unique. Leave a reproducer stash from a run on another commit alone; one from this commit is handled as step 5 says.
- To find a stash later, look in `git stash list` for the entry whose message matches the report's `Reproducers:` message exactly. Never use a remembered `stash@{<n>}`: the numbers shift with every new stash.

Done when `git status --porcelain` lists none of the reproducer files, and `git stash list` shows the message the report prints.

## Before step 7: where fixes go

- **A fork's pull request:** the report only. Fix nothing, and tell the owner the fixes belong to the fork's author.
- **A pull request from this repo:** fixes go on the pull request's own branch, in a new worktree `<dir>`:
  1. `git fetch origin <head ref>`, and note `git rev-parse FETCH_HEAD` as `<head commit>`. Use it rather than `origin/<head ref>`, which a single-branch clone doesn't make.
  2. When `git worktree list` shows `<head ref>` checked out anywhere (the owner's checkout, or an earlier run's worktree), stop and ask the owner where the fixes go.
  3. With no local branch `<head ref>`: `git worktree add --no-track -b <head ref> <dir> <head commit>`. When the fixes are pushed, push with `git push -u origin <head ref>` so the branch tracks the pull request's branch.
  4. With a local branch `<head ref>`: when `git merge-base --is-ancestor <head ref> <head commit>` succeeds, it is behind or equal, so fast-forward it with `git branch -f <head ref> <head commit>`. When `git merge-base --is-ancestor <head commit> <head ref>` succeeds, it is ahead, so keep it. Otherwise it has diverged: stop and ask the owner. Then `git worktree add <dir> <head ref>`.
  5. Once the fixes are committed and the reproducers left are stashed, remove the worktree as in the first section, step 7.
- **Any other target:** fixes go on the current branch when it isn't the default branch. On the default branch, create `security-fix/<short target>` from where you are and commit there. When that branch exists from an earlier run, add the run's head sha7: `security-fix/<short target>-<sha7>`. Leave every branch in place, an earlier run's too.

Then, in that tree:

1. Restore the run's stash once: find the entry in `git stash list` whose message matches the report's `Reproducers:` message exactly, and `git stash pop` that entry.
2. For each finding asked for, in turn: make the fix, run its test file alone and see it pass, then commit the fix and its test together.
3. After the last asked fix, when reproducers are left, set them aside again as above, with a fresh message, and print that message.

Done when each asked fix is committed with its test on the branch named above, and the reproducers left are in a stash whose message you printed, or none are left.

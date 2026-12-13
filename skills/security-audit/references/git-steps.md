# Git steps for a security audit

Optional. Read the section you need: auditing a pull request, setting reproducers aside, or placing fixes. They keep the owner's checkout untouched and failing tests off the default branch; a simpler way that does the same is fine.

## A pull request target

1. Read the pull request with `gh api repos/{owner}/{repo}/pulls/<n>`: `.base.ref`, `.head.ref`, `.head.sha`, `.head.repo.full_name`, `.base.repo.full_name`; `/pulls/<n>/files` lists its files.
2. It is a fork when `.head.repo.full_name` differs from `.base.repo.full_name`, or is null.
3. Read the config from the base branch, so the pull request can't choose its own checks: `git fetch origin <base ref>`, note `git rev-parse FETCH_HEAD` as `<base commit>`, then `git show <base commit>:.claude/project.md`. Read the saved threat model the same way (`git show <base commit>:<its path>`), so the pull request can't choose its own facts or accepted risks.
4. Check it out in a temporary detached worktree: `git fetch origin pull/<n>/head`, then `git worktree add --detach <dir> FETCH_HEAD`, with `<dir>` from `mktemp -d`. The diff is `git diff --merge-base <base commit>` there.
5. A fork runs nothing until the owner says yes (house rules, Safety). Without that yes, trace each probe in the code and give each finding `Test: none — the owner didn't approve running the fork's code`.
6. When the run ends and any reproducers are stashed, remove the worktree with `git worktree remove --force <dir>`, after copying the updated threat model out to the owner's checkout or into the report, since it goes with the worktree. A stash is shared by every worktree, so it survives.

## Set reproducers aside

In the tree where the reproducers were made:

```
git stash push --include-untracked -m 'security-audit reproducers <head sha7> <YYYY-MM-DD HH:MM>' -- <each reproducer path>
```

Name every path: an empty path list takes the owner's own uncommitted work too. To find the stash later, match its message in `git stash list`; `stash@{<n>}` numbers shift.

## Where fixes go

- **A fork's pull request:** the report only.
- **A pull request from this repo:** its own branch, in a new worktree. Fetch `<head ref>` and note `FETCH_HEAD` as `<head commit>`. When `<head ref>` is already checked out somewhere, or a local `<head ref>` has diverged from `<head commit>`, ask the owner. Otherwise create or fast-forward the local branch and `git worktree add <dir> <head ref>`.
- **Any other target:** the current branch when it isn't the default; else a new `security-fix/<short target>` branch (add the sha7 if that name exists).

Then restore the run's stash once (`git stash pop` the entry whose message matches), fix and commit each asked finding with its test, and stash the reproducers left under a fresh message.

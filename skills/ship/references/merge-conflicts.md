# Merge conflicts

Read this when a merge of the base into a branch, or of a parallel task's branch into the phase branch, stops on conflicts. It resolves each hunk by what each side meant, since picking a side by position loses one side's work.

1. **See the state.** `git status` and `git diff --name-only --diff-filter=U` name the conflicted files; `git log --merge -p -- <file>` shows the commits on both sides.
2. **Read why each side changed the hunk:** the commit messages, the pull requests and the issues behind them. With many conflicts, one subagent can return only each side's intent; in app mode, read them yourself.
3. **Resolve each hunk to keep both intents where possible.** Invent no new behaviour: a resolution that does something neither side did is a guess, and no check will say so. Where both can't stand, take the side that matches the merge's goal and note the trade-off in the merge commit.
4. **Stop and ask when the intents clash on an owner decision** (risk, money, scope, a public contract). Leave the merge unresolved, name each hunk and the two intents, and take the owner's choice. In a build run, write a Ruling for a plan-level clash and stop for the owner's.
5. **Abort when the owner asks, or when the merge was a mistake** (the wrong branch, a base the owner didn't mean): `git merge --abort`. Nothing is lost, because the branch is as it was.
6. **Run the config's checks** and fix what the merge broke, then commit the merge. Merge the base in; never rebase the branch and force-push it (house rules).

App mode: there is no shell to resolve in, so give each resolved hunk as text with the file, the two intents and the choice, for the owner to apply.

# Parallel groups

Read this at build's step 2 when the plan marks a group of tasks parallel.

For a group the plan marks parallel, give each implementer its own worktree: the harness's worktree tool when it has one (it cleans up what it makes), else `git worktree add <git common dir>/dev-skills/wt/task-<N> -b <branch>-task-<N>`. Check each starts from the commit you expect (`git -C <worktree> rev-parse HEAD`), since a tool may start from the remote's default branch. Worktrees still share ports, databases and caches: give each worker its own in the dispatch, or run the clashing step one at a time. Dispatch them together and review each. Merge them into the phase branch one at a time in plan order, running the static and unit checks after each. A conflict means the plan's file lists were wrong: write a Ruling, resolve it with the second task's implementer by [merge-conflicts.md](../../ship/references/merge-conflicts.md), and run the rest in order.

---
name: build
description: Use when the owner asks to build, execute or run a written implementation plan or phase plan; when a phase session starts with a plan already written; and when resuming such a build after a break or a compacted context.
---

# Build

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Carry out a plan with subagents. You are the controller: you dispatch one fresh implementer per task, review each task, rule on what the plan didn't settle, verify, and hand the branch to ship. By default you write no feature code yourself, so your context stays free for coordinating the whole phase.

Read `.claude/project.md` first: Checks for commands, Workflow for model tiers, merge policy and the changes that always wait for the owner, Domain and docs for the docs steps.

## The ledger and when to stop

Keep a ledger at `<git common dir>/dev-skills/<plan file name>/ledger.md` (`git rev-parse --git-common-dir`). It sits in git's own folder, so it's never committed and every worktree sees it. Write to it as things happen: it's what you read first after a compacted context. Keep its lines short and consistent; resume looks for these:

- `BASE <sha>`, once, before the first task.
- `Task <N>: dispatched (<model>, base <sha7>)` and `Task <N>: complete (<sha7>..<sha7>, review clean | <K> parked)`.
- `Ruling: <what> — <why> — <cost if wrong>` for each call the plan didn't settle.
- `Task <N>: parked — <finding> — Ruling: <why the code stands>` and `Task <N>: minor — <one line>`.
- `Verify: <one line>` and the `Ship:` lines ship writes.

The ledger, task reports and runner logs live only on this machine; a new cloud session works from the progress log and the pull request instead.

Work straight through the tasks: while work is owed, take the next step rather than announcing it, because a turn that only says what comes next stalls an unattended run. Stop early only for:

1. **An owner decision:** the next step is on the config's "always wait" list, or the brief and the code disagree on something the owner decided.
2. **A dead end:** every way forward is a guess, after [handling-reports.md](references/handling-reports.md).
3. **A broken environment:** a check the plan depends on can't run here, and no task can proceed without it.
4. **A full context:** past about 70% before the final review. Finish the task in progress, then go to step 5 with a draft pull request.

Anything else becomes a Ruling and the work goes on. One item (a dispatch, a check, a merge) that fails three tries with nothing new to change is stop condition 2, a dead end, because a fourth try of the same thing rarely changes the result; the fix loop keeps its own count.

## 1. Prepare

1. Read the plan whole, and the ledger if it exists. When it has `Ship: STATUS: DONE pr=<n>`, print that line and stop (in a chained run whose ledger has no `Chain:` line yet, run step 5's Chain item first). On `Ship: merged`, `Ship: post-merge` or a `merged at` status, go to step 5's Ship item: ship resumes after the merge. Otherwise resume from the first task not marked complete.
2. **Check producers and consumers** (skip when the ledger has `BASE`). For each task that consumes what an earlier one produces (the plan's Interfaces lines, or a file one creates and another reads), compare the two: a name, shape or path that differs passes both task reviews and breaks only when they meet. Per mismatch, write `Ruling: <Task A> produces <x>, <Task B> consumes <y> — <the correction> — <cost if wrong>` to the ledger before the first dispatch, and pass it to both implementers.
3. Work on a branch for this phase, not the default branch. With parallel groups, this branch is where the group worktrees merge.
4. Run the config's static and unit checks once, so a failure you inherit isn't blamed on task 1. In a new project with no checks yet, the first task sets them up; note that as a Ruling.
5. Write `BASE` to the ledger and make a task list item per plan task.
6. **Size the run.** A plan with a few small, low-risk tasks (a pattern the code already has, nothing touching data, security or the always-wait list) costs more to dispatch than to build. Judge it: when it's small, write `Ruling: small plan — run in this session — <why>` and do each task yourself in step 2, following its brief, with the same ledger lines. Step 3's review is then the only review.

## 2. Run each task

Take the tasks in plan order and finish one before starting the next. Each task gets its own review, however small, because a later task built on an unreviewed mistake costs far more to unpick; step 3's whole-branch review comes on top. The exception: consecutive tasks that are each a small edit of one shape (the same rename or field in each file) can go to one implementer as a batch with one review, since a dispatch each costs more than the edits; send each task's brief, and write a `dispatched` and a `complete` line per task naming the shared range.

1. **Extract the brief:** `bash <this skill's folder>/scripts/task-brief.sh <plan> <N> <ledger dir>` writes the task's text plus the plan's Global Constraints to `task-<N>-brief.md` and prints the path. Send that, not the whole plan: the implementer stays focused and can't drift into other tasks.
2. **Record the base** (`git rev-parse HEAD`) on the `dispatched` line.
3. **Dispatch the implementer** on the task's model tier with [implementer.md](references/implementer.md): the brief path, the report path (`task-<N>-report.md` beside it), the interfaces earlier tasks produced, and any Ruling or parked finding that touches this task. Tag each fact you pass on `(verified: <command, or path:line>)` or `(belief)`, and write a negative as `my search found none (<the search>)`: an untagged guess reads as fact, and the implementer builds on it. Not the history of earlier tasks.
4. **Handle the report.** It's a claim: on DONE, read the diff and re-run the focused check the report names yourself (or the config's fast checks). Save your own long output to a file in the ledger folder and keep only its command, exit status, counts and path. Otherwise follow [handling-reports.md](references/handling-reports.md).
5. **Review it:** `bash <this skill's folder>/scripts/review-package.sh <base> HEAD <ledger dir>/task-<N>-diff.md`, then a fresh reviewer with [task-review.md](references/task-review.md), handed files rather than a pasted diff.
6. **Fix loop.** On a spec miss or a Must or Should finding, resume the same implementer with the findings word for word and re-review only the fix. Three rounds is the default; after that a fresh implementer on the strongest tier gets one more, then rule on what's left and park it. Nice findings go to the ledger as minors.
7. **Complete:** write the completion line, naming the review's outcome, and tick the task.

Outside a small plan, resume the implementer rather than fixing code yourself: a controller's fix skips the task review.

**Parallel groups.** For a group the plan marks parallel, give each implementer its own worktree: the harness's own worktree tool when it has one, since it tracks and cleans up what it makes, else `git worktree add <git common dir>/dev-skills/wt/task-<N> -b <branch>-task-<N>`. Check each starts from the commit you expect (`git -C <worktree> rev-parse HEAD`), because a tool may start from the remote's default branch instead. Worktrees still share ports, databases and caches: give each worker its own in the dispatch, or run the clashing step one task at a time. Dispatch them together, and review each. Merge them into the phase branch one at a time in plan order, running the static and unit checks after each. A conflict means the plan's file lists were wrong: write a Ruling, resolve it with the second task's implementer by [merge-conflicts.md](../ship/references/merge-conflicts.md), and run the rest in order.

## 3. Review the whole branch

Call the Skill tool with `review` on the branch against `BASE`, with the brief and plan as the spec, pointing it at the plan's Review Focus and the ledger's minors and parked findings. Fix its Must and Should findings in one wave, one implementer per cluster of findings with one cause, each handed its findings and errors word for word and each re-reviewed. Clusters with unrelated causes can run as a parallel group; then check their edits don't overlap and run the full checks, because two fixes that pass alone can break together. Anything left gets a Ruling. A finding that offers options with none recommended is parked, its Ruling naming the options for the owner, and the merge goes on.

## 4. Verify

Call the Skill tool with `verify` for the whole diff, even when the tests already ran: it picks the checks the diff needs and writes the report the pull request carries. When the project has living docs and the docs close-out task didn't already run them clean, call the Skill tool with `living-docs`. Write `Verify: <one line>` to the ledger.

## 5. Ship and hand off

1. **Progress log.** Append this phase's entry from [progress-log-template.md](../shape/references/progress-log-template.md), creating the log from it when needed: what shipped, every Ruling, what's parked, what the next phase must know. Write `Pull request: pending` and the `Status:` (`DONE`, or `BLOCKED` or `NEEDS_OWNER` with the reason). When the entry is already on the branch, update it instead of adding a second. Commit it on the branch; it reaches the default branch through the merge.
2. **Ship.** Call the Skill tool with `ship` (saying it is resuming when the ledger holds `Ship:` lines), handing it: what a person can now do, the Rulings, what's parked, verify's report word for word or that verify didn't run, anything that waits for the owner, the `Pull request:` line to fill, whether you stopped early, the base branch when it isn't the default, and the ledger. When you stopped early, ship opens a draft and stops; otherwise it merges.
3. **Chain.** Only when this is a chained run (its prompt has the line `Chain: on`; [chaining.md](references/chaining.md)'s "When it runs"), follow chaining.md with `--after phase` before the status line.
4. **Status line.** End on exactly one status line, alone on the last line (house rules: its format is parsed). Print ship's when it printed one; otherwise, after an early stop, your own: `STATUS: BLOCKED <what stops the work>` or `STATUS: NEEDS_OWNER <the decision needed>`. In a chained run, chaining's `STATUS: NEEDS_OWNER chain:` line takes its place on a chain failure.

## Without subagents

With no subagent tool, say up front that you'll build one task at a time in this session, and run each inline from its brief as a small plan runs. Review each as a separate pass with [task-review.md](references/task-review.md) and label it a self-review, in your final message and in the completion line (`review clean (self-review)`): the author misses what a fresh reviewer catches, and the owner decides whether that's enough. With no shell or repo, give the code as files or a patch with their paths, not claimed tested, and give the owner the kickoff from the brief's How to work section to run the rest in Claude Code.

## Running phases automatically

When the owner asks to run a brief's phases automatically from a terminal, give them this, with the skill's folder as an absolute path:

```
bash <this skill's folder>/scripts/run-phases.sh <brief path>
```

It starts each phase in a fresh `claude -p` session, waits for the merge, pulls the default branch and starts the next; it stops on any status other than DONE and carries on from the progress log when run again. `--retro` adds a retro after each phase; `--help` lists the rest. In a cloud session, a chained run needs no terminal: README.md's "Running a chained program in the cloud" has the kickoff prompt, which carries `Chain: on`.

---
name: build
description: Use when the owner asks to build, execute or run a written implementation plan or phase plan; when a phase session starts with a plan already written; and when resuming such a build after a break or a compacted context.
---

# Build

Carry out a plan with subagents. You are the controller: you dispatch one fresh implementer per task, review each task, rule on what the plan didn't settle, verify, and hand the branch to ship. You write no feature code yourself; that keeps your context for coordination across the whole phase. A small plan (step 1.5) is the exception: you build it in this session.

Read `.claude/project.md` first: Checks for commands, Workflow for model tiers, merge policy and the changes that always wait for the owner, Domain and docs for the docs steps.

## The ledger and when to stop

Keep a ledger at `<git common dir>/dev-skills/<plan file name>/ledger.md` (find the directory with `git rev-parse --git-common-dir`). It sits inside git's own folder, so it's never committed and every worktree sees it. Write to it as things happen, not at the end: it's what you read after a compacted context, before anything else.

Ledger lines:

- `BASE <sha>` once, before the first task.
- `Task <N>: dispatched (<model>, base <sha7>)`, `Task <N>: complete (<sha7>..<sha7>, review clean | <K> parked)`.
- `Ruling: <what> — <why> — <cost if wrong>` for every call the plan didn't settle.
- `Task <N>: parked — <finding> — Ruling: <why the code stands>`.
- `Task <N>: minor — <one line>` for findings left to the final review.
- `Verify: <one line of verify's result>` once verify has reported.
- `Background <label>: dispatched` just before you dispatch any subagent in the background, and `Background <label>: returned` as soon as its report arrives, before you read it. The label is a short name of your own without a colon, such as `task 3 implementer`. While a label is dispatched and not returned, the stop hook lets the turn end to wait for it.

Work straight through every task. Stop the session early only for one of these four:

1. **An owner decision:** the next step is on the config's "always wait" list, or the brief and the code disagree on something the owner decided.
2. **A dead end:** a blocker where every way forward is a guess, after the steps in [handling-reports.md](references/handling-reports.md).
3. **A broken environment:** a check the plan depends on can't run here, and no task can proceed without it.
4. **A full context:** past about 70% before the final review. Finish the task in progress, then go to step 5 with a draft pull request.

Anything else becomes a Ruling and the work goes on.

## 1. Prepare

1. Read the plan whole. If the ledger already exists, read it. When it has `Ship: STATUS: DONE pr=<n>`, print that line and stop; in a chained run ([chaining.md](references/chaining.md)'s "When it runs") whose ledger has no `Chain:` line yet, run step 5's Chain sub-step first. Otherwise resume from the first task not marked complete.
2. Make sure you're on a branch for this phase, never the default branch. If the plan has parallel groups, the base branch is where group worktrees will merge.
3. Run the config's static and unit checks once, so a failure you inherit isn't blamed on task 1.
4. Write `BASE` to the ledger, and create a task list item per plan task.
5. **Size the run.** When the plan has three tasks or fewer (the docs close-out not counted) and none names the strongest tier, it is a small plan: write `Ruling: small plan — run in this session — <the task count>` to the ledger. In step 2 you then do each task yourself, following its brief, with the same ledger lines; you dispatch no implementer and no task reviewer, and step 3's review is the only review.

Done when the branch exists, the baseline checks have run with their output read, and the ledger has BASE.

## 2. Run each task

For each task in plan order, finish all seven steps before starting the next task's first step. The task review is the gate that keeps a later task from building on an earlier mistake, so every task gets its own, however small; the whole-branch review in step 3 comes on top of it.

1. **Extract the brief.** Run `bash <this skill's folder>/scripts/task-brief.sh <plan> <N> <ledger dir>`. It writes the task's text plus the plan's Global Constraints to `task-<N>-brief.md` and prints the path. The brief is the single source of requirements; never send the whole plan.
2. **Record the base:** `git rev-parse HEAD`, as `Task <N>: dispatched` in the ledger.
3. **Dispatch the implementer** with the model tier the task names, using [implementer.md](references/implementer.md). The dispatch carries the brief path, the report path (`task-<N>-report.md` beside it), the interfaces earlier tasks produced that the brief can't know, and any Ruling or parked finding that touches this task. It doesn't carry the history of earlier tasks.
4. **Handle the report.** On DONE, check the diff exists and the tests it names ran. On any other status, follow [handling-reports.md](references/handling-reports.md).
5. **Review the task.** Run `bash <this skill's folder>/scripts/review-package.sh <base> HEAD <ledger dir>/task-<N>-diff.md` and dispatch a fresh reviewer with [task-review.md](references/task-review.md): the brief, the report and the package, never the diff pasted inline.
6. **Fix loop.** On a spec miss or any Must or Should finding, resume the same implementer with the findings word for word, then re-review only the fix diff. Up to three rounds; a fourth goes to a fresh implementer on the strongest tier. Still open after that: rule on each finding and park it in the ledger. Nice findings go to the ledger as minors and never enter the loop.
7. **Complete:** write the completion line and tick the task. A completion line names the review's outcome, `review clean` or `<K> parked`; until the review is in, the task is still open.

Outside a small plan, you never fix code yourself in this session: a controller fix skips review. Resume the implementer instead.

**Parallel groups.** For a group the plan marks parallel, give each implementer its own worktree (`git worktree add <git common dir>/dev-skills/wt/task-<N> -b <branch>-task-<N>`), dispatch them in one message, and review each as above. Then merge them into the phase branch one at a time in plan order, running the static and unit checks after each merge. A merge conflict means the plan's file lists were wrong: write a Ruling, resolve it with the implementer whose task came second, and run the group's tasks in order next time.

Done when every task has a completion line in the ledger naming its review outcome, and every Ruling made so far is in the ledger.

## 3. Review the whole branch

Call the Skill tool with `review` on the branch against `BASE`, with the brief and plan as the spec. Point it at the plan's Review Focus and the ledger's minors and parked findings.

Fix its Must and Should findings in one wave: one implementer per finding cluster, each re-reviewed. Anything left gets a Ruling.

Done when the review's Must and Should findings are fixed or carry a Ruling in the ledger.

## 4. Verify

Call the Skill tool with `verify`, even when an implementer or you already ran the tests: it decides which checks the whole diff needs and writes the report the pull request carries. It chooses the checks from the config's Checks and Features sections and reports what ran. When the project has living docs and the plan's docs close-out task didn't already run them clean, call the Skill tool with `living-docs` now. Write `Verify: <one line of verify's result>` to the ledger; the stop hook refuses to end the session without it.

Done when verify's report, in its `Verified: / Stopped at: / Not run:` form, shows every chosen check passed, or names what couldn't run here and why, and the ledger has its `Verify:` line.

## 5. Ship and hand off

1. **Progress log.** Append this phase's entry using the template in [progress-log-template.md](../shape/references/progress-log-template.md), creating the log from that template when it doesn't exist yet: what shipped, every Ruling from the ledger, what's parked, and what the next phase must know. Write `Pull request: pending`, and `Status: DONE` when the work is complete, or `BLOCKED` or `NEEDS_OWNER` and the stop reason when you stopped early. When this phase's entry is already committed on the branch, update it instead of appending a second one, and keep its `Pull request:` line. Commit it on the branch. Leave the Status as written: the entry reaches the default branch only through the merge.
2. **Ship.** Call the Skill tool with `ship`, saying it is resuming when the ledger holds `Ship:` lines. Hand it the description material (what a person can now do, the Rulings, what's parked, verify's report word for word or that verify didn't run, and anything that waits for the owner), the progress log's `Pull request:` line to fill, whether you stopped early, the branch the pull request merges into when it isn't the default, and the ledger. Ship opens the pull request. When you stopped early it opens a draft and stops there; otherwise it watches the checks, fixes failures and merges.
3. **Status line.** End your final message with exactly one status line, alone on the last line. When ship printed a status line, print that one. Otherwise, when you stopped early and ship stopped after opening the draft, print your own, one of:

```
STATUS: BLOCKED <one line: what stops the work>
STATUS: NEEDS_OWNER <one line: the decision needed>
```

Ship's lines take the same three shapes, starting `STATUS: DONE pr=<number>`, `STATUS: BLOCKED` or `STATUS: NEEDS_OWNER`. The phase runner reads this line. When there's no runner, it tells the owner the same thing.
4. **Chain.** When this session is a chained run (chaining is the default; [chaining.md](references/chaining.md)'s "When it runs" says when), follow chaining.md with `--after phase` before printing the status line. On a failure it ends with its own `STATUS: NEEDS_OWNER chain:` line in place of that status line, still the only one.

Done when ship has finished, the progress log entry is in the pull request or ship's status line says why there is none, exactly one status line is printed, and, in a chained run, the `Chain:` line is printed just before it or that line is chaining's `STATUS: NEEDS_OWNER chain:` line.

## Running phases automatically

When the owner asks to run a brief's phases automatically, give them the command to run in a terminal at the repo root, with this skill's folder written out as an absolute path:

```
bash <this skill's folder>/scripts/run-phases.sh <brief path>
```

It starts each phase with `claude -p` in a fresh session, waits for the pull request to merge, pulls the default branch, and starts the next. With `--retro`, only when the owner asks for retros, it also runs a retro session after each merged phase and waits for the retro's pull request to merge. It stops on any status other than DONE, and carries on from the progress log when run again. Run it with `--help` for its options. It runs outside this session on purpose: each phase gets a whole context of its own.

In a cloud session, a chained run needs no terminal: each session schedules the next step itself and the next session starts on its own. README.md's "Running a chained program in the cloud" has the kickoff prompt to paste into the first session.

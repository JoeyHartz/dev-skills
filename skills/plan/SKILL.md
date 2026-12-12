---
name: plan
description: Use when turning a brief, spec or phase into an implementation plan; when asked to plan a phase, write a plan or break work into tasks; and at the start of a phase session, before any code is written.
---

# Plan

Write the plan for one phase: the set of decisions an implementer can't make alone. A good plan lets a fresh subagent build each task from the task's own text, and lets a reviewer check the result against the same values. Everything else, the implementer decides.

Read `.claude/project.md` first: Workflow says where briefs, plans and progress logs live, whether the plan pauses for approval, and the model tiers; Checks says which commands prove what; Domain and docs says what each task must update.

## 1. Read what's true now

In this order:

1. **The progress log,** whole, then the last entry's "For the next phase" again. Rulings there bind this plan.
2. **The brief:** this phase's point, Decisions already made, Anti-goals, Domain words and Global constraints.
3. **The code as built.** Earlier phases may have named things differently from the brief, or left helpers to reuse. Dispatch Explore subagents to map the files this phase touches; ask for function signatures, data shapes and the nearest existing pattern to copy, with paths.

When the code and the brief disagree, the code is the truth: plan against the code, and write a Ruling.

When the program has no brief (a one-session change), the request and the owner's answers are the spec. Call the Skill tool with `shape` first when the change needs owner decisions nobody has made yet.

Once you've read the brief (or the request), run the gate in [design-gate.md](references/design-gate.md) before you cut tasks: a phase that changes what people see needs a prototype answer. When the gate stops, it writes no plan, commits a progress log entry and ends on its status line.

Done when you can name every file this phase creates or changes and the existing function or pattern each one builds on, and the gate has passed, or it stopped with its status line on the last line.

## 2. Fix the names, words and shapes

Write the Global Constraints section: the brief's Global constraints copied word for word, then this phase's own constraints. These are the values two subagents would otherwise invent differently:

- **Names:** files, functions, classes, routes, options, keys, permissions, events, CSS classes, test files and test data prefixes.
- **Data shapes:** every stored field and every response, with types, limits and what "empty" looks like.
- **Wording:** every string a person reads, written out in full and checked against the voice file.
- **Rules:** the behavior the brief states, made exact (dates, rounding, ordering, who may see what).

Done when no task needs a name, shape or string the plan doesn't give.

## 3. Cut the tasks

One task is one reviewable change that leaves the suite passing: a data change, a route, a screen, an email. Order them so each builds on the ones before. Cut each task as a vertical slice (data, logic and screen for one behavior). When several tasks need the same new data model or helper, that foundation is its own first task.

Each task gets the fields in [plan-template.md](references/plan-template.md): Model, Files, Interfaces (Consumes, Produces), and steps that start with a failing check, run it, implement, run the checks, update the docs for exactly what changed, and commit. When the project has living docs, tasks leave the living docs to the close-out task, which updates them once for the whole phase.

**Parallel groups.** Mark tasks that can run at the same time as a group only when all three hold: the interfaces between them are fixed in this plan, their file lists don't overlap, and neither consumes what the other produces. Group members run in separate git worktrees and merge in plan order. When any of the three is unclear, leave the tasks sequential.

**Model tier** per task, from the config's tiers: the strongest for data models, security, tricky rules and anything the brief calls design judgment; mid-tier for mechanical changes that follow a pattern already in the code.

When the project has living docs, the last task is the docs close-out: it calls the Skill tool with `living-docs`, re-running it at most the config's fix rounds until its report shows `Docs check: pass` or `not run` with the reason, and every remaining problem under `Left as is:` or `For the owner:`; then it runs the full suite.

Done when every point of this phase in the brief maps to a task, and every task's Files and Interfaces are filled.

## 4. Review Focus and Rulings

**Review Focus:** the five inputs most likely to break for real users that the spec doesn't spell out. For each, the input, what must happen, and which task's tests cover it. Think about repeats, reverts, empty and huge values, markup and odd characters, permission edges, time zones and dates, and what an earlier phase left in the data.

**Rulings:** every call this plan makes that the brief didn't settle, each as `Ruling: <what> — <why> — <cost if wrong>`. The build session copies them into the progress log.

Done when Review Focus has five items, each tied to a task, and every judgment call in the plan is a Ruling.

## 5. Check the plan

Read the plan once as the implementer of each task would, with only that task and the Global Constraints in hand:

- **Coverage:** every point of the phase and every Global constraint is met by some task.
- **Placeholders:** no "TBD", "similar to Task N", "add appropriate handling" or step without a concrete action. Write the thing out.
- **Consistency:** each name, shape and string is spelled the same everywhere; each Consumes matches an earlier Produces or existing code.
- **Proportion:** the plan fits the phase. A task that needs the whole codebase in its head is two tasks; a task with one trivial step merges into its neighbor.
- **Size:** the plan, the code each task reads, and the reviews fit in one session. If not, split the phase and tell the owner.

Fix what fails. Done when each check passes.

## 6. Save and hand on

Save the plan where the config says plans live, named `<date>-<program>-phase-<N>-<name>.md`, and commit it on the phase branch.

If the config's Plan review is `pause`, show the owner the Rulings and Review Focus and wait. If it's `pr`, carry on: the plan is reviewed in the pull request.

Then call the Skill tool with `build` with the plan's path.

Done when the plan is committed and the build has started, or the owner has been asked to approve it.

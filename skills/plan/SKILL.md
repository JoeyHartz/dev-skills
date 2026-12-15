---
name: plan
description: Use when turning a brief, spec or phase into an implementation plan; when asked to plan a phase, write a plan or break work into tasks; and at the start of a phase session, before any code is written.
---

# Plan

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Write the plan for one phase: the decisions an implementer can't make alone. A good plan lets a fresh subagent build each task from that task's own text, and lets a reviewer check the result against the same values. Everything else, the implementer decides.

A change that fits in one or two sessions needs no plan file: a short task list in the pull request description is enough. Write a plan for a phase of a program, or when the owner asks for one.

Read `.claude/project.md` first: Workflow says where briefs, plans and progress logs live, whether the plan pauses for approval, and the model tiers; Checks says which commands prove what; Domain and docs says what each task must update.

## 1. Read what's true now

When this phase is already under way (its progress-log entry has `### Resume`, in the checked-out log or on the pushed branch that build's step 1 item 1 finds, or that branch's entry reads `DONE` and the branch has an open pull request), plan nothing: check out that branch and call the Skill tool with `build` with this phase's plan on that branch (Resume's `Plan:` line names it; on `DONE` ship has removed Resume, so take the plan in the config's plans folder on that branch), since a second plan rebuilds finished tasks and opens a second pull request.

1. **The progress log,** whole, then the last entry's "For the next phase" again. Its Rulings stand unless the owner changes them.
2. **The brief:** this phase's point, decisions already made, anti-goals, domain words and global constraints. With no brief, the request and the owner's answers are the spec; when the change needs owner decisions nobody has made yet, shape is the tool for them. When a task's technical design is still open (an interface, a data model, a failure path), call the Skill tool with `architecture` before cutting tasks, rather than leaving the implementer to invent it.
3. **The code as built.** Earlier phases may have named things differently from the brief, or left helpers to reuse. Explore subagents can map the files this phase touches: ask for signatures, data shapes and the nearest pattern to copy, with paths. With no repo to read, plan against the brief and mark each path provisional.

When the code and the brief disagree, plan against the code and write a Ruling. When something shipped since an earlier decision or Ruling changes its effect (a new guard, check or stored shape), put that to the owner as a question rather than carry it out or override it, since the decision is theirs; with nobody to answer, keep the decision and write a Ruling that names the changed effect for the owner.

**Design check.** When the phase changes what people see, the Design section has no `- Prototype:` line or `none:` line, and the layout or flow is genuinely open, recommend a prototype: ask the owner when one is present, else note it in the plan, and carry on. Reusing an existing pattern, copy-only changes and bug fixes need none. Read [design-gate.md](references/design-gate.md) only for such a UI phase, and for the one case that stops: the config's "always wait" list covers the change and no one is there to answer.

## 2. Fix the names, words and shapes

Write the Global Constraints: the brief's global constraints word for word (reviews check against them), then this phase's own. These are the values two subagents would otherwise invent differently:

- **Names:** files, functions, routes, options, keys, permissions, events, CSS classes, test files and test data prefixes.
- **Data shapes:** every stored field and response, with types, limits and what "empty" looks like.
- **Wording:** every string a person reads, in full, checked against the voice file when there is one.
- **Rules:** the behavior the brief states, made exact (dates, rounding, ordering, who may see what).

Fill the template's **Test seams:** line (existing and higher seams first, as few as possible, so the tests survive a refactor) and its **Safe because:** line (the one fact that makes the change safe, and where the search for callers stopped), so a reviewer can check both. In a new repo, the seams are the ones the first task creates, and the callers are "nothing calls it yet".

## 3. Cut the tasks

One task is one reviewable change that leaves the suite passing: a data change, a route, a screen, an email. Order them so each builds on the ones before, as vertical slices; a foundation several tasks need (a data model, a helper) is its own first task. In a new, empty repository, the first task sets up the stack, the test runner and the first checks. A removal that still has callers, or a wide rename or retype no single slice can land green or whose old form lives on in stored data, goes in three kinds of task so the suite passes after each: `Expand:` adds the new form or replacement beside the old, `Migrate:` moves one batch of callers or records, and `Contract:` removes the old form, first running the search the plan names and showing it finds no caller. A stored shape changes in separate deploys (add the new shape, write both, backfill, switch reads, then drop the old), so old and new code both run on the data at every step. When the old form must outlast this phase (a data migration run after release, an old word users may still type), the plan names the Contract a later phase does, so the old form isn't kept by accident. A feature flag is an Expand whose Contract a later phase does, on a named removal date.

Each task gets the fields and steps in [plan-template.md](references/plan-template.md). The implementer takes every claim about current code as fact, so a claim such as "nothing else calls it" ends with `(checked: <command, or path:line>)`; where a path may move before the task runs, describe the behavior and interface instead. With living docs, tasks leave them to a last close-out task that calls the Skill tool with `living-docs` (up to the config's fix rounds) and then runs the full suite, unless a required check runs it (verify, step 2).

**Parallel groups** only when the interfaces between the tasks are fixed in this plan, their file lists don't overlap, and neither consumes what the other produces. When unsure, keep them sequential.

**Model tier** per task: the strongest for data models, security, tricky rules and design judgment; mid-tier for changes that follow a pattern already in the code.

**Size the plan to the project.** Early in a new codebase, a plan may spell out more: there is no pattern yet to copy. In an established codebase, keep it short; implementers read the code, so name the pattern to follow rather than writing it out.

## 4. Review Focus and Rulings

**Review Focus:** the riskiest inputs the spec doesn't spell out, usually 3 to 5. For each, the input, what must happen, and which task's tests cover it. Think about repeats, reverts, empty and huge values, markup and odd characters, permission edges, time zones, and what an earlier phase left in the data.

**Rulings:** each call this plan makes that the brief didn't settle, as `Ruling: <what> — <why> — <cost if wrong>`. Build copies them into the progress log.

## 5. Check the plan

Read it once as each task's implementer would, with only that task and the Global Constraints in hand:

- **Coverage:** every point of the phase and every global constraint is met by some task.
- **Placeholders:** no "TBD", "similar to Task N" or step without a concrete action.
- **Consistency:** each name, shape and string is spelled the same everywhere; each Consumes matches an earlier Produces or existing code.
- **Proportion:** a task that needs the whole codebase in its head is two tasks; a one-step task merges into its neighbor. When the plan, the code it reads and the reviews won't fit one session, split the phase and tell the owner.

## 6. Save and hand on

Save the plan where the config says plans live, as `<date>-<program>-phase-<N>-<name>.md`, and commit it on the phase branch. When the config's Plan review is `pause`, show the owner the Rulings and Review Focus and wait; when it's `pr`, carry on, since the plan is reviewed in the pull request. When two reviewers read the plan, a technical point both agree on and a check confirms is settled; ask the owner only the real choices (risk, money, scope), since a question with one right answer wastes their attention. Then call the Skill tool with `build` with the plan's path.

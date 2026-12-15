# Plan template

Copy into `<plans directory>/<date>-<program>-phase-<N>-<name>.md`. Keep the `## Global Constraints` and `### Task <n>:` headings exactly as written: build's task-brief.sh finds each task and its constraints by them, so a wide change's tasks keep the prefix: `### Task <n>: Expand: <what>`, `### Task <n>: Migrate: <batch>`, `### Task <n>: Contract: <what>`. Every other section is optional; leave out what this phase doesn't need, and keep it short where the code already shows the way.

````markdown
# <Program> phase <N>: <name>

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** <What a person can do when this phase ships, in the brief's words.>

**Architecture:** <Three to six bullets: where the new code lives, what existing code it builds on, how the parts talk. Name files.>

**Tech stack:** <Languages, frameworks, test tools, as the config names them.>

**Test seams:** <the interfaces the tests go through: existing and higher seams first, as few as possible; in a new repo, the ones the first task creates>

**Safe because:** <the one fact that makes the change safe> Callers searched up to: <where the search stops: wire formats, stored data, flags; in a new repo, nothing calls it yet>

**Spec:** <path to the brief>, phase <N>, and Global constraints. Progress log: <path> (read phase <N-1>'s "For the next phase").

## Global Constraints

Copied word for word from the brief (none when there is no brief):

<the brief's Global constraints, unchanged>

This phase's own constraints:

- **Names fixed by this plan.** <Files, functions, routes, keys, permissions, events, test files, test data prefixes.>
- **Data shapes.** <Every stored field and response: types, limits, empty values.>
- **Wording.** <Every string a person reads, in full.>
- **The rules.** <The behavior made exact.>

## Rulings (to go in the progress log)

1. Ruling: <what> — <why> — <cost if wrong>

## Review Focus

The riskiest inputs the spec doesn't spell out, usually 3 to 5.

1. **<Input>:** <what must happen>. Tests in Task <n>.
2. ...

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| <path> | Create / Modify | <one line> |

## Parallel groups

<"None: tasks run in order." or, for each group: "Tasks 3 and 4: fixed interfaces (<names>), disjoint files, merge 3 then 4.">

---

### Task 1: <name>

**Model:** <strongest | mid-tier>, because <one line>.

**Files:**
- Create: <paths>
- Modify: <paths>
- Test: <paths>

**Interfaces:**
- Consumes: <existing or earlier-task functions and shapes, with signatures>
- Produces: <new functions, routes, shapes, with signatures; later tasks rely on exactly these>

- [ ] **Step 1: Failing check.** <The test, with inputs and expected outputs written out.>
- [ ] **Step 2: Run** `<command>`. Expected: the new check fails, for the reason the feature is missing.
- [ ] **Step 3: Implement.** <Only the decisions the implementer can't make alone: the pattern to copy, the trap to avoid. A claim about current code ends `(checked: <command, or path:line>)`.>
- [ ] **Step 4: Run** `<commands>`. Expected: pass.
- [ ] **Step 5: Docs.** <Exactly which glossary terms and docs pages outside the living docs change, or `none`. With living docs, leave every entry, fact, code note, stamp and the coverage report to the close-out task's `living-docs` call.>
- [ ] **Step 6: Commit** `<type(scope): message>`.

### Task <last>: Docs close-out and the full suite

<Only when the project has living docs: call the Skill tool with `living-docs` once, and again at most the config's fix rounds, committing the files each run hands back before the next. Done when its report shows `Docs check: pass`, or `not run` with the reason, and every remaining problem is under `Left as is:` or `For the owner:`. Then the full suite, unless a required check runs it (verify, step 2).>
````

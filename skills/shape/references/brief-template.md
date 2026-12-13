# Brief template

Copy into `<specs directory>/<date>-<program>-design.md`. Keep the `Progress log:` line and the numbered `## Phases` list in this shape: the phase runner and next-step.sh read them. Keep the line shapes under `## Approaches` and `## Already built or rejected` too, so a reader finds the pick and the earlier work at a glance. Write `none` under a section with nothing to say, so a reader knows it was considered. Number points so plans and reviews can cite them ("Decision 4", "Constraint 2").

````markdown
# <Program name>

Status: <shaping | approved | building | done>
Progress log: <path from the repository root to the progress log beside this file>

## Goal

<Two or three sentences: who this is for, what they can do afterwards that they can't now, and why it matters now.>

## Approaches

<The two or three real ways to build it from shape's step 2, one line each, then exactly one Picked line: the owner's pick. When only one way is sensible, the others are the ones you dropped, each with why it doesn't fit.>

- <name>: <what it is> — <its main trade-off>
- <name>: <what it is> — <its main trade-off>
- Picked: <name> — <why>

## Already built or rejected

<Optional: the one section left out, not written `none`, when step 1 found nothing. What the idea asks for that the code already does, or that the project tried and dropped, with what the owner decided about it.>

- Already built: <what> — <where, as a path or a decision record>
- Already rejected: <what> — <the source that rejected it, and why>

## Design

<The Design section shape's design part filled, in the form of the design skill's references/design-section.md, its `## Design` heading dropped; or one of that file's `none:` lines. Write `none: no change to what people see.` only when it isn't true that the idea changes a file people see (markup, templates, style sheets, components, screens, and the images and fonts they load); when that's unclear, the design part runs and Explore decides.>

## Decisions already made

Owner decisions. A plan or a builder never reopens these; a conflict with the code is a question for the owner. A `Waiting on` item isn't decided yet: it becomes a decision once the answer is recorded here.

1. **<Decision>.** <What, and why.>
2. **<A decision only someone else can make>.** Waiting on <who>: <questionnaire path>. <What waits for the answer; no phase builds on it until then.>
3. ...

## Builder's calls

Choices left to the plan and the builder, with any limits on them.

1. <For example: "table layout for the import preview, as long as it works at phone width">

## Anti-goals

What this program deliberately won't do, so nobody builds it by accident.

1. <For example: "no bulk delete from an import">

## How to work

<Copy from the defaults below and adjust. This is what each phase session reads first.>

Each phase is one session and one pull request. In order:

1. **Plan.** Call the Skill tool with `plan` for the phase. The plan names this brief as its Spec, copies Global constraints word for word, and reads the progress log's "For the next phase" first.
2. **Build.** Call the Skill tool with `build` with the plan. Subagents write the code; the session coordinates, reviews and verifies.
3. **Finish.** Write the progress log entry; build calls ship, which opens the pull request, watches the checks and merges; end with build's status line, alone on the last line.

Sizing: one task is one reviewable change (a data change, a route, a screen, an email). Each task lists the exact names, keys, routes and wording it creates, starts with a failing check, and updates the docs for what it changed.

If a session runs long: past about 70% of the context before the final review, finish the task in progress, bring the progress log entry up to date (build already writes it after each task), and build hands the branch to ship, which opens the pull request as a draft, so the next session can resume.

## Domain words

New or changed glossary terms this program uses. Already saved to the glossary during shaping.

| Word | Meaning | Changes to existing entries |
| --- | --- | --- |
| **<Term>** | <meaning> | <New, or what it replaces or narrows> |

## Phases

In order; each builds on the ones before.

1. **<Phase name>.** <What it builds, in enough detail that the plan only adds how. Names the screens, data, routes, emails and wording.>
   - Done when: <a check a person can run or see>
2. ...

Not yet specified: <optional; for a big effort, one `- ` line per question in scope but not yet sharp enough to ask. A later round of shaping takes each up when the phases before it have settled enough. Leave it out when there are none.>

## Global constraints

Every phase plan copies this section word for word into its Global Constraints, and every task review checks against it.

1. <For example: "Every new string a visitor reads follows docs/voice.md.">
2. <For example: "Nothing in this program deletes stored data without an Erasure request.">
````

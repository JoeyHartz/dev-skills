# The design gate

Read this in step 1, once you've read the brief (or the request), before you cut tasks. A prototype is recommended for some phases that change what people see, never required: this gate decides whether to recommend one, and stops only when the owner reserved the decision.

## 1. Is it a UI phase?

A UI phase changes files people see: markup, templates, style sheets, components, screens, and the images and fonts they load. Tests, docs, specs, config, build scripts and server-only code are not files people see. Judge by the phase's text and the files its tasks would change. When it isn't a UI phase, the gate ends here.

## 2. Is the layout or flow still open?

The gate ends, with nothing to recommend, when any of these holds:

- The Design section (the brief's `## Design`, or a Design section in the request or the plan's Spec) has a `- Prototype: Winner <key>` line, a `- Prototype: declined by the owner` line, or one of the `none:` lines in design's [design-section.md](../../design/references/design-section.md) "Nothing to see".
- The phase reuses a pattern the code already has, changes copy only, or fixes a bug back to the intended look. That's your judgment; say it in the plan's notes in one line.
- The brief or the owner already settled the layout and flow in words.

Otherwise the layout or flow is genuinely open: go to 3.

## 3. Recommend a prototype, then carry on

- **The owner is there:** ask once, leading with your recommendation: a prototype (the prototype skill, or shape's design part for a fuller Design section) before planning, or plan now. They can decline in one answer. On yes, run it and put its `- Prototype:` line in the plan's Spec; on no, plan as usual.
- **No one to answer:** write the recommendation in the plan's notes (`A prototype of <the open question> is recommended before this phase is built.`) and plan as usual.

**The one stop.** When the config's "Changes that always wait for the owner" covers this phase's change to what people see, and no one is there to answer, write no plan. Instead:

1. On the default branch, switch to a new branch first (`<slug>-needs-prototype`, adding `-2` when taken).
2. Add or replace this change's entry in the progress log (the brief's `Progress log:` path, else a new log in the config's progress log folder, from shape's [progress-log-template.md](../../shape/references/progress-log-template.md)). Its heading is `## Phase <N>: <phase name>` and its status line `- Status: NEEDS_OWNER`; under `### For the next phase`, name the open question and that the owner's always-wait list reserves it.
3. Commit only that file, the message written to a file outside the repository (`docs: <the change> needs the owner's design decision`), and push without force. Report a failed push in one line.
4. End on `STATUS: NEEDS_OWNER prototype: <the change> waits for the owner's design decision`, alone on the last line. In a chained run, follow build's [chaining.md](../../build/references/chaining.md) with `--after phase` before printing it, as build's step 5 does.

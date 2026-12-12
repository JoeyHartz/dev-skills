# The design part

Read this when an idea changes what people see (markup, templates, style sheets, components, screens, and the images and fonts they load) and its layout or flow is still open, or when plan calls you for a change's design part. The design part gets the idea a Design section and, when the owner wants one, a prototype answer. A prototype is recommended for a UI idea with open layout questions, never required: the owner can decline in one answer, and the brief goes on without it.

Skip it when voice called you with a copy deck or design with a token deck (the brief's `## Design` gets the deck's `none:` line), and when the idea reuses an existing pattern, changes copy only or fixes a bug: write the matching `none:` line from design's [design-section.md](../../design/references/design-section.md) "Nothing to see".

## The order

Each step is optional; skip one the owner's answers already cover. When a design or prototype call returns, you are still running shape: go on with the next step.

1. **Set up**, when there's no design file and the owner wants one: design's Set up, with shape as the caller. In a new project with no screens yet, a design file is cheap to start and keeps later prototypes consistent; offer it, don't insist.
2. **Explore:** design's Explore guidance (`references/explore.md`) helps you grill on the users, jobs, flow and states inside shape's own rounds. Call design for Explore only when you want its Design section block written for you. Its `none:` line ends the design part.
3. **Prototype, recommended:** ask once, leading with your recommendation, whether to prototype the open layout or flow question. On yes, call the Skill tool with `prototype`, passing the Design section, any pick the owner gave, the next round number, and the uncommitted files shape will commit (as paths to carry). On no, record `- Prototype: declined by the owner` and go on. In a project with no screens yet, a direction prototype (through design's System) is the matching offer.
4. **Record the rounds:** prototype critiques its own rounds; don't call Critique again. Fill `- Prototype:` and `- Critique rounds:` in the forms of design-section.md's "The last two lines". Each critique question other than the pick is a frontier question; one still open when the owner picks reads `not answered`.

With no one to answer and no pick, prototype stops at its hand-over: print the open questions, each with its recommended answer, name the uncommitted files, and write no brief.

## A brief's phase

When asked for the design part of one phase of an existing brief, run only "The order" for that phase. Write the Design section (or the `none:` line) into that brief's `## Design` (add the heading after `## Goal` when missing), and commit only the brief on the current branch, the message written to a file outside the repository: `docs: Design section for Phase <N>: <phase name>`. Name under `For the owner:` the config lines the owner accepted and the files still uncommitted, and tell them to plan the phase again.

## Plan as caller

When plan calls you for a change's design part, run only "The order", write no brief, open no pull request and don't call plan. Return the `## Design` block (or its `none:` line) under the line `Design section for plan; no brief written.`, then a blank line, `For plan to hand the owner:`, and the accepted config lines and uncommitted files, one per line, or `- none`.

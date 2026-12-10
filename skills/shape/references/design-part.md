# The design part

Read this in step 2 when the idea changes a file people see (markup, templates, style sheets, components, screens, and the images and fonts they load), or when that's unclear, and when plan calls you for a change's design part. The design part gets the idea a Design section and a prototype answer before the brief is written. For a UI idea the prototype is required, not recommended.

Skip the design part when voice called you with a copy deck or design with a token deck: step 4 writes the deck's `none:` line in the brief's `## Design`.

A **UI idea** is an idea whose change adds or changes a screen, layout, component or flow a person sees, and none of the nothing-to-see exemptions in design's [design-section.md](../../design/references/design-section.md) applies. design's Explore decides the exemption: its `none:` line means not a UI idea.

Answers and a pick in the prompt, or passed on by a caller, count as the owner's: use them and skip the questions they answer. A standing answer there, such as "take your recommended answer for every other question", answers each `For the owner:` item and each frontier question it covers with its recommended answer, so the design part goes on. Only with no such answer and no one to answer do you print the open questions and stop, as "No one to answer" says.

A design or prototype report is not the end of your reply. When the Skill call returns, you are still running shape, and your next action is the next step below.

## The order

Run these in order. Each design or prototype call says shape is the caller, and its request ends on this line, copied exactly with the next step filled in:

`Shape is the caller and is still running: after your report, go on with shape's design part, <the next step: step 2, Explore | step 3, prototype | step 4, the rounds and the brief | step 4, the rounds and the block for plan | step 4, the rounds and the brief's Design section>. Your report doesn't end the reply.`

Step 4's choice is `the rounds and the brief` when shape writes a new brief, `the rounds and the block for plan` with plan as caller, and `the rounds and the brief's Design section` for a brief's phase.

1. **Set up, when there's no design file.** When neither the config's `Design file` path nor `docs/design.md` holds a file, call the Skill tool with `design` for Set up, saying shape is the caller. Each item under its report's `For the owner:` is a frontier question. When the owner answers them, call the Skill tool with `design` for Set up again with those answers, saying shape is the caller. Set up leaves the design file it writes uncommitted for you: step 5 commits it. When Set up returns, take its `For the owner:` items as above, then go to step 2.
2. **Explore.** Call the Skill tool with `design` for Explore, with the idea and every answer so far, saying shape is the caller. Each item under its report's `For the owner:` is a frontier question; when the owner answers, call Explore again with the answers. When Explore prints a `none:` line, the idea is not a UI idea: that line is the brief's `## Design`, and the design part ends here. Otherwise keep its Design section block for step 4. When Explore returns, take its `For the owner:` items as above, then go to step 3: call prototype.
3. **Prototype.** When the tracked files hold no UI code (markup, style sheets, templates, components), call no prototype: there is no page to host it. Print the open questions, each with its recommended answer in shape's format, and this line for the owner, copied exactly, write no brief and stop:

   `This project has no screens yet. Run the design skill's System first to adopt a design system or pick a direction, then shape this idea again.`

   Otherwise call the Skill tool with `prototype` with the question the Design section leaves: which layout or flow serves the job. Pass the Design section, and say shape is the caller. Pass a pick the owner gave in the prompt, too, and the next round's number: 1 on the first call, else one more than the last round recorded. Name every file shape's step 5 would commit that is still uncommitted (Set up's design file, domain-docs' glossary and decision records, voice's file and its `Check built:` files) as paths to carry. When prototype returns, record its rounds as step 4 says. Then go back to SKILL.md's step 2 and on to the builder check and the brief; with plan as caller, return the block as "Plan as caller" says instead, and for a brief's phase, write it into that brief as "A brief's phase" says.
4. **Each round's critique.** Prototype critiques each round of variants itself and returns its answer block and each round's critique block. Don't call design's Critique a second time. Record each round as "The two lines" below says.

Done when the brief's Design section is ready: Explore's `none:` line, or its block with `- Prototype:` and `- Critique rounds:` filled from prototype's answer; or, with no one to answer, the open questions are printed as "No one to answer" says; or, with no UI code, the open questions and the no-screens line are printed and no brief is written.

## A round's questions

Each question a critique block asks, other than which variant wins, is a frontier question in shape's format, with the critique's recommended answer. The owner answers it in the round, at prototype's hand-over or in your next round. A question still unanswered at a hand-over that doesn't end in a pick (another round, or `Winner: none`) stays on the frontier.

A pick closes the round. A question still unanswered when the owner picks is recorded as `not answered`, leaves the frontier, and the brief doesn't wait for it.

When the owner asks for another round (a new variant, or a mix to see first), prototype builds it and critiques it as one more round. When prototype returns `Winner: none`, the layout question stays on the frontier: ask the owner what to try next, then call prototype again with the Design section, the owner's reasons and that answer, as step 3 says. Number the rounds 1, 2 and on, in the order they ran across the whole design part; the round number you pass keeps prototype's critique blocks in step with it.

## The two lines

Fill the Design section's `- Prototype:` and `- Critique rounds:` lines in the forms of design's [design-section.md](../../design/references/design-section.md), "The last two lines", copied exactly with their slots filled:

- `- Prototype:` takes the answer block's `Winner:`, `Why:` and `Kept on:` values.
- Each `  - Round <n>` line takes its subject from the critique block's subject line and its findings from the block's `Findings:` list. Each answer is the owner's answer to one of the block's questions; a question still open when the round closed reads `not answered`.

Every answer from a critique round goes in the brief: on its round's line, and in the Design section slot it changes (a state, a component, a flow step).

## No one to answer

With no one to answer (a headless run, or the caller says the owner isn't there) and no pick in the prompt or from the caller, prototype stops at its hand-over and returns saying no variant was picked. Print every open question, each with its recommended answer, in shape's format: the design part's, the critique's and the pick question. Write no brief, and stop. Name every file shape's step 5 would commit that is still uncommitted (Set up's design file, domain-docs' glossary and decision records, voice's file and its `Check built:` files).

When Set up writes no design file, or Explore prints no Design section, there's nothing to prototype yet: print their questions with the rest, write no brief, and stop.

## A brief's phase

When shape runs the design part for a phase of an existing brief (plan's gate's progress log entry sends the owner here, or the owner asks for it), run only the design part: read as step 1 says for that phase, then run "The order". Write no new brief, open no pull request and don't call plan.

Write the filled Design section, or Explore's `none:` line, into that brief under `## Design`, in place of what the section held. When the brief has no `## Design`, add it right after `## Goal`. Commit only the brief, on the current branch: write the message `docs: Design section for Phase <N>: <phase name>` to a file outside the repository, then run `git add -- '<brief path>'` and `git commit -F '<message file>' -- '<brief path>'`. Plan's gate finds the section there.

Then print, under `For the owner:`, each design config line the owner said yes to and every other file shape's step 5 would commit that is still uncommitted, one per line, or `- none`, and tell the owner to plan the phase again. With no one to answer, or no UI code, leave the brief unchanged and stop as "The order" says.

Done when the brief's `## Design` holds the section in a commit on the current branch (`git log -1 --format=%s` shows the message) and the `For the owner:` list is printed; or the open questions are printed and the brief is unchanged.

## Plan as caller

When plan calls you for the design part of a change, run only the design part: read as step 1 says for that change, then run "The order". Write no brief, open no pull request and don't call plan.

Return the filled `## Design` block, or the `none:` line under `## Design`, under this line, copied exactly:

`Design section for plan; no brief written.`

After a blank line under the block, write this line, copied exactly, on its own line:

`For plan to hand the owner:`

Under it, list each design config line (`Design file`, `Accessibility target`, `Accessibility check`) the owner said yes to, and every file shape's step 5 would commit that is still uncommitted (Set up's design file, domain-docs' glossary and decision records, voice's file and its `Check built:` files), one per line; with neither, write `- none`. Plan puts the block in the plan's Spec section.

Done when the line, the block and that list are the last thing printed; or, with no one to answer, the open questions are printed as "No one to answer" says.

# Explore

Guidance for grilling on one idea for something people see, before any UI work: who it is for, the job it does, its bounds, its flow, its states and its components. Shape's grilling can use it as a checklist; design's Explore uses it to print a Design section. Facts are found, decisions are asked.

## Facts to find first

Note where each came from:

- the design file: its audiences, viewports, themes, design system, principles and standing decisions;
- the voice file's audience names;
- the screen, route or component the idea touches, or the nearest one for a new screen;
- existing components that could serve;
- the states the code already handles (loading, errors, permissions, empty lists);
- an earlier brief or Design section for the same idea.

In a new project with none of these, the questions below carry more weight, and the recommended answers come from the request and the owner's words.

## What to ask

Ask in rounds, each question with a recommended answer from the facts; skip what is already answered.

1. **Users and the problem:** which audiences; for each, the last time they hit the problem (a story only the owner has: offer a guess, marked as one, for them to replace); the job (functional, emotional, social); the motive; what triggered the idea now.
2. **Bounds:** what must not change, and the success measure and how it will be read.
3. **Flow and states:** the flow, drafted from the code for the owner to confirm; for each of Empty, Loading, Error, Partial, Full and No permission, what the person sees and can do (recommend what the code already does); any state the idea adds, such as offline or a draft.
4. **Components:** each existing one to reuse, and each new one with why the existing one doesn't serve.

The answers fill [design-section.md](design-section.md)'s block, one slot each. A slot no answer fills reads `Open: <the question>`. Replace a real person's name in a story with their audience name, since the block goes into a committed brief.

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
2. **Bounds:** what must not change, and the success measure: the signal that reads it, whether that signal holds personal data, and what you'd do if it falls. A measure with no signal can't be read, and one with no plan for a fall changes nothing.
3. **Flow and states:** the flow, drafted from the code for the owner to confirm. Mark each step known (the code, data or the owner's story shows it) or guessed; a flow not built from research is a draft for the owner to confirm. Include:
   - every way a person arrives (a link, a notification, a search, a redirect, a deep link) and where Back goes from each, as lines under `- Flow:`, because each skips context the main path assumes;
   - steps outside the product (reading docs, searching an error, asking someone) and the failure path, since that is where people give up;
   - for each page, its one job in a sentence (it goes on the page's container line), and whether its headings alone carry each key message, since a message buried in a sentence goes unread.

   Then the states: for each container, its base states by key as design-section.md's "The states" says (recommend what the code already does), then Partial, Full and No permission, and any state the idea adds, such as offline or a draft. For each state, how people get in and out of it: feedback within a second of an action, and progress shown past ten seconds. For each new control, its states (focus, pressed, pending, disabled, success, error) and what triggers each, on its `- Components:` line, since an unlisted state ships unstyled. Then say what the longest and shortest content, translated text and a slow connection do, on the state lines they change, because those break layouts first. [patterns.md](patterns.md) has the default behaviour per component; offer it as the recommended answer.
4. **Components:** each existing one to reuse, and each new one with why the existing one doesn't serve. A component that fits only with an override or a detached copy is a gap, not a fit.

The answers fill [design-section.md](design-section.md)'s block, one slot each. A slot no answer fills reads `Open: <the question>`. Replace a real person's name in a story with their audience name, since the block goes into a committed brief.

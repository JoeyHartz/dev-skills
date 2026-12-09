# The Design section

The Design section is the block Explore writes for one idea: who it is for, the job it does, its bounds, its flow, its states and its components. A caller, such as shape, places it in a brief under `## Design`; alone, Explore prints it just above the report. Explore fills every slot from `- Users and jobs:` through `- Components:`. shape fills `- Prototype:` and `- Critique rounds:`, in the forms under "The last two lines". When an earlier Design section for the idea has them, Explore copies the `- Prototype:` line and the `- Critique rounds:` line, with every `  - Round <n>` line under it, as they are; otherwise it writes them as `none yet`.

The block goes into a committed brief, so it holds no real person's name: `- Last time:` keeps the owner's words with each real person's name replaced by their audience name (`a customer`).

## The block

Copy the labels exactly, in this order:

```
## Design

- Users and jobs:
  - <audience, the design file's name>: <the job this idea does for them: Functional: ..., Emotional: ..., Social: ...>
- Last time:
  - <audience>: <the owner's story of the last time they hit the problem, in the owner's words, each real person's name replaced by their audience name>
- Motive: <why they come to this, in the owner's words>
- Triggered now by: <what made the idea come up now>
- Must not change:
  - <each thing>
- Success measure: <the measure, and how it will be read>
- Flow:
  1. <where it starts>
  2. <each step>
  3. <where it ends>
- States:
  - Empty: <what the person sees and can do>
  - Loading: <...>
  - Error: <...>
  - Partial: <...>
  - Full: <...>
  - No permission: <...>
  - <each state the idea adds>: <...>
- Components:
  - <path of an existing component>: reused
  - <name of a new component>: new. Why it's not enough: <the existing component checked, and why it doesn't serve>
- Prototype: <an earlier section's line, else none yet>
- Critique rounds: <an earlier section's line with its Round lines, else none yet>
```

One line per audience under `- Users and jobs:` and `- Last time:`, and one per thing under `- Must not change:`. The flow has as many numbered steps as the idea has. A slot no answer fills reads `Open: <the question>`, and the question goes under `For the owner:` with its recommended answer.

## The last two lines

shape fills them from prototype's answer block and each round's critique block:

```
- Prototype: Winner <key> (<name>)[, with <parts kept from other variants>]. Why: <the owner's reasons, in their words>. Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
- Critique rounds:
  - Round <n> (prototype/<slug> variants A <name>, B <name>[, ...]): <each finding as "P<rank> <key>: <what's wrong>", joined by "; ", or "no findings">. Owner's answers: <each answer, in the owner's words, joined by "; ", or "not answered">
```

One `  - Round <n>` line per round, in order. A logic prototype's answer fills `- Prototype:` the same way and writes `- Critique rounds: none (a logic prototype)`. Explore still writes both as `none yet` when no earlier section has them.

## The states

Each state line says what the person sees and what they can do:

- **Empty:** nothing is there yet, such as a first visit or a list with no items.
- **Loading:** the content is on its way.
- **Error:** the content or an action failed.
- **Partial:** some of the content came through and some didn't.
- **Full:** more content than fits, such as a long list or a long name.
- **No permission:** the person can't see or do this.

A state the idea adds (such as offline, or a draft) gets its own line after `- No permission:`, named for the state.

## Nothing to see

An idea with nothing for people to see writes no block. Under `## Design` it writes one of these lines instead, copied exactly:

- `none: copy only; the voice skill handles it.`
- `none: a bug fix that restores the approved design.`
- `none: no change to what people see.`
- `none: a token deck is this brief's spec; design's System chose its values.`

# The Design section

The block Explore or shape writes for one idea: who it is for, the job it does, its bounds, its flow, its states and its components. Shape places it in a brief under `## Design`; plan puts it in a plan's Spec. It holds no real person's name: a story keeps the owner's words with each name replaced by the audience name (`a customer`).

## The block

A suggested shape. Plan and shape look up `- Prototype:` (and its `Winner`) and `- Critique rounds:` by name, so keep those two labels.

```
## Design

- Users and jobs:
  - <audience>: <Functional: ..., Emotional: ..., Social: ...>
- Last time:
  - <audience>: <the owner's story, names replaced>
- Motive: <why they come to this>
- Triggered now by: <what made the idea come up now>
- Must not change:
  - <each thing>
- Success measure: <the measure, and how it will be read>
- Flow:
  1. <where it starts>
  2. <each step>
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
  - <new component>: new. Why it's not enough: <the existing one checked>
- Prototype: <see below, or none yet>
- Critique rounds: <see below, or none yet>
```

A slot no answer fills reads `Open: <the question>`. Explore copies `- Prototype:` and `- Critique rounds:` from an earlier section for the idea, else writes `none yet`.

## The last two lines

Filled from prototype's answer block and each round's critique block:

```
- Prototype: Winner <key> (<name>)[, with <parts kept>]. Why: <the owner's reasons>. Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
- Critique rounds:
  - Round <n> (<the critique's subject>): <each finding as "P<rank> <key>: <what's wrong>", joined by "; ", or "no findings">. Owner's answers: <each answer, or "not answered">
```

When the owner declined a prototype: `- Prototype: declined by the owner` and `- Critique rounds: none`. A logic prototype writes `- Critique rounds: none (a logic prototype)`.

## The states

- **Empty:** nothing there yet (a first visit, a list with no items).
- **Loading:** the content is on its way.
- **Error:** the content or an action failed.
- **Partial:** some content came through and some didn't.
- **Full:** more than fits (a long list, a long name).
- **No permission:** the person can't see or do this.

## Nothing to see

An idea with nothing new for people to see writes one of these lines under `## Design` instead of the block. Shape and plan look for them, so write them as they are:

- `none: copy only; the voice skill handles it.`
- `none: a bug fix that restores the approved design.`
- `none: no change to what people see.`
- `none: a token deck is this brief's spec; design's System chose its values.`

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
- Success measure: <the measure>. Signal: <what reads it>, <holds personal data | no personal data>. If it falls: <what you'd do>
- Flow:
  1. <where it starts> (<known | guessed>)
  2. <each step> (<known | guessed>)
  - Arrives from <a link | a notification | a search | a redirect | a deep link>: <where it lands>; Back goes to <where>
- States:
  - <container> (<page | list | table | form | dialog | panel>): <for a page, its one job>
    - Empty: <container>.empty: <nothing here yet: what the person sees and can do>
    - Empty: <container>.empty-filter: <no results for this filter: ...>
    - Loading: <container>.loading: <...>
    - Ready: <container>.ready: <...>
    - Error: <container>.error: <...>
    - Warning: <container>.warning: <the risk, and ...>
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

One `<container>` group per container, each state line starting with its label, then its key. Leave out `.empty-filter` where there's no filter or search, and `.warning` where there's no risk. A slot no answer fills reads `Open: <the question>`. Explore copies `- Prototype:` and `- Critique rounds:` from an earlier section for the idea, else writes `none yet`.

## The last two lines

Filled from prototype's answer block and each round's critique block:

```
- Prototype: Winner <key> (<name>)[, with <parts kept>]. Why: <the owner's reasons>. Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
- Critique rounds:
  - Round <n> (<the critique's subject>): <each finding as "P<rank> <key>: <what's wrong>", joined by "; ", or "no findings">. Owner's answers: <each answer, or "not answered">
```

When the owner declined a prototype: `- Prototype: declined by the owner` and `- Critique rounds: none`. A logic prototype writes `- Critique rounds: none (a logic prototype)`.

## The states

Every container the idea adds or changes (a page, a list or table, a form, a dialog, a panel) gets four base states, because a state nobody listed ships unstyled or shows the wrong thing:

- **Empty:** nothing there. Where a filter or search exists, split it: "nothing here yet" (`.empty`, a first visit: say what goes here and how to add it) and "no results for this filter" (`.empty-filter`: say so and offer to clear it). They need different help, and an error shown as either one hides the failure.
- **Loading:** the content is on its way.
- **Ready:** the content is there and the person can act on it.
- **Error:** the content or an action failed: what happened and what to do next.
- **Warning,** only where there is risk (data loss, a cost, an irreversible step): what the person is warned of before acting.

Each state has a short key, `<container>.<state>`, lower case with hyphens inside a name (`reading-list.empty`, `add-book-form.error`). The key names the state everywhere: this block, critique findings, tests and review.

After the containers, three states for the idea as a whole:

- **Partial:** some content came through and some didn't.
- **Full:** more than fits (a long list, a long name).
- **No permission:** the person can't see or do this.

A section written in the older shape (six states, no keys, no Ready) still reads as it is. When Explore rewrites it, put it in this shape, and a base state it never listed is an `Open:` question.

## Nothing to see

An idea with nothing new for people to see writes one of these lines under `## Design` instead of the block. Shape and plan look for them, so write them as they are:

- `none: copy only; the voice skill handles it.`
- `none: a bug fix that restores the approved design.`
- `none: reuses an existing pattern; its design already holds.`
- `none: no change to what people see.`
- `none: a token deck is this brief's spec; design's System chose its values.`

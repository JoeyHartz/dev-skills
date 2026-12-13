# Lens round

Read this in shape's step 2 when the owner says yes to a lens round on a costly, hard-to-reverse choice. One line of reasoning, asked once, tends to agree with itself. A few fixed lenses, each written before it sees the others, bring out the clashes a single pass smooths over. It costs several subagent runs, so it's for the choice that is expensive to undo, not for every question.

## 1. Frame the decision

Write what every lens gets: the decision in one sentence; two to four options with neutral names, the smallest among them (no label that judges, like "the safe one"); and the Known items it touches, each with its source. Leave your own leaning out, so the lenses don't just echo it.

## 2. Pick the lenses

Pick 3 to 5 of the six below: at least one that builds (systems or operations), one that challenges (risk or scope), and the user lens. More lenses add noise, not signal: an extra one mostly repeats a point another already made.

Each lens is a checklist and the blind spot it checks itself against. A lens says where to look, not which side to take, so give it its row, not a character to play ("You are a senior …").

| Lens | Its checklist | Its blind spot |
| --- | --- | --- |
| systems | Settle the data model first. Name each contract: what it takes, what it returns, how it fails. Keep a breaking change behind a migration path. | Do we need this flexibility now, or can what we have do it? |
| user | Walk the journey from the entry point, step by step: what the person expects at each step, and what happens when that step fails. | Polish that isn't needed to ship. |
| operations | How it ships, how we see it fail, how we roll it back, and how much breaks when it does. Say what it needs from the platform, not which product. | Running cost for something not yet proven. |
| risk | A pre-mortem: it failed six months from now; why? Which assumption is untested, which input untrusted, and can it be undone? | The cost of not shipping: weigh each risk's likelihood and impact. |
| scope | The smallest version that proves it, built in dependency order. Cut scope, not quality. | A cut that ships something that feels broken, or costs more later. |
| prior art | Who already solved it: the platform, a maintained library, this repo, an earlier decision. Search for a fixed, short time, then decide. | An answer borrowed from a different problem. |

## 3. Write the positions independently

Dispatch one fresh subagent per lens, in parallel, with no history from this conversation. Each gets the frame from step 1 and its lens's row, may read the code, changes nothing, and returns a suggested shape:

```
Position: <one option, or a better framing>
Because: <up to three reasons, each with its source>
Would change my mind: <the one finding that would flip it>
```

A lens that has read the others isn't independent: it drifts toward them. So no lens sees another's position in this step.

In app mode, or with no subagents, write each lens's position in turn, finishing one before starting the next, and say in the session that independence was lost (house rules).

## 4. Challenge the clashes once

From the positions, pick the 2 to 4 real clashes: places where they differ in a way that would change the decision. Skip agreement and differences of emphasis. With only one, challenge that one; with none, write `none` under Clashes and skip this round. Never invent a clash to fill the round. For each clash, give each side a fresh subagent (or take each in turn) with its lens's row, its own position and the other side's, and ask it to keep, narrow or change its position, with the reason. One round only: more rounds make the lenses agree with each other, not make the answer more right.

Then resolve:

- **A changed position needs a stated reason:** a fact or an argument it hadn't weighed. A change with no reason counts for nothing, and the first position stands.
- **Look for a third option** that gives both sides most of what they want, before choosing between the two.
- **No counting.** An option wins on the reasons that survived, not on how many lenses hold it.
- **A tie goes to the option cheaper to undo.**
- **Facts and values.** A clash of facts you settle from the code or a cited source. A clash of values (speed against quality, cost against safety) is the owner's to decide: it goes to them as a question with your recommendation.
- **Keep the dissent.** A lens that still disagrees is named with what it holds, so the owner sees the best case for what lost.

## 5. Report

Print the block in the session, in this shape, so a reader finds the resolution and the dissent at a glance:

```
Lens round: <the decision>
- Lenses: <3 to 5 lens names>
- Positions: <one line per lens, written before it read the others>
- Clashes: <2 to 4 real clashes, each with its challenge and the answer, or none>
- Resolution: <the option> — <why>
- Dissent: <the lens and what it still holds, or none>
- For the owner: <a clash of values, as a question with a recommendation, or none>
```

The Resolution is a recommendation; the owner's pick is the decision. Ask the `For the owner:` question in the next round, worded so "yes" accepts the recommendation. With no one to answer, print it as that question, take the recommendation, and go on.

In the brief, copy the block under the `## Decisions already made` entry for that choice, so a builder or a later plan sees why it went that way and what was weighed against it.

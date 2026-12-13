# Design document template

Read this when writing the design document, the skill's output.

A suggested shape. Save it as `<date>-<component>-design.md` where the config's specs live. When a section doesn't apply, keep its heading with one line saying why, so a reader can tell it was considered.

````markdown
# <Component> design

Status: <draft | accepted | replaced by <link>>

## Scope

- Does: <what it does, as actions an actor takes>
- Numbers: <load, latency, freshness, tolerable loss, cost>
- Out of scope: <what it deliberately won't do>
- Assumptions: <each recommended answer taken with nobody to answer>

## Estimates

<the arithmetic, one significant figure, a unit on every number>

## Options compared

### Option A: <name>

<its calls with inputs, outputs and errors, and what it hides>

### Option B: <name>

<the same, for a radically different shape>

<compared on depth, locality and seam placement; the one chosen and why>

## Data

| Table | Grain (one row is…) | Owner (the one writer) |
| --- | --- | --- |

<constraints that keep its rules, copies kept for speed and what keeps them in step>

## Failure walk

| Dependency or step | What happens | How we detect it | What the caller sees | How we recover |
| --- | --- | --- | --- | --- |

<what running twice, two instances at once and out-of-order events do>

## Who may act

<for each entry point: who can trigger it, what they may touch, where ownership is checked>

## What we'll see

<boundary logs and their fields, the metrics for this kind of component, the alerts, the health check>

## Decisions

| Choice | Solves | Worsens | Signal to change |
| --- | --- | --- | --- |

## Breaks first

<the part that breaks first as load or requirements grow, and the move then>

## Concern sweep

- Files and uploads: <addressed how, or deferred because…>
- IDs:
- Search:
- Caching:
- Logs:
- Alerts:
- Background jobs:
- Cost at 2x, 5x and 10x:

## Open questions

- <question> — blocks: <what>

## Diagram

```mermaid
<drawn last, once the decisions settle>
```
````

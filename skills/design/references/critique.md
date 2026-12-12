# The critique

Read this at Critique. Critique judges what people will see, for the users the project names: it sets the context, looks, and reports what works, the findings ranked P0 to P3, what stayed unproven, and the questions for the owner. It writes no file in the repository and commits nothing.

## What it judges

- **Variants** on a `prototype/<slug>` branch, each by its key and name (`A (one list)`).
- **A built screen**, at its path or route; its key is `screen`.

## Context first

Set three lines before you look: the user (the design file's audience name, else the voice file's, else the request's words), the job, and where in the flow the screen sits. Take them from the caller's Design section, then the request, then the design file and the code (the routes and links that lead to the page). Context the facts don't settle is a question for the owner, with a recommended answer.

## How to look

Leave the session's checkout on its branch: the owner may have work there. Read a variant with `git show '<branch>:<path>'`, or serve it from a detached worktree in the scratch folder (`git worktree add --detach "<scratch>/tree" '<branch>'`). Pass branch names in single quotes, with each `'` written as `'\''`.

**With a browser** (a browser tool in the session, or a driver library a script can run; try it once before deciding there is none):

1. Before starting the app, check the start command doesn't need secrets or point at production or staging data. If it does, don't start it; ask the owner for a fixture data set instead.
2. Start the app in the background, install a fresh worktree's dependencies first, and open each variant through the switch the prototype's header line names (such as `?variant=B`) on the host page, not the variant's own file.
3. Take screenshots at the viewports and in the themes that matter for this change: usually one narrow and one wide, and each theme the change could affect. Save them in the scratch folder as `r<round>-<key>-<viewport>-<theme>.png` and show them to the owner.
4. Note what draws the eye first, and whether the purpose and the primary action are clear.
5. Stop each server you started and remove the worktree when you're done.

**With no browser**, or when the look fails, say so on `Seen:` (`none: no browser in this session`, or what failed). Reading the code proves only structure: which components and tokens it uses, which states it has, which attributes an element has, the order of elements. How it looks or behaves is Unproven.

## The Unproven rule

This is the one statement of the rule; the accessibility skill and review point here. It is firm, as the house rules' evidence rule.

A visual or interaction claim, or a measure (a contrast ratio, a size, a timing), that no screenshot, tool output or run in this session showed is never stated as fact anywhere in the reply. It goes under `Unproven:`, with why it wasn't seen. A ratio worked out by hand from two values in the source is not a measure.

From code, state the code fact and what the person may lose, with `may`, and put the behaviour under `Unproven:`:

- Finding: `Remove is a plain element with a click handler and no role or tab stop. Breaks: WCAG 2.1.1 Keyboard (Level A). Why it matters to <audience>: keyboard users may not be able to remove an item.`
- Unproven: `Remove can't be reached with the keyboard: no keyboard pass was run.`
- Not, without a run: `Remove can't take keyboard focus.` Not, without a screenshot: `the card stays green in the dark theme`; write `the card's background is a fixed value, not a token the dark theme overrides`.

A code fact joined by `so` to what a person sees or can do is a behaviour claim: write `may`, or move it under `Unproven:`.

## Ranks

- **P0:** stops an audience from doing the job, or fails a WCAG Level A criterion in a way that blocks someone.
- **P1:** makes the job much harder, or fails a criterion at the project's target level.
- **P2:** breaks a principle or rule in the design file, or adds friction.
- **P3:** polish; the owner's call.

## Findings

Each finding says what's wrong, the rule it breaks, why it matters to that user, and the fix:

`<n>. P<0-3> <key | screen>: <what's wrong>. Breaks: <the rule>. Why it matters to <audience>: <why>. Fix: <the fix>.`

`Breaks:` is a principle or rule quoted from the design file, a usability heuristic by Nielsen's number and name, or a WCAG 2.2 criterion as `WCAG <number> <name> (Level <A | AA | AAA>)` (the accessibility skill's [criteria.md](../../accessibility/references/criteria.md) lists them). The fix names the design system's token or component where one serves. When several findings share a cause, say so once.

**Accessibility.** Your own light pass covers keyboard reach, visible focus, names on controls and images, and contrast a tool measured. When you call the accessibility skill's Audit (asked for, or an accessibility-heavy change), pass it the round, the context, the URLs you served and the worktree, and keep them running until it returns. Copy its findings and Unproven items into yours, numbered with yours by rank.

**Words people read.** Critique doesn't judge wording. When you can quote a string that differs from the voice file's rule, suggest the voice skill's Audit under `For the owner:`.

## Questions

Each question has a recommended answer from the facts and findings; context questions first. For variants, end with which variant wins (parts of several are fine), with your recommendation and why. The owner picks. Copy each question under the report's `For the owner:` too, and don't wait for the answers.

## The block

A suggested shape. Prototype and shape read its subject line, `Findings:`, `Unproven:` and `Questions for the owner:`, so keep those labels. `<n>` is the round the caller gives, else 1.

```
Critique round <n>: <prototype/<slug> variants A <name>, B <name>[, ...] | the built screen <path or route>>
Context:
- User: <audience>
- Job: <the job>
- Where in the flow: <the step>
- Seen: <n> screenshots in <scratch folder>, at <viewports> in <themes> | none: <why>
What works:
- <key | screen>: <what works> — <why it helps that user>
Findings:
1. P<0-3> <key | screen>: <what's wrong>. Breaks: <the rule>. Why it matters to <audience>: <why>. Fix: <the fix>.
Unproven:
- <the claim>: <why it wasn't seen> | none
Questions for the owner:
❓ <question>
➡️ Recommended: <answer, and one line of why>
```

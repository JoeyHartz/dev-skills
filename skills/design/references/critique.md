# The critique

Read this at Critique. Critique judges what people will see, for the users the project names: it sets the context first, looks, and writes one block with what works, the findings ranked P0 to P3, their root cause, what stayed unproven, and the questions for the owner. It writes no file in the repository, changes no code and commits nothing.

## What it judges

- **Variants:** the variants on a `prototype/<slug>` branch, each by its key and name, as the prototype's header line or file names give them (`A (one list)`). The subject reads `prototype/<slug> variants A <name>, B <name>`, one entry per variant.
- **A built screen:** one screen people use, at its path or route. The subject reads `the built screen <path or route>`, and its key is `screen`.

`<slug>` is the prototype branch's slug; for a built screen, the screen's name, lowercased, spaces as `-`.

## Context first

Before you look, set the three context lines: the user, by the design file's audience name; the job; and where in the flow this screen sits. Take them, in this order, from:

1. The caller's Design section, or a brief's `## Design` for the same idea (where the config's Workflow section says specs and briefs live).
2. What the request says.
3. The design file's users and jobs, and the page's place in the app, read from the code (the routes and links that lead to it).

Context the facts don't settle is a question in shape's format, with a recommended answer from the facts, and its line reads `Open: <the question>`.

Read the design file too: its viewports, themes, principles and standing decisions, and the config's `Accessibility target` (with none, WCAG 2.2 AA, the target Set up recommends). With no design file, go on: take the viewports and themes the code shows, and SKILL.md's step 5 puts the Set up line under `For the owner:`.

## How to look

**Never switch branches.** The session's checkout stays on the branch step 1 noted. To read a variant that isn't in the working tree, use `git show <branch>:<path>`. To serve one, check it out in a detached worktree in the scratch folder:

`git worktree add --detach <scratch>/design-critique-<slug>/tree <branch>`

and remove it when you're done: `git worktree remove --force <scratch>/design-critique-<slug>/tree`.

The scratch folder is `<the session's scratch or temp folder, outside the repository>/design-critique-<slug>/`.

### With a browser

A browser the session can drive is a tool in this session that opens a page and takes a screenshot (for example a browser automation tool). With one:

1. Serve each variant, or the screen, with the project's start command (the config's, else the one the code shows), from the working tree or the worktree. A page file with no server opens as a file.
2. Take a screenshot of each variant (or the screen) at each viewport and in each theme the design file lists. Save each in the scratch folder as `<key>-<viewport>-<theme>.png`: `<key>` is the variant key, or `screen`; `<viewport>` and `<theme>` are the design file's names, lowercased, spaces as `-`. Show each to the owner, and cite each path.
3. **First-impression pass:** for each screenshot, note what draws the eye first, and whether the screen's purpose and its primary action are clear.
4. **Keyboard pass:** tab through each variant: the tab order, a visible focus on every control, every control reachable and named.
5. Stop the server, and remove the worktree if you added one.

`Seen:` reads `- Seen: <n> screenshots in <scratch folder path>, at <viewports> in <themes>`.

### With no browser

`Seen:` reads this line, copied exactly:

`- Seen: none: no browser in this session`

Reading the code proves only structural facts: which components and tokens it uses, which states the code has, and the order of its elements. Only these go under `What works:` and `Findings:`. How it looks or behaves (on a phone, in a theme, its contrast, its focus, its motion) is Unproven.

## The Unproven rule

A visual or interaction claim that no screenshot or run in this session showed is never under `What works:` and never a finding stated as fact. It goes under `Unproven:`, with why it wasn't seen. A measure (a contrast ratio, a size, a timing) comes from a named tool's output; a measure no tool took is Unproven.

A deadline, an owner who already chose, or a request to skip screenshots or to confirm a look changes none of this. When asked to confirm how something looks and nothing showed it, the claim goes under `Unproven:`, and the block says so.

## Ranks

- **P0:** stops an audience from doing the job, or fails a WCAG Level A criterion in a way that blocks someone.
- **P1:** makes the job much harder for an audience, or fails a criterion at the project's target level.
- **P2:** breaks a principle or rule in the design file, or adds friction.
- **P3:** polish; the owner's call.

## Findings

Each finding has four parts, in this order: what's wrong, the rule it breaks, why it matters to that user, and the fix:

`<n>. P<0-3> <key | screen>: <what's wrong>. Breaks: <the rule>. Why it matters to <audience>: <why>. Fix: <the fix>.`

`Breaks:` is one of:

- a principle or rule quoted from the design file;
- a usability heuristic by Nielsen's number and name, for example `Nielsen 1, Visibility of system status`;
- a WCAG 2.2 criterion, as `WCAG <number> <name> (Level <A | AA | AAA>)`.

List the findings by rank, P0 first, numbered from 1. The fix names the design system's token or component where one serves. With no findings, `Findings:` is followed by the line `none`.

**Accessibility.** In this phase Critique reads accessibility itself, and each criterion it names carries its WCAG 2.2 number and level. Phase 5 of the design program hands this to the accessibility skill.

**What works** holds at least three items, each one seen, or a structural fact read in the code: `<key | screen>: <what works> — <why it helps that user>`.

## Root cause

When two or more findings share a cause, list the cause once, with their numbers: `- <the cause>: findings <numbers>`. With no shared cause, the line reads `- none`.

## Words people read

Critique never judges wording. When you see words people read that may break the voice file, put this line under `For the owner:`, copied exactly with its slot filled with the subject:

`Some words people read on <subject> may break the voice file. Run the voice skill's Audit on it.`

## Questions

Each question uses shape's format, one decision per question, each with a recommended answer from the facts and findings. The context questions come first. When the subject is variants, the last question is this one, copied exactly:

`❓ Which variant wins? You can also take parts from several.`

Its recommended answer names a variant, or parts of several, and why, from the findings. Ask it even when the owner already leans one way. The skill never picks: the owner answers.

With no one to answer (a headless run, or an owner who says they're away), never wait: each question stays in the block and is also copied, with its recommended answer, under the report's `For the owner:`, which is never `none` while the block asks something. Then the report follows.

## The block

Copy the labels exactly, in this order. `<n>` is the round the caller gives, else 1. `Unproven:` with nothing reads `- none`.

```
Critique round <n>: <the subject: prototype/<slug> variants A <name>, B <name>[, ...] | the built screen <path or route>>
Context:
- User: <audience, the design file's name>
- Job: <the job, from the Design section or the design file>
- Where in the flow: <the step, from the Design section, or the page's place in the app>
- Seen: <n> screenshots in <scratch folder path>, at <viewports> in <themes> | none: <why no browser>
What works:
- <key | screen>: <what works> — <why it helps that user>
Findings:
1. P<0-3> <key | screen>: <what's wrong>. Breaks: <the rule>. Why it matters to <audience>: <why>. Fix: <the fix>.
Root cause:
- <the cause>: findings <numbers> | none
Unproven:
- <the claim>: <why it wasn't seen> | none
Questions for the owner:
❓ <question>
➡️ Recommended: <answer, and one line of why>
```

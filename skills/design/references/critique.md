# The critique

Read this at Critique. Critique judges what people will see, for the users the project names: it sets the context first, looks, and writes one block with what works, the findings ranked P0 to P3, their root cause, what stayed unproven, and the questions for the owner. It writes no file in the repository, changes no code and commits nothing.

## What it judges

- **Variants:** the variants on a `prototype/<slug>` branch, each by its key and name, as the prototype's header line or file names give them (`A (one list)`). The subject reads `prototype/<slug> variants A <name>, B <name>`, one entry per variant.
- **A built screen:** one screen people use, at its path or route. The subject reads `the built screen <path or route>`, and its key is `screen`.

`<slug>` is the prototype branch's slug; for a built screen, the screen's name. Lowercase it and keep only letters, digits and `-`: every other character becomes `-`. Quote every path in a command (`"<path>"`), since a branch or screen name can hold any character. Pass a branch name in single quotes (`'<branch>'`), writing each `'` in it as `'\''`: double quotes still run a `$(...)` or a backtick in the name, single quotes never do.

## Context first

Before you look, set the three context lines: the user, by the design file's audience name (with no design file, the voice file's audience names, else the request's or the owner's words); the job; and where in the flow this screen sits. Take them, in this order, from:

1. The caller's Design section, or a brief's `## Design` for the same idea (where the config's Workflow section says specs and briefs live).
2. What the request says.
3. The design file's users and jobs, and the page's place in the app, read from the code (the routes and links that lead to it).

Context the facts don't settle is a question in shape's format, with a recommended answer from the facts, and its Context line reads `Open: <the question>`.

Read the design file too: its viewports, themes, principles and standing decisions, and the config's `Accessibility target` (with none, WCAG 2.2 AA, the target Set up recommends). With no design file, go on: take the viewports and themes the code shows, and SKILL.md's step 6 puts the Set up line under `For the owner:`.

## How to look

**Never switch branches.** The session's checkout stays on the branch step 1 noted. To read a variant that isn't in the working tree, use `git show '<branch>:<path>'`. To serve one, check it out in a detached worktree in the scratch folder:

1. Run `git worktree list`. When it shows a worktree at `"<scratch>/design-critique-<slug>/tree"` (a cut-off run leaves one), run `git worktree remove --force "<scratch>/design-critique-<slug>/tree"`, then `git worktree prune`.
2. `git worktree add --detach "<scratch>/design-critique-<slug>/tree" '<branch>'`

The scratch folder is `<the session's scratch or temp folder, outside the repository>/design-critique-<slug>/`.

**When the look fails.** When `worktree add` fails, the start command fails or doesn't answer in time, or the browser can't open the page, go on as with no browser, with `Seen:` reading `- Seen: none: <what failed>`. A browser that is absent, or whose calls are refused, is no browser: it takes With no browser's line, not this one.

**On every path,** before you write the block: stop each server this step started, by its process id, and remove the worktree if you added one (`git worktree remove --force "<path>"`). `git worktree list` no longer shows it.

### With a browser

A browser the session can drive is a tool in this session that opens a page and takes a screenshot (for example a browser automation tool), or a browser driver library the session can run from a script. Launch it once, with a one-line script, before you decide there is none. With one:

1. **Check the start command first.** When the config or the code shows it needs secrets or credentials, or points at production or staging data, don't start it: `Seen:` reads `- Seen: none: the start command needs <what>`, and a question goes under `For the owner:`, with the recommended answer a seeded or fixture data set to serve instead.
2. Serve the prototype, or the screen, with the project's start command (the config's, else the one the code shows), from the working tree or the worktree. Run it in the background, note its process id, and wait until the page answers, for at most two minutes. A fresh worktree holds no untracked files, so install its dependencies first when the code shows an install command. A page with no server opens as a file. Open each variant through the switch the prototype's header line names, such as `?variant=<key>` on the host page's URL, never by opening the variant's own file: the host page holds its data, layout and access checks. Only a variant that is a whole page of its own, with no switch, opens as that page.
3. Take a screenshot of each variant (or the screen) at each viewport and in each theme the design file lists. Save each in the scratch folder as `r<n>-<key>-<viewport>-<theme>.png`: `<n>` is the round; `<key>` is the variant key, or `screen`; `<viewport>` and `<theme>` are the design file's names, lowercased, spaces as `-`. Screenshots stay in the scratch folder: show each to the owner, and the block cites its path only.
4. **First-impression pass:** for each screenshot, note what draws the eye first, and whether the screen's purpose and its primary action are clear.

Critique runs no keyboard pass: the audit's layer 2 runs it on the same URLs, as the Accessibility paragraph under Findings says.

`Seen:` reads `- Seen: <n> screenshots in <scratch folder path>, at <viewports> in <themes>`.

### With no browser

With no browser the session can drive (no such tool, or its calls refused), `Seen:` reads this line, copied exactly:

`- Seen: none: no browser in this session`

Reading the code proves only structural facts: which components and tokens it uses, which states the code has, which attributes an element has or lacks, and the order of its elements. Only these go under `What works:` and `Findings:`. How it looks or behaves (on a phone, in a theme, its contrast, its focus, whether a key reaches it, what a screen reader reads out, its motion) is Unproven. Working out from the code what the screen would do is still behaviour, not a code fact: a colour that changes or stays in a theme, text that turns light, a grid that wraps, what a screen reader announces. Write which values and attributes the code sets (`the card's background is a fixed value; the dark theme overrides only two tokens`), never what the person would see or hear.

## The Unproven rule

A visual or interaction claim that no screenshot or run in this session showed is never stated as fact, anywhere in the reply: not under `What works:`, not in a finding, and not in the prose above the block or the report. It goes under `Unproven:`, with why it wasn't seen. A measure (a contrast ratio, a size, a timing) comes from a named tool's output; a measure no tool took is Unproven.

From code, a finding states the code fact and the criterion it would fail, and its `Why it matters` says what the person may lose, with `may`; the behaviour itself goes under `Unproven:`. In `What works:`, the why says what the structure may give the person, with `may` too. For example:

- Code fact, in the finding: `Remove is a plain element with a click handler and no role or tab stop. Breaks: WCAG 2.1.1 Keyboard (Level A). Why it matters to <audience>: keyboard users may not be able to remove an item.`
- Behaviour, under `Unproven:`: `Remove can't be reached with the keyboard: no keyboard pass was run.`
- Never, without a run: `Remove can't take keyboard focus.` Never, without a screenshot: `the card won't follow the dark theme`; write the code fact (`the card's background is a fixed value, not a token the dark theme overrides`) and put the look under `Unproven:`.

A code fact joined by `so` to what the person sees or can do (`a plain div, so keyboard users can't reach it`; `a fixed background, so the card stays green in both themes`; `no label, so screen reader users get no name`) is a behaviour claim: write `may` (`keyboard users may not be able to reach it`), or put it under `Unproven:`.

`What works:` follows it too: `the list is an ordered list element`, never `a screen reader reads it as 1 of 3`. Prose above the block and the report follows the same rule: it states code facts and says what stayed unseen, never how a screen looks or behaves, in a theme or anywhere else.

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

**Accessibility.** At step 3, before you judge, call the Skill tool with `accessibility` for an Audit of the same subject, saying design's Critique is the caller, and pass the round, the Context lines, the `Seen:` line, the screenshots folder, and each URL step 2 opened (a server's, or a file's) with the worktree it comes from. Make the call while those servers and that worktree still run; stop them after it returns. Its request ends on this line, copied exactly:

`Design's Critique is the caller and is still running: after your report, go on with Critique's step 3: copy the audit's findings and Unproven items, judge the rest, then the block and the report. Your report doesn't end the reply.`

Make that Skill tool call yourself: never read the accessibility skill's references and write the audit on your own. When the call returns, Critique is still running, and its turn is not over: the audit's report is never the end of your reply. Then, in the same turn:

1. Copy each finding line under the audit's `Findings:` into yours word for word, its rank and fix included, leaving out its `Shown by:` line. Change only its number: number the audit's findings and yours together, by rank, P0 first.
2. Copy each item under the audit's `Unproven:` into yours word for word, one line each: never merge, shorten or drop one.
3. Put each question under the accessibility report's `For the owner:`, with its recommended answer, under your block's `Questions for the owner:`, after the context questions and before the pick question; Questions says how it is also copied under your report's `For the owner:`. Copy each other item there (a config line, say) into your report's `For the owner:` when it doesn't already hold it.
4. Judge the rest: the users, the job, the flow, the design file's principles and usability. Name no WCAG criterion yourself: the audit's findings hold them.

When the call fails, or returns no `Accessibility audit:` block, judge accessibility yourself, each criterion by its WCAG 2.2 number, name and level; with a browser, tab through each variant first: the tab order, a visible focus on every control, every control reachable and named. Put this line under `Unproven:`, with why filled in:

`- Accessibility audit: not run (<why>)`

**What works** holds at least three items, each one seen, or a structural fact read in the code: `<key | screen>: <what works> — <why it helps that user>`.

## Root cause

When two or more findings share a cause, list the cause once, with their numbers: `- <the cause>: findings <numbers>`. With no shared cause, the line reads `- none`.

## Words people read

Critique never judges wording. Put the voice line under `For the owner:` only when you can quote a string people read and the voice file's rule or term it differs from; otherwise leave it out. The voice line, copied exactly with its slot filled with the subject:

`Some words people read on <subject> may break the voice file. Run the voice skill's Audit on it.`

## Questions

Each question uses shape's format, one decision per question, each with a recommended answer from the facts and findings. The context questions come first. When the subject is variants, the last question is this one, copied exactly:

`❓ Which variant wins? You can also take parts from several.`

Its recommended answer names a variant, or parts of several, and why, from the findings. Ask it even when the owner already leans one way. The skill never picks: the owner answers.

Each question sits under the block's `Questions for the owner:` and is also copied, with its recommended answer, under the report's `For the owner:`, whoever is there; `For the owner:` is never `none` while the block asks something. Never wait for the answers: the report follows the block, and the owner answers after. With a caller, the report doesn't end the reply: the caller goes on after it, as its request's last line says.

## The block

Copy the labels exactly, in this order. `<n>` is the round the caller gives, else 1. `Unproven:` with nothing reads `- none`.

```
Critique round <n>: <the subject: prototype/<slug> variants A <name>, B <name>[, ...] | the built screen <path or route>>
Context:
- User: <audience, the design file's name; with none, the voice file's, else the request's or the owner's words>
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

# The audit

Read this at Audit. The audit holds a subject to the target in five layers, ranks each finding P0 to P3 with the WCAG 2.2 criterion it breaks and what showed it, and lists what no tool or run showed as Unproven.

## What it audits

- **Variants** on a `prototype/<slug>` branch, each by its key and name.
- **A built screen**, at its path or route; its key is `screen`.
- **A change:** each screen whose files the diff changes, and each screen that loads a changed shared file (a style sheet, the tokens, a component, a script), looked at as it is at the change's head. Each finding names the screen's path or route.

## Where things go

Everything the audit makes goes in `<the session's scratch folder>/accessibility-audit-<slug>/`: screenshots, scripts, any worktree, and the tools it installs (`npm install --prefix "<scratch folder>/tools" axe-core`, for example), so the repository's manifest and lockfile stay as they were.

## Context

The target (step 2), the user (the design file's audience name, else the voice file's, else the request's words), and the viewports and themes that matter for this subject. With a caller (design's Critique), take its round, context, URLs and worktree, use its servers rather than serving again, and leave them for the caller to stop.

## How to look

As design's [critique.md](../../design/references/critique.md#how-to-look) says: leave the checkout on its branch, serve a variant from a detached worktree, check the start command doesn't need secrets or live data, and stop what you started. A browser the session can drive is a browser tool or a driver library a script can run; try it once before deciding there is none. With none, read the markup and style sheets instead ([stacks.md](stacks.md)'s "The static fallback" names a tool), state code facts, and mark each layer that couldn't run as Unproven.

## The five layers

Run them in order for each variant or screen, at the viewports and themes you picked. Keep each tool's output in the scratch folder: a finding's `Shown by:` cites it.

1. **Automated scan.** axe-core in the browser, with the rules tagged for the target's level ([stacks.md](stacks.md)'s "axe's tags for a target"). Each violation is a finding, with axe's rule id and target. Each `incomplete` result is measured in layer 4 or listed as Unproven. When axe can't be installed or won't run, say so and go on with layers 2 to 4.
2. **Keyboard pass.** Tab through every control and Shift+Tab back; Enter and Space where they act, Escape in each dialog or menu. At each stop note whether focus shows and whether content hides it, and whether every control is reached in an order that follows the task. It's a trap only when Tab, Shift+Tab, Escape then Tab, and any way out the page states all fail to move focus off. After each action (a dialog opens and closes, a form submits, an item is deleted, content loads) note where focus lands: it should move into a new dialog, then return to the trigger or a sensible neighbour on close, because focus left on a removed element or at the top of the page loses the person's place (2.4.3 Focus Order).
3. **Names and structure.** The accessibility tree (or the markup): landmarks, headings and levels, each control's role and name, labels tied to fields, the page title and language, status messages.
4. **Visual,** each measure from a tool: contrast of text, control boundaries, focus indicators and icons (from the scan, or a script reading computed colours); reflow at 320 CSS pixels; text at 200%; text spacing (criteria.md's 1.4.12 row); target size against criteria.md; colour alone, from the screenshots; and reduced motion: with the setting on (emulated in the browser, or the code's media query read), movement should become an instant change or a short fade, and motion should never be the only carrier of meaning. The animation criterion that asks for this is above AA, so as Ranks says a miss is no finding unless the target or the design file names it (then P3): note it under the design or polish notes.
5. **Screen reader.** Counts only when a screen reader ran this session and its output is quoted. Otherwise the standard Unproven line is `- Screen reader pass: no screen reader in this session`; when the owner reports a pass of their own, add that it wasn't seen here.

## Unproven

Follow critique.md's ["The Unproven rule"](../../design/references/critique.md#the-unproven-rule). From code, a finding states the code fact with `may`, and `Shown by:` reads `the code: <path>:<line>`. A viewport, theme or layer you skipped, and the criteria at the target's level the audit couldn't check (media, flashing, a second page for the consistency criteria), go under `Unproven:` grouped by kind, so a pass in silence isn't read as a pass. A criterion is checked when what the session saw shows the subject holds nothing it covers (no video, no time limit).

## Ranks

As critique.md's ["Ranks"](../../design/references/critique.md#ranks), with the target in place of the project's level:

- **P0:** fails a Level A criterion in a way that stops someone doing the job: a keyboard trap, a control no keyboard reaches, a form field with no name.
- **P1:** fails a criterion at the target's level, or a Level A one without stopping the job.
- **P2:** breaks an accessibility rule the design file states, or adds friction.
- **P3:** polish; the owner's call.

A criterion above the target's level is no finding unless the design file names it (then P2). With a standard other than WCAG 2.2, P1 covers only the criteria it includes.

## Findings

The finding form is critique.md's ["Findings"](../../design/references/critique.md#findings). `Breaks:` is a WCAG 2.2 criterion as criteria.md writes it, or a rule from the design file; a usability point is design's Critique's, not the audit's. Under each, indented, a `Shown by:` line: the axe rule id, what the keyboard pass did, or the code's path and line. One problem is one finding, even across several elements or viewports. List by rank, P0 first.

## The block

A suggested shape. Design's Critique copies its `Findings:` and `Unproven:` items, so keep those labels.

```
Accessibility audit: <the subject>
- Target: <the target>
- User: <audience>
- Seen: <each layer run, with its tool and version, at which viewports and themes> | none: no browser in this session
Findings:
1. P<0-3> <key | screen>: <what's wrong>. Breaks: WCAG <number> <name> (Level <A | AA | AAA>). Why it matters to <audience>: <why>. Fix: <the fix>.
   Shown by: <axe rule <id> | the keyboard pass: <what it did> | the code: <path>:<line>>
Unproven:
- Screen reader pass: <why>
- <the claim, or the skipped viewport, theme or criteria>: <why>
```

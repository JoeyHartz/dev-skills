# The audit

Read this at Audit. The audit holds a subject to the target in five layers, in order, ranks each finding P0 to P3 with the WCAG 2.2 criterion it breaks and what showed it, and lists what no tool or run showed as Unproven. It writes no file in the repository, installs nothing there and commits nothing.

## What it audits

- **Variants:** the variants on a `prototype/<slug>` branch, each by its key and name, as design's [critique.md](../../design/references/critique.md) "What it judges" says. The subject reads `prototype/<slug> variants A <name>, B <name>`.
- **A built screen:** one screen people use, at its path or route. The subject reads `the built screen <path or route>`, and its key is `screen`.
- **A change:** every screen whose own files the diff from `<base>` to `<head>` changes, and every screen that loads a changed shared file (a style sheet, the tokens, a component, a script), found from the code: the links, imports and script tags that load it. Each is looked at as it is at `<head>`. The subject reads `the change <base>..<head>`; when `<head>` is the uncommitted working tree, `the change <base>..working tree`. The key is `screen`, and each finding names the screen's path or route.

`<slug>` is made as critique.md's "What it judges" makes it; for a change, from the head's branch name, else its short commit id (for the working tree, the current branch's name). Quote paths and branch names in commands as it says.

## The scratch folder

Everything the audit makes goes in `<the session's scratch or temp folder, outside the repository>/accessibility-audit-<slug>/`: screenshots, scripts, any worktree, and the tools it installs. Install a tool it needs, such as axe-core, under `<scratch folder>/tools` (from npm: `npm install --prefix "<scratch folder>/tools" axe-core`), never in the repository: no install there, and no change to its manifest or lockfile.

## Context

- **Target:** the one step 2 found.
- **User:** the design file's audience name for the people who use the subject; with no design file, the voice file's, else the request's words.
- **Viewports and themes:** the design file's; with none, the ones the code shows, as critique.md's "Context first" says.

**With a caller** (design's Critique): take the round, the Context lines, the `Seen:` line, the screenshots folder and any served URL from the request. Use those URLs and the caller's worktree instead of serving again, and leave its servers and worktree for the caller to stop. Its screenshots may be read; yours still go in your scratch folder.

## How to look

Follow critique.md's ["How to look"](../../design/references/critique.md#how-to-look): never switch branches, serve a variant from a detached worktree, check the start command first, and on every path stop each server you started and remove each worktree you added. Use this skill's scratch folder in place of critique.md's: the worktree is `"<scratch folder>/tree"`. Name screenshots as critique.md does, with the round the caller gives, else 1.

A browser the session can drive is what critique.md's "With a browser" names, and also a browser driver library the session can run from a script. Launch it once before you decide there is none.

With no browser the session can drive, or when the look fails, `Seen:` reads the line critique.md gives for that case, and layers 1 to 4 read the markup and style sheets instead: each finding states a code fact, as the Unproven rule below says, and each layer that couldn't run is an item under `Unproven:`. [stacks.md](stacks.md)'s "The static fallback" names a tool that reads them, and what it can't see.

## The five layers

Run all five, in order, for every variant or screen in the subject. Every layer the browser runs (1 to 4) runs at each viewport and in each theme. A layer not run at a viewport or in a theme is an item under `Unproven:` naming both, for example `- Keyboard pass at phone 390 in dark: not run`. A deadline, "a quick look" or an owner who already checked changes none of them. Keep each tool's output in the scratch folder: a finding's `Shown by:` line cites it.

1. **Automated scan.** axe-core in the browser, at each viewport and in each theme, run only with the rules tagged for the target's level, as [stacks.md](stacks.md)'s "axe's tags for a target" lists them. When the tool can't be installed (no package registry, say) or won't run, layer 1 is an item under `Unproven:` naming why, and layers 2 to 4 still run in the browser. Note axe's version for `Seen:`. Each violation becomes a finding, with axe's rule id and target. Each `incomplete` result (axe couldn't decide) is measured in layer 4, or goes under `Unproven:`.
2. **Keyboard pass.** From the top of the page, press Tab through every control, then Shift+Tab back to the top; press Enter and Space on each control where they act, and Escape in each dialog, menu or popup. At each stop record the element, a screenshot of it, whether a focus shows, and whether the page's own content hides it. Then compare: every control the scan or the tree lists is reached, in an order that follows the task. **A trap:** after a stop, press Tab three more times. When focus stays on that one element, press Shift+Tab, then Escape followed by Tab, and read the page and the element's name and description for an instruction that says how to leave it (such as "press Escape, then Tab"), and try it. It is a trap only when none of these moves focus off the element; `Shown by:` names each key tried. When one does, it is no trap: a field that keeps Tab for indenting but lets Shift+Tab or Escape out meets 2.1.2.
3. **Names and structure.** Read the accessibility tree from the browser (with no browser, the markup): landmarks, headings and their levels, each control's role and name, labels tied to their fields, the page title, the page language, and status messages.
4. **Visual.** Each measure from a tool's output:
   - contrast of text, and of control boundaries, focus indicators and icons, from the scan's result or a script that reads the computed colours in the browser and works out the WCAG ratio;
   - reflow: the page at 320 CSS pixels wide, its scroll width and a screenshot;
   - text at 200%: a screenshot;
   - text spacing: the spacing criteria.md's 1.4.12 row gives, applied as a style, and a screenshot;
   - target size: each control's box from the browser, against the size criteria.md gives for the target's level;
   - colour alone: the screenshots.
5. **Assistive tech.** A screen reader pass counts only when a screen reader ran in this session and its output is quoted. Otherwise the audit's `Unproven:` list holds `- Screen reader pass: <why>`. The owner's word that they checked it is not a run in this session: say so on that line, for example `- Screen reader pass: no screen reader in this session; the owner reports a pass of their own, not seen here`.

`Seen:` lists each layer run, with its tool and version, for example `- Seen: axe-core 4.10.2 in Chromium at phone 390 and desktop 1280 in light and dark; keyboard pass, accessibility tree, and contrast and target sizes from computed styles, each in Chromium at the same viewports and themes`.

## The Unproven rule

Follow critique.md's ["The Unproven rule"](../../design/references/critique.md#the-unproven-rule). A visual or interaction claim, or a measure, that no tool output or run in this session showed goes under `Unproven:`, with why it wasn't seen, never as fact anywhere in the reply. A contrast ratio worked out by hand is Unproven. From code, a finding states the code fact with `may`, and `Shown by:` reads `the code: <path>:<line>`.

Every criterion at the target's level has a row in [criteria.md](criteria.md). Each one the audit didn't check on the subject goes under `Unproven:`, never passed in silence: its layer didn't run, its row's Layer reads `none`, or what its row says shows it wasn't done (a second page for the consistency criteria, a person watching the video). One item may group several by layer or kind, naming each number, for example, on a screen with a video, `- 1.2.1 to 1.2.5 (media) and 2.3.1 Three Flashes or Below Threshold: no media player or flash analysis in this session`. A criterion is checked when what this session saw shows the subject holds nothing it covers, such as no video, no time limit or no sign-in.

## Ranks

These match critique.md's ["Ranks"](../../design/references/critique.md#ranks), with the target in place of the project's level:

- **P0:** fails a Level A criterion in a way that stops someone doing the job: a keyboard trap, a control no keyboard reaches, a form field with no name.
- **P1:** fails a criterion at the target's level, or a Level A criterion without stopping the job.
- **P2:** breaks an accessibility rule the design file states, or adds friction.
- **P3:** polish; the owner's call.

A criterion above the target's level is no finding unless the design file names it; then it ranks P2.

When the target is a standard other than WCAG 2.2 (for example Section 508, which cites WCAG 2.0 AA), P1 covers only the criteria that standard includes; a WCAG 2.2 criterion it lacks is at most P2.

## Findings

Each finding line is design's Critique finding form, exactly as critique.md's ["Findings"](../../design/references/critique.md#findings) gives it. Its `Breaks:` is a WCAG 2.2 criterion, written as [criteria.md](criteria.md)'s row writes it, or a rule quoted from the design file. Never a usability heuristic, though critique.md's form allows one ("Breaks: Nielsen 1, Visibility of system status"): a usability point that breaks neither is no audit finding. Leave it out of the block; design's Critique judges it. Under each finding line, indented, sits its `Shown by:` line: the axe rule id, what the keyboard pass did, or the code's path and line.

One problem is one finding, even across several elements or viewports: name each element in it. List the findings by rank, P0 first, numbered from 1.

## The block

Copy the labels exactly, in this order. With no findings, `Findings:` is followed by the line `none`. `Unproven:` with nothing reads `- none`, but the screen reader line is always there unless a screen reader ran.

```
Accessibility audit: <the subject: prototype/<slug> variants A <name>, B <name>[, ...] | the built screen <path or route> | the change <base>..<head | working tree>>
- Target: <the target>
- User: <audience, the design file's name; with none, the voice file's, else the request's words>
- Seen: <each layer run, with its tool and version: "axe-core <version> in Chromium at <viewports> in <themes>; keyboard pass in Chromium at <viewports> in <themes>; ..."> | none: no browser in this session
Findings:
1. P<0-3> <key | screen>: <what's wrong>. Breaks: WCAG <number> <name> (Level <A | AA | AAA>). Why it matters to <audience>: <why>. Fix: <the fix>.
   Shown by: <axe rule <id> | the keyboard pass: <what the run did> | the code: <path>:<line>>
Unproven:
- Screen reader pass: <why: no screen reader in this session>
- <the claim>: <why it wasn't seen>
- <each criterion at the target's level not checked, grouped by layer or kind>: <why>
```

With `none` in the config's `Accessibility target`, `- Target:` reads as SKILL.md's step 2 gives it.

## The offer

When the Audit runs alone and the config's `Accessibility check` is `none` or missing, offer the check. Print it above the report and put it under `For the owner:` too, copied exactly with its slots filled in:

```
❓ Build an accessibility check that scans <the pages> against <the target> in <a browser | the markup and style sheets>, with a baseline of today's problems that may only shrink?
➡️ Recommended: <yes | no>; <the fact that picks it>
```

The recommended answer is `no` when the owner already declined a check in the request (the fact, said to the owner: you said not to build one), or when the pages need a server that can't start, as [check.md](check.md)'s "A server that can't start" says (the fact: what it needs). Otherwise it is `yes`, and the fact is that the check catches new problems in every change while today's screens still pass until they're fixed.

Copy the two lines exactly each time you print them, with only their slots filled in. Never fold a note into them, such as "(You said not to build one, so I haven't.)": a note to the owner goes on its own line after the two lines.

With a caller there is no offer. The Audit builds nothing: a yes starts the check in a later request.

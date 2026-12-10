# The accessibility check

Read this at the Check job, and when Audit offers the check. The accessibility check is a project check that runs an automated accessibility tool over every page people see, against the target. A baseline lists today's problems, and it may only shrink.

## When to offer it

Audit offers it as [audit.md](audit.md)'s "The offer" says. The Check job makes no offer when the request already asks for the check: build it. A request that only asks whether to build one gets the offer, and builds nothing.

## Reuse first

Look for a check that already exists before you build one:

- the config's `Accessibility check` names a command;
- the code has one: an axe spec in an end-to-end suite, a test or script that runs an accessibility tool over pages.

When one exists and has a baseline in this file's shape, leave it: run it, and report it on the `Check built:` line. When it has none, add the baseline: change the check to read [the baseline file](#the-baseline-file), compare as "What fails" says and print the messages below, keeping its pages, tool and rules.

## What it checks

The check holds only what its tool decides with no judgment: the tool's rules at the target's level. A keyboard pass, focus order, reflow and a screen reader pass stay with the Audit, never in the check.

- **The tool.** With a browser driver the project has or can add, axe-core in the browser; with none, the static fallback. [stacks.md](stacks.md) has both for the config's `Languages and frameworks`, the axe tags for each target and what the static fallback can't see.
- **The rules.** Only the rules tagged for the target's level, as stacks.md's "axe's tags for a target" lists them. With `none` in the config's `Accessibility target`, WCAG 2.2 AA's.
- **The pages.** Every page people see: each page file or route the app serves, found from the code. Not a prototype branch, a test fixture or a page only developers open. Find them when the check runs, where stacks.md's row says how, so a new page is checked too; else list them in the script, with a comment above the list that says to add each new page.
- **Viewports and themes.** Each one the design file lists; with none, the ones the code shows. A problem seen at several viewports or in several themes is one problem.
- **Rule ids and targets** come from the tool: the rule's id (`label`, `color-contrast`, `image-alt` for axe), and the element's selector as the tool prints it (axe's `target`; when it holds more than one selector, for a frame or a shadow root, join them with a space).

## What fails

The check finds every problem on every page, then compares them with the baseline's lines, matching all three fields: page, rule id and target.

- A problem the baseline doesn't list fails as new, even when the baseline lists the same page and rule id for another target.
- A baseline line the check doesn't find fails as fixed, whether the element was fixed or no longer exists.

It prints every failure, each on its own line, sorted in byte order, not only the first.

A false positive, a problem the tool reports that isn't one, is fixed in the check (a rule the target doesn't cover, a page that isn't one people see), never in the page or the baseline.

## The messages

Print each on its own line, copied exactly with the slots filled in. `<what fails>` is the tool's one-line description of the rule (axe's `help`). `<baseline path>` is the baseline's path from the repository root.

- A new problem (exit 1): `accessibility check: new problem: <page> <rule id> <target>: <what fails>. Fix it; the baseline only shrinks.`
- A fixed problem still listed (exit 1): `accessibility check: fixed but still in the baseline: <page> <rule id> <target>. Remove its line from <baseline path>.`
- Pass (exit 0): `accessibility check: pass, <n> known problems in the baseline.`

`<n>` is the number of problem lines in the baseline. The check exits 1 when it prints any failure, and 0 with the pass line otherwise. When the tool or the browser can't start, it exits 2 with the tool's error: no pass line.

## The baseline file

`accessibility-check-baseline.txt` sits in the same folder as the check's script. Its first line, copied exactly:

`# Known accessibility check problems. Remove a line when it is fixed; never add one.`

Then one line per known problem, sorted in byte order, with three fields separated by one tab:

```
<page>	<rule id>	<target>
```

`<page>` is the page's path from the repository root, or its route. No viewport, theme or other field. An empty baseline holds the first line only.

## Building it

1. **Its place and language.** Write the check in the project's own language and tooling, as stacks.md's row for the config's `Languages and frameworks` says: its runtime, in the folder where the project keeps its scripts (`scripts/` when it has none). The command runs from the repository root. A tool or driver the check needs is a dev dependency in the project's manifest and lockfile, committed with the check; its installed files (such as `node_modules/`) stay untracked, in the ignore file.
2. **Its pages, tool and rules**, as "What it checks" says.
3. **Its result**, as "What fails" and "The messages" say.
4. **Its baseline**, written once, as below.

Write the baseline once, now, from today's problems:

1. Write the baseline with its first line only.
2. Run the check. Read each new-problem line. When it is a false positive, fix the check and run it again; never list the line. Then take the page, rule id and target from each remaining new-problem line, and write them under the first line, one per line, tab-separated, sorted.
3. Run the check again and see the pass line. When it prints anything else, fix the check and start again from step 1.

The check has no mode, flag or script that writes or updates the baseline: the steps above write it by hand from the check's own output. Never add a line after step 3. A new problem is fixed in the page, not listed. When a problem is fixed, its line comes out.

The baseline holds for the pages as this run left them, so SKILL.md step 5 commits the check only with them.

## The config lines

Once the check prints the pass line, the report's `Check built:` line names its command, its script, its baseline and its kind (`browser` or `static`), and both of these go under `For the owner:`, written in full:

- `- Accessibility check: <command>`
- `| Accessibility | <command> | built screens meet <the target> as far as <axe in a browser | the static fallback> can see; the baseline only shrinks | changes to what people see | <seconds | minutes> |`

With the static fallback, the reply names what it can't see, as stacks.md lists it, above the report. When the check needs a setup command before it runs (installing the dev dependencies, a browser download), put `- Set up the test environment: <command>` under `For the owner:` too.

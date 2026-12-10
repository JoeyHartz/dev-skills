# The accessibility check

Read this at the Check job, and when Audit offers the check. The accessibility check is a project check that runs an automated accessibility tool over every page people see, against the target. A baseline lists today's problems, and it may only shrink.

## Pick the path

Look for a check that already exists first: the config's `Accessibility check` names a command, or the code has one (an axe spec in an end-to-end suite, a test or script that runs an accessibility tool over pages). Then take the first path that fits, and end the run where it says. Only the paths that reach a pass commit and print the config lines.

1. **Offer only.** The request asks whether to build a check, and doesn't ask you to build it. Print the offer from [audit.md](audit.md)'s "The offer" above the report and under `For the owner:`, and build nothing. The run ends on the offer.
2. **A check with a baseline in this file's shape.** Run it as it is. When the request asks to fix the check or its baseline, first remove the line of each problem it reports as fixed, and fix each false positive in the check as "What fails" says; never add a line. It ends on the pass line, or as "When it fails after the baseline" says.
3. **A check with a baseline in another shape** (a JSON file, say). Keep its format, and never regenerate it to add entries. Run it and quote what it printed above the report. When the request asks to fix the check or its baseline, first remove, in its own format, the entry of each problem it reports as fixed, and fix each false positive in the check as "What fails" says; never add an entry; then run it again and quote it. Put a question under `For the owner:`: whether to move the baseline to this file's shape, recommending yes, with the same problems and no new one. The run ends there: on the check's own pass (exit 0), or, when it reports a new problem, as "When it fails after the baseline" says.
4. **A check with no baseline.** Add the baseline: change the check to read [the baseline file](#the-baseline-file), compare as "What fails" says and print the messages below, keeping its pages, tool and rules. Then write the baseline once, as "Building it" says.
5. **No check.** Build one, as "Building it" says.

**A server that can't start.** Before you build a check or change one (paths 4 and 5, and a fix to a check's code on paths 2 and 3), check the start command: when the pages need a server whose start command, as the config or the code shows it, needs secrets or credentials, a database, or production or staging data, don't start it, and build or change nothing on a guess. Put a question under `For the owner:` whose recommended answer is a seeded or fixture data set to serve instead, with the setup command that loads it. The run ends there, without a pass. An existing check that runs as it is, is run as it is.

**The `Check built:` line**, at every end: the check's command, script, baseline and kind whenever the run ran a check, whether it passed or not (on path 3, the path of its own baseline); `none` when it ran none (an offer only, or a server that can't start with no check yet).

**Page fixes.** A page this run fixes, when the request asks for it, is never in the check's commit. Name each changed file above the report; when the request asks for a commit, commit them in a commit of their own, in the project's commit style, before the check's. While a fixed page stays uncommitted, the check's baseline waits for it: SKILL.md step 5 commits no check then.

## When it fails after the baseline

A new problem the check reports once its baseline exists (an existing check's, or this run's once "Building it" wrote it) is never listed. Print the check's new-problem lines above the report, and stop: the run ends without the pass line and commits nothing. Put the page's fix under `For the owner:`; fix the page yourself only when the request asks you to fix pages, then run the check again.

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

A false positive, a problem the tool reports that isn't one, is fixed in the check, never in the page or the baseline. Exclude only that rule on that target on that page, and write a comment beside the exclusion that names all three, quotes the tool's output, and says what shows it false (a computed style, a screenshot, the markup), in this shape:

`<comment syntax> <page> <rule id> <target>: "<the tool's output>". False: <what shows it>.`

The check counts only the tool's violations. A result the tool couldn't decide (axe's `incomplete`) is no problem in the check, and no line in the baseline: the Audit judges it.

## The messages

Print each on its own line, copied exactly with the slots filled in. `<what fails>` is the tool's one-line description of the rule (axe's `help`). `<baseline path>` is the baseline's path from the repository root.

- A new problem (exit 1): `accessibility check: new problem: <page> <rule id> <target>: <what fails>. Fix it; the baseline only shrinks.`
- A fixed problem still listed (exit 1): `accessibility check: fixed but still in the baseline: <page> <rule id> <target>. Remove its line from <baseline path>.`
- Pass (exit 0): `accessibility check: pass, <n> known problems in the baseline.`

`<n>` is the number of problem lines in the baseline. The check exits 1 when it prints any failure, and 0 with the pass line otherwise. When the tool, the browser or the baseline can't load, it exits 2 with the error: no pass line. Catch the load itself, as stacks.md's "Loading the tool" says: a load that throws before the check's own code runs exits with the runtime's own status, which can be 1.

## The baseline file

`accessibility-check-baseline.txt` sits in the same folder as the check's script. Its first line, copied exactly:

`# Known accessibility check problems. Remove a line when it is fixed; never add one.`

Then one line per known problem, sorted in byte order, with three fields separated by one tab:

```
<page>	<rule id>	<target>
```

`<page>` is the page's path from the repository root, or its route. No viewport, theme or other field. An empty baseline holds the first line only.

## Building it

1. **Its place and language.** Write the check in the project's own language and tooling, as stacks.md's row for the config's `Languages and frameworks` says: its runtime, in the folder where the project keeps its scripts (`scripts/` when it has none). The command runs from the repository root. A tool or driver the check needs is a dev dependency in the project's manifest and lockfile, committed with the check; its installed files stay untracked, in the ignore file, as stacks.md's row says.
2. **Its pages, tool and rules**, as "What it checks" says.
3. **Its result**, as "What fails" and "The messages" say.
4. **Its baseline**, written once, as below.

Write the baseline once, now, from today's problems:

1. Write the baseline with its first line only.
2. Run the check. Read each new-problem line. When it is a false positive, fix the check and run it again; never list the line. Then take the page, rule id and target from each remaining new-problem line, and write them under the first line, one per line, tab-separated, sorted.
3. Run the check again and see the pass line. When it prints anything else, fix the check and start again from step 1.
4. Watch both failures once, on a copy: `cp -R` the repository into the scratch folder (`<the session's scratch or temp folder, outside the repository>/accessibility-audit-<slug>/copy`, `<slug>` from the current branch's name as audit.md makes it). In the copy, add a problem to a page (an image with no text alternative) and see the new-problem line and exit 1; undo it, fix one listed problem and see the fixed line and exit 1. With an empty baseline there is none to fix: in the copy only, add one line to the copy's baseline for a problem the check doesn't find, and see the fixed line and exit 1. Then delete the copy. Nothing from the copy enters the repository.

The check has no mode, flag or script that writes or updates the baseline: the steps above write it by hand from the check's own output. Never add a line after step 3: "When it fails after the baseline" says what to do instead. A new problem is fixed in the page, not listed. When a problem is fixed, its line comes out.

The baseline holds for the pages, and every file they load, as this run left them, so SKILL.md step 5 commits the check only with them.

## The config lines

Once the check prints the pass line, the report's `Check built:` line names its command, its script, its baseline and its kind (`browser` or `static`), and both of these go under `For the owner:`, written in full:

- `- Accessibility check: <command>`
- `| Accessibility | <command> | built screens meet <the target> as far as <axe in a browser | the static fallback> can see; the baseline only shrinks | changes to what people see | <seconds | minutes> |`

The row is a line of the config's Checks table: write it with no `- ` before it. With the static fallback, the reply names what it can't see, as stacks.md lists it, above the report.

When the check needs a setup command before it runs (installing the dev dependencies, a browser download), put `- Set up the test environment: <command>` under `For the owner:` too. When the config's line already holds that command, print no line. When it names another command, other than `none`, keep it: `- Set up the test environment: <the config's command>; <command>`.

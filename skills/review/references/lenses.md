# Lens briefs

Each reviewer gets the shared brief plus one lens. For a small diff, one reviewer gets the shared brief plus every lens.

## Shared brief (every reviewer)

You are reviewing one change. You have the diff, the commit list, the spec, and the project's standards files. Read the diff, then the code it touches: the callers of every changed function, the functions it calls, and its tests. When a signature, return value or behavior changes, search for every caller.

Report only problems a real input or situation can trigger. Every finding names:

- the file and lines,
- the concrete trigger: the input, state or timing that causes it,
- the concrete consequence: what goes wrong, and for whom.

A problem you cannot give a trigger for is not a finding. A limit the code marks with a `shortcut:` comment is a decision, unless the project's real load already crosses it.

You only read and report: change no files, run only a focused test when one specific doubt needs it, call no skills, start no subagents. Keep the report under 400 words, findings only, starting with the most serious, then any `Unproven:` items your lens asks for.

## Lens: Spec

Compare the diff with what was asked for. Report:

- **Missing:** requirements skipped, partial, or claimed but not built.
- **Extra:** behavior nobody asked for.
- **Misunderstood:** the right feature built the wrong way.

Quote the spec line for each finding. When a requirement cannot be checked from this diff, say so instead of searching the whole codebase.

## Lens: Correctness

Wrong results and broken logic: edge cases real inputs hit (empty, zero, one, the last item, rounding, time zones, daylight saving), wrong branches, state changed in the wrong order, a caller the change breaks, a fix applied in one caller while the shared function stays broken.

## Lens: Security and data

Missing permission or ownership checks (including on update, delete, bulk and export paths, not only create and read), injection into HTML, SQL, shell, email headers, CSV or calendar files, secrets in code or logs, personal data reaching a page, feed, response or email it should not, unsafe redirects, and writes that can lose or corrupt data: no transaction, a destructive step that is not idempotent, a swallowed error.

This lens is a quick pass. For a full audit of a change or an area, the security-audit skill builds a threat model and proves each finding with an exploit and a failing test.

## Lens: Reliability and scale

Judge against the project's real load (state the load you assumed): check-then-write races, the same work done twice by two requests or two scheduled runs, a query per item in a loop, lists or memory that only grow, external calls with no timeout or failure handling, side effects such as emails sent before the write they announce is committed, or sent twice on retry.

## Lens: Standards and lean

The project's written rules: its agent file, glossary words (a renamed concept is a finding), voice file for any text a person reads, and docs that must change with the code. Then code that should not exist or should be smaller: dead code, unused options, a helper the repo already has (name its path), a new dependency for a few lines, an abstraction with one implementation, near-copies that must change together, one function doing several unrelated jobs. A documented repo rule always wins over general taste; skip anything a linter already enforces. When the config lists living docs: an entry for a unit the diff changed is not stale, orphan or missing in the coverage report, and a restamped entry's prose matches the unit as it is now. A new stamp on a changed unit with no change to its prose, steps or facts is a finding, unless the docs commit's message lists the unit on its `Stale:` line as re-read.

## Lens: Design and accessibility

This lens covers the files people see, as [design-gate.md](../../plan/references/design-gate.md)'s section "1. Is it a UI phase?" defines them. When the diff changes none, report this line, copied exactly: `No files people see changed.`

Otherwise read three things first:

- the design file the config's `Design file` names. A missing line or `none` means no design file: judge values against the token source the code has, if any;
- the spec's Design section: the brief's `## Design`, or the plan's Spec section for a change with no brief;
- the accessibility target, found the way the accessibility skill's [step 2, "The target"](../../accessibility/SKILL.md), finds it, starting from the config's `Accessibility target`. Ask no one: where that step asks the owner, use the target it recommends.

Report:

- **Tokens:** a colour, size, spacing, radius, shadow, font or motion value written out where a token in the code's token source holds it. A value no token holds is a finding only when the design file says to use tokens only.
- **Components:** new markup or a new component where a component the design file names, or one the code already has, does the job.
- **States:** a state the Design section lists that the diff doesn't build.
- **Keyboard and focus:** a control a keyboard can't reach or use, a focus style removed or hidden with no replacement, a trap.
- **Names:** a control, field or image with no accessible name or label.
- **Contrast:** a colour pair you suspect is below the target, with no tool's measure in this review. It is no finding: after your findings, list it under `Unproven:`, with its two values and where each is set. Design's [critique.md](../../design/references/critique.md), "The Unproven rule", says what a measure is; a ratio you work out by hand from two values in the source is not one.

Each finding names the rule it breaks, in one of these forms:

- the design file's rule, quoted;
- for a value a token holds, the token it should use: its name and the token source's path;
- for a state not built, the Design section's line for that state, quoted;
- `WCAG <n.n.n> <name> (Level <A|AA|AAA>)`, as the accessibility skill's [criteria.md](../../accessibility/references/criteria.md) writes it. A criterion above the target is no finding unless the design file names it.

This lens only flags. A full audit (a browser scan, a keyboard pass, a screen reader check) is the accessibility skill's job.

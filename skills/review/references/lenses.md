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

## Lens: Correctness, security and reliability

These generic lenses overlap /code-review; keep them short here. Correctness: edge cases real inputs hit, wrong branches, a caller the change breaks. Security and data: missing permission or ownership checks, injection, secrets or personal data leaking, writes that can lose data (the security-audit skill does a full audit). Reliability: races and double work, a retried operation that isn't safe to repeat, concurrent work with no bound, an error nobody owns (each is expected and handled, retried, or final and reported), a query per item, unbounded growth, external calls with no timeout, judged against the project's real load (state the load you assumed).

## Lens: Standards and lean

The project's written rules: its agent file, glossary words (a renamed concept is a finding), voice file for any text a person reads, and docs that must change with the code. Then code that should not exist or should be smaller: dead code, unused options, a helper the repo already has (name its path), a new dependency for a few lines, an abstraction with one implementation, near-copies that must change together, one function doing several unrelated jobs. A documented repo rule always wins over general taste; skip anything a linter already enforces. When the config lists living docs: an entry for a unit the diff changed is not stale, orphan or missing in the coverage report, and a restamped entry's prose matches the unit as it is now. A new stamp on a changed unit with no change to its prose, steps or facts is a finding, unless the docs commit's message lists the unit on its `Stale:` line as re-read.

## Lens: Design and accessibility

This lens covers the files people see: markup, templates, style sheets, components, screens, and the images and fonts they load. When the diff changes none, say `No files people see changed.`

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
- **Contrast:** a colour pair you suspect is below the target, with no tool's measure in this review. It is no finding: list it under `Unproven:`, with its two values and where each is set. A ratio worked out by hand from the source is not a measure; no visual claim is a finding without a screenshot or run.

Each finding names the rule it breaks, in one of these forms:

- the design file's rule, quoted;
- for a value a token holds, the token it should use: its name and the token source's path;
- for a state not built, the Design section's line for that state, quoted;
- `WCAG <n.n.n> <name> (Level <A|AA|AAA>)`, as the accessibility skill's [criteria.md](../../accessibility/references/criteria.md) writes it. A criterion above the target is no finding unless the design file names it.

This lens only flags. A full audit (a browser scan, a keyboard pass, a screen reader check) is the accessibility skill's job.

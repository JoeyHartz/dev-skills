# Lens briefs

Each reviewer gets the shared brief plus one lens. For a small diff, one reviewer gets the shared brief plus every lens.

## Shared brief (every reviewer)

You are reviewing one change. You have the diff, the commit list, the spec, the project's standards files and any stack files. Read the diff, then the code it touches: the callers of every changed function, the functions it calls, and its tests. When a signature, return value or behavior changes, search for every caller.

Report only problems a real input or situation can trigger. Every finding names:

- the file and lines,
- the concrete trigger: the input, state or timing that causes it,
- the concrete consequence: what goes wrong, and for whom.

A problem you cannot give a trigger for is not a finding. A limit the code marks with a `shortcut:` comment is a decision, unless the project's real load already crosses it. A spec's silence is not permission: where it says nothing, judge by what a reasonable user would expect, and grade the finding by its effect on them.

You only read and report: change no files, run only a focused test when one specific doubt needs it, call no skills, start no subagents. Keep the report under 400 words: findings, starting with the most serious, then any `Unproven:` items your lens asks for, then under `Set aside:` each behaviour you considered and left as out of scope, one line each with the reason, so nothing is dropped silently.

## Lens: Spec

Compare the diff with what was asked for. Report:

- **Missing:** requirements skipped, partial, or claimed but not built.
- **Extra:** behavior nobody asked for.
- **Misunderstood:** the right feature built the wrong way.

Quote the spec line for each finding. When a requirement cannot be checked from this diff, say so instead of searching the whole codebase.

## Lens: Correctness, security and reliability

These generic lenses overlap /code-review; keep them short here, and read as someone trying to break the change. Correctness: name what the change assumes (a key is set, a list isn't empty, setup runs first, a call ends before its timeout) and break it with a real input; a caller the change breaks. Look hardest where a failure is masked: an empty result or default reused to mean an error, so the caller reads "failed" as "nothing"; an error caught and replaced with a default; one of two twin paths (a sibling handler, the command-line and API forms of one action) changed and the other left on the old behaviour. A changed check, test mock, gate or build step that can pass while the real thing fails is a finding. Security and data: read the deleted lines first (a removed guard or check, a narrowed filter, a loosened role or scope, a new route registered on a different router than its neighbours, which is how an endpoint ships unprotected); then ask what the change newly exposes, what it trusts, what can leak through it, and whether each new default is closed (a new route, field or role starts denied); then look for missing permission or ownership checks, injection (into a query, shell or path), secrets or personal data leaking, writes that can lose data (the security-audit skill does a full audit; [secure-defaults.md](../../security-audit/references/secure-defaults.md) lists the safe idiom for each). Reliability: races and double work, two locks taken in opposite orders on two paths, a retried operation that isn't safe to repeat, concurrent work with no bound, an error nobody owns (each is expected and handled, retried, or final and reported), a query per item, unbounded growth, external calls with no timeout, judged against the project's real load (state the load you assumed). Read a schema, migration or query change with [schema-and-migrations.md](schema-and-migrations.md).

## Lens: Standards and lean

The project's written rules: its agent file, glossary words (a renamed concept is a finding), voice file for any text a person reads, and docs that must change with the code. Then code that should not exist or should be smaller: unused options, a helper the repo already has (name its path), a new dependency for a few lines, an abstraction with one implementation. Call code dead only after ruling out each way it is reached: a public interface, a name looked up as a string, framework wiring, a build flag, test-only use. The same kind of work (an endpoint, a screen, a job) follows its nearest sibling's stages, names and error shape; a second pattern for one job is a finding, since the next reader can't predict either. Report one of these smells only with its concrete cost, the later change it makes harder and how: a name that hides what it holds, near-copies that must change together, one function or file changed for several unrelated reasons, one change scattered across many files, a function that works mostly on another module's data, the same few values always passed together, the same branch on one type repeated, a layer that only passes calls on. A documented repo rule always wins over general taste and over these smells; skip anything a linter already enforces.

When the change adds a command, flag or config setting: its errors say what went wrong, why and how to fix it; it has help text; a breaking change to an existing one has a migration path. When the config lists living docs: an entry for a unit the diff changed is not stale, orphan or missing in the coverage report, and a restamped entry's prose matches the unit as it is now. A new stamp on a changed unit with no change to its prose, steps or facts is a finding, unless the docs commit's message lists the unit on its `Stale:` line as re-read.

## Lens: Design and accessibility

This lens covers the files people see: markup, templates, style sheets, components, screens, and the images and fonts they load. When the diff changes none, say `No files people see changed.`

Otherwise read three things first:

- the design file the config's `Design file` names. A missing line or `none` means no design file: judge values against the token source the code has, if any;
- the spec's Design section: the brief's `## Design`, or the plan's Spec section for a change with no brief;
- the accessibility target, found the way the accessibility skill's [step 2, "The target"](../../accessibility/SKILL.md), finds it, starting from the config's `Accessibility target`. Ask no one: where that step asks the owner, use the target it recommends.

Read the change as three people: a first-timer (no data, no context), a power user (keyboard, many items, the same task again and again) and an interrupted one (does a reload, crash or navigating away lose what they typed?).

Report:

- **Tokens:** a colour, size, spacing, radius, shadow, font or motion value written out where a token in the code's token source holds it. A value no token holds is a finding only when the design file says to use tokens only.
- **Components:** new markup or a new component where a component the design file names, or one the code already has, does the job.
- **States:** each container the diff adds or changes (a page, a list or table, a form, a dialog, a panel) builds its four base states: Loading, Empty, Ready and Error, plus Warning where there is risk (data loss, a cost, an irreversible step). Check them even when the Design section is silent or lists older states with no keys, because people meet every state whatever the spec says. Name each state by its Design section key (`reading-list.empty`), or as `<container>.<state>` where it has none. An error shown as Empty is a finding: people read "failed" as "nothing here". Where a filter or search exists, "nothing here yet" and "no results for this filter" stay separate, since each needs a different next step. Each state, and each other state the Design section lists, is built with real content (a long name, an empty field, a real error message), not only sample data. Walk each new interactive element through hover, focus, pressed, disabled, loading, empty and error, in each theme the project has.
- **Known anti-patterns:** a disabled submit, an "Are you sure?" confirm, a page-wide spinner. Each is a finding that cites [patterns.md](../../design/references/patterns.md), unless the design file chose it. A clean scan proves nothing: these are only the patterns a reader can spot, so still walk the states and the three people.
- **Success measure:** where the Design section's `Success measure` names a measure read from the product, the diff builds the signal it reads (an event, a count, a log line), or the signal already exists, because a launch nobody can measure can't be judged.
- **Keyboard and focus:** a control a keyboard can't reach or use, a focus style removed or hidden with no replacement, a trap.
- **Names:** a control, field or image with no accessible name or label.
- **Contrast:** a colour pair you suspect is below the target, with no tool's measure in this review. It is no finding: list it under `Unproven:`, with its two values and where each is set. A ratio worked out by hand from the source is not a measure; no visual claim is a finding without a screenshot or run.

A missing base state or a problem one of the three people hits that no rule below covers is a correctness finding: give its trigger and consequence instead of a rule. Every other finding here names the rule it breaks, in one of these forms:

- the design file's rule, quoted;
- for a value a token holds, the token it should use: its name and the token source's path;
- for another state, or a success measure's signal, not built: the Design section's line for it, quoted;
- for a known anti-pattern, the rule in patterns.md it breaks, quoted;
- `WCAG <n.n.n> <name> (Level <A|AA|AAA>)`, as the accessibility skill's [criteria.md](../../accessibility/references/criteria.md) writes it. A criterion above the target is no finding unless the design file names it.

This lens only flags. A full audit (a browser scan, a keyboard pass, a screen reader check) is the accessibility skill's job.

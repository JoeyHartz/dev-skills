# The Set up interview

Read this at Set up. Facts are found, decisions are asked: look up what the repo can tell you, and ask the owner only about users, motives, goals, priorities and which rules hold.

## Facts to find first

Note where each came from (a file and line, or a command and its output):

- **An existing design file:** the config's `Design file`, `docs/design.md`, or a file found by its name (a design, UI or style guide for screens, not for code). What it says counts as answered.
- **The voice file's audience names**, word for word; the Users table uses them.
- **The design system:** where tokens live and how they are named (a prefix such as `--color-`, a theme object's keys), where components and patterns live. Note the path and the naming, not values. From these, the maturity: `no system yet`, `tokens only`, or `tokens and components`.
- **The platforms:** web, native app, desktop, email, from the README, build files and folders.
- **The viewports:** the breakpoints in the code, in the project's own units.
- **The themes,** and how each is switched.
- **An accessibility check and a stated target:** an axe spec, a lint rule, a CI step; a target named in the README, config or a policy.

In a new project with no code yet, most of these are empty: say so, and ask the owner what they plan (the platforms, the viewports, whether a design system will be adopted or built).

A gap you notice (say, a token the dark theme doesn't override) is a line for `For the owner:` stating the code fact, not something for the file. A measure no tool took is marked Unproven.

## The rounds

Ask in rounds, one decision per question, each with a recommended answer from the facts, worded so "yes" accepts it. Skip what the prompt, a caller or an existing file already answers.

1. **Users:** confirm the audiences (the voice file's names, main audience first), each described by role and situation, not age or gender, and marked seen in data or assumed in its Context cell, so later choices weigh it right. For each: its jobs (functional, emotional, social), motives, context (device, setting, how often), and abilities and assistive tech.
2. **Platforms, viewports and themes:** confirm the ones you found, and which must be supported.
3. **Design system, principles and decisions:** the rules for using the design system (recommend what the code already follows); the principles, each with a one-line why and what it rules out, since a principle that excludes nothing settles no trade-off; the standing decisions, each with its why and when.
4. **Accessibility and open questions:** the target (recommend a stated one, else WCAG 2.2 AA); the questions agents should ask the owner instead of guessing.

## Where each answer goes

| Answer | Design file section |
| --- | --- |
| What the file covers and doesn't | the paragraph under `# Design` |
| Each audience's jobs, motives, context, abilities | `## Users`, one row per audience |
| Platforms and viewports | `## Platforms and viewports` |
| Themes and how each is switched | `## Themes` |
| Maturity, token path and naming, components, patterns, rules | `## Design system` |
| The accessibility target and check | the config, through `For the owner:`; the file only points to it |
| An old file's other accessibility rules | `## Principles` or `## Standing design decisions`, in its own words |
| Principles | `## Principles` |
| Standing decisions | `## Standing design decisions` |
| Open questions | `## Open questions` |

A slot no answer fills (a principle, a rule, a decision of your own) stays out of the file; its question, with your recommended answer, goes under `For the owner:`.

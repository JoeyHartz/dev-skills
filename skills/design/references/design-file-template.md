# Design file template

A suggested shape for the project's design file: the path in the config's `Design file`, or `docs/design.md`. Keep the sections in this order so agents find them; a section the owner has nothing for holds the line `None yet.`

A filled example from another project is [example-design-file.md](example-design-file.md). Copy its structure, never its content.

Replace each slot in angle brackets with the project's own answer. The template holds no project's facts and no rule of taste, and the file never holds a token value: name the tokens file and how its tokens are named instead.

````markdown
# Design

<One paragraph: what the file covers (the screens, components and flows people see), and what it doesn't (words people read: the voice file; the accessibility target: the config).>

## Users

| Audience | Jobs | Motives | Context | Abilities and assistive tech |
| --- | --- | --- | --- | --- |
| <the voice file's audience name, word for word> | Functional: <what they need done>. Emotional: <how they want to feel>. Social: <how they want to be seen or what they share> | <why they come> | <device, setting, how often>; <seen in data | assumed> | <abilities, and the assistive tech they use> |

## Platforms and viewports

- <one platform per bullet>

| Viewport | Width | Why |
| --- | --- | --- |
| <name> | <width as the project's own breakpoints give it, in its own units> | <why the project splits here> |

## Themes

- <one theme per bullet: how it is switched, for example a media query, a class or a setting>

## Design system

- Maturity: <no system yet | tokens only | tokens and components>
- Tokens: <path, and how tokens are named, for example the --color- prefix; or none yet>
- Components: <path; or none yet>
- Patterns: <path; or none yet>
- Rules for using them:
  - <one rule per sub-bullet, as the owner gave it>

<With no system yet, add this line: No design system yet: prototypes flag every value they invent as provisional.>

## Accessibility

The target is the config's Accessibility target, and the check is its Accessibility check.

## Principles

- <the owner's words>. Why: <one line>.

## Standing design decisions

| Decision | Why | Decided |
| --- | --- | --- |
| <what was decided> | <why> | <a date, or before this file> |

## Open questions

- <a question agents ask the owner instead of guessing>
````

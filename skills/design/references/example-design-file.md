Example from one project. Copy its structure, never its content.

# Design

How Field notes looks and behaves for the people who use it: its screens, components and flows. It does not cover the words people read (the voice file) or the accessibility target (the config).

## Users

| Audience | Jobs | Motives | Context | Abilities and assistive tech |
| --- | --- | --- | --- | --- |
| Patrons | Functional: save a note about a book in under a minute. Emotional: feel their notes are safe. Social: share a reading list with a group | Remember what they read | Phone, at home or on the bus, a few times a week; seen in data | Some use larger text; some use a screen reader |
| Staff | Functional: read notes to plan displays; fix sign-up problems. Emotional: feel confident nothing is missed. Social: look prepared at team meetings | Plan displays faster | Desktop at the front desk, daily; assumed | Keyboard users |

## Platforms and viewports

- The web only: phone and desktop browsers.

| Viewport | Width | Why |
| --- | --- | --- |
| Phone | Below 48rem | The layout is one column below the project's one breakpoint |
| Desktop | 48rem and up | The page gets a centered, wider column at the breakpoint |

## Themes

- Light: the default, set by the system's color-scheme setting.
- Dark: set by the same system setting (prefers-color-scheme); there is no switch in the app.

## Design system

- Maturity: tokens and components
- Tokens: `src/tokens.css`, named by prefix: `--color-`, `--space-`, `--radius-` and `--font-`
- Components: `src/components/`
- Patterns: none yet
- Rules for using them:
  - Every color and spacing comes from `src/tokens.css`.
  - New components go in `src/components/`.

## Accessibility

The target is the config's Accessibility target, and the check is its Accessibility check.

## Principles

- A patron can save a note with one hand on a phone. Why: most notes are written on the bus.
- Staff screens show every note without paging. Why: staff scan the whole list.

## Standing design decisions

None yet.

## Open questions

- Should staff get a separate theme?

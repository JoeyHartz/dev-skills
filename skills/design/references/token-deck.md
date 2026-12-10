# The token deck

Read this when system.md says to write the deck. A token deck lists the tokens System proposes for the project, the places in the code each one replaces, and the drift from the tokens the project already has. The owner approves it before anything changes, and the brief shape writes from it names it as its spec.

## Where it goes

The deck is a markdown file at `<the config's Specs and briefs folder>/<YYYY-MM-DD>-tokens-<scope>.md`. With no `Specs and briefs` line, the folder is `docs/specs/`. `<YYYY-MM-DD>` is today's date. `<scope>` is a few words naming what the deck covers, joined by hyphens, for example `whole-app`. It holds only lowercase letters, digits and hyphens, so the path is safe in `git add -- <path>`.

Never overwrite a deck file: it may hold the owner's edits or approval. When the path is taken, write the next free name, `<YYYY-MM-DD>-tokens-<scope>-2.md`, then `-3`, and so on, and put this line under `For the owner:`, copied exactly with its slots filled in, naming each deck already at those paths:

`An earlier token deck for this scope is at <path>; I left it as it was. Delete the one you don't want.`

The file is always written. When the session has a tool that makes a document the owner can edit and comment on (such as Claude Docs), also draft the deck there, with the same content, and put its link on the `Draft:` line. Otherwise the line reads `Draft: none`.

## The template

Copy this shape, with every heading and line in this order. Copy the paragraph under `## How to read this deck` exactly.

```markdown
# Token deck: <scope, in words>

- Status: draft
- Start: <code with no system | a system with gaps or drift | a prototype's provisional values | an adopted system>
- Design file: <path, or none>
- Token source: <path> (<format, for example CSS custom properties>), <existing | proposed>
- Found: <p> places in <m> files, <v> distinct values
- Draft: <link to the editable draft, or none>

## How to read this deck

Each table proposes tokens. Token is the proposed name, Value is what it holds, Source is where the value was found or who gave it, and Replaces is every place in the code that will use the token instead of a value written out, as file and line. Raw values hold the values; Roles say what a value is for and point to a raw value; Component tokens belong to one component. Drift lists the places that already break the tokens the project has. Edit any cell to change a proposal, and check each item under To confirm before the brief is written.

## To confirm

- [ ] <one decision per line, with its recommended answer>

## Raw values

| Token | Value | Source | Replaces |
| --- | --- | --- | --- |
| `<name>` | `<value>` | <source> | `<path>:<line>`, `<path>:<line>` |

## Roles

| Token | Value | Source | Replaces |
| --- | --- | --- | --- |

## Component tokens

| Token | Value | Source | Replaces |
| --- | --- | --- | --- |

## Drift

### Hard-coded values that match a token

| Place | Value | Token to use |
| --- | --- | --- |

### Near-duplicates of a token

| Place | Value | Nearest token | Its value |
| --- | --- | --- | --- |

### Tokens nobody uses

| Token | Defined at |
| --- | --- |
```

## Filling it in

- **Status:** design writes `draft`. Only shape sets `approved`, once the owner approves the deck.
- **Start:** the start system.md picked, copied exactly.
- **Design file:** the design file read, or `none`.
- **Token source:** the existing source and its format, marked `existing`; with none, the path and format system.md's Token source gives, marked `proposed`.
- **Found:** from the inventory: `<p>` places, as inventory.md defines a place (so a line with two values counts two), the `<m>` files they sit in, and `<v>` distinct values after inventory.md's Same value.
- **To confirm:** one checkbox per line, each a decision with its recommended answer and why, in this order:
  1. the naming scheme;
  2. one item per kind the deck holds raw values for (colour, size, spacing and so on): its scale, the kind's values in order, with the recommended answer to keep it as found, or to keep it with the merges the near-duplicate items recommend;
  3. each near-duplicate group, in inventory.md's form;
  4. each value that matches a token in some themes only, as inventory.md's Drift says;
  5. the token source's path: a proposed one, or the existing one the deck extends;
  6. each name or role you're unsure of, and each role that uses several raw tokens, as The tiers says;
  7. with an adopted system, each mapping;
  8. from a direction prototype, each value in a group its header line's `Values:` sentence doesn't name as `the owner's`, with the recommended answer to keep it or a change and why.

  With nothing to confirm, the section holds the line `None.`
- **Token:** the recommended name, in backticks, in the naming scheme the To confirm item recommends: the token source's existing naming, else the naming the code already uses for any shared value, else kind then step (for example `color-1`, `space-2`). A name is a proposal, never settled.
- **Value:** on a Raw values row, the canonical value. On a Roles row, the raw token it points to, in backticks; with themes, `<theme>: <value>; <theme>: <value>`. Every value is one the project holds, the owner gave or a direction prototype proposed (kept with its `provisional in` Source and asked under To confirm): never one of your own.
- **Source:** `found: <value> (<n>)` for each value grouped on the row, comma-separated, the canonical value first, each near-duplicate followed by ` near-duplicate`; or `owner`; or `provisional in '<branch>':<path>`; or the adopted system's name. A Roles row counts only its own places.
- **Replaces:** each place in inventory.md's form (`` `<path>:<line>` ``, or `` `'<branch>':<path>:<line>` `` for a prototype), comma-separated. Every place the inventory found appears exactly once in the whole deck, on the row of the token the code will use there: a Roles row when a role covers it, else a Raw values row, else a Drift row. A Raw values row whose places all moved to roles reads `none (used by roles)`.
- **Empty parts:** an empty table section holds the line `None.` in place of its table. `## Drift` with no token source holds only `None: no token source yet.`

Write a `|` inside a cell as `\|`.

### The tiers

- **Raw values:** one token per canonical value per kind, after inventory.md's Same value and its near-duplicate groups.
- **Roles:** for colours, sort each place by the property it sets: text, surface, border, action or focus. Give each role one role token per raw token it uses, pointing to that raw token; when one role uses several raw tokens, add a To confirm item asking whether they should be one. For other kinds, add a role only when the code shows one value used for one purpose everywhere it appears. With themes the code has (a dark-mode media query, a theme class or attribute), a role's Value gives each theme's raw token.
- **Component tokens:** only when a component holds a value no other place uses and the owner should be able to change it alone. Else `None.`

### With an adopted system

`Start: an adopted system`. Under `## Raw values`, in place of its table, write the line `None.` and under it `The values live in <the adopted system>.` Roles map the project's role tokens to the adopted system's tokens: Value is the adopted token's name, Source is the adopted system's name, and each mapping is a To confirm item. Replaces lists the places the inventory found, as usual; with no code yet, it reads `none (no code yet)`.

## After it's approved

shape asks the To confirm items and the approval question, sets `Status: approved`, and makes the approved deck the brief's spec. How it does each, and the brief's phases, are in shape's `SKILL.md`.

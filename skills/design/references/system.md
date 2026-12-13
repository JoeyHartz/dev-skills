# System

Read this when the owner asks for System. System makes, finds or repairs a design system's tokens: it lists the values the code writes out, proposes tokens for them in a token deck, and hands the deck to shape to become a brief. It writes the deck only. Each value in the deck is one the project holds, the owner gave, or a direction prototype proposed (marked provisional); each name, scale or colour choice is a To confirm item with a recommended answer.

## Pick the start

Take the first that holds:

1. A prototype branch and its winning variant are named: `a prototype's provisional values`.
2. A token source exists (the design file's `- Tokens:` path, or a file that defines shared values the code references): `a system with gaps or drift`.
3. The tracked files hold UI code: `code with no system`.
4. Else: No code yet, below.

Read the design file first for the token source and its naming, themes and viewports. Read a prototype winner with `git show '<branch>:<path>'` rather than switching to it; if the checkout is on a `prototype/*` branch, ask the owner to switch back first.

## The steps

1. **Inventory** every place a token could hold, as [inventory.md](inventory.md) says.
2. **Drift:** with a token source, sort each found value as inventory.md's Drift says.
3. **Tiers:** group the rest into Raw values, Roles and Component tokens, as [token-deck.md](token-deck.md)'s The tiers says.
4. **To confirm:** list the decisions token-deck.md names, each with a recommended answer.
5. **Deck:** write it at token-deck.md's path and shape. When every value already uses a token and none goes unused, write no deck and tell the owner so.
6. **Shape:** hand the deck to shape (the Skill tool with `shape`, design as the caller) to turn it into a brief, or tell the owner that's the next step. Carry shape's open questions and next step under `For the owner:`.

**Components.** When the deck names components, one purpose and behaviour is one component even when it looks different, and the same look with a different purpose is two, since callers depend on what a component does. A new component's spec lists its variant dimensions (such as size and emphasis) and every state; it goes in the brief shape writes from the deck, or as a To confirm item in the deck. Renaming or removing a prop breaks its callers, so mark it there as breaking. Before copying markup from a UI kit's docs or templates, check the installed version: a class the installed version lacks renders unstyled with no error.

**Token source.** An existing one is extended (`existing`). With none, propose the format the platform reads, at a path the deck proposes (`proposed`); the path is a To confirm item.

## No code yet

A new project with no UI code. Find what exists first: an organization brand guide or published design system (search the web by the organization's public name, if the session can), the platform's own design system, a component library already in the package manifest.

A page the owner admires can seed the deck: with a browser, read its style values (on the web, its custom properties and computed styles), not only a screenshot, since a screenshot hides the scale behind each value. Its values are To confirm, like a prototype's.

Ask whether to adopt an existing design system or build one, recommending adopt when one of those exists:

- **Adopt:** write the deck with `Start: an adopted system`, as token-deck.md's With an adopted system says.
- **Build:** offer a direction prototype (the prototype skill's direction kind) for the key screen, passing any colours, fonts or look the owner gave. Once the owner picks a direction, inventory the winner's files as a prototype start and write the deck from its token set; its values stay provisional and To confirm. Without a pick, or with none winning, write no deck and say what's next. A repository with no commit yet needs a first commit before a prototype branch.

With no one to answer, print the adopt-or-build question with its recommendation under `For the owner:` and write no deck.

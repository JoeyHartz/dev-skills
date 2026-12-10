# System

Read this at System. System makes, finds or repairs a design system's tokens: it lists the values the code writes out, proposes tokens for them in a token deck, and calls shape to turn the deck into a brief. It writes the deck only: no code, token source, component or design file changes. A direction prototype it calls for is prototype's, on its own branch. Every value in the deck is one the project holds, the owner gave or a direction prototype proposed, and every name, scale or colour choice goes under `To confirm` with a recommended answer, as token-deck.md's To confirm says.

## Pick the start

Take the first that holds:

1. The request or a caller names a prototype branch and a pick (a `prototype/<slug>` branch and its winning variant's key, or an answer block's `- Winner:` line): `a prototype's provisional values`.
2. A token source exists: the design file's `- Tokens:` path, or a file the inventory finds that defines shared values the code references (CSS custom properties, a theme object, `theme.json`, a platform theme file): `a system with gaps or drift`.
3. The tracked files hold UI code (markup, style sheets, templates, components): `code with no system`.
4. Else: No code yet (below).

No code yet is not a `Start:` value. Its adopt answer writes a deck whose start is `an adopted system`.

## Facts first

Read the design file: the config's `Design file`, else `docs/design.md`. With none, go on. Take from it the token source and its naming, the themes and the viewports.

Never switch branches yourself. A prototype you call switches to its own branch; with a pick it switches back, and with no pick the checkout stays on `prototype/<slug>`. When `git branch --show-current` names a `prototype/*` branch, write no deck and call no shape: put this line under `For the owner:`, copied exactly with its slot filled in, and go to the report:

`This checkout is on <branch>. Switch back to your working branch, then ask System again.`

Read a prototype winner with `git show '<branch>:<path>'`, the branch in single quotes, writing each `'` in it as `'\''`.

## The steps

1. **Inventory.** List every place as [inventory.md](inventory.md) says: where to look, what counts, what never counts, same value and near-duplicates.
2. **Drift.** For `a system with gaps or drift`, and for a prototype's provisional values when a token source exists, sort each found value as inventory.md's Drift says.
3. **Tiers.** Group what's left into Raw values, Roles and Component tokens, as [token-deck.md](token-deck.md)'s The tiers says. Every place lands on exactly one row.
4. **To confirm.** List the decisions token-deck.md's Filling it in names under To confirm, each with its recommended answer. When a `frontend-design` skill is listed in the session, read it: its aesthetic direction informs these recommended answers, and it adds no rule.
5. **Deck.** Write the deck at the path and in the shape token-deck.md gives. **Nothing to change:** when the inventory finds no value written out and drift finds no token nobody uses, write no deck, call no shape, and put this line under `For the owner:`, copied exactly with its slot filled in:

   `Every value in <scope> already uses a token; no token deck needed.`

6. **Shape.** Call the Skill tool with `shape`, with the deck's path, saying design is the caller and the idea is to make or repair the design system's tokens from the deck. When no one is there to answer, say the owner isn't there. A headless run writes the deck and still calls shape.

**Token source.** An existing one is `existing`, and the deck extends it. With none, propose the format the platform reads and the code already uses for any shared value, at a path the deck proposes (`proposed`). Either way, the path is a `To confirm` item, as token-deck.md's To confirm says.

## No code yet

Find the facts first, each with where it came from:

- an organization brand guide or published design system: with a web tool, search for it by the organization's public name; else ask the owner;
- whether the platform has its own design system;
- whether a component library is already chosen, from the package manifest.

Then ask, in shape's format, with a recommended answer that names `adopt <the system>` or `build`, and why from the facts: adopt when one of those exists, else build.

`❓ Should this project adopt an existing design system rather than build its own?`

- **Adopt:** write the deck with `Start: an adopted system`, as token-deck.md's With an adopted system says, and call shape.
- **Build, with no commit yet** (`git rev-parse --verify --quiet HEAD` prints nothing): write no prototype and no deck, call no shape, and put this line under `For the owner:`, copied exactly, then go to the report:

  `This repository has no commit yet. Make a first commit, then ask System again.`

- **Build:** call the Skill tool with `prototype` for a direction prototype, saying design is the caller, with the key screen the request names, the Design section the caller passed (when there is one), any colours, fonts or look the owner gave, the owner's pick when the request or caller names one, and whether the owner is there. Its request ends on this line, copied exactly: `Design's System is the caller and is still running: after prototype returns, go on with System's build answer: the deck from the winner and the shape call, or the no-pick lines. Prototype's hand-over doesn't end the reply.` prototype builds the directions, critiques them and returns its answer block. When it returns no answer block, write no deck and call no shape: put what came back under `For the owner:` and go to the report. Whatever comes back, put under `For the owner:` each item prototype returns from design's reports and each question under `The critique also asks:`, with its recommended answer, and prototype's uncommitted line when it returns one. Then:
  - **A winner:** run the prototype start (`Start: a prototype's provisional values`) on the winner's files, as Pick the start's first start, from The steps' inventory on. The winner's files on the answer block's `prototype/<slug>` are the page, `direction-prototype.<ext>`, and `direction-prototype-variant-<key lowercased>.<ext>`; when the `- Winner:` line keeps parts of other directions, those parts' lines come from their files, and a kept part's token replaces the winner's token of the same name, as inventory.md says. Write the deck from that token set and call shape, as The steps say. Each value in a group the header line's `Values:` sentence names as not `the owner's` keeps its `provisional in` Source and is a To confirm item, with a recommended answer, as token-deck.md's To confirm says.
  - **No pick** (prototype returns saying no variant was picked): write no deck and call no shape. Put these two lines under `For the owner:`, copied exactly with their slots filled in, then the hand-over prototype returned, and go to the report:

    `No token deck yet: pick a direction on prototype/<slug>, then ask System for a token deck from prototype/<slug> and your pick.`

    `This checkout is still on prototype/<slug>. Switch back to your working branch before you ask System for the deck.`

  - **`Winner: none`:** write no deck and call no shape. Put the answer block under `For the owner:`, then go to the report.
  - **The dirty-tree question** (prototype built nothing): write no deck and call no shape. Put the question under `For the owner:`, then go to the report.

- **No one to answer:** write no deck and call no shape. Print the question with its recommended answer, then this line, copied exactly, and put both under `For the owner:`; then go to the report:

  `No token deck yet: the adopt-or-build question is unanswered.`

## For the owner

After a deck is written, put this line under `For the owner:`, copied exactly with its slots filled in:

`I wrote a token deck at <path> for <v> values at <p> places and called shape to turn it into a brief. No code changed.`

When shape ends or stops, also put under `For the owner:`, inside the report block: each question shape asked that no one answered, with its recommended answer; each file shape left for the caller to commit; and the next step shape gave.

A deck path already taken gets token-deck.md's earlier-deck line.

## Done when

The deck is written at its path with shape called on it; or the nothing-to-change line, the prototype-branch line, the no-commit line, the no-pick lines and prototype's hand-over, a `Winner: none` answer block, or what prototype returned with no answer block (its dirty-tree question, its uncommitted line), with every item prototype returned for the owner, the adopt-or-build question and its unanswered line, or a question inventory.md's prototype steps ask is ready for the report; and `git status` shows no file this step wrote other than the deck (shape's files are shape's, and a direction prototype's stay on its `prototype/<slug>` branch, which stays checked out when no direction was picked).

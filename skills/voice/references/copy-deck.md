# The copy deck

Read this when you write a copy deck: a large revision, or one that follows a change to the voice file's rules. A copy deck lists, screen by screen, the copy that changes: what people read today and the new text. The owner approves it before anything changes, and the brief shape writes from it names it as its spec.

## Where it goes

The deck is a markdown file at `<the config's Specs and briefs folder>/<YYYY-MM-DD>-copy-<scope>.md`. With no `Specs and briefs` line, the folder is `docs/specs/`. `<YYYY-MM-DD>` is today's date. `<scope>` is a few lowercase words joined by hyphens naming what the deck covers, for example `sign-up-and-notes`.

Don't overwrite a deck file: it may hold the owner's edits or approval. When the path is taken, write `-2`, `-3` and so on, and tell the owner where the earlier deck is.

When the session has a tool that makes a document the owner can edit and comment on, you may also draft the deck there and put its link on the `Draft:` line; otherwise it reads `Draft: none`.

## The template

A suggested shape. Shape reads the `- Status:`, `- Voice file:` and `- Draft:` lines and the `## To confirm` list, so keep those.

```markdown
# Copy deck: <scope, in words>

- Status: draft
- Voice file: <path, or none (default rules)>
- Copy lives in: <the config's value, or what Audit found>
- Changes: <n> strings on <m> screens
- Draft: <link to the editable draft, or none>

## How to read this deck

Each screen below lists only the strings that change. Field is the name the project's code uses for the string, Current is what people read today, and Proposed is the new text. Edit Proposed to change a line, or write "keep" in it to leave the current text. Check each item under To confirm before the brief is written.

## To confirm

- [ ] <one fact or decision per line>

## <Screen name, as people see it>

| Field | Current | Proposed |
| --- | --- | --- |
| `<the key, id or label the project uses for the string>` | <the text today> | <the new text> |
```

## Filling it in

- **Status:** voice writes `draft`. Only shape sets `approved`, once the owner approves the deck.
- **Changes:** the strings that change, and the screens they sit on.
- **To confirm:** one checkbox per line, each a fact or a decision with your recommended answer. Facts are what Audit couldn't settle from the repo, such as a name the voice file doesn't list or a standing sentence the voice file lacks for a topic the copy covers. Decisions are what only the owner makes, such as which of two names to keep. With nothing to confirm, the section holds the line `None.`
- **Screens:** one `##` section per screen, named as people see it: its current title or heading, as the product shows it today, in the order a person meets them. A screen with no string that changes gets no section.
- **Rows:** only strings that change get a row. Field is the string's key, id or label exactly as the project keys it, in backticks: a dotted path for nested JSON (`checkout.pay_failed`), or the closest thing the code has when copy is scattered (an id, a label, a file and line). The key never changes, even when it reads as copy. Current is the text today, word for word, or `none (new)` for a new string. Proposed is drafted and checked as Write says. Write a `|` inside a cell as `\|`. Write a line break inside a cell as `<br>`; when the text goes into the code, each `<br>` becomes the line break it stands for.

## After it's approved

shape asks the To confirm items and the approval question, and makes the approved deck the brief's spec. Once its `Status:` line reads `approved`, the deck is approved wording for Write.

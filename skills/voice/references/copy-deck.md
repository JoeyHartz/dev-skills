# The copy deck

Read this at Audit, when the strings that change are over the limit. A copy deck lists, screen by screen, the copy that changes: what people read today and the new text. The owner approves it before anything changes, and the brief shape writes from it names it as its spec.

## When to write one

Count the strings that change and the screens they sit on. A screen is what SKILL.md step 3 counts as one: a page or view a person sees at once, a section with its own nav link or route, a dialog, or an email.

- One screen at most and 20 strings at most: write no deck. Audit fixes the strings in place.
- More than one screen, or more than 20 strings: write the deck and change no copy. Both limits must hold to fix in place, so 3 strings on two screens get a deck.

## Where it goes

The deck is a markdown file at `<the config's Specs and briefs folder>/<YYYY-MM-DD>-copy-<scope>.md`. With no `Specs and briefs` line, the folder is `docs/specs/`. `<YYYY-MM-DD>` is today's date. `<scope>` is a few lowercase words joined by hyphens naming what the deck covers, for example `sign-up-and-notes`.

The file is always written. When the session has a tool that makes a document the owner can edit and comment on (such as Claude Docs), also draft the deck there, with the same content, and put its link on the `Draft:` line. Otherwise the line reads `Draft: none`.

## The template

Copy this shape, with every heading and line in this order. Copy the paragraph under `## How to read this deck` exactly.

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
- **Changes:** the counts from "When to write one": strings that change, and the screens they sit on.
- **To confirm:** one checkbox per line, each a fact or a decision with your recommended answer. Facts are what Audit couldn't settle from the repo, such as a name the voice file doesn't list or a standing sentence the voice file lacks for a topic the copy covers. Decisions are what only the owner makes, such as which of two names to keep. With nothing to confirm, the section holds the line `None.`
- **Screens:** one `##` section per screen, named as people see it: its current title or heading, as the product shows it today, in the order a person meets them. A screen with no string that changes gets no section.
- **Rows:** only strings that change get a row. Field is the string's key, id or label exactly as the project keys it, in backticks: a dotted path for nested JSON (`checkout.pay_failed`), or the closest thing the code has when copy is scattered (an id, a label, a file and line). The key never changes, even when it reads as copy. Current is the text today, word for word, or `none (new)` for a string a Write asked for that doesn't exist yet. Proposed is drafted and checked as Write's sub-steps 4 and 5 say. Write a `|` inside a cell as `\|`. Write a line break inside a cell as `<br>`; when the text goes into the code, each `<br>` becomes the line break it stands for.

## After it's approved

shape asks the `To confirm` items with the rest of its questions and writes each answer that changes wording into the Proposed cells. Last, it asks the owner to approve the deck. On no, it writes what they'd change into the Proposed cells and the deck stays `draft`. On yes, when `Draft:` is a link, it compares the draft's text with the file and asks the owner which wins when they differ, then sets `Status: approved`. With no one to answer, shape leaves the deck `draft`, writes no brief and hands back its questions. The approved deck is the brief's spec: the brief names it on a `Copy deck: <path>` line, and its phases split the deck by screen. Each Proposed cell is then approved wording for Write; a cell that reads `keep` leaves the current text as it is.

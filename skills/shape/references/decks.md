# Shaping with a deck

Read this only when voice called shape with a copy deck, or design called it with a token deck. The deck is the spec: shaping settles its open items, gets it approved, and phases the work it describes.

## Grilling (step 2)

- The deck's `To confirm` items join the frontier. Write each answer into the deck line or cell it changes: wording into a copy deck's Proposed cells; a token, a value or the token source into a token deck's tables or its `Token source:` line.
- With a copy deck, skip the no-voice-file Set up call. When its `Voice file:` line reads `none (default rules)`, add a question: run voice's Set up, then Audit again, before approving? On yes, write no brief and tell the owner to run them. Don't run voice's Audit yourself.
- Skip the design part: the deck already covers what people see.
- Last, ask the owner to approve the deck. On no, write what they'd change into it, keep it `draft` and ask again next round. On yes, when `Draft:` is a link, compare its text with the file and ask which wins when they differ; copy the draft back only when it wins. Then set `Status: approved`.
- **No one to answer** (a headless run, or the caller says the owner isn't there): print every open question in one round, the approval question among them, each with your recommended answer; leave the deck `draft`; name each file you changed but didn't commit; write no brief, and stop. Only the owner approves a deck.

## Writing the brief (step 4)

- `## Design` reads `none: copy only; the voice skill handles it.` for a copy deck, or `none: a token deck is this brief's spec; design's System chose its values.` for a token deck.
- Name the deck on a `Copy deck: <path>` or `Token deck: <path>` line under the brief's `Progress log:` line. With a copy deck, the brief points at the deck for wording rather than copying it.
- A copy deck's phases split it by screen; voice's Write takes the approved deck as approved wording.
- A token deck's first phase makes or extends the token source (its `Token source:` line says which; with an adopted system, it adds the role tokens), later phases swap hard-coded values by file or screen, and the last points the design file's `## Design system` at the source, through design's Set up.

## Hand-off (step 5)

Commit the deck with the brief. Then stop without calling plan: the caller still has steps to finish. Give the kickoff line from the brief's How to work section.

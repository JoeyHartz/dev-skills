# Direction prototype

Read this when the kind is direction: which visual direction a new project takes. Step 1 takes its count, keys and names from When; step 3, after `prototype/<slug>` is checked out, follows the rest.

A direction prototype shows two or three looks for one key screen of a project that has no UI code yet. It is the one prototype whose variants differ in style rather than structure, and the one allowed a standalone page, because a new project has no host page. Each direction carries its own provisional token set, and the winner's set becomes design's token deck. Every rule of the skill holds: the branch, no tests, no real writes, the gated switcher, the header line, a critique each round, and the owner picks.

## When

Build a direction prototype only when design's System calls you for one, from its No code yet build answer. Step 1 says where other requests for directions go.

Pick two or three directions, three by default, keyed `A` to `C`. Name each for its look: `B (warm paper)`. This replaces step 1's count of two to five.

Done when design's System is the caller, and each direction has its key and a name for its look.

## The key screen

Every direction shows the same key screen, so the owner compares looks, not content. Take the first that holds:

1. The main screen of the flow in the Design section the caller passed.
2. The screen the request or the caller names ("the plot booking page").
3. Ask, in shape's format, with a recommended answer from the request:

   `❓ Which screen should the directions show? It should be the one people use most.`

   With no one to answer, build on the recommended answer and add this sentence to the header line, copied exactly with its slot filled in: `Key screen: <screen>, the recommended answer; no one was there to confirm it.`

Fill the screen with content that reads as real for the project's users, from the request, the README and the Design section, held in memory: the skill's no-real-writes limit holds, so every save, booking or send is a stub.

Done when the key screen is named, and its content and stubs are in memory.

## The directions

Each direction lives in its own file, `direction-prototype-variant-<key lowercased>.<ext>` (`direction-prototype-variant-b.<ext>`), at the repository root, unless the platform keeps pages in a folder the code or config names. Use the page format of the platform the config or README names; with none, a web page that opens from its file, with no build step.

At the top of each file sits the direction's token set, in the format the page's styling reads (for example, custom properties at the top of its style sheet):

- **palette:** the text, surface, border, action and focus colours;
- **type:** the font families, sizes, line heights and weights;
- **spacing:** the steps of its spacing scale;
- **shape:** the corner radius, and any border width or shadow the look needs.

Every value in the set is on its own line and carries the provisional marker, as [ui.md](ui.md)'s "The provisional marker" says. Below the set, the file uses only the set's names; a value the set lacks joins the set, marked.

Where each group's values (palette, type, spacing, shape) come from, take the first that holds for that group:

1. The owner's: colours, fonts or a look the prompt or the caller gives.
2. A `frontend-design` skill listed in this session: read it, and let its aesthetic direction choose each direction's values.
3. Else your own proposals.

Every value stays marked provisional, whatever its source.

Say which in the header line, copied exactly with each slot filled in: `Values: palette <the owner's | the frontend-design skill's | this session's proposals>, type <...>, spacing <...>, shape <...>.` Each `<...>` takes one of the same three. design's System reads it to know which values the owner has yet to confirm.

The directions differ from each other in palette, type, spacing and shape, and never in structure: each shows the key screen with the same content, layout and order. When two come out alike, redo one and name what it must avoid ("no serif type, no warm palette").

Done when each direction has its file with its token set at the top, every value in the set is marked provisional, the rest of the file uses only the set's names, and no two directions share a palette or type.

## The page and the switch

The page is `direction-prototype.<ext>`, beside the direction files. It holds the header line, loads the switcher bar, and shows the direction the switch names.

The header line is step 3's, at the top of the page as a comment, with this sentence, copied exactly: `Standalone page: a new project has no host page.` The sentences before `Throwaway:` go in this order: `Key screen:` (when there is one), `Values:`, `Standalone page:`. Its `Provisional values:` sentence counts the marked values in every direction's token set and in the page.

The switch and the switcher bar are [ui.md](ui.md)'s "The switch" and "The switcher bar". With no dev-only check in a new project, the bar is gated on the switch being present, as the skill's hard limit says.

Done when the page shows each direction by its key, a missing or unknown key shows `A`, the bar cycles through every direction, and the header line holds the `Standalone page:` sentence and a count that matches the marked lines.

## Before the hand-over

Open each direction once: with the project's start command when it has one, else by opening the page's file in a browser. With no browser and no run that shows a direction, put this line where step 4 puts a check you could not run, before the critique block, copied exactly with its slots filled in: `Unproven: how A (<name>), B (<name>)[, C (<name>)] render; no browser or run in this session showed them.` Note what the owner will use: the start command and its URL with `?variant=A`, or, with no start command, the page's `file://` path with `?variant=A`.

Check each direction against the caller's Design section, as [ui.md](ui.md)'s "Before the hand-over" says, with its gap lines.

For each group whose values are not the owner's, tell design's Critique, in the step 4 call, that its values are proposals (yours or the `frontend-design` skill's), so the block asks the owner to confirm the winner's values in that group.

Done when every direction renders on the page, or the `Unproven:` line names each direction no browser or run showed; you have the start command and URL or the `file://` path, each carrying `?variant=A`, and each direction was checked against the caller's Design section.

## The hand-over

The skill's step 4 sends ui.md's web-page hand-over, word for word. With no start command, fill `<command>` with `your browser` and `<URL>` with the page's `file://` path and `?variant=A`:

`The prototype is ready. Start it with your browser, then open file:///<path>/direction-prototype.<ext>?variant=A. Switch variants with ...`

In step 5's answer block, `- Kind:` reads `direction`, and `- Rewrite:` reads, copied exactly with its slot filled in with the `- Winner:` line's key and name:

`System writes a token deck from <winner>'s provisional token set.`

With `- Winner: none`, `- Rewrite:` reads `none`, as step 5 says. Step 6 returns the block to design's System.

Done when the hand-over was sent in ui.md's web-page form with the URL or `file://` path, and the answer block's `- Kind:` and `- Rewrite:` lines read as above.

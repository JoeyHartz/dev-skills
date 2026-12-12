# Direction prototype

Read this when the kind is direction: which visual direction a new project takes. It shows two or three looks for one key screen of a project with no UI code yet. Its variants differ in style, not structure, and it is the one prototype allowed a standalone page, since a new project has no host page. Each direction carries its own provisional token set; design's System can turn the winner's set into a token deck.

The `frontend-design` skill is a lighter alternative when the owner wants one direction chosen for them rather than two or three to compare; when it's listed, it can also inform the values here.

## The key screen

Every direction shows the same key screen, so the owner compares looks, not content: the main screen of the caller's Design section, the screen the request names, or, failing both, ask which screen people will use most, with your recommendation. Fill it with content that reads as real for the project's users, held in memory, with every save or send stubbed.

## The directions

Each direction lives in its own file, `direction-prototype-variant-<key>.<ext>`, at the repository root or in the folder the platform keeps pages in. Use the platform's page format; with none chosen yet, a web page that opens from its file with no build step.

At the top of each file sits its token set, in the format the page's styling reads (for example custom properties):

- **palette:** text, surface, border, action and focus colours;
- **type:** families, sizes, line heights and weights;
- **spacing:** the steps of its scale;
- **shape:** corner radius, and any border width or shadow the look needs.

Each value is on its own line with the provisional marker ([ui.md](ui.md)'s "The provisional marker"), and the rest of the file uses only the set's names. Take values from the owner first (colours, fonts or a look they gave), then the `frontend-design` skill if listed, then your own proposals; say in the header line which groups are the owner's, so the critique asks the owner to confirm the rest.

The directions differ in palette, type, spacing and shape, and keep the same content, layout and order. When two come out alike, redo one and name what it must avoid ("no serif type").

## The page and the switch

The page is `direction-prototype.<ext>`, beside the direction files: it holds the header line, loads the switcher bar, and shows the direction the switch names, as [ui.md](ui.md)'s "The switch and the switcher bar" says. With no dev-only check in a new project, gate the bar on the switch being present.

## Before the hand-over

Open each direction once, with the start command if there is one, else from the file in a browser. With no browser, say in the hand-over that how the directions render is unproven. Hand over as ui.md suggests, with the `file://` path and `?variant=A` when there's no start command.

In the answer block, `- Kind:` reads `direction`, and `- Rewrite:` says that design's System can write a token deck from the winner's provisional token set.

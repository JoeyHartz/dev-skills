# UI prototype

Read this in step 3 when the question is how something should look: a page, a screen, a layout, which information comes first. You have already written the question and checked out `prototype/<slug>`. When the question is whether a state model or flow holds up, read `logic.md` instead.

A UI prototype puts two to five variants inside the real page the feature would live in. The owner flips between them with one switch and picks a winner, or takes parts from several.

## The host page

Find the page the feature would live in, and put the variants inside it. A variant judged beside the real header, navigation, data and density shows its problems; the same variant on an empty page looks fine. A feature that has no page yet but would sit inside one (a new section, a new card, a new step in a flow) still goes inside that page.

A new route is the last resort, for when no existing page could host the feature. Follow the project's own routing convention, put `prototype` in its path or file name, and give the reason in the header line.

**Reproduce it first.** Before drafting any variant, get the host page rendering on the branch as it is now: its current screen, with its real header, navigation, components and data. Read the files it renders and the components it uses. Each variant then replaces only the part the question is about, so the rest of the screen stays the real product.

Done when you can name the host page, or the new route and why no existing page could host it, and the host page renders on the branch as it is, before any variant.

## The header line

Write the header line in the skill's step 3 at the top of the prototype's main file, as a comment. With a new route, its reason goes where step 3 says. Fill in its `Provisional values:` sentence once the variants are drafted, from "The provisional marker" below.

Done when the header line is at the top of the main file with every variant, the switch and the `Provisional values:` sentence filled in.

## The variants

Draft one variant for each key step 1 picked.

First read the design file's `## Design system` (the file at the config's `Design file` path, else `docs/design.md`): its `Maturity:` line, where the tokens and components live, and its rules for using them. Then read the tokens and components it names.

Each variant:

- Differs from the others in structure: the layout, the order of information, the primary action. A change of colour or copy alone is a tweak, not a variant. Variants can share a small part such as a header; each one owns its layout.
- Lives in its own file, named with `prototype` and sitting beside the page: `settings-prototype-variant-b.<ext>`.
- Uses the page's own data and the project's own tokens and components, so it reads as part of the product. A value no token holds (a colour, a size, a spacing, a radius, a font, a shadow, a duration) is written out and marked provisional, as below.

With `Maturity: no system yet`, or no design file, every value the prototype writes out is marked provisional: in the variants, the host page and any part they share.

When two drafts come out alike, redo one and name the structure it must avoid ("no card grid").

Done when each variant has its key, name and file, no two share a layout, and every value the prototype writes out, in a variant, the host page or a part they share, uses a token or is marked provisional.

## The provisional marker

A provisional value carries the word `provisional` in a comment on the same line as the value, in the file's own comment syntax: `/* provisional */`, `// provisional`, `# provisional` or `<!-- provisional -->`. Put each provisional value on its own line, so one marker marks one value:

```
gap: 0.75rem; /* provisional */
row.style.gridTemplateColumns = "4.5rem 1fr"; // provisional
```

The header line's `Provisional values:` sentence counts the marked values. design's System later reads the marked values as the prototype's proposals for new tokens.

Done when each value no token holds is on its own line with the marker, and the header line's count matches the marked lines.

## The switch

For a web page the switch is the `variant` URL query parameter (`?variant=B`). For anything else, use the closest thing the project already has, a flag or an environment variable, and name it in the header line.

Keep the page's data loading, parameters and access checks above the switch, as they are. Only the part that renders changes per variant. Read the switch in one place, and again when it changes: a missing or unknown key shows `A`.

On a web page, changing variant replaces the query parameter through the project's own router, or a reload with the new query parameter, so a variant survives a reload and can be shared as a link.

Done when each key shows its variant, and a missing or unknown key shows `A`.

## The switcher bar

Add a small bar, fixed at the bottom centre of the screen, in one shared file named with `prototype`:

- A back arrow and a forward arrow; both wrap around.
- Between them, the label `<key> (<name>)`, for example `B (sidebar layout)`.
- The left and right arrow keys also switch, except while focus is in a text input, a text area or an editable area.
- It looks unlike the page (high contrast, a shadow) so no one judges it as part of a design.

Gate the bar as the skill's hard limit on production builds says.

The bar is for web pages. A prototype that is not a web page is switched by its flag or environment variable alone, so the hand-over names only that.

Done when the arrows and keys cycle through every variant and wrap, and the bar is hidden in a production build.

## Stubbed writes

The skill's no-real-writes limit holds here. A variant reads the page's real data; in the page, replace each save, delete or send call with a stub that changes only the page's in-memory copy, so the variant still reacts as if it had saved.

Skip polish: handle only the errors that stop the page from rendering.

Done when no variant can change real data.

## Before the hand-over

Start it with the project's usual command and open each variant once. For a web page, note the start command and the URL the owner will use; the URL carries `?variant=A`, so the bar shows even when the project has no dev-only check. For anything else, note the one command that runs it.

Then check each variant against the Design section the caller passed: every state it lists can be shown in the variant, and nothing under `Must not change:` changed. Fix what you can. Each gap left goes before the hand-over, one line per variant, copied with its slots filled: `Gap in <key> (<name>): <each state it can't show, and each thing under Must not change it changed>.` With no Design section, skip this check.

Done when every variant renders in the host page, you have, for a web page, its start command and its URL with `?variant=A`, or otherwise the one command that runs it, and each variant was checked against the caller's Design section, with a gap line for each variant that still has a gap.

## The hand-over

The skill's step 4 sends the one that fits, word for word, and its "Done when" covers this section:

- A web page, where the switch is `?variant=<key>`:

  `The prototype is ready. Start it with <command>, then open <URL>. Switch variants with <the switch> or the arrows on the bar at the bottom. Which one wins? You can also take parts from several, for example "B's layout with A's header".`

- Not a web page, so there is no bar:

  `The prototype is ready. Run <command>. Switch variants with <the switch>. Which one wins? You can also take parts from several, for example "B's layout with A's header".`

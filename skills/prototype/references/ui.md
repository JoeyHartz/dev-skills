# UI prototype

Read this in step 3 when the question is how something should look: a page, a screen, a layout, which information comes first. You have already written the question and checked out `prototype/<slug>`. When the question is whether a state model or flow holds up, read `logic.md` instead.

A UI prototype puts two to five variants inside the real page the feature would live in. The owner flips between them with one switch and picks a winner, or takes parts from several.

## The host page

Find the page the feature would live in, and put the variants inside it. A variant judged beside the real header, navigation, data and density shows its problems; the same variant on an empty page looks fine. A feature that has no page yet but would sit inside one (a new section, a new card, a new step in a flow) still goes inside that page.

A new route is the last resort, for when no existing page could host the feature. Follow the project's own routing convention, put `prototype` in its path or file name, and give the reason in the header line.

Done when you can name the host page, or the new route and why no existing page could host it.

## The header line

Put this at the top of the prototype's main file, as a comment:

```
Prototype: <question>. Variants: A <name>, B <name>[, ...]. Switch: <the switch>. Throwaway: lives only on prototype/<slug>.
```

For a web page the switch is the `variant` URL query parameter (`?variant=B`). For anything else, use the closest thing the project already has, a flag or an environment variable, and name it here. With a new route, add the reason after the switch.

Done when the header line is at the top of the main file with every variant and the switch filled in.

## The variants

Draft three variants by default; at least two, at most five. Past five they stop being different and turn into noise. Key them `A`, `B`, `C`, `D`, `E`, each with a short name: `B (sidebar layout)`.

Each variant:

- Differs from the others in structure: the layout, the order of information, the primary action. A change of colour or copy alone is a tweak, not a variant. Variants can share a small part such as a header; each one owns its layout.
- Lives in its own file, named with `prototype` and sitting beside the page: `settings-prototype-variant-b.<ext>`.
- Uses the page's own data and the project's own components and styling, so it reads as part of the product.

When two drafts come out alike, redo one and name the structure it must avoid ("no card grid").

Done when each variant has its key, name and file, and no two share a layout.

## The switch

Keep the page's data loading, parameters and access checks above the switch, as they are. Only the part that renders changes per variant. Read the switch in one place, and again when it changes: a missing or unknown key shows `A`.

On a web page, the switch reads the `variant` query parameter, and changing variant replaces it through the project's own router, or a reload with the new query parameter, so a variant survives a reload and can be shared as a link.

Done when each key shows its variant, and a missing or unknown key shows `A`.

## The switcher bar

Add a small bar, fixed at the bottom centre of the screen, in one shared file named with `prototype`:

- A back arrow and a forward arrow; both wrap around.
- Between them, the label `<key> (<name>)`, for example `B (sidebar layout)`.
- The left and right arrow keys also switch, except while focus is in a text input, a text area or an editable area.
- It looks unlike the page (high contrast, a shadow) so no one judges it as part of a design.

The bar never shows in a production build. Gate it on the project's own dev-only check; when the project has none, show it only when the switch is present.

The bar is for web pages. A prototype that is not a web page is switched by its flag or environment variable alone, so the hand-over names only that.

Done when the arrows and keys cycle through every variant and wrap, and the bar is hidden in a production build.

## No real writes

A variant reads real data and writes nothing real. Point every save, delete or send at a stub that keeps the change in memory. When storage itself is the question, use a scratch store named `PROTOTYPE, wipe me`.

Skip tests and polish: handle only the errors that stop the page from rendering. The rewrite gets the tests.

Done when no variant can change real data.

## Before the hand-over

Start the page with the project's usual command and open each variant once. Note the URL or command the owner will use; for a web page, the URL carries `?variant=A`, so the bar shows even when the project has no dev-only check. The skill's step 4 hands it over.

Done when every variant renders on the host page and you have the one command or URL that opens it.

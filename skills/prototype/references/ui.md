# UI prototype

Read this in step 3 when the question is how something should look: a page, a screen, a layout, which information comes first. A UI prototype puts two to five variants inside the real page the feature would live in; the owner flips between them with one switch and picks a winner, or takes parts from several.

## The host page

Put the variants inside the page the feature would live in. A variant judged beside the real header, navigation, data and density shows its problems; the same variant on an empty page looks fine. A feature with no page yet but that would sit inside one (a new section, card or step) still goes inside that page. A new route is the last resort; put `prototype` in its path and say why in the header line.

Get the host page rendering on the branch as it is first, with its real header, navigation, components and data. Each variant then replaces only the part the question is about.

## The variants

Read the design file's `## Design system` first, then the tokens and components it names.

Each variant:

- differs from the others in structure: the layout, the order of information, the primary action. A change of colour or copy alone is a tweak, not a variant;
- lives in its own file beside the page, named with `prototype`: `settings-prototype-variant-b.<ext>`;
- uses the page's own data and the project's own tokens and components, so it reads as part of the product.

When two drafts come out alike, redo one and name the structure it must avoid ("no card grid").

Once the owner picks a variant, refine that one in place. Make new variants only when they ask for options, because each round costs a review.

## The provisional marker

A value no token holds (a colour, size, spacing, radius, font, shadow or duration) is written out on its own line with the word `provisional` in a comment on that line, in the file's comment syntax:

```
gap: 0.75rem; /* provisional */
row.style.gridTemplateColumns = "4.5rem 1fr"; // provisional
```

With no design system yet, every value the prototype writes out is provisional. Design's System reads the marked values as proposals for new tokens, and the header line counts them.

## The switch and the switcher bar

For a web page the switch is the `variant` query parameter (`?variant=B`); otherwise the closest thing the project has, a flag or an environment variable. Keep the page's data loading and access checks above the switch; only the rendered part changes. A missing or unknown key shows `A`. Change variant through the project's router or a reload, so a variant survives a reload and can be shared as a link.

On a web page, add a small bar fixed at the bottom centre, in one shared `prototype` file: back and forward arrows that wrap around, the label `<key> (<name>)` between them, and the left and right arrow keys switching too (except while typing in a field). Make it look unlike the page so no one judges it as part of a design, and gate it off production builds.

## Stubbed writes

Read the page's real data; replace each save, delete or send with a stub that changes only the in-memory copy, so the variant still reacts as if it saved. Skip polish: handle only the errors that stop the page rendering.

## Before the hand-over

Start it with the project's usual command and open each variant once. Note the start command and the URL with `?variant=A` (or the one command that runs it). When a caller passed a Design section, check each variant can show its states and changes nothing under `Must not change:`; mention any gap per variant in the hand-over.

A suggested hand-over: `The prototype is ready. Start it with <command>, then open <URL>. Switch variants with ?variant=<key> or the arrows on the bar at the bottom. Which one wins? You can also take parts from several, for example "B's layout with A's header".`

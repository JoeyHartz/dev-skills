# React review notes

Read this when the config's `Languages and frameworks` names React; it adds the gotchas specific to React to every lens.

Fix performance findings by impact, biggest first: request waterfalls (start independent requests together), then bundle size, then work on the server, and re-render tuning last. A waterfall adds a full round trip for each step, while a saved re-render is rarely noticed.

- **An effect used as an event handler:** a `useEffect` that watches state to respond to a user's action. It also runs on any other render that changes that state (a remount, a restored draft), so the action fires twice or at the wrong time. Put the logic in the handler that changes the state.
- **A stale closure:** a timer, listener or long-lived callback that captured state or props when it was made. When it fires, it reads old values and can write over newer ones. Read current state at call time (a ref, the store's getter, a functional update).
- **An effect with no cleanup:** a listener, subscription, interval or request started in an effect with no cleanup function. Each mount adds another, so a long session leaks memory and runs handlers for unmounted components.
- **A missing dependency:** a value an effect, memo or callback reads but doesn't list. It keeps the first value it saw, so later changes are ignored.
- **An index as the key** of a list that reorders, inserts or removes items. React keeps the wrong item's state, so an input or checkbox stays with the wrong row.
- **Derived state kept in its own state** and synced in an effect. The two disagree for a render or for good. Compute it during render.
- **A component that subscribes to a whole store or context** but reads one value. It re-renders on every change to any of it, which slows long lists and busy screens.
- **An import of one item from a barrel file** (an index that re-exports a whole folder). The bundle can pull in everything the barrel re-exports, so the page loads code it never runs. Import from the item's own file.

## Search

Only when the config's `Public site:` line names an address (and, in a review, the diff changes what a page serves, as [seo.md](../seo.md) defines it); with no such line or `none`, skip this section. Read it with seo.md.

- **Metadata set in an effect, or only after the client renders,** is missing from the HTML the server sends, so the search engine may never read it. Prerender or server-render the pages search should reach.
- **Head tags come from the framework's server-side metadata mechanism,** checked in the served page source, not in the browser's live page.

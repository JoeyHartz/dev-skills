# Default visual rules

Each rule here applies only when the design file and the code's token source are both silent on it. Offer it to the owner as a proposed standing decision for the design file; it never overrides the design file. Numbers are proposed defaults, each with its reason, so the owner can pick another one knowing what it was for.

## Spacing and type

- Take spacing from one small scale (multiples of 4 or 8 px): tight inside a group, wider between groups, so the space itself shows what belongs together.
- Keep body text to about 65 to 75 characters a line. Longer lines lose the eye on the way back.
- Use few type sizes and at most three weights. Each extra one is a level of hierarchy people must decode.
- Keep main content above the smallest size; that size is for timestamps and fine print.
- Let line height shrink as size grows: about 1.5 for body text, tighter for headings, which look loose otherwise.

## Colour and depth

- One accent colour for actions, links and focus, so people learn what is clickable. The rest stays neutral.
- Separate surfaces with a border before a shadow. A border is crisp at every size and theme; soft shadows blur together and vanish in dark themes.
- Lists and tables keep a visible frame (row lines or a border): restraint removes decoration, not structure.

## Viewports

- No sideways page scroll at a narrow width (about 375 px, a common phone) or a wide one (about 1280 px, a common laptop), the two widths most people use. Inside a wide table, scroll the table, not the page. Accessibility's reflow check goes narrower, to 320 CSS px.
- Hover is never the only way to an action, since touch screens have no hover. Hover may only add to what is already there.
- Side navigation folds into a menu at narrow widths, so content keeps the screen.
- Give each control a hit area of 44 by 44 px by default. WCAG 2.2 AA's floor is 24 px; 44 is what a thumb hits reliably, so keep 24 for dense desktop tables where the owner accepts it. When the accessibility target is AAA, 44 px is required, not a default (criterion 2.5.5).

## Motion

- One duration scale: 100 ms for small feedback (a press, a focus ring), 150 ms for exits and hover, 200 ms for something entering (a popover, a side panel), 300 ms only for a large surface. Few values keep the interface feeling consistent; anything slower feels like waiting.
- Move and resize things only through transform and opacity. Animating size or position makes the page recalculate its layout each frame, and it stutters. A short colour or outline fade for hover and focus is fine: colour repaints but doesn't recalculate layout.
- Ease out for both enter and exit, with exit a little faster than enter (150 against 200 ms). Ease-out answers at once; a slow start feels sluggish, and leaving matters less than arriving.
- Things that move together share one duration and curve, so they read as one change.
- Stagger a list's items by at most about 30 ms each and 200 ms in all, and only for a new batch, never on each filter keystroke. Longer cascades make people wait.
- No bounce or elastic curves on product controls, and no decorative loops (pulsing borders, spinning logos). A loop is only for ongoing work, like a progress indicator.
- Motion explains a change (where something came from or went) or is left out.
- Skip animation on things people use many times a day (a menu, a common shortcut, a list filter). Delight the first time is delay the hundredth.
- Escape and focus never wait for an animation: the element closes or takes focus at once, and the exit plays while the keyboard already works.
- Each animation has a reduced-motion version. The accessibility skill owns that rule: [../../accessibility/references/audit.md](../../accessibility/references/audit.md).

## Layout stability

- Content that changes never shifts the layout. Reserve the space (fixed sizes for images, loaders shaped like their content, room for an error line), so people don't misclick.
- Numbers that change (counters, timers, prices, table columns) use even-width digits, so they don't jitter and columns line up.
- Opening or closing something never shoves the elements around it: overlays sit above the page, and in-place edits keep their height.
- A rounded corner nested inside another uses the outer radius minus the padding between them, so the two curves stay parallel.
- Transition named properties, never all of them, so a later style change doesn't start animating by accident.

## Generic-look list

Before calling a new screen done, look for the defaults generated screens fall into: the accent colour on every element, gradients, maximum rounding on every corner, a grid of identical cards, equal padding everywhere, and default system fonts chosen for no reason. Use the project's tokens and the hierarchy the content needs instead. Delete decoration whose only job is decoration (glass blur, rainbow buttons, cartoon people, pills on plain metadata), but never delete structure such as the frame of a table or the line between groups.

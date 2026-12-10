# The criteria

Read this at Audit, before you judge, and whenever you name a criterion. It lists the WCAG 2.2 success criteria the audit checks, each by number, name and level as WCAG 2.2 defines them, the layer of [audit.md](audit.md) that checks it, and what shows it.

Name each criterion in a finding exactly as its row writes it: `WCAG <number> <name> (Level <A | AA | AAA>)`. A criterion above the target's level is no finding unless the design file names it (audit.md's Ranks).

**4.1.1 Parsing is obsolete in WCAG 2.2.** It is never a finding. Markup errors that matter show under 1.3.1 or 4.1.2.

| Criterion | Level | Layer | What shows it |
| --- | --- | --- | --- |
| 1.1.1 Non-text Content | A | 1 scan, 3 names | an image, icon or control with no text alternative: the scan's rule (`image-alt`, `svg-img-alt`, `input-image-alt`), or the accessibility tree |
| 1.3.1 Info and Relationships | A | 1 scan, 3 names | structure shown only by looks: a label not tied to its field, a heading that is styled text, a list or table not marked up as one |
| 1.3.2 Meaningful Sequence | A | 3 names | the reading order in the accessibility tree differs from the order the screen shows |
| 1.3.5 Identify Input Purpose | AA | 1 scan, 3 names | a field asking for the user's own data (name, email, address) with no valid `autocomplete` value |
| 1.4.1 Use of Color | A | 4 visual | colour alone tells something apart (an error, a link in text, a state): a screenshot, and the same screen in greyscale |
| 1.4.3 Contrast (Minimum) | AA | 1 scan, 4 visual | text below 4.5:1 against its background, or large text (at least 24 CSS pixels, or 18.66 bold) below 3:1, measured by a tool |
| 1.4.4 Resize Text | AA | 4 visual | text at 200% that is cut off, overlaps or hides content: a screenshot at 200% |
| 1.4.6 Contrast (Enhanced) | AAA | 1 scan, 4 visual | text below 7:1, or large text below 4.5:1, measured by a tool |
| 1.4.10 Reflow | AA | 4 visual | at 320 CSS pixels wide, content that needs scrolling in two directions or is lost: a screenshot and the page's scroll width |
| 1.4.11 Non-text Contrast | AA | 4 visual | a control's boundary, a state or a graphic needed to understand the screen below 3:1 against what is next to it, measured by a tool |
| 1.4.12 Text Spacing | AA | 4 visual | content lost or overlapping with line height 1.5 times the font size, paragraph spacing 2 times, letter spacing 0.12 times and word spacing 0.16 times: a screenshot with those styles applied |
| 1.4.13 Content on Hover or Focus | AA | 2 keyboard | content shown on hover or focus that can't be dismissed with Escape, disappears when the pointer moves onto it, or doesn't stay |
| 2.1.1 Keyboard | A | 2 keyboard | a control or action that no key press reaches or works |
| 2.1.2 No Keyboard Trap | A | 2 keyboard | focus stays on one element after repeated Tab presses, or Tab and Shift+Tab can't leave a part of the page |
| 2.4.1 Bypass Blocks | A | 3 names | repeated blocks before the main content with no skip link and no landmarks |
| 2.4.2 Page Titled | A | 1 scan, 3 names | a page with no title, or one that doesn't say what the page is |
| 2.4.3 Focus Order | A | 2 keyboard | a Tab order that breaks the meaning or the task's order |
| 2.4.4 Link Purpose (In Context) | A | 3 names | a link whose name, with its sentence or list item, doesn't say where it goes |
| 2.4.6 Headings and Labels | AA | 3 names | a heading or label that doesn't say what its section or field is |
| 2.4.7 Focus Visible | AA | 2 keyboard | a control with no visible focus when Tab reaches it: a screenshot of each focus stop |
| 2.4.11 Focus Not Obscured (Minimum) | AA | 2 keyboard | a focused control entirely hidden by the page's own content, such as a sticky header or a banner: a screenshot of the focus stop |
| 2.4.12 Focus Not Obscured (Enhanced) | AAA | 2 keyboard | any part of a focused control hidden by the page's own content |
| 2.4.13 Focus Appearance | AAA | 2 keyboard | a focus indicator smaller than a 2 CSS pixel perimeter of the control, or below 3:1 between its focused and unfocused states |
| 2.5.3 Label in Name | A | 3 names | a control whose accessible name doesn't contain the text it shows |
| 2.5.5 Target Size (Enhanced) | AAA | 4 visual | a pointer target smaller than 44 by 44 CSS pixels, measured from its box |
| 2.5.7 Dragging Movements | AA | 2 keyboard | an action that only dragging does, with no single-pointer way |
| 2.5.8 Target Size (Minimum) | AA | 4 visual | a pointer target smaller than 24 by 24 CSS pixels, measured from its box, unless: a 24 CSS pixel circle centred on it intersects no other target and no other undersized target's circle (spacing); an equal control on the page meets the size (equivalent); it is inline in text; its size is the user agent's and the author didn't change it (user agent control); or that size is essential or legally required |
| 3.1.1 Language of Page | A | 1 scan, 3 names | a page with no `lang`, or a wrong one |
| 3.2.1 On Focus | A | 2 keyboard | focus alone changes the context: opens a window, submits, moves focus |
| 3.3.1 Error Identification | A | 2 keyboard | an input error that isn't named in text: submit the form empty or wrong and read what it says |
| 3.3.2 Labels or Instructions | A | 1 scan, 3 names | a field with no visible label or instruction |
| 4.1.2 Name, Role, Value | A | 1 scan, 3 names | a control with no accessible name, the wrong role, or a state (expanded, checked, selected) that the accessibility tree doesn't show |
| 4.1.3 Status Messages | AA | 3 names | a status message (saved, an error count, results found) with no live region or status role |

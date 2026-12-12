# The criteria

Read this at Audit, before you judge, and whenever you name a criterion. It lists every WCAG 2.2 Level A and AA success criterion, and the AAA ones the audit measures, each by number, name and level as WCAG 2.2 defines them, the layer of [audit.md](audit.md) that checks it, and what shows it. A Layer of `none` means no layer of the audit runs it: its row names what would show it, and audit.md's Unproven section says what the audit writes when that wasn't done.

Name each criterion in a finding exactly as its row writes it: `WCAG <number> <name> (Level <A | AA | AAA>)`. A criterion above the target's level is no finding unless the design file names it (audit.md's Ranks).

**4.1.1 Parsing is obsolete in WCAG 2.2.** It is never a finding. Markup errors that matter show under 1.3.1 or 4.1.2.

| Criterion | Level | Layer | What shows it |
| --- | --- | --- | --- |
| 1.1.1 Non-text Content | A | 1 scan, 3 names | an image, icon or control with no text alternative: the scan's rule (`image-alt`, `svg-img-alt`, `input-image-alt`), or the accessibility tree |
| 1.2.1 Audio-only and Video-only (Prerecorded) | A | 3 names | recorded audio with no transcript, or recorded video with no sound and neither a transcript nor an audio track: the markup shows whether an alternative is linked; whether it matches the media needs a person to play it |
| 1.2.2 Captions (Prerecorded) | A | 1 scan, 3 names | recorded video with sound and no captions: axe's `video-caption`, or a `<video>` with no captions `<track>`; whether the captions are right needs a person to watch it |
| 1.2.3 Audio Description or Media Alternative (Prerecorded) | A | 3 names | recorded video with neither an audio description nor a text alternative: the markup shows whether one is linked; whether it covers what the picture shows needs a person to watch it |
| 1.2.4 Captions (Live) | AA | none | live audio in video with no live captions: needs the live stream running and a person to watch it |
| 1.2.5 Audio Description (Prerecorded) | AA | 3 names | recorded video with no audio description: a descriptions track or a described version in the markup; whether it covers the picture needs a person to watch it |
| 1.3.1 Info and Relationships | A | 1 scan, 3 names | structure shown only by looks: a label not tied to its field, a heading that is styled text, a list or table not marked up as one |
| 1.3.2 Meaningful Sequence | A | 3 names | the reading order in the accessibility tree differs from the order the screen shows |
| 1.3.3 Sensory Characteristics | A | 3 names | an instruction that works only by shape, colour, size, place or sound ("press the round button", "the box on the right"): the page's text |
| 1.3.4 Orientation | AA | 4 visual | content locked to portrait or landscape when the task doesn't need it: a screenshot in each orientation, or an orientation lock in the code |
| 1.3.5 Identify Input Purpose | AA | 1 scan, 3 names | a field asking for the user's own data (name, email, address) with no valid `autocomplete` value |
| 1.4.1 Use of Color | A | 4 visual | colour alone tells something apart (an error, a link in text, a state): a screenshot, and the same screen in greyscale |
| 1.4.2 Audio Control | A | 1 scan | audio that plays on its own for more than 3 seconds with no way to pause or stop it, or to set its volume apart from the system's: axe's `no-autoplay-audio`, or the page played with sound |
| 1.4.3 Contrast (Minimum) | AA | 1 scan, 4 visual | text below 4.5:1 against its background, or large text (at least 24 CSS pixels, or 18.66 bold) below 3:1, measured by a tool |
| 1.4.4 Resize Text | AA | 4 visual | text at 200% that is cut off, overlaps or hides content: a screenshot at 200% |
| 1.4.5 Images of Text | AA | 3 names, 4 visual | text shown as an image where text would do (a logo is exempt): the screenshots and the image's markup |
| 1.4.6 Contrast (Enhanced) | AAA | 1 scan, 4 visual | text below 7:1, or large text below 4.5:1, measured by a tool |
| 1.4.10 Reflow | AA | 4 visual | at 320 CSS pixels wide, content that needs scrolling in two directions or is lost: a screenshot and the page's scroll width |
| 1.4.11 Non-text Contrast | AA | 4 visual | a control's boundary, a state or a graphic needed to understand the screen below 3:1 against what is next to it, measured by a tool |
| 1.4.12 Text Spacing | AA | 4 visual | content lost or overlapping with line height 1.5 times the font size, paragraph spacing 2 times, letter spacing 0.12 times and word spacing 0.16 times: a screenshot with those styles applied |
| 1.4.13 Content on Hover or Focus | AA | 2 keyboard | content shown on hover or focus that can't be dismissed with Escape, disappears when the pointer moves onto it, or doesn't stay |
| 2.1.1 Keyboard | A | 2 keyboard | a control or action that no key press reaches or works |
| 2.1.2 No Keyboard Trap | A | 2 keyboard | focus that no exit moves off an element or a part of the page: Tab, Shift+Tab, Escape followed by Tab, and any way out the page tells the user, each tried as audit.md's keyboard pass says. A field that keeps Tab but lets Shift+Tab, Escape or a stated key out meets it |
| 2.1.4 Character Key Shortcuts | A | 2 keyboard | a shortcut fired by a single letter, number, punctuation or symbol key, with no way to turn it off or remap it, and not limited to when its control has focus: those keys pressed outside any field, and the code's key handlers |
| 2.2.1 Timing Adjustable | A | 1 scan, 2 keyboard | a time limit the user can't turn off, adjust or extend (to at least ten times the default, or after a warning with at least 20 seconds to act): axe's `meta-refresh`, or the code's timers and session timeout |
| 2.2.2 Pause, Stop, Hide | A | 4 visual | content that moves, blinks or scrolls for more than 5 seconds, or updates on its own, with no way to pause, stop or hide it: screenshots seconds apart, or the code's animations and timers |
| 2.3.1 Three Flashes or Below Threshold | A | none | anything that flashes more than three times in any one second, above the general and red flash thresholds: needs a frame-by-frame recording and a flash analysis tool |
| 2.4.1 Bypass Blocks | A | 3 names | repeated blocks before the main content with no skip link and no landmarks |
| 2.4.2 Page Titled | A | 1 scan, 3 names | a page with no title, or one that doesn't say what the page is |
| 2.4.3 Focus Order | A | 2 keyboard | a Tab order that breaks the meaning or the task's order |
| 2.4.4 Link Purpose (In Context) | A | 3 names | a link whose name, with its sentence or list item, doesn't say where it goes |
| 2.4.5 Multiple Ways | AA | 3 names | a page in a set of pages that only one way reaches (no search, site map or links from more than one place), unless it is a step in a process: the navigation of the site's pages |
| 2.4.6 Headings and Labels | AA | 3 names | a heading or label that doesn't say what its section or field is |
| 2.4.7 Focus Visible | AA | 2 keyboard | a control with no visible focus when Tab reaches it: a screenshot of each focus stop |
| 2.4.11 Focus Not Obscured (Minimum) | AA | 2 keyboard | a focused control entirely hidden by the page's own content, such as a sticky header or a banner: a screenshot of the focus stop |
| 2.4.12 Focus Not Obscured (Enhanced) | AAA | 2 keyboard | any part of a focused control hidden by the page's own content |
| 2.4.13 Focus Appearance | AAA | 2 keyboard | a focus indicator smaller than a 2 CSS pixel perimeter of the control, or below 3:1 between its focused and unfocused states |
| 2.5.1 Pointer Gestures | A | 2 keyboard | an action that needs a path-based or multipoint gesture (a swipe, a pinch, two fingers) with no single-pointer way, such as a button: the code's touch and pointer handlers, and the controls on the screen |
| 2.5.2 Pointer Cancellation | A | 2 keyboard | an action that fires on the pointer's down event with no way to abort or undo it: the code's `mousedown`, `pointerdown` or `touchstart` handlers, and a press dragged off the control before release |
| 2.5.3 Label in Name | A | 3 names | a control whose accessible name doesn't contain the text it shows |
| 2.5.4 Motion Actuation | A | none | an action that shaking or tilting the device fires, with no control that does the same or no way to turn the motion off: the code's `devicemotion` and `deviceorientation` handlers; working it needs a device with motion sensors |
| 2.5.5 Target Size (Enhanced) | AAA | 4 visual | a pointer target smaller than 44 by 44 CSS pixels, measured from its box |
| 2.5.7 Dragging Movements | AA | 2 keyboard | an action that only dragging does, with no single-pointer way |
| 2.5.8 Target Size (Minimum) | AA | 4 visual | a pointer target smaller than 24 by 24 CSS pixels, measured from its box, unless: a 24 CSS pixel circle centred on it intersects no other target and no other undersized target's circle (spacing); an equal control on the page meets the size (equivalent); it is inline in text; its size is the user agent's and the author didn't change it (user agent control); or that size is essential or legally required |
| 3.1.1 Language of Page | A | 1 scan, 3 names | a page with no `lang`, or a wrong one |
| 3.1.2 Language of Parts | AA | 1 scan, 3 names | a passage in another language than the page's with no `lang`, or a wrong one: axe's `valid-lang`, and the page's text |
| 3.2.1 On Focus | A | 2 keyboard | focus alone changes the context: opens a window, submits, moves focus |
| 3.2.2 On Input | A | 2 keyboard | changing a setting (choosing an option, checking a box, typing in a field) that changes the context, such as submitting or opening another page, with no notice before: change each control by keyboard and watch |
| 3.2.3 Consistent Navigation | AA | 3 names | navigation repeated across pages in a different relative order, when the user didn't change it: the accessibility tree of two or more pages |
| 3.2.4 Consistent Identification | AA | 3 names | controls with the same function named differently across pages (a search button named "Search" on one and "Find" on another): the names in the accessibility tree of two or more pages |
| 3.2.6 Consistent Help | A | 3 names | help (contact details, a contact form or chat, a self-help link) repeated across pages in a different relative order: the structure of two or more pages |
| 3.3.1 Error Identification | A | 2 keyboard | an input error that isn't named in text: submit the form empty or wrong and read what it says |
| 3.3.2 Labels or Instructions | A | 1 scan, 3 names | a field with no visible label or instruction |
| 3.3.3 Error Suggestion | AA | 2 keyboard | an input error the page detects and knows a fix for, with no fix suggested in text: submit the form wrong and read what it says |
| 3.3.4 Error Prevention (Legal, Financial, Data) | AA | 2 keyboard | a submission that makes a legal commitment or a payment, or changes or deletes the user's data, with no way to reverse it, check and correct it, or confirm it before it is final: go through the form to its last step |
| 3.3.7 Redundant Entry | A | 2 keyboard | a process that asks again for something the user already gave in it, neither filled in nor offered to pick, unless re-entry is essential, for security, or the earlier answer is no longer valid: go through the process |
| 3.3.8 Accessible Authentication (Minimum) | AA | 2 keyboard, 3 names | a sign-in step that needs a cognitive function test (remembering a password, solving a puzzle, transcribing characters) with no other way, no help such as paste or a password manager, and no object or personal-content recognition: the sign-in form (paste blocked, `autocomplete` off, a puzzle CAPTCHA) |
| 4.1.2 Name, Role, Value | A | 1 scan, 3 names | a control with no accessible name, the wrong role, or a state (expanded, checked, selected) that the accessibility tree doesn't show |
| 4.1.3 Status Messages | AA | 3 names | a status message (saved, an error count, results found) with no live region or status role |

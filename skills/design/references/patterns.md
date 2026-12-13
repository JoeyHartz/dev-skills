# Component patterns

Read this when a Design section, a critique or a review touches one of these components. Each line is a default with its reason. A rule in the design file wins over it; where you take a better way for the case, say what and why.

States are named by key, `<container>.<state>` (`reading-list.empty`, `add-book-form.error`), as design-section.md lists them.

## Actions and undo

- Default to undo for an action that can be reversed (an archive, a move, a delete kept in a bin). Undo costs one click when someone slips; a confirm costs one click every time.
- Confirm only when a mistake is serious and can't be undone. Title the confirm as a question naming the object and the count ("Delete 3 invoices?"), and label its buttons with the action ("Delete invoices", "Cancel"), never Yes and No, so people read what will happen.
- Ask someone to type the object's name only for a rare, catastrophic action (deleting a whole account or project). Used more often, people type it without reading.

## Dialogs

A dialog interrupts, so it is for a short task or a decision needed now. Pick by the job:

| The job | Pattern |
| --- | --- |
| A decision before a hard-to-reverse action | Confirm dialog (see Actions and undo) |
| A short form (about six fields or fewer) while the page stays in view | Dialog with a form |
| Look at details while still working in the list | Side panel, not modal |
| A long form, several steps, tabs, or a link worth sharing | Its own page |
| Information with no decision | Inline on the page, no dialog |

- On open, focus goes to the first field, or to the safe action in a confirm, so a stray Enter does no harm.
- An error stays inside the dialog with the input kept. A dialog that closes on error loses the person's work.
- Escape and Cancel close it, and focus returns to the trigger (or its nearest neighbour when the trigger is gone), so keyboard users don't land at the top of the page.
- A click outside never closes a form, and closing one with unsaved input asks first.

## Forms

- Validate when a field is left and on submit, not on every keystroke: errors while typing scold people mid-word.
- Show the error at the field, saying how to fix it, and keep what was typed.
- Clear a field's error as soon as the person starts fixing it, so the form doesn't keep shouting about a solved problem.
- Keep submit enabled. A disabled button can't say what is missing; pressing it can, and moves focus to the first problem.
- Cut each field the system can infer or look up. Every field is a chance to give up.

## Tables, lists and empty results

- Keep `<list>.empty` (nothing here yet) apart from a no-results state for a filter or search, and both apart from `<list>.error`. Each needs a different next step, and showing "No items" for a failed load tells people their data is gone.
- The no-results state names the filter or search that caused it and offers to reset it.
- Show the count of results, and of selected rows when rows can be selected, so people know what a bulk action will touch.

## Tabs

- Use tabs for equal views of one object, never for steps in order: tabs promise free movement a wizard can't give.
- Put the open tab in the URL, so a refresh, Back or a shared link opens the same view.
- Mark a tab that holds unsaved changes or an error, because the person can't see inside it.

## Dates

- Always let people type a date, parsed tolerantly, with the expected format shown. Picking a date years away from a calendar is slow.
- A date range is one control validated as a whole (the end after the start), never two loose fields that can disagree.

## Charts

- A chart answers the one question its heading asks; pick its form for that question.
- Make its numbers available as a table too, for screen readers, for people who need exact values, and for export.

## Passive feedback

- Put a message at the object it is about first, then a hint on the page, and a toast last: a toast is far from the cause and gone before it is read.
- Never move focus to a status message. Announce it to screen readers instead, so people aren't pulled away from their task.
- Show when data is stale, and when someone else changed what is being edited. Never overwrite another person's change silently.

## Loaders

- Show no loader for a wait under about 0.1 s, since a flash reads as a glitch.
- Up to about 1 s, show a small indicator at the control that started the work.
- Beyond that, when content is loading, show a skeleton shaped like it, so the layout doesn't jump when it arrives. An action keeps its indicator at the control.
- Show progress where the content will appear, never a spinner over the whole page, so the rest stays usable.

## Empty states

- A first-use empty state says what belongs here and why it helps, and offers one action to add the first item. A blank area leaves people unsure whether it is broken.
- An empty result for a filter offers to clear the filters instead (see Tables, lists and empty results).

## Surfaces and page patterns

- Before building a page, name its one job and its pattern (list, detail, form, dashboard, settings). A page with two jobs does neither well.
- Different views of the same records (a table, a board, a calendar) are one page with a view switch, not separate pages.
- Use the lightest surface that fits: one field edits in place with no layout jump, a short task opens a side panel, a long one gets its own page.

## Icon buttons

- An icon-only button needs a name for screen readers and a tooltip on hover and on keyboard focus, because few icons are understood alone.
- Keep words on primary and destructive actions, where a misread icon costs the most.

## Defaults and drafts

- Prefill what the system can infer (the person's country, today's date, the last choice), and show it as prefilled so it can be changed.
- Save drafts of long forms so a refresh or a wrong click loses nothing. Short forms need none.
- Never save passwords, payment details or other secrets in a draft, because drafts sit on the device unprotected.

## Navigation and Back

- Decide where Back goes from every way into a screen, a deep link included, so nobody is stranded on a screen with no way up.
- When a link needs sign-in, return the person to the screen they asked for afterwards, not to the home page.

## Device permissions

- Ask for a device permission (camera, location, notifications) at the moment the person uses the feature that needs it, with the reason on screen. Asked at launch, it reads as a demand and gets refused.
- Design the `<container>.no-permission` state for each: denied, not available on this device, and failing. Each needs another way forward.

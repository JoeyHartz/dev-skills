# Logic prototype

Read this in step 3 when the question is whether a state model, a set of rules or a flow holds up.

A logic prototype is one self-contained page that drives a pure state module. Anyone can open it by double-click, press buttons and watch the state change. It is written for the people who know the domain, so it speaks their words, not the code's.

## The question

Open the page with a visible intro: a title, then the header line as plain text. Under it, one or two plain sentences on what to try and what to watch for.

When the question is whether an approach can work at all and a pure module can answer it (a spike; a real library or server needs the real code), put three lines in the intro before any code: the one question, the evidence that will answer it, and a timebox; the question also becomes the answer block's `Question:`. When the time is up, stop, and in the hand-over recommend proceed, pivot or stop with the evidence, so the spike ends in a decision instead of growing into the build; the owner's pick still decides.

## The pure module

Put the logic that answers the question in one module, in its own block of the page. Give it the shape and names the real module would have, so the rewrite can follow it. Pick the shape the question needs, not the one easiest to wire up:

- A reducer, `(state, action) -> state`, when actions are separate events on one state value.
- A state machine, with named states and transitions, when "which actions are allowed now" is part of the question.
- A few pure functions over plain data, when there is no current state, only transformations.
- A small object with a clear set of methods, when the logic owns state over time.

The module never touches the page: no page elements, no event handlers inside it. The page calls the module; nothing flows back. Answer this one question; leave out options for later cases.

## The page

One file, plain markup, styles and script, all inline: no build step, no server, no install. It opens by double-click and still works when sent by email. Name it with `prototype` and put it beside the module it prototypes for: `orders-prototype.html`.

From top to bottom:

1. **The intro** from the section above.
2. **The state panel.** Every relevant field, as labelled fields rather than raw data, re-drawn after every action. Mark what the last action changed, and show the action that ran. When the module refuses an action, say so in the panel in plain words.
3. **Free play.** One button per action, always available, so anyone can press them in any order.
4. **Walkthrough tabs.** One tab per scenario. Each tab holds a short description (what it sets up, what to watch for) and, under it, the ordered steps as real buttons: pressing one runs that action and moves on to the following step. Opening a tab resets the state to a known start, so a scenario runs the same way every time. Write at least three:
   - the happy path;
   - a tricky edge case, the one hard to reason about on paper;
   - an action that should be refused.

Every label uses the domain's words: "Cancel order", not `dispatch(CANCEL)`. State lives in memory only.

## The look

Restrained: clean type, generous spacing, one accent colour. No animation, nothing that competes with the state and the buttons.

## Before the hand-over

Open the file yourself, run each walkthrough to the end, and press a few free-play buttons out of order. Fix what breaks.

## The hand-over

A suggested hand-over (a logic prototype gets no design critique):

`The prototype is ready. Open <file> in a browser. Try the walkthrough tabs, then press the actions in any order. Does the model hold up? Say what surprised you.`

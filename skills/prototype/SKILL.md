---
name: prototype
description: "Use when a design question is easier to see than to answer: what a page or screen should look like, which layout, which visual direction a new project takes, or whether a state model or flow holds up; when asked to prototype, mock up, try a few layouts, variants or directions, or show options before building; and when shape, plan or design offers one and the owner says yes."
---

# Prototype

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

A prototype is throwaway code that answers one question. It is offered, never required: the owner can say no, and the work goes on without it. The question decides its shape:

- **UI:** two to five variants inside the real page, switched with one control. [references/ui.md](references/ui.md).
- **Logic:** one self-contained page that drives a pure state module, for whether a state model, rules or a flow hold up. [references/logic.md](references/logic.md).
- **Direction:** two or three visual directions for one key screen of a project with no UI yet. [references/direction.md](references/direction.md).

The owner picks; the winner is rewritten through plan and build, and the prototype stays on its own branch as reference.

**Firm, because they protect the owner's work and data** (the house rules' safety and data rules):

- Prototype code lives on `prototype/<slug>`, never on the working branch or the default branch. The rewrite goes through plan and build.
- No real writes: keep state in memory, point every save, delete or send at a stub, and when storage is the question, use a scratch store named `PROTOTYPE, wipe me`.
- No force push.

**Defaults, and why:**

- No tests for prototype code: it's throwaway; the rewrite gets the tests.
- Gate the switcher on the project's dev-only check (or on the switch being present), so it never shows in a production build.
- A critique each round of UI or direction variants (design's Critique), so the owner picks with the findings in front of them. Skip it when the owner asks to.
- You recommend; the owner picks. A winner named in the prompt or by a caller is the owner's pick.

Read `.claude/project.md` for the start command if it names one; otherwise read the code.

In app mode (no shell or git), skip the branch: build each variant as a standalone artifact page with a switcher, give each as a download or code block with its path, and say the rewrite is not started.

## 1. State the question and pick the kind

Write the question in one sentence, in the owner's words: "Which layout makes the settings page easiest to scan?" Pick UI for how something looks, logic for whether a model holds up, direction for a new project's look (with no UI code yet, a direction prototype is the natural start; design's System can turn the winner into tokens). A question that needs proven correctness over many cases is a job for tests, not a prototype: say so and suggest plan.

Pick the variant count (three by default for UI, two or three directions, one or more logic models), key them `A`, `B`… and give each a short name: `B (sidebar layout)`.

## 2. Start the prototype branch

1. Note the starting branch and its sha.
2. Check `git status`. Uncommitted changes would ride onto the prototype branch: ask the owner whether to commit, stash or carry them. Carried files stay uncommitted and come back with you; a caller may name paths to carry.
3. Make the slug from the question, two to four lowercase words (`settings-layout`), adding `-2` if `prototype/<slug>` exists locally or on origin.
4. `git switch -c prototype/<slug>`.

The owner may switch branches between turns. Before each change or commit, check you're still on `prototype/<slug>`; if not, check for stray changes before switching back.

## 3. Build it

Follow the kind's reference. Put a header line at the top of the main file (a comment, or the visible intro of a logic page) saying the question, the variants, the switch, how many values are marked provisional, and that it is throwaway and lives only on `prototype/<slug>`. Every file the prototype creates carries `prototype` in its name.

Open it yourself before handing it over (the reference's "Before the hand-over"), stop anything you started, and remove stray files it made.

Commit only the prototype's files, by path, with the message written to a file outside the repository: `prototype: <question> (work in progress)`, with body lines `Started from: <branch or detached> at <full sha>`, `Carried: <paths | none>` and `Round: <n>`. Design's System reads the `Started from:` line. When a commit hook refuses or changes the commit, show the owner what it said and ask how to go on (fix it, or `--no-verify` with their yes).

## 4. Critique and hand it over

For UI and direction variants, call the Skill tool with `design` for Critique of `prototype/<slug>`'s variants, with the round number and any Design section, unless the owner asked to skip it. Print its block, then hand over: how to open the prototype (the start command and the URL with `?variant=A`, or the file or command), how to switch variants, and the question: which wins? Parts from several are fine. Add the critique's other questions with their recommended answers, and remind the owner the checkout is on `prototype/<slug>` until they pick.

When the owner already named a winner, say so and go on to step 5. With no pick and no one to answer, stop here on `prototype/<slug>` and tell the caller no variant was picked.

When the owner asks for changes (a new variant, a mix to see first), make them, commit, and run this step again as the next round. Repeat until the owner picks or says none wins.

## 5. Record the answer and keep the prototype

Write the answer block. Shape, plan and design's System read `Winner:`, `Why:` and `Kept on:`; the rest is a suggested shape:

```
Prototype answer
- Question: <the question>
- Kind: <UI | logic | direction>
- Variants: A <name>, B <name>[, ...]
- Winner: <key> (<name>)[, with <parts kept>] | none
- Why: <the owner's reasons, in their words>
- Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
- Rewrite: <what the real change must do, as plan input>, or none
```

1. Commit the answer block in a last prototype commit (`prototype: <question>`), staging only prototype files.
2. Ask whether to push `prototype/<slug>` so it outlives the session, mentioning that a host that previews every branch will put it live. Push only on yes, never with force; on failure, note git's error and keep it local.
3. Fill in `Kept on:`, switch back to the starting branch (carried changes come with you), and leave `prototype/<slug>` in place.

## 6. Hand off the winner

A critique is not a user test. After the pick, offer a short usability test of the winner: three to five people from the real audience, a task scenario each, and the success measures (done or not, time, errors) set before anyone tries it.

With a caller, return the answer block and each round's critique block. Asked directly, offer to plan the rewrite of the winner (the plan skill, quoting the block as its Spec): the rewrite follows the winner with tests, in the project's real structure, and copies no prototype file.

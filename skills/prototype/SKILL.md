---
name: prototype
description: "Use when a design question is easier to see than to answer: what a page or screen should look like, which layout, or whether a state model or flow holds up; when asked to prototype, mock up, try a few layouts or variants, or show options before building; and when shape offers a prototype."
---

# Prototype

A prototype is throwaway code that answers one question. The question decides its shape: a **UI prototype** shows two to five variants inside the real page, and a **logic prototype** is one self-contained page that drives a pure state module. The owner looks, picks, and the winner is rewritten properly through plan and build. The prototype itself is kept on its own branch as reference.

Read `.claude/project.md` first: `Languages and frameworks`, `Checks` and the default branch. A missing config, or a missing field, is no stop: read the code instead and go on.

**Hard limits**, each with what to do instead:

- Prototype code never reaches the working branch or the default branch. Build it on `prototype/<slug>`; the rewrite goes through plan and build.
- No tests for prototype code. A prototype that needs tests is no longer a prototype; the rewrite gets the tests.
- No real writes. Keep state in memory, point every save, delete or send at a stub, and when storage is the question, use a scratch store named `PROTOTYPE, wipe me`.
- The switcher never shows in a production build. Gate it on the project's own dev-only check; if there is none, on the switch being present.
- The skill never picks the winner. The owner picks; when no one can answer, the run stops at the hand-over.

Resuming: when the owner's answer comes for a prototype already built on `prototype/<slug>`, go on from step 4's pick without rebuilding. First `git switch prototype/<slug>` (carried changes come along); when several `prototype/*` branches exist and the owner named none, ask which. A fresh session then reads the starting branch, its sha and the carried paths from the `Started from:` and `Carried:` lines of the work-in-progress commit (`git log prototype/<slug>`); when they are missing, ask the owner.

## 1. State the question and pick the kind

Write the question in one sentence, in the owner's words: "Which layout makes the settings page easiest to scan?"

- **UI** when the question is how something looks: a page, a screen, a layout, which information comes first.
- **Logic** when the question is whether a state model, a set of rules or a flow holds up.

When the question could be either and nobody can answer, pick by the code it touches: a page means UI, a module means logic. Say so in the header line.

Pick the variant count: three by default, at least two, at most five, keyed `A` to `E`, each with a short name (`B (sidebar layout)`). A logic prototype of one model has one: `A <model name>`.

Done when the question is one sentence, the kind is UI or logic, and each variant has its key and name.

## 2. Start the prototype branch

1. Record the starting branch (`git branch --show-current`; empty means `detached`) and its full sha (`git rev-parse HEAD`).
2. Run `git status --porcelain` and keep its output. When it lists anything, ask, and build nothing until answered:

   `You have uncommitted changes in <paths>. A prototype branch would carry them. Commit or stash them first, or say "carry them" to go on.`

   Carried paths stay uncommitted: no prototype commit ever includes them, and they come back with you in step 5. When the prototype must change a carried file, ask the owner to commit or stash it first.

3. Make the slug: two to four lowercase words from the question, joined by `-` (`settings-layout`). When `prototype/<slug>` exists (`git rev-parse --verify --quiet refs/heads/prototype/<slug>`, then the same for `refs/remotes/origin/prototype/<slug>`), add `-2`, then `-3`.
4. `git switch -c prototype/<slug>`.

Done when `prototype/<slug>` is checked out, and the starting branch, its sha, step 2's porcelain output and any carried paths are written down.

## 3. Build it

Read the reference for the kind and follow it:

- UI: [references/ui.md](references/ui.md). The host page, the header line, the variants, the switch, the switcher bar.
- Logic: [references/logic.md](references/logic.md). The intro, the pure module, the page and its walkthrough tabs.

Both start with the header line, at the top of the prototype's main file (as a comment, or as the visible intro of a logic page):

```
Prototype: <question>. Variants: A <name>, B <name>[, ...]. Switch: <the switch>. Throwaway: lives only on prototype/<slug>.
```

Every file the prototype creates carries `prototype` in its name and sits next to the page or module it prototypes for. The prototype starts with one command or one file open.

Run it once yourself: start it with the project's usual command, or open the file, and see that it loads and each variant renders (for logic, each walkthrough runs to its end). Then stop what you started. Remove any file that run created and that isn't a prototype file (a log, a cache), naming each.

Commit the prototype's own files: `git add -- <each file it created or changed>`, then `git commit --only -m <message> -- <those paths>`, so nothing else in the index goes in. The message is `prototype: <question> (work in progress)` with a body of two lines: `Started from: <branch or "detached"> at <full sha>` and `Carried: <paths | none>`.

Done when the reference's last "Done when" holds, you have the one command, URL or file that opens the prototype, and `git status --porcelain` lists only the carried paths.

## 4. Hand it over

Send the hand-over that fits, word for word, filling in the brackets:

- A UI prototype on a web page. The URL carries `?variant=A`, and the switch is `?variant=<key>`:

  `The prototype is ready. Start it with <command>, then open <URL>. Switch variants with <the switch> or the arrows on the bar at the bottom. Which one wins? You can also take parts from several, for example "B's layout with A's header".`

- A UI prototype that is not a web page has no bar:

  `The prototype is ready. Open <command>. Switch variants with <the switch>. Which one wins? You can also take parts from several, for example "B's layout with A's header".`

- A logic prototype:

  `The prototype is ready. Open <file> in a browser. Try the walkthrough tabs, then press the actions in any order. Does the model hold up? Say what surprised you.`

When changes were carried in step 2, add one line after it: `Your uncommitted changes in <paths> stay uncommitted; they are not part of the prototype.`

The hand-over is the last thing in your reply. Anything else you must say, such as a check you could not run, goes before it.

Then stop for the owner's answer. A headless run, with no one to answer, ends here, on `prototype/<slug>`, with the work-in-progress commit.

When the owner names a winner, even with parts from others ("B wins, keep A's header"), that is the pick: go to step 5. Build a mix only when the owner asks to see it first.

When the owner asks for changes (a new variant, a mix the owner asks to see, a missing case in a walkthrough), make them on the branch, keep the header line in step, run it again, commit them the same way (`--only`, prototype paths only), and hand it over again. Repeat until the owner picks a winner or says none wins.

Done when the owner has named a winner, with any parts kept from other variants and their reasons, when given, or said none wins and why; or, in a headless run, the hand-over is the last thing printed.

## 5. Record the answer and keep the prototype

Write the answer block. Copy the labels exactly:

```
Prototype answer
- Question: <the question, one sentence>
- Kind: <UI | logic>
- Variants: A <name>, B <name>[, ...]
- Winner: <key> (<name>)[, with <parts kept from other variants>]
- Why: <the owner's reasons, in their words>
- Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
- Rewrite: <what the real change must do, as plan input: the winner's structure, the data it reads, the parts dropped>
```

When no variant wins: `- Winner: none`, `- Why:` gives the reason, and `- Rewrite: none`.

1. Stage any prototype file changed since the last commit, by name: `git add -- <paths>`. Never a carried path.
2. Commit with `git commit --only -m <message> -- <those paths>`, or `git commit --allow-empty --only -m <message>` when nothing changed since the last commit. The message is `prototype: <question>`; its body holds the header line, then the answer block. The commit can't hold its own sha, so its `Kept on:` line reads `prototype/<slug>` alone.
3. Ask: `Push prototype/<slug> to origin so it outlives this session?` Only on yes, run `git push -u origin prototype/<slug>`. Without an answer, it stays local. When the push fails, report git's error in one line, write `local only`, and go on; never retry with force.
4. Fill in the block's `Kept on:` line: the commit's short sha (`git rev-parse --short=7 HEAD`), and `pushed to origin` or `local only`.
5. Go back: `git switch <starting branch>`, or `git switch --detach <sha>` when it was `detached`. Carried changes come back with you. Leave `prototype/<slug>` in place; the owner may delete it.
6. Print the answer block, with `Kept on:` filled in, as text in your reply.

Done when `prototype/<slug>` holds the commit with the answer block, the starting branch (or the detached sha) is checked out at the sha from step 2, `git status --porcelain` matches step 2's output (in a fresh session, lists only the `Carried:` paths), and the push happened only after a yes.

## 6. Hand off the winner

- **Winner `none`:** the block is already printed in step 5; return it to the caller if there is one, and stop. Nothing goes to plan.
- **A caller handed you the question** (shape, or another skill): return the answer block to the caller and stop.
- **A person asked:** print `Next: planning the rewrite of <winner>.`, then call the Skill tool with `plan`, giving the answer block as the request, to be quoted whole in the plan's Spec. The plan rewrites the winner with tests, in the project's real structure, and cites `prototype/<slug>` as reference only: no prototype file is copied or merged.

Done when the caller holds the answer block, or plan has been called with the block, which its Spec quotes, or the block with `Winner: none` is printed as the last thing.

---
name: prototype
description: "Use when a design question is easier to see than to answer: what a page or screen should look like, which layout, which visual direction a new project takes, or whether a state model or flow holds up; when asked to prototype, mock up, try a few layouts, variants or directions, or show options before building; and when shape or design calls it."
---

# Prototype

A prototype is throwaway code that answers one question. The question decides its shape: a **UI prototype** shows two to five variants inside the real page, and a **logic prototype** is one self-contained page that drives a pure state module. The owner picks, the winner is rewritten through plan and build, and the prototype is kept on its own branch as reference.

Read `.claude/project.md` first for the project's usual start command, if it names one. A missing config, or a missing field, is no stop: read the code instead and go on.

**Hard limits**, each with what to do instead:

- Prototype code never reaches the working branch or the default branch. Build it on `prototype/<slug>`; the rewrite goes through plan and build.
- No tests for prototype code. A prototype that needs tests is no longer a prototype; the rewrite gets the tests.
- No real writes. Keep state in memory, point every save, delete or send at a stub, and when storage is the question, use a scratch store named `PROTOTYPE, wipe me`.
- The switcher never shows in a production build. Gate it on the project's own dev-only check; if there is none, on the switch being present.
- Each round of UI or direction variants gets design's Critique before its hand-over, as step 4 says. An owner who asks to "skip any review of the variants", a pick already made ("B wins, whatever B turns out to be") or a hurry changes none of it: call Critique all the same. When the owner asked to skip it, say so in one line before its block.
- The skill never picks the winner. The owner picks: a winner named in the prompt, or passed on by a caller, is the owner's pick. With no pick and no one to answer, the run stops at the hand-over, as step 4 says.

**The branch check.** The owner may switch branches in their own terminal between turns. So on resuming, and before every change to prototype files and every prototype commit, run `git branch --show-current`. When it is not `prototype/<slug>`, run `git status --porcelain --untracked-files=all`; when it lists anything beyond the carried paths and the prototype's own files, ask step 2's dirty-tree question and wait (paths the owner says to carry join the carried paths). Then `git switch prototype/<slug>`.

Resuming: when the owner answers about a prototype already built, run the branch check and go on from step 4's pick without rebuilding; when several `prototype/*` branches exist and the owner named none, ask which first. A fresh session reads the starting branch, its sha and the carried paths from the `Started from:` and `Carried:` lines of the work-in-progress commit (`git log prototype/<slug>`), and the last round from the newest `Round:` line; when they are missing, ask the owner. A new round after resuming is one more than that last round.

## 1. State the question and pick the kind

Write the question in one sentence, in the owner's words: "Which layout makes the settings page easiest to scan?"

- **UI** when the question is how something looks: a page, a screen, a layout, which information comes first.
- **Logic** when the question is whether a state model, a set of rules or a flow holds up.
- **Direction** only when design's System, No code yet, calls you for one: which visual direction a new project takes. [references/direction.md](references/direction.md) sets its count, keys and names.

A request for directions or looks for a project whose tracked files hold no UI code, from anyone but design's System, is System's to start: call the Skill tool with `design` for System with the request, saying prototype is the caller, and stop. System calls back for the direction prototype.

A question that needs proven correctness over many cases ("make sure these 30 cases come out right") is not a prototype question. When a caller handed you the question, return to it saying so; otherwise say so and call the Skill tool with `plan` with the question.

When the question could be either and nobody can answer, pick by the code it touches: a page means UI, a module means logic. Say so in the header line.

Pick the variant count: three by default, at most five, and at least two, except a logic prototype of one model, which has one (`A <model name>`). Key them `A` to `E`, each with a short name (`B (sidebar layout)`).

Done when the question is one sentence, the kind is UI, logic or direction, and each variant has its key and name; or the question went back to the caller, to plan or to design's System.

## 2. Start the prototype branch

1. Record the starting branch (`git branch --show-current`; empty means `detached`) and its full sha (`git rev-parse HEAD`).
2. Run `git status --porcelain --untracked-files=all` and keep its output. Paths a caller names to carry are carried paths, with no question. When it lists anything else, build nothing until answered. Ask this about those other paths, word for word:

   `You have uncommitted changes in <paths>. A prototype branch would carry them. Commit or stash them first, or say "carry them" to go on.`

   With no one to answer (a headless run, or the caller says the owner isn't there), build nothing and make no branch: print the question. Called by a skill, return it to the caller as an open question; alone, stop with it as the last line.

   Carried paths stay uncommitted: no prototype commit ever includes them, and they come back with you in step 5. When the prototype must change a carried file, ask the owner to commit or stash it first.

3. Make the slug: two to four lowercase words from the question, joined by `-` (`settings-layout`). When `prototype/<slug>` exists (`git rev-parse --verify --quiet refs/heads/prototype/<slug>`, then the same for `refs/remotes/origin/prototype/<slug>`), add `-2`, then `-3`.
4. `git switch -c prototype/<slug>`.

Done when `prototype/<slug>` is checked out, and the starting branch, its sha, step 2's porcelain output and any carried paths are written down; or, with no one to answer, the dirty-tree question is returned to the caller or is the last line printed, and no branch was made.

## 3. Build it

Read the reference for the kind and follow it:

- UI: [references/ui.md](references/ui.md). The host page, the variants, the switch, the switcher bar, the hand-over.
- Logic: [references/logic.md](references/logic.md). The intro, the pure module, the page and its walkthrough tabs, the hand-over.
- Direction: [references/direction.md](references/direction.md). The key screen, the directions and their token sets, the page, the hand-over.

Each starts with the header line, at the top of the prototype's main file (as a comment, or as the visible intro of a logic page):

```
Prototype: <question>. Variants: A <name>, B <name>[, ...]. Switch: <the switch>. Provisional values: <n>, each marked provisional on its line. Throwaway: lives only on prototype/<slug>.
```

The `Provisional values:` sentence counts the values the variants mark provisional, as ui.md's "The provisional marker" says. With none, it reads, copied exactly: `Provisional values: none; every value uses a token.` A logic prototype leaves the sentence out.

A logic prototype of one model writes `Switch: none`; one that compares models switches with a selector on the page, and the selector is the switch. A reason the run must record, such as why a UI prototype needs a new route or why this kind was picked, goes just before `Throwaway:` as one more sentence.

Every file the prototype creates carries `prototype` in its name and sits next to the page or module it prototypes for.

After the reference's "Before the hand-over" run, stop what you started, and remove any file that run created and that isn't a prototype file (a log, a cache), naming each.

Commit the prototype's own files, the same way every time:

1. Run the branch check.
2. `git add -- <each file it created or changed>`.
3. Write the message to a file in a scratch or temp folder outside the repository; it holds the owner's words, so it never goes on the command line. Here it is `prototype: <question> (work in progress)` with a body of three lines: `Started from: <branch or "detached"> at <full sha>`, `Carried: <paths | none>` and `Round: <n>`, the number of the round these variants go to Critique in (step 4).
4. `git commit --only -F <message file> -- <those paths>`, so nothing else in the index goes in.

After each prototype commit, run `git status --porcelain --untracked-files=all`. When a commit hook refused the commit, or let it through but changed files, stop, show its message and the changed files, and ask this, word for word: `A commit hook stopped or changed the prototype commit: <its message, the files>. Commit the prototype files as they stand with --no-verify?` Add `--no-verify` only after a yes. On no, or with no one to answer, stay on `prototype/<slug>`, never switch back, and give this line after the hand-over, or as the last line of step 5: `Uncommitted prototype files on prototype/<slug>: <paths>. Started from: <branch or "detached"> at <full sha>.`

Done when the reference's "Before the hand-over" check holds, you have what opens the prototype (for a web page its start command and its URL with `?variant=A`; otherwise one command or one file), and `git status --porcelain --untracked-files=all` lists only the carried paths, or the uncommitted line is ready.

## 4. Critique and hand it over

Each round of variants gets one critique and one hand-over. The round's number is the one the caller passed; alone, 1. Each later round in this run is one more.

1. **Critique, UI and direction kinds only.** Call the Skill tool with `design` for Critique on `prototype/<slug>`'s variants, saying prototype is the caller, with the round's number and the caller's Design section when there is one. Its request ends on this line, copied exactly, with `, then the pick and steps 5 and 6` kept only when a pick was given in advance: `Prototype is the caller and is still running: after your report, go on with prototype's step 4, the hand-over, then the pick and steps 5 and 6. Your report doesn't end the reply.` Make that Skill tool call yourself: never read design's references and write the critique block on your own. When the call returns, prototype is still running, and its turn is not over. Then, in order, in the same turn: print the critique block, then design's report, as text in your reply; then items 2 to 4 (the hand-over and its lines); then item 5 or 6; and, with a caller, step 6's return to it. Design's report is never the end of your reply. A logic prototype gets no critique.
2. **The hand-over.** Send the hand-over from the reference's "The hand-over" section, word for word, filling in the brackets, even when a pick was given in advance: your own summary of how to open the prototype does not replace it.
3. **The critique's other questions.** When the critique block asks anything besides its pick question, add this line, copied exactly: `The critique also asks:`. Under it, copy each of its other questions with its recommended answer, in shape's format, as the block has them. Never copy the pick question: the hand-over asks it.
4. **The branch lines.** Add: `This checkout is now on prototype/<slug>. Stay on it until you pick; the skill switches back after.` When changes were carried in step 2, add one more line: `Your uncommitted changes in <paths> stay uncommitted; they are not part of the prototype.`
5. **A pick given in advance.** When the prompt or a caller named a winner, print items 2 to 4 all the same, then this line, copied exactly with its slots filled, all before step 5's first command, and go to step 5 without stopping:

   `You already picked <key> (<name>); going on with that pick.`

6. **No pick yet.** Stop for the owner's answer: the hand-over and its lines are the last thing in your reply. Anything else you must say, such as a check you could not run, goes before the critique block. With no one to answer (a headless run, or the caller says the owner isn't there), the run ends here, on `prototype/<slug>`, with the work-in-progress commit. Called by a skill, it returns to the caller saying no variant was picked: put this line, copied exactly, just before the hand-over: `No variant was picked: no one is there to answer.`

When the owner names a winner, even with parts from others ("B wins, keep A's header"), that is the pick: go to step 5. Build a mix only when the owner asks to see it first.

When the owner asks for changes (a new variant, a mix the owner asks to see, a missing case in a walkthrough), make them on the branch, keep the header line in step, run the reference's "Before the hand-over" again, commit them as in step 3, and run this step again as the next round. Repeat until the owner picks a winner or says none wins.

Done when the owner has named a winner, with any parts kept from other variants and their reasons, when given, or said none wins and why; or a pick given in advance is printed on the pick line; or, with no one to answer and no pick, the hand-over and its lines, then any uncommitted line, are the last thing printed. For a UI or direction prototype, each round's critique block was printed before its hand-over.

## 5. Record the answer and keep the prototype

Write the answer block. Copy the labels exactly:

```
Prototype answer
- Question: <the question, one sentence>
- Kind: <UI | logic | direction>
- Variants: A <name>, B <name>[, ...]
- Winner: <key> (<name>)[, with <parts kept from other variants>]
- Why: <the owner's reasons, in their words>
- Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
- Rewrite: <what the real change must do, as plan input: the winner's structure, the data it reads, the parts dropped>
```

When no variant wins: `- Winner: none`, `- Why:` gives the reason, and `- Rewrite: none`.

1. Commit as in step 3, staging only prototype files changed since the last commit, never a carried path. The message is `prototype: <question>`; its body holds the header line, then the answer block. The commit can't hold its own sha, so its `Kept on:` line reads `prototype/<slug>` alone. When nothing changed since the last commit, run `git commit --allow-empty --only -F <message file>`. When it stays uncommitted under step 3's hook rule, stop there.
2. Ask this, word for word: `Push prototype/<slug> to origin so it outlives this session? If your host deploys a preview of every pushed branch, the prototype goes live there.` Only on yes, run `git push -u origin prototype/<slug>`. Without an answer, it stays local. When the push fails, report git's error in one line, write `local only`, and go on; never retry with force.
3. Fill in the block's `Kept on:` line: the commit's short sha (`git rev-parse --short=7 HEAD`), and `pushed to origin` or `local only`.
4. Go back: `git switch <starting branch>`, or `git switch --detach <sha>` when it was `detached`. Carried changes come back with you. Leave `prototype/<slug>` in place; the owner may delete it.
5. Print the answer block, with `Kept on:` filled in, as text in your reply.

Done when `prototype/<slug>` holds the commit with the answer block, the starting branch is checked out (the start sha only when the start was detached), `git status --porcelain --untracked-files=all` lists only the carried paths, and the push happened only after a yes; or, after a refused commit, `prototype/<slug>` is still checked out and the uncommitted line is the last thing printed, with nothing pushed and nothing handed off.

## 6. Hand off the winner

- **Winner `none`:** the block is already printed in step 5; return it to the caller if there is one, with each round's critique block and the other items below, and stop. Nothing goes to plan.
- **A caller handed you the question** (shape, or another skill): return the answer block and each round's critique block to the caller, with every item under design's reports' `For the owner:` that isn't one of its block's questions (a voice line, a config line), and stop.
- **A person asked:** print `Next: planning the rewrite of <winner>.`, then call the Skill tool with `plan`, with a request that starts `Plan the rewrite of this prototype answer. Quote the block whole as the plan's Spec.` followed by the answer block. The plan rewrites the winner with tests, in the project's real structure, and cites `prototype/<slug>` as reference only: no prototype file is copied or merged.

Done when the caller holds the answer block, or plan has been called with that request, or the block with `Winner: none` is printed as the last thing.

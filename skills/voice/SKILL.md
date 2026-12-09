---
name: voice
description: "Use before writing or changing any string a person reads: labels, buttons, messages, errors, empty states, emails, notifications, page copy or help text; when asked to write, reword or fix the wording, user-facing copy or microcopy; when asked to review, check, audit or revise a project's existing copy; when asked to set up or update a project's voice and tone or voice file; and when shape or setup-project calls it."
---

# Voice

Copy is any string a person reads in the product: labels, buttons, messages, errors, empty states, emails, notifications, page copy and help text. The project's voice file holds its rules for copy. This skill writes that file through an interview (**Set up**), writes copy that follows it (**Write**), and reviews existing copy against it (**Audit**). Audiences, names, style guides and wording belong to each project's voice file, never to this skill.

Read `.claude/project.md` first, its Domain and docs section: `Voice and tone` names the voice file, `Copy lives in` says where the strings are defined and how each is keyed, and `Voice check` names the command that checks copy. A missing config, or a missing field, is no stop: treat the field as unknown, find the answer, and propose the line under `For the owner:` in step 5.

**Hard limits**, each with what to do instead:

- Never edit `.claude/project.md`. Print each config line under `For the owner:`, written in full; the caller, or setup-project, writes it.
- Never write more than one screen or 20 strings of your own wording. Instead, Audit writes a copy deck (step 4), and a Write reports step 3's over-limit line; either way, change no copy.
- Never rename a key, id or label in code as part of a wording change. Change the text only. When a string's fix needs a key change, Write and Audit leave it as it is and put it under `For the owner:` with the fix it needs, as a separate task.
- When the request is a Write alone, never start the Set up interview before it. Use the default rules and offer Set up.
- No project fact in the skill. It goes in the project's voice file.

## 1. Pick the job

At the start of the run, run `git status --short --untracked-files=all` and sort every file it shows into two lists. **The session's own:** files this session itself edited, as its own tool calls show. **Noted:** every other file; it holds someone else's uncommitted work, such as the owner's edits between turns. Step 5 leaves both out of this run's commit. Note the current branch too: step 5 commits only on it.

Pick the job from the request:

- **Set up:** a request to make or update the voice file, or a call from setup-project or shape.
- **Write:** a request to write, reword or fix strings, or any task that adds or changes a string a person reads.
- **Audit:** a request to review, check or revise a project's existing copy, or a Write over the limit that the owner asks to go on with.

When the request names strings to fix and also asks for a voice file, the job is **Set up, then Write**: run step 2, then step 3, and print one report.

Note who started you. **Alone** means the owner asked for this skill directly. When setup-project, shape or another skill called you, that skill is the caller.

Done when the files `git status` shows are sorted into the two lists, the branch is noted, and the job is Set up, Write, Set up, then Write, or Audit.

## 2. Set up

Read [references/interview.md](references/interview.md) and follow it. It lists the facts to find, the four rounds, the question format, the style guide lookup, and where each answer goes.

Find the facts first. Ask the owner only about audiences, goals, tone and wording choices. Every question uses shape's format, copied:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

Answers in the prompt, or passed on by a caller, count as the owner's: use them and skip the questions they answer. Never answer your own question. When no one is there to answer (a headless run, or an owner who says they're away), never wait for answers:

- Round 1 answered: write the file from what was answered, put every unanswered question under `For the owner:` with its recommended answer, and go on. A noted guide is the exception: see Which file.
- Round 1 not answered: write no file. The report says `- Voice file: none (not written yet)`, copied exactly, and lists round 1's questions under `For the owner:`. Go to step 3 for Set up, then Write; otherwise to step 5, then stop.

Round 2's style guide lookup is in interview.md, and it binds: with a web search or fetch tool, search for the organization's published guide by its public name, even when the owner says it isn't online. Print a fallback line only as round 2 says.

**Which file.** An existing guide to the words people read (voice, tone, copy, UI text or content style) is the file to update, at its own path: move it into the template's headings and keep every rule it holds that the answers didn't change. A file at the config's `Voice and tone` path or at `docs/voice.md` is that guide. A file found by its name alone is adopted only after the owner says yes to a question with a recommended answer; a guide to code style is never one. When that guide is a noted file, ask the owner before rewriting it, with a recommended answer: git can't restore its uncommitted edits. With no one there to answer, write no file at all: the report says `- Voice file: none (not written yet)`, and that question goes under `For the owner:`. With no such guide, write a new file at the config's `Voice and tone` path; when that is `none` or missing, at `docs/voice.md`.

Use [references/voice-file-template.md](references/voice-file-template.md): every heading, in its order, with its tables. Write only what the owner answered, the default rules they kept, and the facts you found; a question no answer covers goes under `For the owner:` with its recommended answer, not into the file. A section the owner has nothing for holds the line `None yet.` Write `## Measures` only when the owner asked for measures. [references/example-voice-file.md](references/example-voice-file.md) shows a filled one: copy its structure, never its rules.

Set up writes the voice file only; it changes no copy. When existing copy breaks the new rules, put this line under `For the owner:`, copied exactly, and never offer Write for it:

`Existing copy may break the new rules. Run the voice skill's Audit to list and revise it.`

After writing the file, offer the voice check as [references/voice-check.md](references/voice-check.md) says: its "When to offer it" holds the condition, the question and what to do with no one to answer. On yes, build it as that reference says. When the run changed the voice file and the config's `Voice check` names a command, put this line under `For the owner:` instead, with the slot filled in: `The voice check <command> holds the old rules: update its rules from the new voice file.`

Done when the voice file is written or updated in the template's shape, with every answer in its section and every unanswered question ready for `For the owner:`, and the check is offered, built or flagged for update where voice-check.md says to offer it; or, with round 1 unanswered or a noted guide no one could clear, no file is written and the questions are ready for the report.

## 3. Write

Write covers labels, buttons, messages, errors, empty states, emails, notifications, page copy and help text. It doesn't cover code comments, commit messages, logs, identifiers or the project's docs for developers.

**Approved wording.** When the task carries a brief or plan the owner approved that writes out the strings, or a copy deck whose `Status:` line reads `approved` (a brief built from a deck points at it), the wording isn't yours: write each as it gives it, at any size. From a deck, write each Proposed cell as written, and leave the current text unchanged where a cell reads `keep`. Check each in sub-step 5, but change none; put each that breaks a rule under `For the owner:` as a question, with your fix recommended.

1. **Read the rules.** Read the voice file the config's `Voice and tone` names; when that is `none` or missing, read `docs/voice.md` if it exists. With no voice file, print this line, copied exactly, before you draft:

   `No voice file: this change follows dev-skills' default copy rules.`

   Then use [references/default-rules.md](references/default-rules.md), and add this offer under `For the owner:`, copied exactly:

   `Run the voice skill's Set up to write a voice file for this project.`

2. **Find where copy goes.** The config's `Copy lives in` names it. When the field is missing, find it: the file where similar strings sit, and how they're keyed; step 5 proposes the line. A new string goes beside the strings like it, keyed the way the project keys them.

3. **Count before writing.** Count the strings and the screens the change touches. A screen is one page or view a person sees at once: a section with its own nav link or route, a dialog, or an email each counts as one. One screen at most and 20 strings at most: go on.

   Over the limit with approved wording: go on.

   Otherwise change nothing, put this line under `For the owner:`, copied exactly with its slots filled in, and go to step 5:

   `This change touches <n> strings on <m> screens, more than one screen or 20 strings: it needs a copy deck and a brief. Run the voice skill's Audit to write the deck.`

4. **Draft.** Write each string where copy goes. Change the text only: the key, id or label in code stays as it is. A standing sentence in the voice file is used word for word when its topic comes up.

5. **Check each string.** Read each string against every rule in the voice file, or the default rules: the baseline, the editorial style, the names to keep consistent, the audience's tone and Never, the standing wording and the examples. Fix each string that breaks a rule, except approved wording (above). For each string, note the rule that shaped it most, quoted word for word from the voice file or the default rules.

Done when each string is written where copy goes and checked against every rule, with a rule quoted for each; or the over-limit line is ready and nothing changed.

## 4. Audit

Audit reviews copy that exists and revises what breaks the voice file. It never starts the Set up interview.

1. **Scope.** The scope is what the request names: a screen, a feature, or the whole project. With no scope named, it is every string in `Copy lives in`.

2. **List the copy.** When `Copy lives in` names files or a store, read every string in scope from them, each with its file and key. When it is `scattered` or missing, find the strings by search (templates, markup, string literals a person reads), each with its file and the closest thing the code has to a key: an id, a label, or a line. Group the strings by screen, as step 3 counts one.

3. **Compare.** Read the rules as Write's sub-step 1 says; with no voice file, print its no-voice-file line, use the default rules and offer Set up. Read each string against every rule. A string changes when it breaks a rule; a string that breaks none stays as it is. When the job is a Write over the limit that the owner asked to go on with, each string that Write asked for is also a string that changes, new strings included; in the deck, a new string's Current reads `none (new)`. Draft and check each new text as Write's sub-steps 4 and 5 say, with a rule quoted for each.

4. **Count.** Count the strings that change and the screens they sit on. With none, change nothing and put this line under `For the owner:`, copied exactly with its slot filled in, then go to sub-step 6:

   `Every string in <scope> already follows the voice file.`

5. **Fix, or write the deck.** The voice file's rules changed when the request says so, when Set up ran earlier in this session, or when `git status` shows the voice file with uncommitted changes.
   - One screen at most, 20 strings at most, and the rules didn't change: fix each string in place now. Change the text only; every key stays as it is.
   - Otherwise change no copy. Read [references/copy-deck.md](references/copy-deck.md) and write the deck at the path and in the shape it gives, with only the fields that change. Put this line under `For the owner:`, copied exactly with its slots filled in:

     `This revision changes <n> strings on <m> screens, more than one screen or 20 strings, so I wrote a copy deck at <path> and called shape to turn it into a brief. No copy changed.`

     When the deck is there because the rules changed and the count is within the limit, put this line instead, copied exactly with its slots filled in:

     `This revision follows a change to the voice file's rules, so I wrote a copy deck at <path> for <n> strings on <m> screens and called shape to turn it into a brief. No copy changed.`

     Then call the Skill tool with `shape`, with the deck's path, saying voice is the caller and the idea is to revise the copy in the deck. A headless run writes the deck and still calls shape. When shape ends, or stops for answers no one is there to give, put under `For the owner:`, inside the block, each question shape asked that no one answered, with its recommended answer, each file shape left for the caller to commit, and the next step shape gave the owner. Then go to sub-step 6.

6. **Offer the check.** Offer the voice check as [references/voice-check.md](references/voice-check.md) says, after the fixes or the deck. On yes, build it there: its baseline comes from the problems the check finds after this run's fixes.

Done when each string that breaks a rule is fixed in place with its key unchanged, or listed in the deck at the deck path with shape called on it, or the nothing-to-change line is ready, or, when its fix needs a key change, put under `For the owner:` as the hard limits say; and the check is offered or built where voice-check.md says to offer it.

## 5. Report and commit

**Config lines.** Whatever the job, put under `For the owner:` each of these the config lacks or has wrong, written in full:

- `- Voice and tone: <path>`, when the run read or wrote a voice file at a path the config doesn't name.
- `- Copy lives in: <the value you found>`, when the config lacks the field or names a place the strings aren't.
- `- Voice check: none`, when the config lacks the field and this run built no check. A built check's two lines are in voice-check.md, "The config lines".

Print the report last, in this order, with every line present; anything else you tell the owner, such as what you skipped and its risks, goes above it. Write `none` when a line is empty. Copy the labels exactly, so a calling skill can find each line.

```
Voice:
- Job: <Set up | Write | Set up, then Write | Audit>
- Voice file: <path> (<written | updated | read>), or none (default rules), or none (not written yet)
- Changed: <each string written or changed, as file and key, or none>
- Rules followed: <for each string: "<the string>" follows "<the rule, quoted from the voice file or the default rules>", or none>
- Copy deck: <path>, or none
- Check built: <command> (<script path>, <baseline path>), or none
- Not committed: <files this run edited that step 1 noted, and the check files that wait for them, or none>
- For the owner: <each config line to add or change, written in full; offers; questions; or none>
```

Set up lists no strings on `Changed:` or `Rules followed:`; the voice file goes on the `Voice file:` line. For Set up, then Write, those two lines list the Write's strings. An Audit that wrote a deck changed no string: those two lines read `none`, and the deck holds the proposals. With several strings, write each on its own indented line under the label. Write each `For the owner:` item on that line, or on indented lines right under it inside the block, never after the block: a caller reads only the block.

Commit when you were started alone, the current branch is the one step 1 noted, and it isn't the default branch (the config's `Default branch`, or the branch `origin/HEAD` names). Commit only the files this run changed: stage each with `git add -- <path>`, write the message to a file outside the repo, and run `git commit -F <message file> -- <those paths>`, so nothing else staged rides along. One commit per item below, in this order; the message, copied exactly:

- The voice file (Set up): `docs: voice file`
- Strings written or fixed (Write, Audit's fixes): `copy: <what changed, a few words>`
- The deck, unless shape already committed it with its brief: `docs: copy deck <scope>`
- The check, its baseline and any file it needs: `test: voice check`

Otherwise leave the commit to the caller, or to the owner on the default branch or on a branch a nested shape run switched to, and name the changed files in the reply above the report.

The check goes in a commit only with the strings file it was baselined against. When that file has changes this run doesn't commit (step 1 sorted it into either list), commit no check either, and list the check's files on `Not committed:`, whether that file was noted or the session's own: they wait for it.

A file step 1 noted still gets this run's edits, but no commit includes it: not this skill's and not the caller's. List it on `Not committed:`. Besides the check files that wait for one, a file the run didn't edit never goes on that line.

A file on step 1's list of the session's own also stays out of this run's commit: a commit by path takes the whole file, the session's unrelated edits included. Name it in the reply above the report, for the session to commit with its own work.

Done when the report is printed last, with each config line the config lacks or has wrong under `For the owner:`, and the changed files are committed or named for the caller, the session or the owner.

---
name: voice
description: "Use before writing or changing any string a person reads, even a one-line rewording: labels, buttons, messages, errors, empty states, emails, notifications, page copy or help text; when asked to write, reword or fix the wording, user-facing copy or microcopy; when asked to review, check, audit or revise a project's existing copy; when asked to set up or update a project's voice and tone or voice file; and when shape or setup-project calls it."
---

# Voice

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Copy is any string a person reads in the product: labels, buttons, messages, errors, empty states, emails, notifications, page copy and help text. The project's voice file holds its rules for copy. This skill writes that file through an interview (**Set up**), writes copy that follows it (**Write**), and reviews existing copy against it (**Audit**). Audiences, names, style guides and wording belong to each project's voice file, never to this skill.

Read `.claude/project.md` first, its Domain and docs section: `Voice and tone` names the voice file, `Copy lives in` says where the strings are defined and how each is keyed, and `Voice check` names the command that checks copy. A missing config or field is no stop: find the answer and propose the config line under `For the owner:`.

**Firm:** never rename a key, id or label in code as part of a wording change; change the text only. Code, saved data and translations look strings up by key, so a renamed key loses them. When a fix needs a key change, leave it and name it under `For the owner:` as a separate task.

Pick the job from the request: **Set up** (make or update the voice file, or setup-project or shape calls), **Write** (write, reword or fix strings, or any change that adds a string a person reads), or **Audit** (review or revise existing copy). A request for both a voice file and strings is Set up, then Write. A Write alone doesn't need the Set up interview first: use the default rules and offer Set up.

## 1. Set up

Read [references/interview.md](references/interview.md): the facts to find, the four rounds, the style guide lookup, and where each answer goes. In a new project with no copy yet, the interview still works: the answers set the rules before the first string is written.

Find the facts first; ask the owner only about audiences, goals, tone and wording choices, one decision per question, in shape's format:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

Answers in the prompt or from a caller count as the owner's: skip the questions they answer. With no one there to answer, write the file from what was answered and put each open question under `For the owner:`. When round 1 (audiences and speaker) is unanswered, write no file and report `- Voice file: none (not written yet)`.

**Which file.** Update an existing guide to the words people read (voice, tone, copy, UI text or content style) in place, keeping every rule the answers didn't change: the config's `Voice and tone`, or `docs/voice.md`; a guide found only by name is adopted after the owner says yes. A guide to code style isn't one. When it has uncommitted changes you didn't make, ask before rewriting it: git can't restore them. With none, write `docs/voice.md`, or the config's path.

Write it in [references/voice-file-template.md](references/voice-file-template.md)'s shape ([references/example-voice-file.md](references/example-voice-file.md) shows a filled one). Write only what the owner answered, the default rules they kept, and the facts you found. A section with nothing yet reads `None yet.`

Set up changes no copy. When existing copy may break the new rules, suggest an Audit under `For the owner:`. Then offer the voice check where [references/voice-check.md](references/voice-check.md) says to; when the config already names one and the rules changed, note that its rules need updating.

## 2. Write

Write covers strings a person reads, not code comments, commit messages, logs, identifiers or developer docs; developer docs, READMEs and pull request text go to the prose skill.

1. **Read the rules** in the voice file (the config's `Voice and tone`, else `docs/voice.md`). With none, say this change follows dev-skills' default copy rules, use [references/default-rules.md](references/default-rules.md), and offer Set up under `For the owner:`.
2. **Find where copy goes:** the config's `Copy lives in`, else where similar strings sit and how they're keyed. A new string goes beside the strings like it, keyed the same way.
3. **Draft** each string. A standing sentence in the voice file is used word for word when its topic comes up.
4. **Check** each against the voice file's rules (or the default rules): the baseline, editorial style, names to keep consistent, the audience's tone and Never, standing wording and the examples. Fix what breaks one.

When the project has several languages, also follow [references/i18n.md](references/i18n.md).

**Approved wording.** When an approved brief, plan or copy deck (`Status: approved`) gives the strings, write them as given; where a deck cell reads `keep`, leave the text. Check them, and raise any that breaks a rule under `For the owner:` with your fix, rather than changing it.

**A large rewrite** (many screens, or a change of tone across the product): consider a copy deck, so the owner approves the wording before it lands. Audit's step 4 says how.

## 3. Audit

Audit reviews copy that exists and revises what breaks the voice file.

1. **Scope:** what the request names, else every string in `Copy lives in`.
2. **List the copy** in scope, each string with its file and key (or the closest thing the code has: an id, a label, a line), grouped by screen.
3. **Compare** each against the rules, as Write's step 1 reads them. A string changes only when it breaks a rule. With none to change, say so.
4. **Fix, or write a deck.** Fix the strings in place, text only. For a large revision, or one that follows a change to the voice file's rules, consider a copy deck instead: write it as [references/copy-deck.md](references/copy-deck.md) says, change no copy, and offer to hand it to shape (the Skill tool with `shape`, voice as the caller) to turn it into a brief.
5. **Several languages:** check the strings against [references/i18n.md](references/i18n.md) too.
6. **Offer the check** where [references/voice-check.md](references/voice-check.md) says to.

## 4. Report and commit

Tell the owner what you did and what you skipped, then end with a short report. A suggested shape; keep the labels another skill reads (`Voice file:`, `Check built:`, `Not committed:`, `For the owner:`):

```
Voice:
- Job: <Set up | Write | Set up, then Write | Audit>
- Voice file: <path> (<written | updated | read>), or none (default rules), or none (not written yet)
- Changed: <each string written or changed, as file and key, or none>
- Copy deck: <path>, or none
- Check built: <command> (<script path>, <baseline path>), or none
- Not committed: <files you edited that had someone else's uncommitted changes, or none>
- For the owner: <config lines written in full, offers, questions with recommended answers, or none>
```

Put every `For the owner:` item inside the block: a caller reads only the block. Config lines to propose: `- Voice and tone: <path>`, `- Copy lives in: <value>`, and `- Voice check: <command, or none>`.

Commit and git hygiene follow the house rules: when started alone on a branch other than the default, commit the files this run changed, by path, one commit per kind (`docs: voice file`, `copy: <what changed>`, `docs: copy deck <scope>`, `test: voice check`); with a caller, leave it for the caller. A file that had someone else's uncommitted changes stays out and goes on `Not committed:`; a voice check commits only with the strings file it was baselined against.

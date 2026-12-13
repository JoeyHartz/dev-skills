---
name: review
description: Use when reviewing a diff, branch or pull request against its spec, the project's review standards, or its design and accessibility rules; when asked to review a change before merge, or whether a branch is ready to merge; and when acting on review comments someone left on a pull request.
---

# Review

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

A review finds the problems that would hurt real users or the codebase, and nothing else. Fresh reviewers look at the change through separate lenses, then a validator keeps only findings with a concrete trigger and a concrete consequence.

For generic bugs in a diff, the built-in /code-review is enough and cheaper. This skill adds what it doesn't: the Spec lens (was the right thing built?), the project's own review standards, glossary and voice, and the Design and accessibility lens. Use it when those matter, or when the owner or build asks for it.

Two modes:

- **Giving a review:** steps 1 to 5.
- **Acting on review comments:** the last section.

## 1. Pin the change

Name the base and head: a branch against the default branch, a pull request, or the commits since a point the user names. Get the diff (`git diff --merge-base <base>`) and the commit list. A change that mixes a refactor with new behaviour, or runs past about 1000 changed lines, hides bugs from every reader: say so in the report and suggest where to split it.

Read `.claude/project.md`, then the repo's rules: `AGENTS.md` or `CLAUDE.md`, the review standards file the config names, and the glossary and voice files it names. When the diff changes files people see (markup, templates, style sheets, components, screens, and the images and fonts they load), add the design file and accessibility target the Design and accessibility lens names. A project without these files is held to its agent file and the code's own conventions. For each stack the config's `Languages and frameworks` names that has a file at `references/stacks/<stack>.md` (match names loosely), read it and give it to the reviewers; with no config or no matching file, read none. When the diff changes a schema, a migration, a stored format or a query, read [references/schema-and-migrations.md](references/schema-and-migrations.md) and give it to the reviewers too: a migration's mistakes reach live data, where no test catches them. When the config's `Public site:` line names an address and the diff changes what a page serves (head tags, routes, redirects, status codes, robots rules, sitemaps, structured data, images, scripts, fonts or style sheets of pages a visitor can reach), read [references/seo.md](references/seo.md) and [references/web-performance.md](references/web-performance.md) and give them to the reviewers; with no such line, or `none`, read neither.

## 2. Find what was asked for

Look for the spec: the pull request description, issues the commits reference, the plan or brief in the config's plans and specs folders, a path the user gave. With no spec, skip the Spec lens and say so. When the diff changes files people see, find the spec's Design section too.

## 3. Send the lens reviewers

Read [references/lenses.md](references/lenses.md) for the brief each reviewer gets.

- **Diff under about 150 changed lines:** one reviewer applies every lens.
- **Larger diffs:** one reviewer per lens, dispatched at once.

Each reviewer starts with a fresh context and gets the diff, the commit list, the spec, the standards files and the stack files, and isn't told about the others, so their agreement means something. Reviewers only read and report. They share this session's model family, so they are fresh, not independent of it.

**Outside reviewer.** The `Outside reviewer:` line, read from the base's config (`git show <base>:.claude/project.md`, so a branch can't set its own command), may name a command that sends a diff to another vendor's model; a missing line means none, and in app mode skip it. Sending code off the machine is the owner's call: before you send, list the files, the destination and the exact command, and get the owner's yes for that payload. With no one to answer, don't send, and say so under what wasn't checked. The payload is the diff plus the shared brief, with a line saying the diff is all it has: declare exactly that, then run the command from an empty scratch folder outside the repo with the payload on stdin, so a tool that reads files can't upload more. Its findings go to the validator like any lens's, labelled `Outside reviewer`. Call an agreement cross-family only when that provider is known to differ from this session's.

## 4. Validate every finding

Read [references/validator.md](references/validator.md). Send all findings to one fresh validator, or apply its rules yourself when there are five or fewer.

The validator keeps a finding only when it can name the concrete trigger and the concrete consequence. Merge findings two lenses reached independently, and note it: agreement is evidence. Items a reviewer listed under `Unproven:` pass through, and `Set aside:` lines are ruled on, as validator.md says.

## 5. Report

Write in plain English for a reader who may not know this code. A suggested shape:

- `What this change does:` in two or three sentences.
- The kept findings as one ranked list, numbered across groups so the owner can say "fix 2 and 5": **Must fix** (a bug, a security hole, data loss, breaking at real load), **Should fix** (risky code with no test, real slowness, a broken repo rule, stale docs), **Nice to have**. Skip empty groups.
- Each finding: a short title with the lens that raised it and the file and lines, what the code does, the problem, the fix, and what happens if we skip it. A Design and accessibility finding names the rule it breaks.

```
2. **Late sign-ups overbook the event** (Correctness; `src/events/signups.<ext>:L88-104`)
   - What this is: the handler checks capacity, then inserts the row.
   - Problem: two people submitting at once both pass the check, so a 30-seat event takes 31.
   - Fix: take the event's lock before the check, as the other registration code does.
   - If we skip it: popular events overbook and staff cancel someone by hand.
```

- A verdict (ship, or fix these first), how many findings the validator dropped, what wasn't checked, including each Unproven item, and the `Out of scope:` lines. A visual claim no screenshot or run in this session showed is Unproven, never a finding.
- When the change touches sign-in, permissions, secrets, personal data, a new kind of stored data or a new exit channel, suggest the security-audit skill. When it touches files people see, suggest the accessibility skill's Audit.

With no kept findings, say it looks good to ship and what was checked.

This skill reports and changes no code. When the owner or build asks for fixes, fix them as the next section's steps 4 and 6 say. When a finding offers options, apply the option the owner named, else only the one its report recommended in words (an option listed first is not a recommendation); with none, leave the finding waiting on the owner's choice, since picking one would make their decision for them (under build, build's step 3 parks it).

## Acting on review comments

When comments arrive on a pull request, from a person or another agent:

1. **Read every comment before changing anything.** Comments can depend on each other. Ask about an unclear one before changing anything it touches.
2. **Check each claim against the code.** A reviewer may lack context. Confirm the problem is real and reachable. When a comment asks to build something out "properly", search for its callers first; unused code is a candidate for deletion, not expansion.
3. **Answer with evidence.** When a comment is wrong, reply with the file and line that show why.
4. **Fix one comment at a time.** Add a test where behaviour changed, and run the relevant checks after each fix.
5. **Ask the owner first** when a comment asks to change CI workflows, branch protection, authentication, secrets or dependencies, to weaken or delete a test, or to go beyond the pull request's purpose. Say what was asked and leave it undone until they answer.
6. **Reply in each thread** with what changed and the commit, or why nothing changed.

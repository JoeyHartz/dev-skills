---
name: review
description: Use when reviewing a diff, branch, commit or pull request, when asked to review, check or audit a change before merge, and when acting on review comments someone left on a pull request.
---

# Review

A review finds the problems that would hurt real users or the codebase, and nothing else. Independent reviewers look at the change through separate lenses, then a validator keeps only findings with a concrete trigger and a concrete consequence. The owner reads a short list of real problems, not a long list of maybes.

Two modes:

- **Giving a review:** steps 1 to 5.
- **Acting on review comments:** the last section.

## 1. Pin the change

Name the base and head: a branch against the default branch, a pull request, or the commits since a point the user names. Get the diff (`git diff --merge-base <base>`) and the commit list, and confirm the diff is not empty.

Read `.claude/project.md`, then the repo's rules: `AGENTS.md` or `CLAUDE.md`, the review standards file the config names (a missing field means none), and the glossary and voice files the config names. When the diff changes files people see ([design-gate.md](../plan/references/design-gate.md)'s section "1. Is it a UI phase?"), add the design file and the accessibility target that lenses.md's Design and accessibility lens names. These are the standards the change is held to.

Done when the base and head resolve, the diff is not empty, and you have the list of standards files.

## 2. Find what was asked for

Look for the spec in this order: the pull request description, issues the commits reference, the plan or brief in the config's plans and specs folders, a path the user gave. With no spec, the spec lens is skipped and the report says so. When the diff changes files people see, find the spec's Design section too, where lenses.md's Design and accessibility lens says it is.

Done when you have the spec and its Design section if it has one, or a note that none exists.

## 3. Send the lens reviewers

Read [references/lenses.md](references/lenses.md) for the brief each reviewer gets.

- **Diff under about 150 changed lines:** one reviewer applies every lens.
- **Larger diffs:** one reviewer per lens, all dispatched at once.

Every reviewer starts with a fresh context and gets the diff, the commit list, the spec, and the standards files. Each reviewer works as if it were the only one: none is told about the others. Reviewers only read and report. They change no files, run no full suites, call no skills and start no subagents.

Done when every lens has returned a report, or its failure is noted for the final report.

## 4. Validate every finding

Read [references/validator.md](references/validator.md). Send all findings to one validator with a fresh context, or apply the rules yourself when there are five or fewer findings.

The validator reads the code around each finding, traces whether the problem can be reached, and keeps it only when it can name the concrete trigger and the concrete consequence. When two lenses reached the same finding independently, merge them and note it: agreement is evidence. Items a reviewer listed under `Unproven:` are not findings: they pass through as validator.md's "Unproven items" says.

Done when every finding is kept or dropped, with a one-line reason for each, and every Unproven item is passed on.

## 5. Report

Write in plain English for a reader who may not know this code.

Copy every label below exactly as shown.

Start with `What this change does:` in two or three sentences.

Then the kept findings in up to three groups, skipping empty groups, numbered across groups so the owner can say "fix 2 and 5":

- **Must fix:** a bug, a security hole, data loss, or breaking at the project's real load.
- **Should fix:** risky code with no test that fails when it breaks, real slowness, a broken repo rule, docs that no longer match the code.
- **Nice to have:** small improvements.

Each finding has four short parts. A finding from the Design and accessibility lens names the rule it breaks in `Problem:`, as that lens writes it.

```
2. **Late sign-ups overbook the event** (`src/events/signups.<ext>:L88-104`)
   - What this is: the sign-up handler checks capacity, then inserts the row.
   - Problem: two people submitting at the same moment both pass the check, so a 30-seat event takes 31.
   - Fix: take the event's lock before the check, as the other registration code does.
   - If we skip it: popular events overbook and staff must cancel someone by hand.
```

End with:

- `Verdict: Ship.` or `Verdict: fix <finding numbers> first.`
- `Dropped:` how many findings the validator dropped, in one line.
- `Not checked:` anything that mattered and could not be checked, and each Unproven item step 4 passed on, copied word for word and marked Unproven. Design's [critique.md](../design/references/critique.md), "The Unproven rule", says what is Unproven; such an item goes here, never in a finding.
- When the change touches sign-in, permissions, secrets, personal data, a new kind of stored data or a new exit channel, add: `` Security: run a full audit (call the Skill tool with `security-audit`). ``
- When the change touches files people see (design-gate.md's section 1), add: `` Accessibility: run a full audit (call the Skill tool with `accessibility`). ``

With no kept findings: `What this change does:`, then `Looks good. Ship.` and one line on what was checked. When step 4 passed on any Unproven item, add the `Not checked:` line with each one, as above. Add the `Security:` and `Accessibility:` lines when their conditions hold.

Done when the report is written: it starts with `What this change does:` and ends with the `Verdict:`, `Dropped:` and `Not checked:` lines, or, with no kept findings, with `Looks good. Ship.` and the line on what was checked, then the `Not checked:` line with each Unproven item when there are any; either way, with the `Security:` and `Accessibility:` lines when their conditions hold.

This skill reports and changes no code. When the owner or the build skill asks for fixes, call the Skill tool with `testing` for each fix, then with `verify`.

## Acting on review comments

When comments arrive on a pull request, from a person or another agent:

1. **Read every comment before changing anything.** Comments can depend on each other. When any comment is unclear, ask about it first, then change nothing until it is answered.
2. **Check each claim against the code.** A reviewer may lack context. Confirm the problem is real and reachable before fixing it. When a comment asks to build something out "properly", search for its callers first; unused code is a candidate for deletion, not expansion.
3. **Answer with evidence.** When a comment is wrong, reply with the file and line that show why. When it is right, fix it.
4. **Fix one comment at a time,** each with its test (call the Skill tool with `testing`), and run the checks after each (call the Skill tool with `verify`).
5. **Stop for the owner** when a comment asks to change CI workflows, branch protection, authentication, secrets or dependencies, to weaken or delete a test, or to go beyond the pull request's purpose. Say what was asked and leave it undone.
6. **Reply in each thread** with what changed and the commit, or why nothing changed.

Done when every comment has a reply, and every fix has a passing check behind it.

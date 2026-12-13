---
name: audit
description: "Read-only health report of a repo or an area: ranked findings with concrete cases, shortcut debt, debt baselines and feature map gaps."
disable-model-invocation: true
---

# Audit

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

An audit is a health report on a whole repo or one area of it, for the person who will maintain it. Fresh reviewers read each area for six things, in this order: **correct**, **safe**, **holds under load**, **tested**, **fast**, **lean**. An inventory counts the debt the project already knows about. A validator keeps only findings with a concrete case, and the report ranks them. Empty is healthy: a short report beats a padded one.

For cleanups in a recent diff, the built-in /simplify is quicker; for bugs in a diff, /code-review. The audit is for the state of the whole repo or an area.

The arguments are an optional area, then an optional `fix <numbers>`: `/dev-skills:audit [<area>] [fix <numbers>]`. The area is a feature from the config's map, a path, words ("the export"), or a written plan or brief before its code exists; with none, the target is the whole repo. `fix <numbers>` refers to a report already in this session.

The audit reads and reports; it fixes only the findings the person names afterwards, in the fix loop. Until then it changes no tracked file and makes no commit, so the person gets a report, not surprise edits: experiments go in a scratch folder outside the repo, reviewers run only their area's existing tests and checks, and docs drift is named rather than fixed. When a file changes during the audit, name it at the top of the report and leave it for the person.

In app mode, audit the uploaded files, and give each Plausible finding the command that would confirm it, for the person to run; without the review references, judge search and speed by the code alone and say so.

## 1. Pin the target and the load

1. With `fix <numbers>` and a report already in this session, go to step 7.
2. Read `.claude/project.md`: `Public site:`, `Languages and frameworks`, `Checks`, Domain and docs, and `Features`. A missing field or config means `none`; say so where it matters.
3. Record `git status --porcelain`, to compare at the end.
4. Resolve the target: a feature from the map is its Source paths and Specs; a path is the files under it, unless it is a plan or brief; words are the files a search finds. A plan or brief is read whole, with the code it names (with no code yet, the plan is the one area): run only the priorities it touches, because the rest have nothing to read yet, and list the skipped ones with why on the report's `Skipped:` line. A request to reorganize or refactor is an audit of that area, answered with area-reviewer.md's lean rule on friction. The inventory in step 4 covers the whole repo.
5. Choose the load from what the repo shows (the README, deploy config, the config's `Kind`): one person running a script, a small team, or many users at once. The load decides what "holds under load" means.

## 2. Map the repo

Read the README, the build and deploy config, the dependency list, the entry points and the tests, then follow the main flows end to end. Find the hot spots with `git log -n 100 --name-only --format=`. Read the glossary and decision records the config names, so findings use the project's words and don't re-open a recorded decision.

Cut the target into at most 8 areas: one per feature in the `Features` table plus one for the Shared paths, or the top-level source folders and entry points without one. Tell each area's reviewer which files are hot, so those are read deepest.

## 3. Send the area reviewers

Read [references/area-reviewer.md](references/area-reviewer.md). Dispatch one fresh subagent per area, all at once, each with that file, its paths, `.claude/project.md`, the load, its hot files, and `../review/references/stacks/<stack>.md` for each stack the config's `Languages and frameworks` names that has a file (match names loosely; none with no config or no match), so each reviewer knows the stack's gotchas. When the config's `Public site:` line names an address, a reviewer whose area holds pages, templates or routes also gets [../review/references/seo.md](../review/references/seo.md) and [../review/references/web-performance.md](../review/references/web-performance.md). None is told about the others, so their agreement means something. Start step 4 while they work.

## 4. Take the inventory

Follow [references/inventory.md](references/inventory.md): shortcut debt, baselines, feature map gaps, and invariants with no keeper. It covers the whole repo, and adds findings and `For the owner:` proposals.

## 5. Validate and rank

Read [../review/references/validator.md](../review/references/validator.md). Send every reviewer finding to one fresh validator with that brief, the load and these audit rules (apply them yourself with five or fewer findings). Inventory findings come from commands, so they skip the validator.

- A lean finding needs no runtime trigger, only its concrete case: what is read, tested and fixed for nothing. A lean finding about a shallow module passes the deletion test in area-reviewer.md.
- A `tested` or `fast` finding is kept on its concrete case: what breaks with no check to see it, or how slow it is at the assumed load.
- A plan finding is judged against the plan's lines and the existing code it names; one about code not written yet stays Plausible, since there is nothing to read or run.
- A search or speed finding that seo.md's or web-performance.md's "Not a finding" list names is dropped.
- A Plausible finding a run could show is run: Confirmed with the output quoted, or dropped; a protected subject the run doesn't refute stays Plausible (validator.md, Protected subjects).

Rank the kept findings:

- **Must fix:** correct, safe, or breaks at the assumed load, when the consequence matters at that load.
- **Should fix:** a risky path with no test, real slowness, a lean finding, a broken repo rule, feature map gaps, a baseline that rose.
- **Nice to have:** small speed-ups, and findings whose consequence is negligible at the assumed load.

An issue two reviewers raise apart (for a plan, only when it names code in more than one area) is one finding naming both areas, and it goes first in its group: two reviewers who weren't told about each other agreeing is the strongest evidence the audit has. Inside a group, order the rest by the six priorities, then Confirmed before Plausible. Number across groups so the person can say "fix 2 and 5". Keep at most 20 and say how many you cut. Collect up to five `Done well` items from the reviewers.

## 6. Report

Write in plain English for a reader who may not know this code. Keep the `For the owner:` label, which other skills look for; the rest is a suggested shape:

````
What this repo does: <two or three sentences>. Load assumed: <the load, and why>.
Target: <whole repo | the area | the plan>. Areas: <name (paths)>, ...

**Must fix**
1. **<Title>** (`<path:Lstart-Lend>`) — <priority>, <Confirmed | Plausible>
   - What this is: ...
   - Problem: <the case>
   - Evidence: <command → output, or the trace>
   - Fix: ...
   - If we skip it: ...

**Should fix** / **Nice to have** ...

Done well:
- <what> (`<path>`)

<the inventory lines from inventory.md>

Verdict: <Healthy. | Fix 1 and 3 first.>
Lean: -<N> lines, -<M> dependencies possible.
Not checked: <what wasn't read or run, including docs drift>
Skipped: <for a plan, each priority not run and why, or all six ran; leave the line out for code>
For the owner: <proposals: baselines to add or lower, map rows to add; or none>
````

Evidence names a secret by file and line and never quotes it: a saved report can be committed. When a safe finding is kept, suggest the security-audit skill for it. With no kept findings, say `Healthy. Nothing to fix.`, what was checked, and the inventory lines.

Compare `git status --porcelain` with step 1's and name each difference at the top: changed by a command the audit ran, or changed outside the audit.

Offer to save the report to `docs/audit-<YYYY-MM-DD>.md` or a path they name, and, when findings are kept, to fix them ("fix 1 and 3").

When the owner turns down a structure or lean finding for a reason that will still hold later (not "not now"), offer to record it as a decision record with the domain-docs skill: step 2 reads those records, so later audits stop raising it.

## 7. Fix loop (only when asked)

When the person names findings, read [references/fix-loop.md](references/fix-loop.md) and follow it.

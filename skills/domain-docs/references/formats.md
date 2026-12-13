# Domain doc formats

Read this before you write to a domain doc. It gives the default format for each kind, and when to add or change an entry. Examples use a made-up tool library.

## Which format wins

The project's own files win. Before you write, read the existing file and copy its headings, ordering, numbering and file naming. A project format with other field names still gets the same facts.

These defaults apply only to a file you create. Add to an existing file rather than replacing it.

## Glossary

Default path: `CONTEXT.md`. It opens with `# Glossary` and one line saying what the project is.

Entry: `**<Term>**:` then a one- or two-sentence definition of what it is, with other glossary terms in bold. Then `_Avoid_: <other words for it>` when there are any. Group terms under `##` subheadings when clusters emerge.

- Be opinionated. When several words name one thing, pick the best and list the rest under `_Avoid_`.
- Define what the term is, not what it does, in one or two sentences.
- Write other glossary terms in bold, and let the sentence say how they relate.
- Only terms specific to this project. A general programming idea stays out, however often the code uses it.
- No implementation detail. The glossary is not a spec or a scratch pad.

One meaning per term:

- Already defined with the same meaning: no change.
- Already defined with a different meaning: ask the owner which wins, or split it into two terms. Put the question under `For the owner:` and leave the entry as it is until they answer.
- A synonym of an existing term: use the existing term and add the synonym to its `_Avoid_`. A field such as "Not to be confused with" lists different things, so a synonym written there must say it is the same thing, such as `Reservation (same thing; say Booking)`.
- A rename: the new word becomes the term; move the old word to its `_Avoid_`, and update definitions that bold the old term.

```
**Loan**:
One **Member** holding one **Tool** from pickup to return.
_Avoid_: Rental, checkout
```

## Decision records

Default path: `docs/adr/`, files `NNNN-<slug>.md`. Number by scanning the directory for the highest number and adding one; the first is `0001`.

Entry: `# <NNNN>. <short title>`, then 1 to 3 sentences of context, decision and why. Add `## Considered options` or `## Consequences` only when they add something. Note what would make the decision wrong (a scale, a cost, a change in who works on it), so a later reader knows when to reopen it.

Write a record only when all three tests hold:

- **hard to reverse**: changing your mind later costs real work.
- **surprising**: a future reader would look at the code and ask why it is this way.
- **a real trade-off**: there were real alternatives, and this one won for stated reasons.

These are a guide, not a gate. A choice that fails them usually needs no record; one that fails only **surprising** may get a one-line why-comment at the code it explains.

Choices that often pass:

- The overall shape of the system, and how its parts talk to each other.
- A dependency or platform that would take months to swap out.
- Who owns which data, and what is out of scope. A no is worth as much as a yes.
- A deliberate step off the obvious path, so nobody "fixes" it.
- A limit the code can't show, such as a contract or a rule from outside.
- A rejected option whose reason isn't obvious.

A changed decision amends its record in place. A record that hasn't reached the default branch yet is simply edited, with no banner. Otherwise add a banner as the first line after the title, newest first, one per change:

`> **Amended <YYYY-MM-DD>:** <what changed, what it was before, and why>.`

The body below always states the current decision. An amendment keeps the record's number and file name, since other docs link to it; the title may change to state the current decision. A reversed decision keeps its record and number:

`> **Reversed <YYYY-MM-DD>:** <what replaced it and why>.`

Amend or reverse a record rather than writing a second one or deleting it, so the history and the links stay in one place.

```
# 0003. Holds expire after two days

> **Amended 2026-11-02:** two days, was five, because popular tools sat unused.

A **Hold** keeps a **Tool** for one **Member** for two days, then frees it for the queue.
```

## Invariants

Default path: `docs/invariants.md`. It opens with `# Invariants` and one line: the rules the code depends on, and what breaks if one fails.

Entry: `**<n>. <what must hold, one sentence>**` then these bullets:

- `- Why:` the reason the code depends on it.
- `- Kept by:` the test, check, type or code that keeps it, with a path, or `nothing yet`.
- `- Limit:` what it doesn't cover, or `none known`.
- `- If broken:` what a person sees.

Record an invariant when the code starts to depend on a rule that no single test makes obvious. Search the file for it first and update a match instead of adding a second. A new invariant takes the next number; keep the old numbers, because other docs and comments cite them. When a change alters what keeps it, change its `Kept by` and `Limit` in the same commit. `Kept by: nothing yet` marks a gap a check could close.

```
**4. A Tool is on at most one open Loan.**

- Why: the shelf count and the overdue list both assume it.
- Kept by: the unique-open-loan check in `loans/store`.
- Limit: none known.
- If broken: two members are told the same tool is theirs.
```

## Locked decisions

Default path: `docs/locked-decisions.md`. It opens with: `Decisions the owner has locked. Change one only with the owner's yes, in its own pull request.`

Entry: `- <the decision> — <why, one clause> — <record path, or no record>. Locked <YYYY-MM-DD>.`

Only the owner locks a decision. Propose a lock under `For the owner:`, and write the line after a yes in the session, or when the caller hands over a decision the owner already locked. A brief's "Decisions already made" stays in the brief; don't copy it here.

```
- Members never see each other's loan history — privacy promised at sign-up — docs/adr/0002-private-loans.md. Locked 2026-10-14.
```

## Shortcut log

The code shortcut log is the `shortcut:` markers: `shortcut: <the limit>, <when to upgrade>`. List them with one search across tracked files, for example `git grep -n 'shortcut:'`. Skip the lines in docs that describe the marker itself, such as the house rules and this file. A marker that lacks a limit or a when-to-upgrade is incomplete: report it by `path:line`.

Default path for the file: `docs/shortcuts.md`. It opens with `# Shortcuts` and one line: shortcuts no single code line carries. It holds only those, such as a limit spread across several places or one in a process. It never copies a marker.

Entry: `## <name>` then:

- `- Limit:` what it can't do.
- `- Upgrade when:` the sign that it's time.
- `- Where:` the places it touches.

Add an entry when a change takes a shortcut that no single line can carry. Search the file first and update a match instead of adding a second. When a change moves the limit or the places it touches, update the entry in the same commit. When a change upgrades it, remove the entry in the same commit as the upgrade. The same goes for a code marker: change or remove it with the code it describes.

```
## Overdue notices go out once a day

- Limit: a tool returned late in the morning still gets that day's notice.
- Upgrade when: members complain about wrong notices.
- Where: the nightly job, the notice template, the help page.
```

## Tried already

Default path: `docs/tried-already.md`. It opens with: `Search here before you build an idea. A verdict is not a prohibition: read its reason, and try again when the reason no longer holds.`

Entry:

```
### <the idea, in the words someone would propose it>

**Verdict: <verdict>** · <YYYY-MM-DD> · <link to the pull request, commit or log entry>

<one to five lines of what happened and why>

_Also asked as:_ <other words for the same idea>
```

Title it with the proposal, not the symptom that showed up later.

| Verdict | Meaning |
| --- | --- |
| `rejected` | Built or measured, and the result was too poor. |
| `reverted` | It merged, then was taken out. |
| `superseded` | The problem was real; another fix replaced this one. |
| `abandoned` | Work started and stopped, with no result. |
| `open` | A good idea with the work unfinished; it can be picked up. |
| `landed` | It merged, but an alternative that was tried is still a trap. |

Add an entry when an approach was built or measured and then dropped: a pull request closed unmerged, a revert, a plan approach abandoned after work, a fix that didn't hold. Before adding, search the file for the idea and its `_Also asked as_` words. Update a matching entry instead of adding a second.

Add a `landed` entry when the change merges but an alternative that was measured is still a trap. Add it in the same pull request.

Age alone is no reason to remove an entry. Remove one only when the system it describes is gone; when the idea shipped and the first failure is no longer a trap; or when it holds no specific trap, only a general lesson. Say why in the commit.

```
### Text members when a hold is ready

**Verdict: reverted** · 2026-09-20 · https://code.example.org/tool-library/pulls/212

Texts cost more than the library's monthly budget within a week. Email covers the same members.

_Also asked as:_ SMS alerts, phone notifications for holds
```

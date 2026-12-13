# The pull request description

Read this at ship's step 3. A reviewer scans a description in seconds and decides where to look. It has to stand without the diff: say why the change exists and what it does, in the order a reviewer needs them.

## The template

The file holds the body only, since ship sends it as is. The title goes in its own field.

```markdown
## Problem

- <who is affected, and what is wrong for them today>

## Changes

- <what a person now sees or does differently>
- <the mechanism under it>
- **Before:** <failing test, output or screenshot> **After:** <the same, now passing>
- **Left untouched:** <what was deliberately not changed, and why>

## Version

<the `Version:` line from versioning.md>

## Not checked

- <what wasn't run or checked, and why>

## Merge danger

**Door:** <one-way or two-way>: <one line on why>

**Blast radius:** <who or what a bad merge would reach>

**Rollback:** <the steps that undo a bad release, and the signal that says to take them>

<details><summary>Verify's report</summary>

<verify's report, word for word>

</details>

<details><summary>Fix rounds</summary>

<one line per round: the check, the cause, the fix>

</details>

<details><summary>Rulings</summary>

<one bullet per Ruling>

</details>

<details><summary>Parked</summary>

<one bullet per parked item>

</details>

## <the caller's section name>

- <its items, as the caller gave them>
```

A section the caller hands over by name, such as retro's "Proposals for the owner" and "For dev-skills", goes after Merge danger and its blocks as its own `##` section, never collapsed. Leave it out when the caller handed over none.

Leave out the Fix rounds, Rulings and Parked blocks when there are none. Under any heading with nothing to say, write `- None.`; that is a full answer, not a gap.

When the repo has a pull request template (in the GitHub case, `.github/pull_request_template.md`), keep every `##` heading it has, in its order. Put each of the sections above under the heading that fits, and add the ones that fit nowhere after them. A section the caller handed over stays under its own heading, after the template's.

## Title

Read the titles of recent merged pull requests: `gh api "repos/{owner}/{repo}/pulls?state=closed&base=<base>&per_page=20" --jq '.[] | select(.merged_at) | .title'`. Match their shape, such as a type prefix. With no pattern, write one plain line under 70 characters that says what changes.

## Problem: lead with the need

The first line of Problem is the one line a reviewer surely reads. Spend it on the need that caused the work, not the mechanism.

- Say who is affected and what is wrong for them today: what breaks, what a person is trying to get done and what stands in the way, or who is blocked by the gap a chore removes.
- Take the need from a source: the caller's material, a linked issue, the brief, a measurement. When no source gives the reason, say so in one line, so the reviewer knows to ask. Never invent a person, a cost or a frequency.
- Problem stays true if a different solution were chosen. "There is no export" is a solution with a "not" in it.
- When line 1 opens with a file path, a function or a setting, it leads with the mechanism. Rewrite it.

## Changes

- The first bullet says what a person now sees or does differently, then the mechanism under it. When nothing a person sees changed, say so in one line.
- Say which part is mechanical, such as renames or regenerated files, and put it last, before Left untouched.
- When one part is riskier than the rest, name it.
- Evidence comes after the change: before and after. A screenshot for a visual change; otherwise the test or command that failed before and passes after. Link the run or output, or say it wasn't checked.
- **Left untouched** is the last bullet: what was deliberately not changed, such as a similar gap nearby or an old form kept for callers, and why. It tells a reviewer the scope was chosen, not missed. Leave it out when nothing was.

## Route each fact to its form

| The fact | The form |
| --- | --- |
| A visual change | Screenshots, before and after |
| Several values compared on the same points | A table |
| A config or setting change | A fenced `diff` block |
| A change that is easier seen than told | Its smallest view (a call tree, file tree or diff sketch) beside the line it explains |
| Test output, logs, long transcripts | A `<details>` block |
| A behavior change a reviewer must not miss | A `> [!WARNING]` line |
| Anything else | Bullets |

## Cut

Keep why the change is needed, what it does, the alternative that was rejected, and what to watch after the merge. Cut what the diff carries better: file-by-file narration, exact values, process ("then ran X"), and restatements of the title.

- Aim for about 150 words above the collapsed blocks. A short diff gets a short body.
- Problem and Changes never go inside `<details>`: a reviewer skips collapsed text.
- Delete claims CI already makes, such as "tests pass". Verify's report carries the rest.

## Not checked

Name each check that wasn't run, and why: "The end-to-end specs: this session has no browser." Copy the `Not run:` items from verify's report, and add any check a fix round left unrun. Never claim a check that didn't run.

Not checked holds only what wasn't checked. What a fix round found and fixed goes in the Fix rounds block, one line per round, as step 6 of ship writes it.

## Merge danger

- **Door:** two-way when a revert undoes it cleanly; one-way when it deletes or migrates stored data, changes a public interface others build on, or sends something that can't be recalled.
- **Blast radius:** one plain phrase for what a bad merge would reach, such as "this one screen", "every page", or "every project that installs this".
- **Rollback,** only when the project deploys (ship's step 3 says how to tell): the steps that undo a bad release, such as reverting the merge or turning a flag off, and the signal that says to take them, such as an error rate or a failing health check. Writing them before the release means nobody works them out during an outage. A stored-shape change ships add-first, so the old release still runs on it; plan's Expand, Migrate and Contract tasks hold the steps.
- When the caller named anything that waits for the owner, add a `> [!WARNING]` line here for each item.

## Shape

1. One fact per bullet, with the subject that carries the fact first.
2. Sentences under 25 words, in the active voice.
3. The same word for the same thing (the prose skill's rule).
4. No "I", "me" or "my": the subject is the change. "The export now retries once."
5. Plain words, as the prose skill reads them; a comma, colon or hyphen in place of a dash; sentence case in headings.

## Updating an open pull request

When ship updates a pull request that already exists, read its body first: `gh api repos/{owner}/{repo}/pulls/<n> --jq .body`. A person may have added screenshots, links or ticked boxes. Carry each one into the new body under the heading it belongs to.

## Check the draft

Read only the title, the first line of Problem and the first bullet of Changes: a reviewer should know who is affected, what was wrong and what this pull request does, with no file path or symbol.

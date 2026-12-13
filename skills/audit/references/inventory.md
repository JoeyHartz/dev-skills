# Inventory

Read this in step 4, while the area reviewers work. It has four parts, each with a report line. Run every command from the repo root; none changes a file. The inventory covers the whole repo: with an area target, mark its lines `(whole repo)`. Keep each printed list to about 20 rows, then `- and <n> more`.

## Shortcut debt

Every deliberate shortcut carries a `shortcut: <the limit>, <when to upgrade>` marker (house rules). The ledger lists them, so a shortcut can't quietly become permanent.

1. Find the markers in tracked files with `git grep -n "shortcut:"`, keeping the ones in comments that defer work, not prose about the convention.
2. When the config's `Shortcut log` names a file, its entries (`## <name>` with `Limit:` and `Upgrade when:`) count too.
3. For each, read the whole comment: the limit is what the shortcut can't do, the trigger is the clause that says when to upgrade. One with no trigger is tagged `no-trigger`.

A suggested shape:

```
Shortcut debt: <N> markers, <M> with no trigger.
- <file>:<line>, <what was simplified>. ceiling: <limit>. upgrade: <trigger>. [no-trigger]
```

A marker is a decision, not a finding, unless the assumed load already crosses its limit; then the area reviewer reports it.

## Baselines

A baseline holds shrink-only counts of known debt. When the project has its own baseline check (a row in the config's Checks, or the command beside `Debt baselines`), run that and report what it says.

When the config's `Debt baselines` names a tab-separated file, one line per pattern as `<max><TAB><label><TAB><extended regex>[<TAB><pathspec>...]`, the helper script counts it:

```
bash <this skill's folder>/scripts/baseline.sh <file>
```

It prints `<label><TAB><now><TAB><max><TAB><rise|same|fell>` per baseline, then one `BASELINE:` line (`PASS`, `RISE <labels>`, `FELL <labels>` or `ERROR <reason>`); `--help` says more. Report it as `Baselines: <the BASELINE line>`, and act on it:

- **A rise:** one Should fix finding per label, Confirmed, quoting up to 20 matching lines added since the default branch (`git diff <default>... -- <pathspecs>`, then grep the added lines for the regex). On the default branch that diff is empty: quote up to 20 lines of `git grep -n -I -E -e '<regex>' -- <pathspecs>` instead.
- **A fall:** a `For the owner:` line, `lower <label> to <now>`. A fall to 0 first gets one `git grep -n -E` of the regex on a line it is meant to match; when nothing matches, the pattern is at fault, so the line asks to fix it instead.
- **An error:** a `For the owner:` line to fix the file.

The audit doesn't write the baseline file. When it finds countable debt that should only shrink, count it with `git grep -I -c -E` and propose a ready-to-paste line under `For the owner:`. With no baselines in the config, print `Baselines: none in the config.`

## Feature map

With no `Features` table in the config, print `Feature map: none in the config.` and skip this part.

1. **Source files:** each tracked source file (`git ls-files`, in the config's languages, outside tests, generated files and docs-coverage exclusions) matches a feature's Source paths or the Shared paths.
2. **Specs:** each spec the config's feature or full check runs is named in a feature's Specs or the Smoke specs.
3. **Map entries:** each glob, path and spec in the map matches at least one tracked file.

Print `Feature map: <n> source files and <m> specs not in the map; <k> map entries match nothing.` with the list, or `Feature map: complete.` Gaps are one Should fix finding, priority `tested`, Confirmed; propose the map rows under `For the owner:`. When the map still has setup-project's `Draft map, to confirm with the owner.` line, add `For the owner: confirm the feature map, then delete its Draft map line`.

## Invariants with no keeper

Read the file the config's `Invariants` names and count the entries whose `Kept by:` is `nothing yet` or missing: `Invariants with no keeper: <n>`, or `none.` One is a `tested` finding only when an area reviewer names a concrete break no check catches.

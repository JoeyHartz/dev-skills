# Inventory

Read this in step 4, while the area reviewers work. It has four parts, each with its command and the exact report line. Run every command from the repo root. None of them changes a file. The inventory always covers the whole repo: with an area target, the Feature map, Shortcut debt and Baselines lines end with ` (whole repo)`. Every list it prints holds at most 20 rows, then `- and <n> more` when there are more.

## Shortcut debt

Every deliberate shortcut carries a `shortcut: <the limit>, <when to upgrade>` marker. The ledger lists them, so a shortcut can't quietly become permanent.

1. List the code markers in tracked files:

   ```
   git grep -nE "(^[[:space:]]*|#|//|/?\*|--|;|<!--|\"\"\"|''') ?shortcut:"
   ```

   The prefix matches comment openers, ` * ` block comment lines, docstrings, and a line that starts with the marker. It keeps out most prose that only mentions the convention. Skip any hit that is still prose about it, in Markdown docs or skill text, and any hit that isn't a deferral, such as a settings key named `shortcut`.
2. When the config's `Shortcut log` names a file, read its entries too: each `## <name>` with its `Limit:` and `Upgrade when:` lines is one row, at the line of its heading. When the field is `none`, missing, or names a file that doesn't exist, use the markers alone; a missing file goes under `For the owner:`.
3. Read each marker's whole comment block: a marker often runs over several comment lines, and its limit can hold commas. The limit is what the shortcut can't do; the trigger is the clause that says when to upgrade ("when ...", "if ... is seen", "raise it once ..."), wherever it sits in the block. A marker with no such clause gets `upgrade: none.` and `no-trigger` at the end of its row. So does a log entry with no `Upgrade when:`.
4. Write the count line, then one row per marker or entry under it, grouped by file. `N` is every row, `M` the rows tagged `no-trigger`:

   ```
   Shortcut debt: <N> markers, <M> with no trigger.
   - <file>:<line>, <what was simplified>. ceiling: <limit>. upgrade: <trigger>. [no-trigger]
   ```

   The row's line is the line of the `shortcut:` marker. Print `no-trigger` only on the rows that have it.

   With no rows, print `Shortcut debt: 0 markers, 0 with no trigger.` and no list.

A marker is a decision, not a finding, unless the assumed load already crosses its limit. Then the area reviewer reports it.

## Baselines

A baseline file holds shrink-only counts for known debt: one line per pattern, `<max><TAB><label><TAB><extended regex>[<TAB><pathspec>...]`. Run it on the file the config's `Debt baselines` names:

```
bash <this skill's folder>/scripts/baseline.sh <file>
```

It prints one row per baseline, `<label><TAB><now><TAB><max><TAB><rise|same|fell>`, then one `BASELINE:` line. Copy that last line into the report as `Baselines: <the BASELINE line>`, and act on it:

- `BASELINE: PASS`: nothing more.
- `BASELINE: RISE <labels>`: one Should fix finding per label that rose, Confirmed, with the priority the debt fits (`lean` when unsure). The case is the new matches. Quote up to 20 matching lines added since the default branch, then `- and <n> more`. `<base>` is `<default>` when `git rev-parse -q --verify <default>` finds it, else `origin/<default>`. Run the diff on its own, into a scratch file outside the repo:

  ```
  git diff --no-color --no-ext-diff -U0 --output-indicator-new='>' <base>... -- <pathspecs> ':(exclude,top,literal)<file>' > <scratch>/added.diff
  sed -n 's/^>//p' <scratch>/added.diff | grep -E -e '<regex>'
  ```

  When the diff exits non-zero (no such branch, or no merge base in a shallow clone), write `Added lines unknown: <git's error>`; then, or when no added line matches, quote the first 20 matches of `git grep -n -I -E -e '<regex>' -- <pathspecs> ':(exclude,top,literal)<file>'` instead, labelled `first matches, not only new ones`. `-I` and the exclude make it count what `baseline.sh` counts: no binary files, and never the baseline file itself. Either way, the evidence quotes the command you ran. `<default>` is the config's `Default branch`, or the remote's default when it's missing.
- `BASELINE: FELL <labels>`: one `For the owner:` line per label, `lower <label> to <now>`.
- `BASELINE: ERROR <reason>`: no finding; add `fix <file>: <reason>` under `For the owner:`.

When `Debt baselines` is `none` or missing, skip the script and print `Baselines: none in the config.`

The audit never writes the baseline file. When it finds countable debt (a pattern that recurs and should only shrink), count it now with `git grep -I -c -E -e '<regex>' -- <pathspecs> ':(exclude,top,literal)<file>'`, summed, as `baseline.sh` will, and propose a ready-to-paste line under `For the owner:`: `add to <file>: <now><TAB><label><TAB><regex>[<TAB><pathspec>...]`, with a real tab for each `<TAB>`. With no baseline file in the config, propose `Debt baselines: docs/debt-baselines.tsv` with that line as its first.

## Feature map

When the config has no `Features` table, print `Feature map: none in the config.` and skip this part.

1. **Source files.** List tracked files with `git ls-files`. A source file is one in a language the config's `Languages and frameworks` names, outside test folders, the config's `Generated files` and the living docs `Exclude from coverage` paths. Each must match a feature's Source paths or the Shared paths.
2. **Specs.** A spec is a file the config's Feature or Full check runs: read the command for its test folder or file pattern, then list the matches with `git ls-files`. Each must be named in a feature's Specs or the Smoke specs.
3. **Map entries.** Each glob, path and spec in the map must match at least one tracked file.

Read shorthand as its author meant: a bare file name after a path in the same cell sits in that path's folder; `a through b` covers the files between them in name order; a spec named without its extension matches the file with it. An entry you can't resolve goes under `For the owner:`, not in the counts.

Then print one line:

- `Feature map: <n> source files and <m> specs not in the map; <k> map entries match nothing.`, followed by the list: `- <path>, in no feature`, `- <spec>, in no feature's Specs`, `- <entry> (<feature>), matches nothing`.
- `Feature map: complete.` when all three counts are 0.

Gaps are one Should fix finding, priority `tested`, Confirmed. Its evidence is `git ls-files` and a pointer to the Feature map line, without repeating its list. Propose the map rows to add under `For the owner:`.

## Invariants with no keeper

Read the file the config's `Invariants` names. Count the entries whose `Kept by:` is `nothing yet` or missing:

```
Invariants with no keeper: <n>
```

With none, or when `Invariants` is `none`, missing, or names a file that doesn't exist, print `Invariants with no keeper: none.`

An invariant with no keeper is a `tested` finding only when an area reviewer names a concrete break that no check catches. Otherwise it is only this count.

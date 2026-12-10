# The inventory

Read this at System's inventory and drift steps (system.md). The inventory lists every value the code writes out that a token could hold, each at its place, so the deck can say which token each place will use.

**A place** is one value at one path and line. A line that sets two values, such as `background` and `color`, holds two places. Write a place as `<path>:<line>`; for a prototype's provisional values, as `'<branch>':<path>:<line>`. Each place is listed once, on the row of its own token. When two places on one line land on the same row, write that `<path>:<line>` once, followed by ` (2)`, or the count it holds.

## Where to look

Look only in tracked files (`git ls-files`) that style what people see: style sheets, inline `style` attributes in markup and templates, style properties set in scripts and components, and platform theme files.

Skip:

- the token source itself;
- dependencies and vendored code;
- build output and minified files;
- generated files the config lists;
- tests and their fixtures;
- docs and specs.

For a prototype's provisional values, read the winning variant's files on its branch, never switching to it. The variant's files are the ones the caller names. Else:

1. List the files the prototype's commits changed: `git diff --name-only '<base>'...'<branch>'`. `<base>` is the sha on the `Started from:` line of the prototype's work-in-progress commit (`git log '<branch>'`). With no such line, it is the current branch step 1 noted, when that is a branch other than `<branch>`. Else ask the owner, in shape's format, with a recommended answer from the facts (such as `git merge-base` of `<branch>` and the default branch): `❓ Which commit did '<branch>' start from?` Write no deck and call no shape until it is answered. With no one to answer, put the question under `For the owner:` and go to the report.
2. Drop the switcher bar's files and every file the prototype's header line marks as its own scaffolding: their styling is throwaway.
3. Keep the winning variant's files, where the file names or the header line tell the variants apart. From a host page the variants share, keep only the changed lines the winning variant uses. A direction prototype's page, `direction-prototype.<ext>`, is one of the winner's files, kept whole.
4. When nothing tells the variants apart, ask the owner, in shape's format, with a recommended answer from the facts: `❓ Which files on '<branch>' are the winning variant's?` Write no deck and call no shape until it is answered. With no one to answer, put the question under `For the owner:` and go to the report.

Read each with `git show '<branch>:<path>'`, the branch in single quotes, and write its places as `'<branch>':<path>:<line>`, as the file reads on that branch. Inventory only the winning variant's files, and, when the `- Winner:` line keeps parts of other variants, those parts' lines from their files. A kept part's token replaces the winner's token of the same name. Read the current branch's token source, when one exists, only to check drift (Drift, below); inventory none of the current branch's other files.

Find each place with `grep -n`, so its line number is the file's own.

**The provisional marker.** A prototype marks each value it invented with the word `provisional` in a comment on the same line, as prototype's `references/ui.md` says. In the winner's files, a value on a line that carries the marker is marked provisional: its Source is `provisional in '<branch>':<path>`. A value written out on a line with no marker is inventoried the same way, at its place, with Source `found:`; when a token source exists, Drift sorts it. A row whose values come both ways keeps each source, comma-separated.

## What counts

Count every kind below, even when the request names only some, such as "colour and spacing": the deck becomes the brief's spec, and a kind left out stays hard-coded with no question asked. Count each value by kind:

- **colour:** hex, `rgb()`, `rgba()`, `hsl()`, `hsla()` and other colour functions, and named colours. Not `transparent`, `currentColor`, `inherit`, `initial` or `unset`.
- **size:** font sizes, line heights, border widths and icon sizes. A media-query breakpoint counts only when the token source's format, existing or proposed, can be used in a media query condition (for example a preprocessor variable or a platform theme setting). CSS custom properties can't, so with them, leave breakpoints out of the inventory.
- **spacing:** margin, padding, gap, and offsets such as `top` or `inset`.
- **radius.**
- **shadow:** the whole value.
- **font:** family stacks and numeric weights.
- **motion:** durations, delays and easing.

## What never counts

- `0`, with or without a unit;
- `auto` and `none`;
- percentages and `fr` used for layout;
- a value already written as a token reference.

## Same value

Two places with the same value join one row. Read values this way before you compare them:

- Hex is lowercased, and `#abc` reads as `#aabbcc`.
- An opaque `rgb()` reads as its hex.
- Lengths are compared in px. `rem` and `em` are read at the root font size the code sets; with none, 16px.

## Near-duplicates

A near-duplicate group is a candidate the owner confirms. Two values of the same kind are near-duplicates when:

- colours of equal alpha differ by at most 8 (of 255) in each of red, green and blue;
- lengths differ by at most 1px, or by at most 10% of the larger;
- durations differ by at most 10%;
- font stacks have the same first family.

The group's canonical value is the most used. On a tie, it is the one a token already holds; else the first in `git ls-files` order, then line order. The group shares one row, with every place in it, and is one To confirm item, copied exactly with its slots filled in:

`- [ ] Use <canonical> for <the others> (<places>)? Recommended: <yes | no>, <why>.`

The recommended answer comes from the facts. Yes, when the values set the same property for the same purpose. No, when they sit side by side as distinct steps: steps of one scale, or a border beside a focus ring. The why names the property and purpose, or the steps, that decided it.

## Drift

Check drift when the start is `a system with gaps or drift`, and for a prototype's provisional values when a token source exists. Read every token's value in each theme the source defines. Then sort each found value:

- equal to a token's value in every theme the place applies in (a value inside a theme-only block, such as a dark-mode media query, applies in that theme alone): `### Hard-coded values that match a token`, with that token;
- equal to a token's value in some of the themes the place applies in: `### Hard-coded values that match a token`, its Token to use cell reading `<token> (<the themes it matches>) only`, and a To confirm item asking what the place should use in the other themes, with a recommended answer from the tokens the source holds;
- a near-duplicate of a token's value: `### Near-duplicates of a token`, with the nearest token and its value;
- matching no token, near or equal: the tier tables, as a proposed new token.

A token is used when a tracked file references it, outside the source and the files Where to look skips (docs and specs, earlier decks among them), or when another token in the source that is itself used references it. A token that isn't used goes under `### Tokens nobody uses`, with the line that defines it.

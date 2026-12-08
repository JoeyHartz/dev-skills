# Versioning

Read this at ship's step 2. It picks the level from the config's rules, edits every version file, and writes the `Version:` line for the description. The agent reads and edits the files itself: version files come in many formats, and no script covers them all.

## 1. Find the version files

Read the Versioning section of the branch's `.claude/project.md`: the scheme, `Release version lives in`, the release trigger, and the size or semver rules. Read the Features section for a feature map with a Version column.

- **No release version.** The field is missing, empty or `none`: change nothing. The line is `Version: none (the config names no release version).`
- **Not major.minor.patch.** Read the version in each file. When one isn't three whole numbers joined by dots, change nothing and go back to ship's step 2 with the version and the file; it stops with `STATUS: NEEDS_OWNER pull request #<n>: the version <version> in <file> isn't major.minor.patch`.

Done when you have each version file and the version it holds, or the `none` line.

## 2. Check whether the branch already changed it

Compare each version file with the merge base, so a newer base doesn't count as a change on this branch:

```
git diff --quiet "$(git merge-base origin/<base> HEAD)" HEAD -- <version files>
```

A non-zero exit means the branch changed a version file. Leave every file as it is. Still work out the level the rules give (step 3), and write both:

`Version: <level> (<old> → <new>), set on this branch before ship. The rules give <level>: <rule>.`

The first level is the step from the base's version to the branch's. When the two levels differ, the description shows it and review decides.

Then check whether the base released after the branch forked: compare each release version file, and the Version column of the Features table in `.claude/project.md`, on `origin/<base>` (`git show origin/<base>:<file>`) with the merge base's. When any holds a different version, change nothing and go back to ship's step 2; the branch can't bump from the base's version without bringing the base in. Ship stops with:

`STATUS: NEEDS_OWNER pull request #<n>: the base released <version> after this branch forked; bring the base into the branch, then ship again`

Use the base's release version. When only a feature moved, name the feature and its version.

Done when you know whether the branch already changed a version file, and the base's versions match the merge base's, or you went back to ship's step 2.

## 3. Pick the level

List the files that change against the merge base: `git diff --name-only "$(git merge-base origin/<base> HEAD)" HEAD`. Judge the level from what a person who uses the release gets.

- **Size scheme.** Use the config's size rules, major, minor and patch, and their triggers. A trigger the change matches sets that level, even when the change is small.
- **Semver scheme.** Use the config's semver rules.
- **No rules in the config.** Use the template's: major for substantial changes that touch every aspect of the release; minor for a new feature, a substantial change to a feature, the interface or the backend, or a security fix; patch for any small change. Under semver: major for a breaking change; minor for something added with nothing broken; patch for fixes only.
- **`none`.** When nothing that ships changed (only tests, CI, or the repo's own developer notes), the level is `none` and nothing is bumped. The line is `Version: none (nothing that ships changed: <what changed>).`

Quote the rule or trigger the change matched, in the config's words. When two match, the larger level wins; quote that one.

Done when you have one level and the config's words that gave it.

## 4. Feature versions

Skip this when the Features section has no Version column or says `none`.

1. Sort each changed file: into the feature whose source paths match it, or outside all features.
2. Give each touched feature the level of its own changed files, by step 3's rules.
3. The release version takes the largest level among the features and the files outside all features.

The description gets one more line per touched feature, under the release line:

`- <feature>: <level> (<old> → <new>): <rule>.`

Done when every touched feature has a level and the release level is the largest of them.

## 5. Bump

The arithmetic, from `X.Y.Z`:

- major: `X+1.0.0`
- minor: `X.Y+1.0`
- patch: `X.Y.Z+1`

1. Write the new release version into every file the config names. Change only the version, not the formatting around it.
2. Write each touched feature's new version where the config keeps it, such as the Version column of the Features table.
3. Read the files back: every release version file holds the same new version.
4. When the repo keeps a changelog, add a heading for the new version in the file's own format, above the last one, with the changes a person will notice. Follow the entries already there for date, wording and order.
5. Commit only these files: `chore: release <version>`.

The line for the description is:

`Version: <level> (<old> → <new>): <the rule or trigger it matched, in the config's words>.`

Done when `git show --stat HEAD` lists only the version files, the feature versions and the changelog, every release version file holds the new version, and you have the `Version:` line.

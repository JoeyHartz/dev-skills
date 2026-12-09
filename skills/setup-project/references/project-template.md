# Project config template

Copy this into the project as `.claude/project.md` and fill every section. dev-skills reads this file at run time; it is the only place a project's commands, paths and policies live. Delete a section only when the project truly has nothing for it, and write `none` rather than leaving a heading empty.

````markdown
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: <name>
- Kind: <site | app | library | service | other>
- Languages and frameworks: <for example PHP 8.2 with WordPress 6.x; Python 3.12>
- Who reads the docs: <for example "the owner, a non-developer, plus coding agents">
- Default branch: <main>
- Issue tracker: <GitHub Issues in owner/repo | local files in .scratch/ | other: describe>

## Checks

Cheapest first. Each row says what the check proves and which changes it is enough for.

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | <lint / type check command> | <syntax, style, types> | <copy, comments, config> | <seconds> |
| Unit | <fast test command> | <pure rules and logic> | <logic changes> | <seconds> |
| Feature | <end-to-end command for one feature, with {specs}> | <the feature works in a real browser or runtime> | <changes inside one feature> | <minutes> |
| Full | <full suite command> | <everything works together> | <shared code, test setup, releases> | <minutes> |

- Set up the test environment: <command, or none>
- Tear it down: <command, or none>
- Required checks on pull requests: <the CI check names that must pass; with none, ship never merges by itself>

## Domain and docs

- Glossary: <path, for example CONTEXT.md>
- Voice and tone: <path to the file that governs text people read, or none>
- Copy lives in: <where the strings people read are defined, and how each is keyed; or scattered>
- Voice check: <the command that checks copy against the voice file, or none>
- Design file: <path to the project's design file, or none>
- Accessibility target: <the standard and level the UI must meet, for example WCAG 2.2 AA, or none>
- Accessibility check: <the command that checks built UI against the target, or none>
- Decision records: <directory, for example docs/adr/>
- Review standards: <path to the judgment rules reviewers enforce, for example docs/review-standards.md, or none>
- Invariants: <path to the rules the code depends on, for example docs/invariants.md, or none>
- Locked decisions: <path to the decisions only the owner may reopen, for example docs/locked-decisions.md, or none>
- Shortcut log: <path for shortcuts no single code line carries, for example docs/shortcuts.md, or none; code shortcuts are the shortcut: markers>
- Debt baselines: <path to a file of shrink-only counts for known debt, read by the audit skill, for example docs/debt-baselines.tsv, or none>
- Tried already: <path to ideas tried and dropped, for example docs/tried-already.md, or none>
- Developer reference: <path, or none>
- Living docs: <none, or the lines below>
  - Writing guide: <path to the project's rules for entries, facts and code notes, or none>
  - Entries: <where entries live, and how an entry names its unit and hash>
  - Facts: <where facts live, or none>
  - Code notes: <path, or none>
  - Index units: <command>
  - Coverage report: <command that lists missing, orphan and stale entries>
  - Strict: <on | off, and the file that sets it>
  - Stamp a checked page: <command, with {page}>
  - Stamp a code note: <command, with {id}, or none>
  - Regenerate agent docs: <command, or none>
  - Docs check: <command that fails on any docs problem, or none>
  - Unit extractors: <language: extractor script>
  - Exclude from coverage: <vendored or generated paths, or none>
- Prose that no check covers, to sweep after a change: <paths>
- Generated files, never edited by hand: <path: command that regenerates it>

## Workflow

- Specs and briefs: <directory>
- Plans: <directory>
- Progress log: <path or pattern, for example docs/specs/<program>-progress.md>
- Plan review: <pr (the plan is reviewed in the pull request) | pause (wait for approval before building)>
- Merge: <auto (ship merges when every required check passes) | wait (a person merges)>
- Merge method: <merge | squash | rebase> (how ship merges; merge when left out)
- Changes that always wait for the owner: <none, or a list such as "deleting stored data", "changing permissions">
- Fix rounds before stopping on a failing check: <3>
- Model tiers: <for example "strongest for data models and security; mid-tier for mechanical edits">

## Versioning

- Scheme: <size | semver>
- Release version lives in: <file paths, or none>
- Release trigger: <for example "a change to VERSION on main">
- Size rules (scheme: size):
  - Major: substantial changes that significantly touch every aspect of the release.
  - Minor: substantial changes to a feature; new features; substantial changes to the user interface or backend; substantial security or bug fixes. Triggers: a new screen, new stored data, a new email or notification, a new route or endpoint, any security fix.
  - Patch: any small change to any part of a release, such as wording, styling, or a small behavior change inside an existing feature.
- Semver rules (scheme: semver): major for a breaking change; minor for something added with nothing broken; patch for fixes only.

## Features

Each feature lists its source paths, its end-to-end specs and its own version. A pull request runs the specs of the features it touches, plus the smoke specs. Changes to shared paths run the full suite.

| Feature | Source paths | Specs | Version |
| --- | --- | --- | --- |
| <name> | <globs> | <spec files> | <x.y.z> |

- Shared paths (run everything): <globs>
- Smoke specs (always run): <spec files>

## Stack notes

- <optional facts an agent cannot find by looking, for example "the end-to-end suite needs Docker">
````

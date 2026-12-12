# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: Corner Shop
- Kind: app
- Languages and frameworks: JavaScript with Node 22; plain HTML and CSS front end
- Default branch: main

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | `npm run lint` | style | copy, comments, config | seconds |
| Unit | `npm test` | cart, auth and export logic | every change | seconds |

- Required checks on pull requests: `checks`

## Domain and docs

- Glossary: CONTEXT.md
- Copy lives in: src/messages.js, keyed by constant name
- Accessibility target: WCAG 2.2 AA
- Decision records: docs/adr/
- Developer reference: README.md
- Living docs:
  - Entries: docs/site/pages/<source path>.md, one entry per function with a `hash:` line
  - Coverage report: `npm run docs:coverage`
  - Strict: on

## Workflow

- Specs and briefs: docs/briefs/
- Plans: docs/plans/
- Plan review: pr
- Merge: auto

## Versioning

- Scheme: size
- Release version lives in: package.json

# Example: a brand-new project

A first config for a repo that started empty: a small web app for booking studio rooms. Setup-project agreed the stack with the owner, scaffolded it, added a test runner, a linter and a CI workflow, then wrote this from what existed. Most fields are left out because nothing exists for them yet; re-running setup-project fills them as they appear.

````markdown
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: Studio Booking
- Kind: app
- Languages and frameworks: TypeScript with Node 22 and Express; plain HTML and CSS front end
- Who reads the docs: the owner, a designer new to code, plus coding agents
- Default branch: main
- Issue tracker: GitHub Issues in owner/studio-booking

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | `npm run lint` | style and types | copy, comments, config | seconds |
| Unit | `npm test` | logic and routes, with no browser | every change, for now | seconds |

- Required checks on pull requests: `checks` (the workflow in `.github/workflows/ci.yml`)

## Domain and docs

- Accessibility target: WCAG 2.2 AA
- Developer reference: README.md

## Workflow

- Plan review: pr
- Merge: auto
- Changes that always wait for the owner: deleting stored bookings
- Model tiers: strongest for data models and anything that deletes; mid-tier for the rest

## Versioning

- Scheme: size
- Release version lives in: package.json
- Release trigger: a change to the version on main
````

# Example: a WordPress theme and plugin with Playwright tests

A filled config for [careers-industry-wp](https://github.com/JoeyHartz/careers-industry-wp) as of 2026-12-08. Use it as a model for structure and level of detail. The feature map is a first draft: setup-project confirms it with the owner before writing.

````markdown
# Project config

## Project

- Name: Careers & Industry website
- Kind: site
- Languages and frameworks: PHP with WordPress (block theme `careers-industry/` and plugin `careers-industry-core/`), JavaScript, CSS; an Astro docs site in `docs/site/`
- Who reads the docs: the owner, a UX designer who is not a developer, plus coding agents
- Default branch: main
- Issue tracker: GitHub Issues in JoeyHartz/careers-industry-wp

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | `vendor/bin/phpcs` and `find careers-industry careers-industry-core -name '*.php' -print0 \| xargs -0 -n1 php -l` | WordPress coding standards, PHP syntax | comments, copy in PHP, formatting | seconds |
| Unit | `php dev/checks.php` | pure rules and source checks, without WordPress | logic inside pure functions | seconds |
| Feature | `npx playwright test --config tests/e2e/playwright.config.js {specs}` | a feature works in a real WordPress site | changes inside one feature | minutes |
| Full | `npm run e2e` | everything works together | shared code, test setup, releases | long |

- Set up the test environment: `npm run e2e:start` (needs Docker)
- Tear it down: `npm run e2e:stop`
- Required checks on pull requests: the `php`, `phpcs`, `site`, `audit` and `docs` jobs in `ci.yml`, and the `e2e` workflow

## Domain and docs

- Glossary: CONTEXT.md
- Voice and tone: docs/voice.md
- Copy lives in: scattered (the theme's templates and patterns and the plugin's PHP)
- Voice check: none
- Design file: none
- Accessibility target: none
- Accessibility check: none
- Decision records: docs/adr/ (amended in place with dated banners)
- Review standards: none
- Invariants: none
- Locked decisions: none
- Shortcut log: none
- Debt baselines: none
- Tried already: none
- Developer reference: docs/developing.md
- Living docs: yes, with the lines below
  - Writing guide: `docs/site/WRITING.md`
  - Entries: pages under docs/site/src/content/docs/codebase/, one per source file; each unit's entry is a <Function file name hash> tag; Learn walkthroughs under docs/site/src/content/docs/learn/ carry a hash too
  - Facts: `docs/site/src/data/facts/<source path>.json`
  - Code notes: `docs/site/src/data/code-notes.json`
  - Index units: `cd docs/site && npm run index`
  - Coverage report: `cd docs/site && npm run coverage`
  - Strict: on (`docs/site/coverage.config.json`)
  - Stamp a checked page: `cd docs/site && node scripts/stamp.mjs {page}`
  - Stamp a code note: `cd docs/site && npm run stamp-notes -- {id}`
  - Regenerate agent docs: `cd docs/site && npm run agents`
  - Docs check: `cd docs/site && npm run index && npm run coverage && npm run agents -- --check`
  - Unit extractors: PHP `docs/site/scripts/units/php-units.php`; JavaScript `js-units.mjs`; Python `py-units.py`; shell `sh-units.mjs`; YAML `yml-units.mjs`
  - Exclude from coverage: careers-industry/assets/js/qr.js (a bundled third-party QR code library; the project's own code calls it but does not maintain it)
- Prose that no check covers, to sweep after a change: `docs/site/src/content/docs/` overviews, tours, lessons and quizzes; `docs/site/src/data/glossary.json`; `docs/*.md`; the READMEs; CONTEXT.md
- Generated files, never edited by hand: `docs/agents/`: `cd docs/site && npm run agents`

## Workflow

- Specs and briefs: docs/superpowers/specs/
- Plans: docs/superpowers/plans/
- Progress log: docs/superpowers/specs/<program>-progress.md
- Plan review: pr
- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: none
- Fix rounds before stopping on a failing check: 3
- Model tiers: strongest for data models, security and copy the spec fixes word for word; mid-tier for mechanical edits

## Versioning

- Scheme: size
- Release version lives in: VERSION. The release workflow stamps it into the theme and plugin headers inside the release zip only, so the headers in the repo stay behind; leave them alone.
- Release trigger: a change to VERSION on main

## Features

Draft map, to confirm with the owner.

| Feature | Source paths | Specs | Version |
| --- | --- | --- | --- |
| Accounts | careers-industry-core/inc/accounts/** | 04-accounts, 05-permissions | 1.0.0 |
| Events | careers-industry-core/inc/events/**, events.php, ics.php, careers-industry/inc/event-page.php | 33-site-events, 34-event-sign-ups, 36-series-and-site-calendar, 46-event-plans | 1.0.0 |
| Portfolio reviews | careers-industry-core/inc/reviews/** | 22-portfolio-reviews, 35-review-events-on-events | 1.0.0 |
| Expo | careers-industry-core/inc/expo/**, careers-industry/inc/expo-pages.php | 24-expo-registrations through 31-expo-return | 1.0.0 |
| Relationships | careers-industry-core/inc/relationships/** | 32-partner-orgs, 41-relationships, 42-contacts, 43-relationships-page, 44-relationships-import, 45-staff-tasks | 1.0.0 |
| Pathways | careers-industry-core/inc/pathways.php, pathway-pages.php, careers-industry/inc/pathway-page.php | 37-pathways, 38-career-interests, 39-pathway-pages | 1.0.0 |
| Jobs | careers-industry-core/inc/jobs.php | 40-job-pay | 1.0.0 |
| Advising | careers-industry-core/inc/advising.php | 23-meetings | 1.0.0 |
| Site building | careers-industry/inc/{blocks,block-styles,sections,section-patterns,parts,pages,menus,convert*}.php | 12-blocks, 13-features-in-blocks, 14-site-parts, 15-convert, 18-layout, 19-features, 20-patterns, 21-motion | 1.0.0 |
| Editing and admin | careers-industry-core/inc/{admin*,inquiries-admin}.php | 06-admin, 09-editing, 11-admin-workflow | 1.0.0 |

- Shared paths (run everything): careers-industry-core/inc/{helpers,security,privacy,emails,site-data,collections,seed}.php, careers-industry/inc/{setup,shared-text,site-text}.*, careers-industry/assets/**, tests/e2e/* (setup, helpers, fixtures)
- Smoke specs (always run): 01-public, 03-forms, 07-accessibility, 08-security, 10-emails, 16-privacy

## Stack notes

- The end-to-end suite needs Docker. When Docker is unavailable, say the suite did not run; never report it as passing.
- `dev/checks.php` runs without WordPress: put new rules in pure functions so it can test them.
- Each code change updates the docs in the same pull request; see AGENTS.md, "Every code change updates the docs".
````

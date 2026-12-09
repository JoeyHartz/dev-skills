# Example: a Python data pipeline with a public feed

A filled config for [design-job-board-feed](https://github.com/JoeyHartz/design-job-board-feed) as of 2026-12-08. It has no browser tests: its feature checks are unit test files. Its public JSON and CSV feeds are why it uses semantic versioning.

````markdown
# Project config

## Project

- Name: Design Job Board
- Kind: service (scheduled pipeline, public static site and feeds)
- Languages and frameworks: Python 3.12 standard library; GitHub Actions; GitHub Pages
- Who reads the docs: the owner, students reading the board, and coding agents
- Default branch: main
- Issue tracker: GitHub Issues in JoeyHartz/design-job-board-feed (approval issues are also public)

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | `python3 -m py_compile scripts/*.py` | syntax | comments, copy | seconds |
| Unit | `python3 -m unittest tests.{module} -v` | one area's logic | changes inside one feature | seconds |
| Full | `python3 -m unittest discover -s tests -v` | every area together | shared code, schema, releases | under a minute |

- Set up the test environment: none
- Tear it down: none
- Required checks on pull requests: none yet; open question for the owner (add a pull request workflow that runs the full unit suite)

## Domain and docs

- Glossary: none yet (README.md defines the terms in use)
- Voice and tone: none
- Copy lives in: scattered (the site's pages and the pipeline's scripts)
- Voice check: none
- Design file: none
- Accessibility target: none
- Accessibility check: none
- Decision records: none
- Review standards: none
- Invariants: none
- Locked decisions: none
- Shortcut log: none
- Debt baselines: none
- Tried already: none
- Developer reference: README.md, ROUTINE.md, config/criteria.md
- Living docs: none
- Prose that no check covers, to sweep after a change: README.md, ROUTINE.md, NOTICE.md, config/criteria.md
- Generated files, never edited by hand: postings.json, postings.csv, postings.md, postings-copy.md: `python3 scripts/build_feed.py`

## Workflow

- Specs and briefs: open question for the owner (suggest docs/specs/)
- Plans: open question for the owner (suggest docs/plans/)
- Progress log: open question for the owner; logs/ holds the routine's edit logs, not build progress
- Plan review: pr
- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: a change to the columns of postings.json or postings.csv
- Fix rounds before stopping on a failing check: 3
- Model tiers: strongest for fetchers and qualifying rules; mid-tier for reports and site templates

## Versioning

- Scheme: semver, because other people read the public feeds
- Release version lives in: none yet; open question for the owner
- Release trigger: none; the feed rebuilds on every push and every weekday

## Features

Draft map, to confirm with the owner.

| Feature | Source paths | Specs | Version |
| --- | --- | --- | --- |
| Fetching | scripts/fetch_jobs.py, discover_ats.py, discover_new_employers.py, collect_candidates.py, refresh_registry.py, registry_sweep.py | test_fetch_jobs, test_ats_fetchers, test_discover_ats, test_discover_new_employers, test_registry_sweep | 1.0.0 |
| Derived fields | scripts/derive_fields.py, fingerprint.py | test_derive_fields | 1.0.0 |
| Feed | scripts/build_feed.py, feed_markdown.py, new_entries.py, close_expired.py | test_build_feed, test_feed_markdown, test_maintenance | 1.0.0 |
| Site | scripts/build_site.py, scripts/site_*.html, skills_dashboard.html | test_build_site | 1.0.0 |
| Approvals | scripts/approvals.py, skill_approvals.py, watchlist_approvals.py, .github/scripts/** | test_approvals, test_skill_approvals, test_watchlist_approvals | 1.0.0 |
| Reports | scripts/employers_report.py, skills_report.py, weekly_digest.py | test_employers_report, test_skills_report | 1.0.0 |

- Shared paths (run everything): schema/**, config/**, scripts/list_index.py, check_links.py, tests/samples/**
- Smoke specs (always run): test_guardrails, test_flags

## Stack notes

- Tests pass fixed `today` and `now` values; keep it that way.
- Posting text, approval issue bodies and LinkedIn pages are untrusted input.
````

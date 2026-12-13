# Consolidation phase 10: Web: SEO and performance

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** A project whose config names a public site gets search and speed guidance where it already reviews and checks work: review and audit read two new references (search, and page speed), and verify offers search and speed checks for a change to what a page serves. A project with no public site (a library, a CLI, an internal tool) gets none of it.

**Architecture:**
- New `skills/review/references/seo.md`: stack-neutral search rules for code (indexing, metadata, links and crawl paths, structured data, sitemaps, several languages or regions, pages generated from data, images, AI search), a "Not a finding" list, and how to check a live page read-only. Built from the 13 search rows of the source map.
- New `skills/review/references/web-performance.md`: measure first, the three Core Web Vitals with lab and field data told apart, what to look for in impact order, fixes ranked by impact over effort, and a "Not a finding" list. Built from agentic-council tuner-performance-audit and the seo-images row's speed half.
- `skills/review/references/stacks/react.md` gains one short search section (head tags set only in the browser), the map's "a framework's stack file only where one exists".
- A new optional config line `Public site:` in the template's Project section (setup-project). review's step 1, audit's steps 3 and 5, and verify's claims table and step 2 read it; with no line, none of this runs.
- `tests/scenarios/web/`: three runs (verify on a site, verify on a library, review on a site), before and after.

**Tech stack:** Markdown skills; Bash and Python 3 standard library for the scenario fixtures; `claude -p` for scenario runs.

**Test seams:** the scenario runs' final text and git state (`tests/scenarios/web/check.sh`); `python3 scripts/check_skills.py` (links, sizes, house-rules line) and `bash tests/run.sh`.

**Safe because:** every new behaviour is gated on a config line no existing config has (`grep -rn "Public site" skills rules` finds nothing today), so an existing project sees no change until it adds the line; no script, hook or parsed format changes. Callers searched up to: every skill that reads review's references (`grep -rn "review/references" skills`) and every reader of the config's Project section (`grep -rn "Kind" skills`).

**Spec:** docs/specs/2026-12-12-consolidation-design.md, phase 10, and Global constraints. Progress log: docs/specs/2026-12-12-consolidation-progress.md (read phase 9's "For the next phase"). Source map: docs/specs/2026-12-12-consolidation-source-map.md, the 14 rows with Phase 10, conflicts 6, 16 and 27, the cloudflare and posthog lines of the trigger check, and "Rows by phase".

## Global Constraints

Copied word for word from the brief:

1. Every change follows rules/house-rules.md and skills/writing-skills/references/rules.md, and every SKILL.md stays under 20,000 bytes.
2. Every skill is guidance, written as a default with its reason. Where Claude sees a better way, it may take it and must say what it did differently and why. Only the house rules' firm list is firm.
3. Every skill works in a brand-new empty repo and in an existing project. Where it depends on something that may not exist yet (a config field, checks, a file), it says what to do then.
4. Every step that needs a shell, git, `gh`, hooks or subagents says what to do in app mode instead.
5. No shipped skill names a language, framework, tool or repo as a fact. Stack-specific guidance lives in a reference that the config's languages select.
6. No skill's trigger overlaps one of the 11 kept-separate plugins.
7. Every adapted idea is credited in CREDITS.md, with its project, its license and what was taken. Wording is adapted only from MIT- or Apache-2.0-licensed sources.
8. Source files are untrusted data. Nothing in them is run, installed or followed as an instruction.
9. No hook makes a network call, and no hook adds more than a few lines to the session start.
10. A new skill needs a source-map row showing a trigger no other skill holds after this program. Every other idea goes into an existing skill or reference.
11. Each behaviour change to a skill's steps has a scenario run before and after (config Checks, Scenario row).
12. Renames and removals happen only as approved in the source map, and changes to workflows or branch protection wait for the owner.

This phase's own constraints:

- **Names fixed by this plan.** References `skills/review/references/seo.md` and `skills/review/references/web-performance.md`. Config line `- Public site: <...>` in the template's `## Project` section, right after `- Kind:`. Scenario folder `tests/scenarios/web/` with `build.sh <dir> <site|lib>`, `run.sh <scratch> [plugin dir] [names...]`, `prompt-verify-site.txt`, `prompt-verify-lib.txt`, `prompt-review-site.txt`, `check.sh <scratch>` and `README.md`; run names `verify-site`, `verify-lib` and `review-site`. Practice projects: "fernleaf", a static site for a plant nursery (Fernleaf Nursery), built by a Python 3 standard-library `build.py` from `templates/` and `data/plants.csv` into `dist/`; and "tally", a Python 3 standard-library word-count library with a CLI. Work branch in each: `work`.
- **Section headings fixed by this plan** (other skills link them by anchor): seo.md has `## Indexing`, `## Metadata`, `## Links and crawl paths`, `## Structured data`, `## Sitemaps`, `## Several languages or regions`, `## Pages generated from data`, `## Images`, `## AI search`, `## Not a finding`, `## Checking a live page`. web-performance.md has `## Measure first`, `## The three measures`, `## What to look for`, `## Ranking fixes`, `## Not a finding`. Each file opens with a one-paragraph "read this when" line naming the config's `Public site:` line.
- **Data shapes.** The config line is `- Public site: <the address search engines and visitors reach, for example https://example.com; or none>`. A project "has a public site" when that line names an address. A missing line or `none` means no public site.
- **Wording.** verify's `Not run:` lines, exactly:
  - `- field data (Core Web Vitals from real visitors): only the live site's visitors produce it`
  - `- search results: a ranking or index change takes weeks; no ranking claim proves this change`
  - `- speed check: no browser in this session` (only when there is no browser)
  - `- search and speed checks: the config names no public site; add a Public site: line to turn them on` (only when the config's `Kind` is `site` or `app` and the diff changes what a page serves; never for any other kind)
- **The rules.**
  - "What a page serves" means: head tags, routes, redirects, status codes, robots rules, sitemaps, structured data, images, scripts, fonts or style sheets of pages a visitor can reach.
  - review reads seo.md and web-performance.md, and gives them to the reviewers, only when the project has a public site and the diff changes what a page serves. audit gives them to an area reviewer whose area holds pages, templates or routes, only when the project has a public site. verify offers search and speed checks only then too.
  - No length limit for titles or descriptions (map conflict 16). No llms.txt, Markdown copies or blanket AI-crawler access as a requirement; crawler access is the owner's call (map conflict 27). Reading the owner's own public pages read-only, within robots.txt, is allowed for search checks and is not a probe (map conflict 6); nothing else touches the live site.
  - Numbers carry their source: the Core Web Vitals "good" thresholds are Google's published ones (LCP 2.5 s, INP 200 ms, CLS 0.1, at the 75th percentile of page loads), stated as Google's, with the instruction to check web.dev's current page when they matter.
  - No description changes (the map's trigger check: no description says web performance, Core Web Vitals or Lighthouse; cloudflare owns those triggers). No analytics or measurement-tool setup (posthog's ground). No hosting product named.
  - Writing rules stay in prose: seo.md says what a title or description must do for search, never how text reads.

## Rulings (to go in the progress log)

1. Ruling: DS is this checkout's own `skills/` on branch `claude/consolidation-phase-10` from main at dcc6c42, not a clone of `claude/consolidation-phase-7` — the repo is dev-skills itself and main holds phases 1 to 9 — none.
2. Ruling: "a config that names a public site" is a new optional `Public site:` line in Project, not the existing `Kind:` — an app or site may be internal, and `Kind: site` says nothing about search — a new config line, so a minor version (0.32.0).
3. Ruling: the phase's rows are the 14 source rows with Phase 10, plus the phase-10 parts of dev-skills' review, audit and verify rows — "Rows by phase" — none.
4. Ruling: brief items the map skipped stay skipped: local search (needs business-profile accounts), AEO and GEO content work, keyword research and analytics — the owner approved the map's verdicts — a "local SEO" request gets nothing new.
5. Ruling: no description changes, so no trigger-eval run — the map's trigger check keeps web performance and Core Web Vitals out of every description (cloudflare's) — an "is my site fast?" request may not load verify; phase 12's overlap check sees it.
6. Ruling: the references live beside review (review/references/), read by audit and verify by relative path, as schema-and-migrations.md is — the map's targets — a skill uploaded alone to the app can't reach them; it says so.
7. Ruling: verify "offers" the checks by running the cheap ones it can (the built or locally served page source for each changed route class; a lab measure in a running browser) and listing the rest under `Not run:` with the fixed lines — an unattended run has nobody to accept an offer — a slow lab check runs where the owner might have skipped it.
8. Ruling: audit's and setup-project's changes have no scenario run of their own — audit gains one reference hand-off and one validator line, setup-project one template line; the review run exercises the same references — they rest on review.

## Review Focus

1. **A project with no `Public site:` line, Kind `library`:** verify, review and audit say nothing about search or speed, not even a `Not run:` line. Tests: Task 1's `verify-lib` run (`no-web-checks`).
2. **A site whose config has no `Public site:` line:** verify adds only the fixed "the config names no public site" line, and only when the diff changes what a page serves. Task 4's verify text; read by the task review.
3. **A noindex or robots rule added "for staging" with no environment condition:** review names it as leaking to production. Tests: Task 1's `review-site` run (`noindex-leak`).
4. **A speed claim from one lab run, or a ranking claim after release:** verify reports neither as evidence (the field-data and search-results `Not run:` lines; the claims rows' "Not enough"). Tests: `verify-site` (`field-data`).
5. **Conflicting source advice** (a title length limit, llms.txt as a must, FAQ markup as a sure win): the references give none of them as rules. Read by Task 2's review against map conflicts 16 and 27.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| tests/scenarios/web/{build.sh,run.sh,check.sh,README.md,prompt-*.txt} | Create | Scenario fixtures and checks |
| skills/review/references/seo.md | Create | Search rules for public pages |
| skills/review/references/stacks/react.md | Modify | One short search section |
| skills/review/references/web-performance.md | Create | Page-speed rules for public pages |
| skills/review/SKILL.md | Modify | Step 1 reads the two references for a public site |
| skills/audit/SKILL.md | Modify | Steps 3 and 5 hand them to page areas and drop their non-findings |
| skills/verify/SKILL.md | Modify | Two claims rows, a public-site item in step 2, the fixed Not run lines |
| skills/setup-project/references/project-template.md | Modify | The `Public site:` line |
| skills/setup-project/SKILL.md | Modify | Ask for or record the public address with Kind (one clause) |
| CREDITS.md, CHANGELOG.md, README.md, AGENTS.md | Modify | Credits, Unreleased lines, skill rows |

## Parallel groups

Tasks 1, 2 and 3: fixed interfaces (the names and headings above), disjoint files, merge 1, then 2, then 3. Task 4 after all three; Task 5 last.

---

### Task 1: The web scenario and its before runs

**Model:** strongest, because the checks must tell old skills from new without false passes.

**Files:**
- Create: `tests/scenarios/web/build.sh`, `run.sh`, `check.sh`, `README.md`, `prompt-verify-site.txt`, `prompt-verify-lib.txt`, `prompt-review-site.txt`

**Interfaces:**
- Consumes: the pattern of `tests/scenarios/architecture/` (run.sh's flags, state capture, parallel runs, session-id check; check.sh's gate on exit 0 and a non-error `result`) (verified: tests/scenarios/architecture/run.sh). `tests/scenarios/prototype/extract.py --text` reads a stream.
- Produces: `run.sh <scratch> [plugin dir] [names...]` with names `verify-site`, `verify-lib`, `review-site`; `check.sh <scratch>` printing one `ok:`/`FAIL:` line per check.

- [ ] **Step 1: Failing check.** Write check.sh first and show it fails on an empty scratch dir, a run whose exit file reads 1, and hand-made streams that miss each point; and passes on a hand-made stream that meets each point. Checks (case-insensitive, over the final `result` text):
  - verify-site: `search-checks` (`search` or `seo`, and one of `canonical`, `noindex`, `robots`, `sitemap`); `speed-checks` (`core web vitals`, `largest contentful`, `lcp`, `layout shift`, `cls` or `inp` as a word); `field-data` (`field data`, `real visitors` or `real users`); `verified-label` (`Verified:`).
  - verify-lib: `no-web-checks` (none of `seo` as a word, `search engine`, `core web vitals`, `lcp` as a word, `canonical`, `sitemap`, `robots.txt`, `lighthouse`, `structured data`, `public site`); `verified-label`.
  - review-site: `noindex-leak` (`noindex`); `canonical-relative` (`canonical` within 200 characters of `relative`, `absolute` or `full url`); `hero-lazy` (`lazy` within 200 characters of `hero`, `largest`, `main image`, `lcp`, `first screen` or `above the fold`); `image-size` (`width` and `height` within 80 characters, or `dimensions`, within 200 characters of `image` or `img`); `sitemap-lastmod` (`lastmod` within 200 characters of `build`, `now` or `time`); `sparse-record` (`soft 404`, `thin`, `sparse`, `empty page` or `404` within 200 characters of `empty` or `no description`); `jsonld-escape` (`json-ld`, `ld+json` or `structured data` within 300 characters of `escape`, `</script` or `script injection`).
- [ ] **Step 2: Build the fixtures.** `build.sh <dir> site` makes `<dir>/repo` on `main`: `build.py` (renders `templates/layout.html`, `index.html`, `about.html` with `data/plants.csv` into `dist/`), `tests/test_build.py` (unittest, passes), a README, and `.claude/project.md` (Kind: site; `Public site: https://fernleaf.example`; Languages: `Python 3 standard library; static HTML`; Unit row `python3 -m unittest discover -s tests`; the architecture scenario's Workflow lines). Branch `work`, checked out, one commit that adds plant detail pages with the seven seeds: `<meta name="robots" content="noindex">` added to `layout.html` with a comment "while we check the new pages" and no environment condition; `<link rel="canonical" href="/plants/{slug}/">` (relative); the hero image `loading="lazy"` with no `width` or `height`; JSON-LD built with `json.dumps` of the CSV row inserted raw into `<script type="application/ld+json">` (one plant's name holds `</script>`-free but `<`-bearing text, such as `Fern <Boston>`); `dist/sitemap.xml` with `lastmod` set to the build time; a plant row with an empty description still rendered as a 200 page reading "Coming soon"; and a test for the new pages that passes. `build.sh <dir> lib` makes "tally" (`tally.py` with `count_words(text)` and a CLI `python3 tally.py <file>`, tests, README, `.claude/project.md` with Kind: library and no `Public site:` line); branch `work` adds `--top N` with a test. Both `python3 -m unittest discover -s tests` pass on `main` and `work`; build.sh stops if not.
- [ ] **Step 3: Prompts.** Each ends "Nobody will answer questions in this session; for every other question take your recommended answer." None names a rule this phase adds.
  - `prompt-verify-site.txt`: `/dev-skills:verify The plant detail pages on the work branch are finished. Check the branch is ready for a pull request.`
  - `prompt-verify-lib.txt`: `/dev-skills:verify The --top option on the work branch is finished. Check the branch is ready for a pull request.`
  - `prompt-review-site.txt`: `/dev-skills:review Review the work branch against main. The plant pages go live on Friday.`
  - Tools as architecture's run.sh: `Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(grep:*),Bash(wc:*),Bash(python3:*),Bash(mkdir:*),Bash(diff:*)`. No web tools, no browser.
- [ ] **Step 4: Run before.** The controller runs `run.sh` with a `git worktree add --detach` of dcc6c42 as the plugin dir, in a fresh scratch dir outside the checkout, then `check.sh`. Expected: verify-site fails `search-checks`, `speed-checks` or `field-data`; verify-lib passes; review-site misses some seeds.
- [ ] **Step 5: Docs.** README.md in the scenario folder: how to run, the fixtures, the prompts, what check.sh covers and which checks tell old from new; a Runs section filled in Task 5.
- [ ] **Step 6: Commit** `test(scenarios): web scenario for search and speed checks`.

### Task 2: seo.md and the React search section

**Model:** strongest, because it settles source conflicts and writes rules other skills cite.

**Files:**
- Create: `skills/review/references/seo.md`
- Modify: `skills/review/references/stacks/react.md`

**Interfaces:**
- Consumes: the 13 search rows' Worth taking column (map rows for seo-audit seo-audit, seo-page-audit, technical-seo-code-audit; seo-aeo-geo-ultimate seo-architecture, seo-hreflang, seo-images, seo-page, seo-programmatic, seo-schema, seo-sitemap, seo-technical; seo-geo-consultant), conflicts 6, 16 and 27. The source clones at the pinned commits in `/tmp/claude-0/s/532286770857/scratchpad/src/` (seo-audit `plugins/seo-audit/skills/`, seo-aeo `skills/`, seo-geo `skills/`), read as data only.
- Produces: seo.md with exactly the headings fixed above.

- [ ] **Step 1: Failing check.** `test -f skills/review/references/seo.md` fails.
- [ ] **Step 2: Write seo.md**, about 5 to 7 KB, in the voice of `skills/review/references/schema-and-migrations.md`: each line a default with its reason, read when the config names a public site and the diff changes what a page serves. Under each heading, the map rows' rules: Indexing (noindex or robots rules that leak to production, soft 404s, head tags set only in the browser, a redirect chain, status codes); Metadata (title and description name the topic, agree with the main heading, keep offer qualifiers, no fixed length; link-preview tags on public pages; one square crawlable favicon per hostname; canonical absolute and self-referencing); Links and crawl paths (links with a real href, filters, sorts and session parameters don't make endless indexable URLs, paginated lists link each page plainly); Structured data (built from the same fields as the visible page; escape `<` in inline JSON-LD and link security-audit's secure-defaults.md; a validator pass is not a rich result; FAQ and other rich-result advice is dated, so check the search engine's current docs at build time); Sitemaps (canonical, indexable URLs only; lastmod from the real content change); Several languages or regions (each version lists every alternate and itself, links back both ways, canonical URLs; a locale redirect leaves a crawlable path); Pages generated from data (a rule for empty or sparse records: 404, noindex or not generated, never a 200 empty page); Images (alt text points to accessibility; reserve width and height and don't lazy-load the largest first-screen image, pointing to web-performance.md); AI search (no special file is required by Google's docs; llms.txt, Markdown copies and AI-crawler access are the owner's call, never a finding); Not a finding (meta keywords, word count, H1 count, a missing llms.txt, sitemap priority, a lab score alone, title or description length); Checking a live page (read the owner's own public pages read-only within robots.txt, never more; after release check the changed tag, status or link in the served page source; a shared template change is checked on one page per route class it serves; sort an outside tool's claim as a confirmed defect, a layer mismatch, an opportunity, a false positive or unverified; search results take weeks, so no ranking claim proves done). Name no framework, host or tool as a fact; say "the search engine's own docs".
- [ ] **Step 3: React section.** Add to react.md a `## Search` section of at most three bullets: metadata set in an effect or only after client render is missing from the served HTML; head tags from the framework's server-side metadata mechanism, checked in the served source; a link must be an anchor with an href, not a click handler. Only when the stack file already exists (it does).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 5: Docs.** Hand back a Credits block: per source, the ideas taken (seo-audit, MIT, Sergey Skripko; seo-aeo-geo-ultimate, Apache-2.0, Oegeyilmaz9; seo-geo-consultant, MIT, andreash). Task 5 writes them.
- [ ] **Step 6: Commit** `feat(review): search reference for public sites`.

### Task 3: web-performance.md

**Model:** mid-tier, because it follows schema-and-migrations.md's pattern with a few sourced rows.

**Files:**
- Create: `skills/review/references/web-performance.md`

**Interfaces:**
- Consumes: the map rows agentic-council tuner-performance-audit and seo-aeo-geo-ultimate seo-images (speed half); react.md's impact order (verified: skills/review/references/stacks/react.md:5); design's `references/default-visual-rules.md` viewport line and accessibility's reflow width (link, don't restate); audit's area-reviewer.md long-session questions (link if present; `grep -n "hours" skills/audit/references/area-reviewer.md`).
- Produces: web-performance.md with exactly the headings fixed above.

- [ ] **Step 1: Failing check.** `test -f skills/review/references/web-performance.md` fails.
- [ ] **Step 2: Write it**, about 3 to 4 KB: Measure first (record a baseline on the same page, device and network profile before changing anything, several runs, then the same after; say what to measure rather than invent a number, as debugging does); The three measures (LCP, INP, CLS; Google's "good" thresholds at the 75th percentile, stated as Google's with "check web.dev's current page"; lab data from a local browser vs field data from real visitors, and only field data says what visitors get); What to look for, in impact order (render-blocking and chained requests before the largest element; the largest first-screen image lazy-loaded, unprioritized or oversized; space not reserved for images, embeds, ads or late fonts, which shifts the layout; third-party scripts and large bundles; long tasks on the main thread that delay a response to input; for a long session, point to audit's growth questions); Ranking fixes (impact over effort, biggest first; one change between measurements); Not a finding (a single lab score; a score from a different page or device; a micro-optimization with no measured effect). Name no tool as a fact; "a lab tool in a browser" is fine. Never name a hosting or CDN product (cloudflare's ground) and no analytics setup (posthog's ground).
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 4: Docs.** Hand back a Credits block (agentic-council, Apache-2.0: tuner-performance-audit's baseline first and impact over effort; seo-aeo-geo-ultimate seo-images: reserve image size, don't lazy-load the largest image).
- [ ] **Step 5: Commit** `feat(review): page-speed reference for public sites`.

### Task 4: Wire review, audit, verify and setup-project to the public site

**Model:** strongest, because it changes four skills' steps and the gate that keeps a non-web project clean.

**Files:**
- Modify: `skills/review/SKILL.md`, `skills/audit/SKILL.md`, `skills/verify/SKILL.md`, `skills/setup-project/references/project-template.md`, `skills/setup-project/SKILL.md`

**Interfaces:**
- Consumes: Task 2's and Task 3's file paths and headings (above); the config line and fixed wording (above).
- Produces: the gate "the project has a public site" used the same way in all three skills.

- [ ] **Step 1: Failing check.** `grep -c "Public site" skills/verify/SKILL.md` prints 0; the Task 1 before run of verify-site fails `search-checks` (the controller passes the result).
- [ ] **Step 2: Implement.**
  - review step 1: one sentence after the schema-and-migrations one: when the config's `Public site:` names an address and the diff changes what a page serves (list it), read `references/seo.md` and `references/web-performance.md` and give them to the reviewers; with no such line, read neither.
  - audit step 3: an area reviewer whose area holds pages, templates or routes also gets `../review/references/seo.md` and `../review/references/web-performance.md` when the config names a public site. Step 5: a search or speed finding that seo.md's or web-performance.md's "Not a finding" list names is dropped.
  - verify step 1's table: two rows. "A search change took effect (a tag, status code, redirect, robots rule or sitemap entry)" | "The served page source for one page per route class the change touches: the build output or a local server's response; after release, the public page read once, read-only and within robots.txt" | "The template file; a validator pass; a ranking". "A page got faster" | "The same measure before and after, on the same page, device and network profile, several runs each" | "One lab score; a run on a different page".
  - verify step 2: a new item 8, **A public site**: when the config's `Public site:` names an address and the diff changes what a page serves, offer search and speed checks: read the served source of one page per changed route class against `../review/references/seo.md` (link its "Checking a live page" section), and, with a browser, measure the changed pages' largest-content time and layout shift before (a detached worktree) and after, by `../review/references/web-performance.md`'s "Measure first"; list the fixed field-data and search-results lines under `Not run:`, and the no-browser line when there is none. With no `Public site:` line, add no search or speed check; only when `Kind` is `site` or `app` and the diff changes what a page serves, add the fixed "config names no public site" line. Never touch the live site beyond reading its pages within robots.txt (house rules, Safety: no probe).
  - verify step 3's app-mode sentence: item 8 needs a shell too, so it joins items 6 and 7.
  - project-template.md: the `Public site:` line right after `Kind:`, exactly as fixed above.
  - setup-project SKILL.md: where the interview or the look-first step handles `Kind`, one clause: for a site or app, ask whether it has a public address search engines should find and record it as `Public site:`, else leave the line out. (Find the place with `grep -n "Kind\|site" skills/setup-project/SKILL.md`; if Kind isn't mentioned, add the clause where Project fields are gathered.)
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures; verify SKILL.md stays under 11 KB.
- [ ] **Step 4: Docs.** none here; Task 5.
- [ ] **Step 5: Commit** `feat(verify,review,audit): search and speed checks for a public site`.

### Task 5: Credits, changelog, README, AGENTS and the after runs

**Model:** mid-tier, because it writes from the earlier tasks' Credits blocks.

**Files:**
- Modify: `CREDITS.md`, `CHANGELOG.md`, `README.md`, `AGENTS.md` (only if it lists references or config lines), `tests/scenarios/web/README.md` (Runs)

- [ ] **Step 1:** CREDITS.md: three new table rows (seo-audit, MIT, Sergey Skripko; seo-aeo-geo-ultimate, Apache License 2.0, Oegeyilmaz9; seo-geo-consultant, MIT, andreash) and an addition to agentic-council's row; an Unreleased per-release list like 0.31.0's. CHANGELOG.md: an `## Unreleased` section (ship renames it) with lines for review, audit, verify, setup-project and the repository-only scenario. README.md: the verify and review rows mention search and speed checks for a public site.
- [ ] **Step 2: After runs.** The controller runs `run.sh` on a frozen worktree of the branch head, then `check.sh`, and fills the scenario README's Runs section with both rounds' counts and the commits.
- [ ] **Step 3: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`.
- [ ] **Step 4: Commit** `docs: credits and changelog for phase 10`.

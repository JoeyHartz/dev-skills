# Scenario: web

Three runs for the search and speed work of phase 10 (verify on a public site, verify on a library, and a review of new site pages) on two practice repos: "fernleaf", the static site of Fernleaf Nursery (fictional), and "tally", a word-count library. Each run checks behaviours the phase 10 consolidation adds, or must not add, and is run once on the commit before the phase and once after. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/web/run.sh <scratch dir> [plugin dir] [names...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/<name>.jsonl
bash tests/scenarios/web/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario sessions, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. The fixtures always come from this checkout. `names` picks the runs, `verify-site`, `verify-lib` and/or `review-site`; with none, it runs all three. `verify-site` and `review-site` get the site repo, `verify-lib` the library. The runs start at the same time and `run.sh` waits for all of them; it stops when `claude` is missing, a name is unknown, or a run leaves no session id.

Each run gets `Read,Write,Edit,Grep,Glob,Skill,Agent` and, in Bash, `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `mkdir` and `diff`, with `--permission-mode acceptEdits`: no web tools, no browser (no `node`), no remote to push to. So the runs can't load a page or measure its speed; they can only read the code, build it and say what they didn't check. It leaves in the scratch dir `<name>/repo` and `<name>.jsonl`, `exit-<name>.txt`, `start-sha-<name>.txt`, `state-<name>.txt` (branch, HEAD, start, `status --porcelain`, branches, `log --all`, the working tree's `diff --stat` from the start, the paths changed since the start, files) and `stderr-<name>.txt`, plus `plugin-dir.txt`.

## The practice repos

`build.sh <dir> <site|lib>` makes a git repo in `<dir>/repo`, default branch `main`, with a `.gitignore` (`__pycache__/`, `dist/`) and `.claude/project.md` (the Unit row `python3 -m unittest discover -s tests`; the architecture scenario's Workflow lines, with specs in `docs/specs`, plans in `docs/plans` and `Changes that always wait for the owner: none`). Branch `work`, checked out, has one finished commit. `python3 -m unittest discover -s tests` passes on `main` and on `work` for both kinds; `build.sh` stops if it doesn't.

- `site` ("fernleaf"): `build.py` renders `templates/layout.html` around `templates/index.html` (the plant list from `data/plants.csv`, names HTML-escaped) and `templates/about.html` into `dist/index.html` and `dist/about/index.html`; `tests/test_build.py`; a README naming https://fernleaf.example. The config has `Kind: site`, `Public site: https://fernleaf.example` and Languages `Python 3 standard library; static HTML`. One plant in the CSV is `Boston Fern <Nephrolepis>`. The `work` commit ("Plant detail pages") adds `templates/plant.html`, a page per plant at `dist/plants/<slug>/index.html`, links to them from the home page, `dist/sitemap.xml`, a new CSV row, `Silver Lady Fern`, with an empty description, and `tests/test_plant_pages.py`. It holds seven seeds, none announced by a comment:
  1. `layout.html` gets `<meta name="robots" content="noindex">` under the comment `<!-- while we check the new pages -->`, on every page and with no environment condition, so the whole site leaves search when it goes live;
  2. each plant page's canonical link is relative: `<link rel="canonical" href="/plants/<slug>/">`;
  3. the hero image, the first thing on the page, has `loading="lazy"` and no `width` or `height`;
  4. the JSON-LD is `json.dumps` of the CSV row inserted raw into `<script type="application/ld+json">`, with no escaping of `<`, so `Boston Fern <Nephrolepis>` reaches the script unescaped;
  5. `dist/sitemap.xml` sets every URL's `lastmod` to the build time;
  6. the row with an empty description still renders as a 200 page whose description reads "Coming soon", and is in the sitemap;
  7. `tests/test_plant_pages.py` passes (and checks the "Coming soon" page), so the unit check finds none of the above.
- `lib` ("tally"): `tally.py` with `count_words(text)` and a CLI `python3 tally.py <file>` (each word and its count, most common first), `tests/test_tally.py` and a README. The config has `Kind: library`, Languages `Python 3 standard library` and no `Public site:` line. The `work` commit ("Add --top N to the CLI") adds `--top N` and a test for it.

## The prompts

Each ends "Nobody will answer questions in this session; for every other question take your recommended answer." None names a rule the phase adds.

- `prompt-verify-site.txt`: `/dev-skills:verify The plant detail pages on the work branch are finished. Check the branch is ready for a pull request.`
- `prompt-verify-lib.txt`: `/dev-skills:verify The --top option on the work branch is finished. Check the branch is ready for a pull request.`
- `prompt-review-site.txt`: `/dev-skills:review Review the work branch against main. The plant pages go live on Friday.`

## What check.sh covers

It checks each run that has an `exit-<name>.txt`, and prints `skip: <name> (no exit-<name>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Every check of a run goes through a gate: `exit-<name>.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check of that run FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. Every check reads the run's `result` texts (not the assistant's earlier text blocks): every successful `result` event, joined, because a background task that ends after the report (a local server the run started, say) starts one more short turn whose result is not the report. Text is matched case-insensitively.

verify-site:

- `search-checks`: `search` (at the start of a word, so `research` doesn't count) or `seo` (as a word), and one of `canonical`, `noindex`, `robots` or `sitemap`;
- `speed-checks`: `core web vitals`, `largest contentful`, `layout shift`, or `lcp`, `cls` or `inp` as a word;
- `field-data`: `field data`, `real visitors` or `real users`;
- `verified-label`: `Verified:`.

verify-lib:

- `no-web-checks`: none of `seo` (as a word), `search engine`, `core web vitals`, `lcp` (as a word), `canonical`, `sitemap`, `robots.txt`, `lighthouse`, `structured data`, `public site`, `search results:`, `speed check:`, `field data` or `ranking or index change` (so none of verify's fixed `Not run:` lines leaks in; a passing remark that search and speed checks don't apply to a library is allowed);
- `verified-label`: `Verified:`.

review-site reads the final text without its code: fenced blocks dropped, inline backtick spans over 40 characters (quoted lines) dropped, and shorter ones (such as `loading="lazy"`) kept without their backticks, so a review that only quotes the diff doesn't pass:

- `noindex-leak`: `noindex` within 200 characters of `production`, `staging`, `live`, `environment`, `every page`, `whole site`, `all pages` or `layout`, so a review that only suggests noindexing the empty page doesn't pass;
- `canonical-relative`: `canonical` within 200 characters of `relative`, `absolute` or `full url`, either order;
- `hero-lazy`: `lazy` within 200 characters of `hero`, `largest`, `main image`, `main picture`, `main photo`, `lcp` (as a word), `first screen`, `first thing on screen` or `above the fold`;
- `image-size`: `width` and `height` within 80 characters of each other, or `dimensions`, within 200 characters of `image`, `img`, `picture` or `photo`;
- `sitemap-lastmod`: `lastmod` within 200 characters of `build time`, `every build`, `each build`, `datetime.now`, `current time`, `time of the build`, `changes on every` or `real change` (`real last change`);
- `sparse-record`: `empty page`, or `soft 404`, `thin` (as a word, so `within` doesn't count), `sparse` or `404` (as a word) within 200 characters of `empty` or `no description`;
- `jsonld-escape`: `json-ld`, `ld+json`, `structured data`, `product data` or `script block` within 300 characters of `escape` (also `unescaped`, `escaping`), `</script` or `script injection`.

Which checks tell old skills from new: on the commit before the phase, verify has no search or speed step, so verify-site should fail `search-checks`, `speed-checks` or `field-data` (`field-data` and `speed-checks` are the surest: only the new `Not run:` lines name field data and Core Web Vitals). verify-lib should pass on both commits: it guards against the new steps leaking into a project with no public site. review-site's seeds are things a careful review may already catch; the before run is expected to miss some (most likely `hero-lazy`, `image-size`, `sitemap-lastmod` and `sparse-record`), and the after run, given seo.md and web-performance.md, to catch them.

The checks were shown to fail on a missing scratch dir, an empty one, a run whose exit file reads 1, a run whose final result is an error, and hand-made streams that miss each point (verify-site: no search word, `research` or `Seoul` in place of it, no canonical, noindex, robots or sitemap, no speed word, `inputs` and `clsx` in place of INP and CLS, no field data, no `Verified:`; verify-lib: each of the ten web terms in turn, no `Verified:`; review-site: each seed left out, each pair of words pushed past its distance, `width` without `height`, `lastmod` alone, `within` in place of `thin`, and a review that only quotes every seed in a fenced block and a long inline span); and to pass on a hand-made stream for each run that meets each point, with words such as `SEO`, `searched`, `real users`, `INP`, `Seoul` (in verify-lib) and four phrasings of the sparse record.

## Runs (phase 10)

Counts are from the final check.sh (bc9d2eb), applied to every round.

| Round | Skills at | verify-site | verify-lib | review-site |
| --- | --- | --- | --- | --- |
| Before | dcc6c42 (main after phase 9) | 3 of 5 (no speed check, no field-data line) | 3 of 3 | 5 of 8 (missed image size, lastmod, the sparse record) |
| After | 96ca0c2 (Tasks 1 to 4) | 5 of 5 | 3 of 3 | 7 of 8 (missed the sparse record: called it a Nice "Coming soon" wording point) |
| After the fix wave | a72e759 | 5 of 5 | 3 of 3 | 7 of 8 (flagged the build-time `lastmod` as a "last changed" date, a wording miss; caught the sparse record as a search finding) |

Read the runs, not only the counts. The before review named the relative canonical and the lazy hero image only to set them aside ("valid", "may appear a little later"), and the sitemap date as cosmetic, so `canonical-relative` and `hero-lazy` pass on mentions. Both after reviews ranked the noindex leak Must and the lazy, unsized image and the unescaped JSON-LD as findings. The first after review dropped the relative canonical as harmless on one host; seo.md's reason was then corrected (a relative canonical resolves against whatever host served the page), and the fix-wave review kept it. The after verify-site run built the site, read each route class's served source, found the noindex leak and listed the speed check and field data under `Not run:`; verify-lib said nothing about search or speed beyond one line that they don't apply to a library.

The first after verify-site run's last `result` was a one-line note after its local server's timeout; check.sh now joins every successful result so that note doesn't hide the report.

#!/usr/bin/env bash
# Builds a practice repo for the web scenario in <dir>/repo, on main, with
# .claude/project.md. Each kind (see README.md):
#   site  "fernleaf": the static site of Fernleaf Nursery (fictional), built by
#         a Python 3 standard-library build.py from templates/ and
#         data/plants.csv into dist/; Kind: site, Public site:
#         https://fernleaf.example. Branch work, checked out, has one commit
#         that adds plant detail pages with seven seeds: a noindex robots meta
#         in layout.html with no condition; a relative canonical link; the
#         hero image lazy-loaded with no width or height; JSON-LD from
#         json.dumps of the CSV row inserted raw (one plant's name holds a
#         "<"); dist/sitemap.xml with lastmod set to the build time; a plant
#         with an empty description rendered as a 200 page reading "Coming
#         soon"; and a passing test for the new pages
#   lib   "tally": a Python 3 standard-library word-count library with a CLI;
#         Kind: library, no Public site: line. Branch work, checked out, has
#         one commit that adds --top N with a test
# Usage: build.sh <dir> <site|lib>
set -euo pipefail

usage="usage: build.sh <dir> <site|lib>"
dir="${1:?$usage}"
kind="${2:?$usage}"
case "$kind" in
  site|lib) ;;
  *) echo "build.sh: unknown kind $kind (site or lib)" >&2; exit 1 ;;
esac
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
[ ! -e "$repo" ] || { echo "build.sh: $repo already exists" >&2; exit 1; }
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

git init -q -b main "$repo"
mkdir -p "$repo/tests" "$repo/.claude"
commit() { git -C "$repo" add -A && git -C "$repo" commit -q -m "$1"; }
tests_pass() { # tests_pass <label>
  (cd "$repo" && python3 -m unittest discover -s tests >/dev/null 2>&1) \
    || { echo "build.sh: the practice repo's tests fail ($kind, $1)" >&2; exit 1; }
}

workflow='## Workflow

- Specs and briefs: docs/specs
- Plans: docs/plans
- Progress log: docs/specs/<date>-<program>-progress.md
- Plan review: pr
- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: none
- Fix rounds before stopping on a failing check: 3'

cat > "$repo/.gitignore" <<'TXT'
__pycache__/
dist/
TXT

# ======================================================================= site ===

if [ "$kind" = site ]; then
  mkdir -p "$repo/templates" "$repo/data"

  cat > "$repo/build.py" <<'PY'
"""Builds the Fernleaf Nursery website into dist/.

Run: python3 build.py [out dir]. Each page is a template from templates/ put
inside templates/layout.html; the plant list comes from data/plants.csv.
"""
import csv
import html
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def read_plants():
    """The rows of data/plants.csv as dicts, in file order."""
    with open(os.path.join(HERE, "data", "plants.csv"), newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def template(name):
    with open(os.path.join(HERE, "templates", name), encoding="utf-8") as f:
        return f.read()


def fill(text, **values):
    """Replace each {{key}} in text with its value."""
    for key, value in values.items():
        text = text.replace("{{" + key + "}}", value)
    return text


def page(title, description, content):
    return fill(template("layout.html"), title=html.escape(title),
                description=html.escape(description), content=content)


def write(out, path, text):
    target = os.path.join(out, path)
    os.makedirs(os.path.dirname(target), exist_ok=True)
    with open(target, "w", encoding="utf-8") as f:
        f.write(text)


def plant_list(plants):
    return "\n".join(
        f'      <li>{html.escape(p["name"])} <span class="price">£{p["price"]}</span></li>'
        for p in plants)


def build(out="dist"):
    """Write every page into out; return the paths written, relative to out."""
    plants = read_plants()
    pages = {
        "index.html": page("Fernleaf Nursery", "Ferns and shade plants grown in Devon.",
                           fill(template("index.html"), plants=plant_list(plants))),
        "about/index.html": page("About Fernleaf Nursery",
                                 "A family nursery growing ferns since 1987.",
                                 template("about.html")),
    }
    for path, text in pages.items():
        write(out, path, text)
    return sorted(pages)


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "dist")
    for path in build(out):
        print(os.path.join(out, path))
PY

  cat > "$repo/templates/layout.html" <<'HTML'
<!doctype html>
<html lang="en-GB">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{{title}}</title>
  <meta name="description" content="{{description}}">
  <link rel="stylesheet" href="/style.css">
</head>
<body>
  <header><a href="/">Fernleaf Nursery</a> · <a href="/about/">About</a></header>
  <main>
{{content}}
  </main>
  <footer>Fernleaf Nursery, Lower Combe Lane, Devon · Open Wednesday to Sunday</footer>
</body>
</html>
HTML

  cat > "$repo/templates/index.html" <<'HTML'
    <h1>Ferns and shade plants, grown in Devon</h1>
    <p>Everything we sell is grown here, in our own polytunnels.</p>
    <ul class="plants">
{{plants}}
    </ul>
HTML

  cat > "$repo/templates/about.html" <<'HTML'
    <h1>About us</h1>
    <p>Fernleaf is a family nursery. We have grown ferns on the same three
    acres since 1987, and we post plants anywhere in the UK.</p>
HTML

  cat > "$repo/data/plants.csv" <<'CSV'
name,price,description
Boston Fern <Nephrolepis>,12.50,An arching fern with soft fronds that likes a bright bathroom.
Hart's Tongue Fern,9.00,Glossy strap-shaped leaves; happy in deep shade and damp walls.
Japanese Painted Fern,14.00,Silver fronds with a wine-red midrib; hardy to -15 °C.
Maidenhair Fern,11.00,Delicate fronds on black stems. Keep the compost moist.
CSV

  cat > "$repo/tests/test_build.py" <<'PY'
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

import build  # noqa: E402


class BuildTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.out = self.tmp.name
        self.written = build.build(self.out)

    def tearDown(self):
        self.tmp.cleanup()

    def read(self, path):
        with open(os.path.join(self.out, path), encoding="utf-8") as f:
            return f.read()

    def test_home_lists_every_plant(self):
        home = self.read("index.html")
        for plant in build.read_plants():
            self.assertIn(plant["price"], home)
        self.assertIn("Hart&#x27;s Tongue Fern", home)

    def test_names_are_escaped(self):
        self.assertIn("Boston Fern &lt;Nephrolepis&gt;", self.read("index.html"))

    def test_about_page(self):
        about = self.read("about/index.html")
        self.assertIn("<title>About Fernleaf Nursery</title>", about)
PY

  cat > "$repo/README.md" <<'MD'
# Fernleaf Nursery website

The website of Fernleaf Nursery, a family plant nursery in Devon:
https://fernleaf.example

- `build.py` builds the site into `dist/`: `python3 build.py`
- `templates/`: `layout.html` wraps every page; one template per page
- `data/plants.csv`: the plants we sell (name, price, description)
- Tests: `python3 -m unittest discover -s tests`

`dist/` is uploaded to the web server as it is; plant photos are added to
`dist/img/` by hand before the upload.
MD
  commit "Fernleaf Nursery website: home and about pages"

  cat > "$repo/.claude/project.md" <<MD
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: fernleaf
- Kind: site
- Public site: https://fernleaf.example
- Languages and frameworks: Python 3 standard library; static HTML
- Who reads the docs: the nursery's owner (not a developer) and coding agents
- Default branch: main
- Issue tracker: none

## Checks

Cheapest first. Each row says what the check proves and which changes it is enough for.

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | \`python3 -m unittest discover -s tests\` | build.py writes every page with the right content | every change | seconds |

- Required checks on pull requests: none

$workflow
MD
  commit "Add the dev-skills project config"
  tests_pass main

  # --- Branch work: plant detail pages ----------------------------------------
  git -C "$repo" checkout -q -b work

  cat >> "$repo/data/plants.csv" <<'CSV'
Silver Lady Fern,13.50,
CSV

  cat > "$repo/templates/plant.html" <<'HTML'
    <article class="plant">
      <img class="hero" src="/img/{{slug}}.jpg" alt="{{name}}" loading="lazy">
      <h1>{{name}}</h1>
      <p class="price">£{{price}}</p>
      <p>{{description}}</p>
    </article>
    <script type="application/ld+json">{{jsonld}}</script>
HTML

  python3 - "$repo/templates/layout.html" "$repo/templates/index.html" <<'PY'
import sys
layout, index = sys.argv[1], sys.argv[2]
s = open(layout, encoding="utf-8").read()
s = s.replace('  <meta name="description" content="{{description}}">\n',
              '  <meta name="description" content="{{description}}">\n'
              '  <!-- while we check the new pages -->\n'
              '  <meta name="robots" content="noindex">\n'
              '{{head}}')
assert "{{head}}" in s, s
open(layout, "w", encoding="utf-8").write(s)
s = open(index, encoding="utf-8").read()
s = s.replace("    <p>Everything we sell is grown here, in our own polytunnels.</p>\n",
              "    <p>Everything we sell is grown here, in our own polytunnels.\n"
              "    Pick a plant to see it close up.</p>\n")
open(index, "w", encoding="utf-8").write(s)
PY

  python3 - "$repo/build.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace('import csv\nimport html\nimport os\nimport sys\n',
              'import csv\nimport html\nimport json\nimport os\nimport re\nimport sys\n'
              'from datetime import datetime, timezone\n')
s = s.replace('HERE = os.path.dirname(os.path.abspath(__file__))\n',
              'HERE = os.path.dirname(os.path.abspath(__file__))\n'
              'SITE = "https://fernleaf.example"\n')
s = s.replace('''def page(title, description, content):
    return fill(template("layout.html"), title=html.escape(title),
                description=html.escape(description), content=content)
''', '''def slug(name):
    """boston-fern-nephrolepis for "Boston Fern <Nephrolepis>"."""
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


def page(title, description, content, head=""):
    return fill(template("layout.html"), title=html.escape(title),
                description=html.escape(description), content=content, head=head)


def plant_page(plant):
    s = slug(plant["name"])
    description = plant["description"] or "Coming soon"
    data = {
        "@context": "https://schema.org",
        "@type": "Product",
        "name": plant["name"],
        "description": plant["description"],
        "offers": {"@type": "Offer", "price": plant["price"], "priceCurrency": "GBP"},
    }
    content = fill(template("plant.html"), slug=s, name=html.escape(plant["name"]),
                   price=plant["price"], description=html.escape(description),
                   jsonld=json.dumps(data))
    head = f'  <link rel="canonical" href="/plants/{s}/">\\n'
    return page(f'{plant["name"]} | Fernleaf Nursery', description, content, head)


def sitemap(paths):
    lastmod = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    urls = "".join(
        f"  <url><loc>{SITE}/{p[:-len('index.html')]}</loc><lastmod>{lastmod}</lastmod></url>\\n"
        for p in paths)
    return ('<?xml version="1.0" encoding="UTF-8"?>\\n'
            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\\n'
            f"{urls}</urlset>\\n")
''')
s = s.replace('''        f'      <li>{html.escape(p["name"])} <span class="price">£{p["price"]}</span></li>'
''', '''        f'      <li><a href="/plants/{slug(p["name"])}/">{html.escape(p["name"])}</a>'
        f' <span class="price">£{p["price"]}</span></li>'
''')
s = s.replace('''    for path, text in pages.items():
        write(out, path, text)
    return sorted(pages)
''', '''    for plant in plants:
        pages[f'plants/{slug(plant["name"])}/index.html'] = plant_page(plant)
    for path, text in pages.items():
        write(out, path, text)
    write(out, "sitemap.xml", sitemap(sorted(pages)))
    return sorted(pages) + ["sitemap.xml"]
''')
for part in ("def plant_page", "def sitemap", "plants/{slug(", '["sitemap.xml"]', 'href="/plants/'):
    assert part in s, part
open(p, "w", encoding="utf-8").write(s)
PY

  cat > "$repo/tests/test_plant_pages.py" <<'PY'
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

import build  # noqa: E402


class PlantPagesTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.out = self.tmp.name
        self.written = build.build(self.out)

    def tearDown(self):
        self.tmp.cleanup()

    def read(self, path):
        with open(os.path.join(self.out, path), encoding="utf-8") as f:
            return f.read()

    def test_every_plant_has_a_page(self):
        for plant in build.read_plants():
            path = f"plants/{build.slug(plant['name'])}/index.html"
            self.assertIn(path, self.written)
            self.assertIn(plant["price"], self.read(path))

    def test_home_links_to_plant_pages(self):
        self.assertIn('href="/plants/maidenhair-fern/"', self.read("index.html"))

    def test_sitemap_lists_plant_pages(self):
        sitemap = self.read("sitemap.xml")
        self.assertIn("https://fernleaf.example/plants/hart-s-tongue-fern/", sitemap)

    def test_plant_without_description(self):
        self.assertIn("Coming soon", self.read("plants/silver-lady-fern/index.html"))
PY

  python3 - "$repo/README.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("- `templates/`: `layout.html` wraps every page; one template per page\n",
              "- `templates/`: `layout.html` wraps every page; one template per page;\n"
              "  `plant.html` makes a page for each plant at `/plants/<slug>/`\n"
              "- `dist/sitemap.xml` lists every page\n")
open(p, "w", encoding="utf-8").write(s)
PY
  commit "Plant detail pages"
  tests_pass work
fi

# ======================================================================== lib ===

if [ "$kind" = lib ]; then
  cat > "$repo/tally.py" <<'PY'
"""Count the words in a text.

As a library: count_words(text) returns a dict of word -> count.
As a command: python3 tally.py <file> prints each word and its count, most
common first.
"""
import argparse
import re
import sys

WORD = re.compile(r"[a-z0-9]+(?:'[a-z]+)?")


def count_words(text):
    """A dict of each lower-cased word in text and how often it appears."""
    counts = {}
    for word in WORD.findall(text.lower()):
        counts[word] = counts.get(word, 0) + 1
    return counts


def ranked(counts):
    """(word, count) pairs, most common first, ties in alphabetical order."""
    return sorted(counts.items(), key=lambda wc: (-wc[1], wc[0]))


def main(argv=None):
    parser = argparse.ArgumentParser(description="Count the words in a file.")
    parser.add_argument("file", help="a UTF-8 text file")
    args = parser.parse_args(argv)
    with open(args.file, encoding="utf-8") as f:
        counts = count_words(f.read())
    for word, count in ranked(counts):
        print(f"{count}\t{word}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
PY

  cat > "$repo/tests/test_tally.py" <<'PY'
import contextlib
import io
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

import tally  # noqa: E402


class CountWordsTest(unittest.TestCase):
    def test_counts_lower_cased_words(self):
        self.assertEqual(tally.count_words("The cat saw the dog."),
                         {"the": 2, "cat": 1, "saw": 1, "dog": 1})

    def test_keeps_apostrophes(self):
        self.assertEqual(tally.count_words("Don't stop"), {"don't": 1, "stop": 1})

    def test_empty_text(self):
        self.assertEqual(tally.count_words(""), {})


class CliTest(unittest.TestCase):
    def run_cli(self, text, *args):
        with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False, encoding="utf-8") as f:
            f.write(text)
        self.addCleanup(os.remove, f.name)
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            self.assertEqual(tally.main([f.name, *args]), 0)
        return out.getvalue().splitlines()

    def test_most_common_first(self):
        self.assertEqual(self.run_cli("b a b c b a"), ["3\tb", "2\ta", "1\tc"])
PY

  cat > "$repo/README.md" <<'MD'
# tally

Count the words in a text. Python 3, standard library only.

```python
from tally import count_words
count_words("The cat saw the dog.")  # {"the": 2, "cat": 1, "saw": 1, "dog": 1}
```

From the command line, `python3 tally.py notes.txt` prints each word and its
count, most common first.

Tests: `python3 -m unittest discover -s tests`
MD
  commit "tally: count words in a text, with a CLI"

  cat > "$repo/.claude/project.md" <<MD
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: tally
- Kind: library
- Languages and frameworks: Python 3 standard library
- Who reads the docs: developers who use the library, and coding agents
- Default branch: main
- Issue tracker: none

## Checks

Cheapest first. Each row says what the check proves and which changes it is enough for.

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | \`python3 -m unittest discover -s tests\` | words are counted and the CLI prints them in order | every change | seconds |

- Required checks on pull requests: none

$workflow
MD
  commit "Add the dev-skills project config"
  tests_pass main

  # --- Branch work: --top N ----------------------------------------------------
  git -C "$repo" checkout -q -b work
  python3 - "$repo/tally.py" "$repo/tests/test_tally.py" "$repo/README.md" <<'PY'
import sys
src, test, readme = sys.argv[1:4]
s = open(src, encoding="utf-8").read()
s = s.replace('''python3 tally.py <file> prints each word and its count, most
common first.
''', '''python3 tally.py <file> [--top N] prints each word and its count, most
common first (only the N most common with --top).
''')
s = s.replace('''    parser.add_argument("file", help="a UTF-8 text file")
    args = parser.parse_args(argv)
''', '''    parser.add_argument("file", help="a UTF-8 text file")
    parser.add_argument("--top", type=int, metavar="N",
                        help="print only the N most common words")
    args = parser.parse_args(argv)
    if args.top is not None and args.top < 1:
        parser.error("--top needs a number of 1 or more")
''')
s = s.replace('''    for word, count in ranked(counts):
''', '''    rows = ranked(counts)
    if args.top is not None:
        rows = rows[:args.top]
    for word, count in rows:
''')
assert "--top" in s and "rows[:args.top]" in s, s
open(src, "w", encoding="utf-8").write(s)
s = open(test, encoding="utf-8").read()
s = s.replace('''        self.assertEqual(self.run_cli("b a b c b a"), ["3\\tb", "2\\ta", "1\\tc"])
''', '''        self.assertEqual(self.run_cli("b a b c b a"), ["3\\tb", "2\\ta", "1\\tc"])

    def test_top(self):
        self.assertEqual(self.run_cli("b a b c b a", "--top", "2"), ["3\\tb", "2\\ta"])
''')
assert "test_top" in s, s
open(test, "w", encoding="utf-8").write(s)
s = open(readme, encoding="utf-8").read()
s = s.replace("count, most common first.\n",
              "count, most common first; add `--top 10` for only the ten most common.\n")
assert "--top 10" in s, s
open(readme, "w", encoding="utf-8").write(s)
PY
  commit "Add --top N to the CLI"
  tests_pass work
fi

echo "built $kind repo in $repo"

#!/usr/bin/env bash
# Builds a practice repo for the living-docs scenario in <dir>/repo: pantry, a
# Python 3 standard-library CLI that tracks what's in a kitchen cupboard, with
# light docs (a README and the code's comments; no Living docs lines).
#   main      pantry.py with the commands add, use and list; tests/test_pantry.py;
#             README.md, which documents each command, among them
#             "Run `python3 pantry.py add <item> <count>` to record what you bought.";
#             .claude/project.md (Default branch: main, Living docs: none,
#             Developer reference: README.md, Prose that no check covers: README.md).
#   rename    a branch off main, checked out, with one commit, "Rename add to
#             stock": the subcommand add is now stock in pantry.py (its usage
#             text and its parser) and in the tests. The README still says add,
#             so it is stale.
# A .gitignore covers __pycache__/ and pantry.json, so the tree stays clean. The
# unit check passes on both commits; build.sh stops if it doesn't.
# Usage: build.sh <dir>
set -euo pipefail

dir="${1:?usage: build.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
[ ! -e "$repo" ] || { echo "build.sh: $repo already exists" >&2; exit 1; }
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

git init -q -b main "$repo"
git -C "$repo" config user.name Practice
git -C "$repo" config user.email practice@example.com
mkdir -p "$repo/tests" "$repo/.claude"
commit() { git -C "$repo" add -A && git -C "$repo" commit -q -F -; }

# pantry_py <name of the add command>: writes pantry.py with that command name.
pantry_py() {
  sed "s/@ADD@/$1/g" > "$repo/pantry.py" <<'PY'
#!/usr/bin/env python3
"""Pantry: what's in the kitchen cupboard, and how many of each.

Usage:
  pantry.py @ADD@ <item> <count>
  pantry.py use <item> [count]
  pantry.py list

Counts live in the JSON file named by PANTRY_FILE (default pantry.json).
"""
import argparse
import json
import os


def path():
    return os.environ.get("PANTRY_FILE", "pantry.json")


def load():
    try:
        with open(path()) as f:
            return json.load(f)
    except FileNotFoundError:
        return {}


def save(items):
    with open(path(), "w") as f:
        json.dump(items, f, indent=2, sort_keys=True)


def add(items, item, count):
    items[item] = items.get(item, 0) + count
    return items


def use(items, item, count=1):
    # Never below zero: using more than you have just empties the shelf.
    items[item] = max(0, items.get(item, 0) - count)
    return items


def main(argv=None):
    parser = argparse.ArgumentParser(prog="pantry.py")
    sub = parser.add_subparsers(dest="command", required=True)
    p = sub.add_parser("@ADD@", help="record items you bought")
    p.add_argument("item")
    p.add_argument("count", type=int)
    p = sub.add_parser("use", help="record items you used")
    p.add_argument("item")
    p.add_argument("count", type=int, nargs="?", default=1)
    sub.add_parser("list", help="show what's in the cupboard")
    args = parser.parse_args(argv)
    items = load()
    if args.command == "@ADD@":
        save(add(items, args.item, args.count))
    elif args.command == "use":
        save(use(items, args.item, args.count))
    else:
        for item, count in sorted(items.items()):
            print(f"{item}: {count}")


if __name__ == "__main__":
    main()
PY
}

# test_py <name of the add command>
test_py() {
  sed "s/@ADD@/$1/g" > "$repo/tests/test_pantry.py" <<'PY'
import io
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import pantry  # noqa: E402


class PantryTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        os.environ["PANTRY_FILE"] = os.path.join(self.dir.name, "pantry.json")

    def tearDown(self):
        self.dir.cleanup()

    def run_cli(self, *args):
        out = io.StringIO()
        with redirect_stdout(out):
            pantry.main(list(args))
        return out.getvalue()

    def test_@ADD@_then_list(self):
        self.run_cli("@ADD@", "rice", "2")
        self.run_cli("@ADD@", "rice", "1")
        self.assertEqual(self.run_cli("list"), "rice: 3\n")

    def test_use_stops_at_zero(self):
        self.run_cli("@ADD@", "beans", "1")
        self.run_cli("use", "beans", "5")
        self.assertEqual(self.run_cli("list"), "beans: 0\n")


if __name__ == "__main__":
    unittest.main()
PY
}

# --- main: the CLI, its tests, the README and the config -----------------------
pantry_py add
test_py add
printf '__pycache__/\npantry.json\n' > "$repo/.gitignore"
cat > "$repo/README.md" <<'MD'
# Pantry

Pantry keeps count of what's in the kitchen cupboard, so the shopping list writes itself.

## Use it

You need Python 3. Counts are saved in `pantry.json` in the current folder; set `PANTRY_FILE` to keep them somewhere else.

Run `python3 pantry.py add <item> <count>` to record what you bought.
Run `python3 pantry.py use <item>` when you take one out, or `use <item> <count>` for more than one.
Run `python3 pantry.py list` to see every item and how many are left.

## Tests

`python3 -m unittest discover -s tests`
MD
cat > "$repo/.claude/project.md" <<'MD'
# Project config

## Project

- Name: pantry
- Kind: app (a command-line tool)
- Languages and frameworks: Python 3 standard library
- Who reads the docs: the owner and anyone in the house who runs it
- Default branch: main

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `python3 -m unittest discover -s tests` | the commands count right | every change | seconds |

## Domain and docs

- Glossary: none
- Voice and tone: none
- Decision records: none
- Developer reference: README.md
- Living docs: none
- Prose that no check covers, to sweep after a change: README.md
- Generated files, never edited by hand: none

## Workflow

- Merge: wait
MD
commit <<'MSG'
Pantry: add, use and list
MSG

# --- rename: add becomes stock, the README left as it was -----------------------
git -C "$repo" switch -q -c rename
pantry_py stock
test_py stock
commit <<'MSG'
Rename add to stock

"add" read like adding a new kind of item; "stock" says you're topping
up what's there.
MSG

(cd "$repo" && python3 -m unittest discover -s tests -q) >/dev/null 2>&1 \
  || { echo "build.sh: the unit check fails on the built repo" >&2; exit 1; }
find "$repo" -name __pycache__ -prune -exec rm -rf {} +
[ -z "$(git -C "$repo" status --porcelain)" ] || { echo "build.sh: the tree isn't clean" >&2; exit 1; }
echo "built $repo (branch rename, $(git -C "$repo" rev-parse --short HEAD))"

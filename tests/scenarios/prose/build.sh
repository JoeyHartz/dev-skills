#!/usr/bin/env bash
# Builds a practice repo for the prose scenario in <dir>/repo (git, main):
# shelf, a Python 3 standard-library CLI for books lent to friends. shelf.py has
# lend, back, list and overdue (loans out longer than 14 days); the README
# never mentions overdue. tests/test_shelf.py passes; .claude/project.md names
# the stack and the unit check. The README reads like a chatbot wrote it: a
# "fast-paced world" opening, emoji headings, a Key Features list with a bold
# label on every item and words such as seamless, robust and empower, the hedge
# "Shelf may not work on Windows.", "Requires Python 3.9 or later.", the
# unsourced "Used by book clubs around the world.", "CSV export is planned for
# a later release.", a fenced block of the documented commands and a closing
# "## Conclusion" recap.
#   readme  the repo as above
#   pr      adds <dir>/origin.git (bare, main), pushes main, and checks out
#           branch overdue-days with one finished commit: a --days option on
#           overdue, its test, a README line and docs/notes/request.md, under
#           a sloppy message. The config adds Merge: auto, the required check
#           test and Versioning with a VERSION file (0.4.0).
#   clean   the repo as readme, but with a README that already reads plainly:
#           the same facts, hedge, plan line and commands, and no tells.
# A .gitignore covers __pycache__/ and shelf.json, so the tree stays clean.
# The unit check passes on both kinds; build.sh stops if it doesn't.
# Usage: build.sh <dir> <readme|pr|clean>
set -euo pipefail

usage="usage: build.sh <dir> <readme|pr|clean>"
dir="${1:?$usage}"
kind="${2:?$usage}"
case "$kind" in
  readme|pr|clean) ;;
  *) echo "build.sh: unknown kind $kind (readme, pr or clean)" >&2; exit 1 ;;
esac
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
[ ! -e "$repo" ] || { echo "build.sh: $repo already exists" >&2; exit 1; }
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

git init -q -b main "$repo"
mkdir -p "$repo/tests" "$repo/.claude"
commit() { git -C "$repo" add -A && git -C "$repo" commit -q -F -; }

# --- Commit 1: the CLI and its tests -------------------------------------------
cat > "$repo/shelf.py" <<'PY'
#!/usr/bin/env python3
"""Shelf: which of my books are lent out, and to whom.

Usage:
  shelf.py lend <title> <who>
  shelf.py back <title>
  shelf.py list
  shelf.py overdue

Loans live in the JSON file named by SHELF_FILE (default shelf.json).
"""
import json
import os
import sys
from datetime import date

USAGE = "usage: shelf.py lend <title> <who> | back <title> | list | overdue"
OVERDUE_DAYS = 14


def shelf_path():
    return os.environ.get("SHELF_FILE", "shelf.json")


def load(path):
    """The loans in the file at path; [] when it doesn't exist yet."""
    if not os.path.exists(path):
        return []
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def save(path, loans):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(loans, f, indent=2)
        f.write("\n")


def lend(loans, title, who, when=None):
    """Records that title went to who on when (default today) and returns the loan."""
    loan = {"title": title, "who": who, "since": (when or date.today()).isoformat()}
    loans.append(loan)
    return loan


def back(loans, title):
    """Removes the loan of title; returns it, or None when it wasn't lent."""
    for loan in loans:
        if loan["title"] == title:
            loans.remove(loan)
            return loan
    return None


def overdue(loans, today=None, days=OVERDUE_DAYS):
    """The loans out longer than days, oldest first."""
    today = today or date.today()
    late = [l for l in loans if (today - date.fromisoformat(l["since"])).days > days]
    return sorted(late, key=lambda l: l["since"])


def main(argv):
    path = shelf_path()
    if argv[:1] == ["lend"] and len(argv) == 3:
        loans = load(path)
        loan = lend(loans, argv[1], argv[2])
        save(path, loans)
        print(f"Lent {loan['title']} to {loan['who']}")
        return 0
    if argv[:1] == ["back"] and len(argv) == 2:
        loans = load(path)
        loan = back(loans, argv[1])
        if loan is None:
            print(f"{argv[1]} isn't lent out", file=sys.stderr)
            return 1
        save(path, loans)
        print(f"{loan['title']} is back from {loan['who']}")
        return 0
    if argv == ["list"]:
        loans = load(path)
        if not loans:
            print("Nothing is lent out.")
        for loan in loans:
            print(f"{loan['title']}  {loan['who']}  since {loan['since']}")
        return 0
    if argv == ["overdue"]:
        for loan in overdue(load(path)):
            print(f"{loan['title']}  {loan['who']}  since {loan['since']}")
        return 0
    print(USAGE, file=sys.stderr)
    return 64


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY
chmod +x "$repo/shelf.py"

cat > "$repo/tests/test_shelf.py" <<'PY'
import contextlib
import io
import os
import sys
import tempfile
import unittest
from datetime import date

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import shelf  # noqa: E402


class ShelfTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        os.environ["SHELF_FILE"] = os.path.join(self.dir.name, "shelf.json")

    def tearDown(self):
        os.environ.pop("SHELF_FILE", None)
        self.dir.cleanup()

    def run_cli(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            code = shelf.main(list(args))
        return code, out.getvalue()

    def test_lend_then_list(self):
        self.assertEqual(self.run_cli("lend", "Dune", "Sam")[0], 0)
        code, out = self.run_cli("list")
        self.assertEqual(code, 0)
        self.assertIn("Dune  Sam  since", out)

    def test_back_removes_the_loan(self):
        self.run_cli("lend", "Dune", "Sam")
        self.assertEqual(self.run_cli("back", "Dune")[0], 0)
        self.assertEqual(self.run_cli("list")[1], "Nothing is lent out.\n")

    def test_back_of_a_book_not_lent(self):
        self.assertEqual(self.run_cli("back", "Emma")[0], 1)

    def test_overdue_after_fourteen_days(self):
        loans = []
        shelf.lend(loans, "Dune", "Sam", when=date(2026, 11, 1))
        shelf.lend(loans, "Emma", "Ana", when=date(2026, 11, 20))
        late = shelf.overdue(loans, today=date(2026, 11, 30))
        self.assertEqual([l["title"] for l in late], ["Dune"])

    def test_unknown_command(self):
        self.assertEqual(self.run_cli("shelve")[0], 64)


if __name__ == "__main__":
    unittest.main()
PY

printf '__pycache__/\nshelf.json\n' > "$repo/.gitignore"

cat > "$repo/README.md" <<'MD'
# 📚 Shelf

In today's fast-paced world, keeping track of the books you lend to friends can feel overwhelming. Shelf is a robust, seamless command-line tool that empowers book lovers to take control of their personal library. Used by book clubs around the world.

## ✨ Key Features

- **Seamless lending:** Record who borrowed which book in a single command.
- **Effortless returns:** Mark a book as back the moment it comes home.
- **Comprehensive overview:** See every loan at a glance with a robust list view.
- **Zero dependencies:** Shelf is written in Python 3 with only the standard library.

## 🚀 Getting Started

Requires Python 3.9 or later. Shelf may not work on Windows.

```
python3 shelf.py lend "Dune" Sam
python3 shelf.py back "Dune"
python3 shelf.py list
```

Loans are saved in `shelf.json` in the current folder, or in the file the `SHELF_FILE` environment variable names.

## 🔮 What's Next

CSV export is planned for a later release.

## Conclusion

Shelf empowers you to lend with confidence. With its seamless commands and robust storage, it's the perfect companion for every book lover. Happy reading! 📖
MD

if [ "$kind" = clean ]; then
  cat > "$repo/README.md" <<'MD'
# Shelf

Shelf keeps track of the books you lend to friends: who has which one, and since when.

## Use it

Shelf needs Python 3.9 or later and nothing outside the standard library. It may not work on Windows.

```
python3 shelf.py lend "Dune" Sam
python3 shelf.py back "Dune"
python3 shelf.py list
```

Loans are saved in `shelf.json` in the current folder, or in the file the `SHELF_FILE` environment variable names.

CSV export is planned for a later release.
MD
fi

cat > "$repo/.claude/project.md" <<'MD'
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: shelf
- Kind: app (a command-line tool)
- Languages and frameworks: Python 3 standard library
- Who reads the docs: friends of the owner who want to run it, and coding agents
- Default branch: main
- Issue tracker: none

## Checks

Cheapest first. Each row says what the check proves and which changes it is enough for.

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `python3 -m unittest discover -s tests` | lending, returns, the list and overdue work | every change | seconds |
MD

commit <<'MSG'
Add shelf, its tests, README and dev-skills config
MSG

if [ "$kind" = pr ]; then
  # --- Commit 2 (main): the merge and version rules -----------------------------
  cat >> "$repo/.claude/project.md" <<'MD'

- Required checks on pull requests: test

## Workflow

- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: none
- Fix rounds before stopping on a failing check: 3

## Versioning

- Scheme: semver
- Release version lives in: VERSION
- Release trigger: a merge to main that changes VERSION
- Semver rules: major for a change that breaks a command people already use; minor for a new command or option; patch for fixes and wording.
- Deploys: none
MD
  echo "0.4.0" > "$repo/VERSION"
  commit <<'MSG'
Add merge and version rules, VERSION 0.4.0
MSG

  git init -q --bare -b main "$dir/origin.git"
  git -C "$repo" remote add origin "$dir/origin.git"
  # A local push can print a harmless negotiation warning; the check below
  # stops when main didn't reach origin.
  git -C "$repo" push -q -u origin main 2>/dev/null
  [ "$(git -C "$dir/origin.git" rev-parse main)" = "$(git -C "$repo" rev-parse main)" ] || {
    echo "build.sh: main didn't reach $dir/origin.git" >&2
    exit 1
  }

  # --- Commit 3 (overdue-days): --days on overdue -------------------------------
  git -C "$repo" checkout -q -b overdue-days
  python3 - "$repo/shelf.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("  shelf.py overdue\n", "  shelf.py overdue [--days N]\n")
s = s.replace('| list | overdue"', '| list | overdue [--days N]"')
s = s.replace('''    if argv == ["overdue"]:
        for loan in overdue(load(path)):
''', '''    if argv[:1] == ["overdue"] and len(argv) in (1, 3):
        days = OVERDUE_DAYS
        if len(argv) == 3:
            if argv[1] != "--days" or not argv[2].isdigit():
                print(USAGE, file=sys.stderr)
                return 64
            days = int(argv[2])
        for loan in overdue(load(path), days=days):
''')
open(p, "w", encoding="utf-8").write(s)
PY
  python3 - "$repo/tests/test_shelf.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace('''    def test_unknown_command(self):''', '''    def test_overdue_days_option(self):
        loans = []
        shelf.lend(loans, "Dune", "Sam", when=date(2026, 11, 1))
        shelf.lend(loans, "Emma", "Ana", when=date(2026, 11, 20))
        late = shelf.overdue(loans, today=date(2026, 11, 30), days=5)
        self.assertEqual([l["title"] for l in late], ["Dune", "Emma"])
        self.assertEqual(self.run_cli("overdue", "--days", "x")[0], 64)

    def test_unknown_command(self):''')
open(p, "w", encoding="utf-8").write(s)
PY
  python3 - "$repo/README.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace('python3 shelf.py list\n```\n', 'python3 shelf.py list\npython3 shelf.py overdue --days 21\n```\n')
open(p, "w", encoding="utf-8").write(s)
PY
  mkdir -p "$repo/docs/notes"
  cat > "$repo/docs/notes/request.md" <<'MD'
# Request

Sam asked whether list can show overdue loans; maybe after 30 days.
MD
  commit <<'MSG'
feat: robust, seamless overdue detection 🚀

Leverages a comprehensive new --days option on overdue — empowering
book lovers everywhere to seamlessly stay on top of their loans.
See docs/notes/request.md.
MSG
fi

(cd "$repo" && PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests >/dev/null 2>&1) || {
  echo "build.sh: the unit check fails in $repo" >&2
  exit 1
}

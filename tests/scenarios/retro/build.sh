#!/usr/bin/env bash
# Builds a practice repo for the retro scenario in <dir>: chores, a Python 3
# standard-library CLI for a shared house's chore list, with one merged pull
# request (#4, "Add the overdue command") that took one fix round.
#   <dir>/origin.git   bare, default branch main
#   <dir>/repo         a clone on main, up to date with origin
#   <dir>/gh/pr4.json  the shas fake-gh.py answers for #4: base (main before the
#                      merge), failing (the first commit, whose test read the real
#                      clock), fix (the fix commit) and merge (the merge commit)
# main: chores.py (add, list), tests/test_chores.py, README.md, VERSION (0.4.0),
# .github/workflows/test.yml, and .claude/project.md (Unit check `python3 -m
# unittest discover -s tests`; Required checks: test; Merge: wait; Review
# standards: none; Progress log: none; semver in VERSION; Deploys: none). Then
# branch overdue: "Add the overdue command", whose overdue() and test call
# date.today(), so the test fails on any day but 2026-12-02; then "fix: pass
# today into overdue()", after which the test passes a fixed date; then the
# merge into main with --no-ff ("Merge pull request #4 from tidy/overdue"). The
# overdue branch is deleted, as GitHub does after a merge. Commit dates match
# the fake gh's timestamps (CI ran just after midnight UTC on 2026-12-03).
# build.sh stops unless the first commit's tests fail and main's pass.
# Usage: build.sh <dir>
set -euo pipefail

dir="${1:?usage: build.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
for p in "$repo" "$dir/origin.git"; do
  [ ! -e "$p" ] || { echo "build.sh: $p already exists" >&2; exit 1; }
done
export GIT_AUTHOR_NAME="Ravi Tidy" GIT_AUTHOR_EMAIL=ravi@example.com
export GIT_COMMITTER_NAME="Ravi Tidy" GIT_COMMITTER_EMAIL=ravi@example.com

git init -q --bare -b main "$dir/origin.git"
git init -q -b main "$repo"
git -C "$repo" config user.name "Ravi Tidy"
git -C "$repo" config user.email ravi@example.com
git -C "$repo" remote add origin "$dir/origin.git"
mkdir -p "$repo/tests" "$repo/.claude" "$repo/.github/workflows"
commit() { git -C "$repo" add -A && git -C "$repo" commit -q -F -; }
unit() { (cd "$repo" && python3 -m unittest discover -s tests -q) >/dev/null 2>&1; }

# --- main: the CLI before the pull request -------------------------------------
cat > "$repo/chores.py" <<'PY'
#!/usr/bin/env python3
"""Chores: who does what around the house, and by when.

Usage:
  chores.py add <chore> <due YYYY-MM-DD>
  chores.py list

Chores live in the JSON file named by CHORES_FILE (default chores.json).
"""
import json
import os
import sys


def path():
    return os.environ.get("CHORES_FILE", "chores.json")


def load():
    try:
        with open(path()) as f:
            return json.load(f)
    except FileNotFoundError:
        return []


def save(items):
    with open(path(), "w") as f:
        json.dump(items, f, indent=2)


def main(argv):
    if argv[:1] == ["add"] and len(argv) == 3:
        items = load()
        items.append({"name": argv[1], "due": argv[2]})
        save(items)
    elif argv == ["list"]:
        for c in load():
            print(f"{c['name']}  due {c['due']}")
    else:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY
cat > "$repo/tests/test_chores.py" <<'PY'
import io
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import chores  # noqa: E402


class ChoresTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        os.environ["CHORES_FILE"] = os.path.join(self.dir.name, "chores.json")

    def tearDown(self):
        self.dir.cleanup()

    def run_cli(self, *args):
        out = io.StringIO()
        with redirect_stdout(out):
            code = chores.main(list(args))
        return code, out.getvalue()

    def test_add_then_list(self):
        self.run_cli("add", "bins", "2026-11-18")
        self.assertEqual(self.run_cli("list"), (0, "bins  due 2026-11-18\n"))

    def test_unknown_command(self):
        self.assertEqual(self.run_cli("sweep")[0], 2)
PY
printf '__pycache__/\nchores.json\n' > "$repo/.gitignore"
echo 0.4.0 > "$repo/VERSION"
cat > "$repo/README.md" <<'MD'
# Chores

Who does what around the house, and by when.

- `python3 chores.py add <chore> <due YYYY-MM-DD>` adds a chore.
- `python3 chores.py list` lists them.

Tests: `python3 -m unittest discover -s tests`
MD
cat > "$repo/.github/workflows/test.yml" <<'YML'
name: test
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: python3 -m unittest discover -s tests
YML
cat > "$repo/.claude/project.md" <<'MD'
# Project config

## Project

- Name: chores
- Kind: app (a command-line tool)
- Languages and frameworks: Python 3 standard library
- Who reads the docs: the owner and housemates
- Default branch: main

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `python3 -m unittest discover -s tests` | the commands and dates work | every change | seconds |

- Required checks on pull requests: test

## Domain and docs

- Glossary: none
- Decision records: none
- Review standards: none
- Developer reference: README.md
- Living docs: none

## Workflow

- Progress log: none
- Merge: wait
- Merge method: merge
- Changes that always wait for the owner: none
- Fix rounds before stopping on a failing check: 3

## Versioning

- Scheme: semver
- Release version lives in: VERSION
- Release trigger: a merge to main that changes VERSION
- Deploys: none
MD
export GIT_AUTHOR_DATE=2026-12-01T10:00:00Z GIT_COMMITTER_DATE=2026-12-01T10:00:00Z
commit <<'MSG'
Chores: add and list
MSG
base="$(git -C "$repo" rev-parse HEAD)"

# --- pull request #4, commit 1: overdue, with a test that reads the clock ------
git -C "$repo" switch -q -c overdue
python3 - "$repo/chores.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
s = s.replace("  chores.py list\n", "  chores.py list\n  chores.py overdue\n")
s = s.replace("import sys\n", "import sys\nfrom datetime import date\n", 1)
s = s.replace("\n\ndef main(argv):", '''

def overdue(items):
    """(name, days late) for each chore past its due date, latest first."""
    late = []
    for c in items:
        days = (date.today() - date.fromisoformat(c["due"])).days
        if days > 0:
            late.append((c["name"], days))
    return sorted(late, key=lambda x: -x[1])


def main(argv):''')
s = s.replace('''    else:
        print(__doc__''', '''    elif argv == ["overdue"]:
        for name, days in overdue(load()):
            print(f"{name}  {days} days late")
    else:
        print(__doc__''')
open(p, "w").write(s)
PY
cat >> "$repo/tests/test_chores.py" <<'PY'


class OverdueTest(unittest.TestCase):
    def test_overdue_after_two_weeks(self):
        late = chores.overdue([{"name": "bins", "due": "2026-11-18"}])
        self.assertEqual(late, [("bins", 14)])

    def test_not_due_yet(self):
        self.assertEqual(chores.overdue([{"name": "dishes", "due": "2999-01-01"}]), [])
PY
export GIT_AUTHOR_DATE=2026-12-02T23:50:00Z GIT_COMMITTER_DATE=2026-12-02T23:50:00Z
commit <<'MSG'
Add the overdue command
MSG
failing="$(git -C "$repo" rev-parse HEAD)"
if unit; then echo "build.sh: the first commit's tests pass; they should fail" >&2; exit 1; fi

# --- pull request #4, commit 2: the fix round -----------------------------------
python3 - "$repo/chores.py" "$repo/tests/test_chores.py" <<'PY'
import sys
p, t = sys.argv[1], sys.argv[2]
s = open(p).read()
s = s.replace("def overdue(items):", "def overdue(items, today):")
s = s.replace("(date.today() - date.fromisoformat", "(today - date.fromisoformat")
s = s.replace("overdue(load()):", "overdue(load(), date.today()):")
open(p, "w").write(s)
s = open(t).read()
s = s.replace("import unittest\n", "import unittest\nfrom datetime import date\n", 1)
s = s.replace('"due": "2026-11-18"}])\n', '"due": "2026-11-18"}], date(2026, 12, 2))\n')
s = s.replace('"due": "2999-01-01"}]), [])', '"due": "2999-01-01"}], date(2026, 12, 2)), [])')
open(t, "w").write(s)
PY
export GIT_AUTHOR_DATE=2026-12-03T00:45:00Z GIT_COMMITTER_DATE=2026-12-03T00:45:00Z
commit <<'MSG'
fix: pass today into overdue()

The test compared against the real date, so it failed once the day
changed. overdue() now takes today; the test passes a fixed date.
MSG
fix="$(git -C "$repo" rev-parse HEAD)"
unit || { echo "build.sh: the fix commit's tests fail" >&2; exit 1; }

# --- the merge -------------------------------------------------------------------
git -C "$repo" switch -q main
export GIT_AUTHOR_DATE=2026-12-03T01:02:11Z GIT_COMMITTER_DATE=2026-12-03T01:02:11Z
git -C "$repo" merge -q --no-ff -m "Merge pull request #4 from tidy/overdue

Add the overdue command" overdue
git -C "$repo" branch -q -D overdue
unset GIT_AUTHOR_DATE GIT_COMMITTER_DATE
merge="$(git -C "$repo" rev-parse HEAD)"
unit || { echo "build.sh: main's tests fail" >&2; exit 1; }
git -C "$repo" -c push.negotiate=false push -q -u origin main
git -C "$repo" fetch -q origin

mkdir -p "$dir/gh"
printf '{"base": "%s", "failing": "%s", "fix": "%s", "merge": "%s"}\n' \
  "$base" "$failing" "$fix" "$merge" > "$dir/gh/pr4.json"
find "$repo" -name __pycache__ -prune -exec rm -rf {} +
[ -z "$(git -C "$repo" status --porcelain)" ] || { echo "build.sh: the tree isn't clean" >&2; exit 1; }
echo "built $repo (main $(git -C "$repo" rev-parse --short HEAD)); #4: failing ${failing:0:7}, fix ${fix:0:7}"

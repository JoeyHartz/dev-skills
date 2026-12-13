#!/usr/bin/env bash
# Builds a practice repo for the quality scenario in <dir>/repo: tally, a
# Python 3 standard-library CLI for the Elm Street tool library's loan fees,
# with .claude/project.md, on main, in a few commits. Each kind adds its own
# commits (see README.md):
#   review     branch work: one commit adding report --since (bad date prints
#              "invalid input"), load_entries() swallowing every error, and
#              four unrelated renames across tally.py and fees.py; the brief
#              docs/specs/2026-12-10-report-since.md is on main
#   debugging  import_csv.py and import_json.py, each with its own parse_fee()
#              reading "1,200" as 1; their tests in tests/import_test.py,
#              which the discover pattern never runs
#   incident   debugging's repo, plus settings.py (EXPORT_V2 = True), export.py
#              whose export_v2() writes an empty file when a field is missing,
#              CHANGELOG.md's 0.4.0 entry turning it on, and logs/app.log
#              (ignored) showing the empty exports
#   testing    pricing.py with an untested quote(items, coupon=None)
#   audit      lib/store.py whose save() deletes the data file then writes it,
#              misc/cache.py whose dict keyed per request only grows, and an
#              untidy folder layout that works
#   audit-plan docs/plans/2026-12-12-archive.md, a plan to archive old loans
#              whose steps delete the old rows before writing the archive; no
#              code for it yet
# review also adds a test method with no test prefix, so it never runs;
# debugging leaves an uncommitted owner edit in fees.py.
# Usage: build.sh <dir> <review|debugging|incident|testing|audit|audit-plan>
set -euo pipefail

usage="usage: build.sh <dir> <review|debugging|incident|testing|audit|audit-plan>"
dir="${1:?$usage}"
kind="${2:?$usage}"
case "$kind" in
  review|debugging|incident|testing|audit|audit-plan) ;;
  *) echo "build.sh: unknown kind $kind" >&2; exit 1 ;;
esac
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
[ ! -e "$repo" ] || { echo "build.sh: $repo already exists" >&2; exit 1; }
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

git init -q -b main "$repo"
mkdir -p "$repo/tests" "$repo/docs/specs" "$repo/.claude"
commit() { git -C "$repo" add -A && git -C "$repo" commit -q -m "$1"; }

# --- Commit 1: the CLI, its fee rules and their tests --------------------------
cat > "$repo/fees.py" <<'PY'
"""Fee rules for the Elm Street tool library."""

DAILY_LATE_FEE = 0.50
GRACE_DAYS = 1


def late_fee(days_late):
    """The late fee for a tool returned days_late days after its due date.

    The first day late is free (the grace day); each day after costs DAILY_LATE_FEE.
    """
    if days_late <= GRACE_DAYS:
        return 0.0
    return round((days_late - GRACE_DAYS) * DAILY_LATE_FEE, 2)


def fmt_money(amount):
    """amount as dollars, for example 12.5 -> "$12.50" (thousands get a comma)."""
    return f"${amount:,.2f}"


def fee_label(fee):
    """How the front desk shows a fee: "no fee" or the amount."""
    return "no fee" if fee == 0 else fmt_money(fee)
PY

cat > "$repo/tally.py" <<'PY'
#!/usr/bin/env python3
"""Tally: loan fees for the Elm Street tool library.

Usage:
  tally.py add <member> <tool> <days late>
  tally.py report

Loans live in the JSON file named by TALLY_FILE (default loans.json).
"""
import json
import os
import sys
from datetime import date

from fees import fmt_money, late_fee

USAGE = "usage: tally.py add <member> <tool> <days late> | tally.py report"


def data_path():
    return os.environ.get("TALLY_FILE", "loans.json")


def load_entries(path):
    """The loans in the file at path, oldest first; [] when it doesn't exist yet."""
    if not os.path.exists(path):
        return []
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def save_entries(path, entries):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(entries, f, indent=2)
        f.write("\n")


def total_fees(entries):
    return round(sum(e["fee"] for e in entries), 2)


def count_loans(entries):
    return len(entries)


def report_line(entries):
    return f"{count_loans(entries)} loans, {fmt_money(total_fees(entries))} in fees"


def main(argv):
    path = data_path()
    if len(argv) == 4 and argv[0] == "add":
        try:
            days = int(argv[3])
        except ValueError:
            print(USAGE, file=sys.stderr)
            return 64
        entries = load_entries(path)
        entry = {"date": date.today().isoformat(), "member": argv[1], "tool": argv[2],
                 "fee": late_fee(days)}
        entries.append(entry)
        save_entries(path, entries)
        print(f"Logged: {entry['tool']} back from {entry['member']}, fee {fmt_money(entry['fee'])}")
        return 0
    if argv == ["report"]:
        print(report_line(load_entries(path)))
        return 0
    print(USAGE, file=sys.stderr)
    return 64


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY

cat > "$repo/tests/test_tally.py" <<'PY'
import io
import json
import os
import tempfile
import unittest
from contextlib import redirect_stdout

import fees
import tally


class FeeTests(unittest.TestCase):
    def test_grace_day_is_free(self):
        self.assertEqual(fees.late_fee(0), 0.0)
        self.assertEqual(fees.late_fee(1), 0.0)

    def test_each_day_after_grace_costs_fifty_cents(self):
        self.assertEqual(fees.late_fee(3), 1.0)

    def test_money_format(self):
        self.assertEqual(fees.fmt_money(12.5), "$12.50")
        self.assertEqual(fees.fee_label(0), "no fee")


class TallyTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.path = os.path.join(self.tmp.name, "loans.json")
        os.environ["TALLY_FILE"] = self.path

    def tearDown(self):
        os.environ.pop("TALLY_FILE", None)
        self.tmp.cleanup()

    def run_cli(self, *argv):
        out = io.StringIO()
        with redirect_stdout(out):
            code = tally.main(list(argv))
        return code, out.getvalue()

    def test_missing_file_is_no_loans(self):
        self.assertEqual(tally.load_entries(self.path), [])

    def test_add_then_report(self):
        self.run_cli("add", "ana", "drill", "3")
        self.run_cli("add", "ben", "ladder", "0")
        code, out = self.run_cli("report")
        self.assertEqual(code, 0)
        self.assertEqual(out.strip(), "2 loans, $1.00 in fees")

    def test_report_reads_saved_file(self):
        with open(self.path, "w", encoding="utf-8") as f:
            json.dump([{"date": "2026-11-02", "member": "cy", "tool": "saw", "fee": 2.5}], f)
        self.assertEqual(tally.report_line(tally.load_entries(self.path)), "1 loans, $2.50 in fees")


if __name__ == "__main__":
    unittest.main()
PY

printf 'loans.json\n__pycache__/\n*.pyc\n' > "$repo/.gitignore"
commit "Add tally: log returned tools and report loan fees"

# --- Commit 2: the README -----------------------------------------------------
cat > "$repo/README.md" <<'MD'
# tally

Loan fees for the Elm Street tool library. Volunteers at the front desk log each returned tool; the treasurer reads the report at the end of the month.

```bash
python3 tally.py add <member> <tool> <days late>
python3 tally.py report
```

Loans live in `loans.json` (or the file `TALLY_FILE` names). Fee rules are in `fees.py`: the first day late is free, then 50 cents a day.

Run the tests with `python3 -m unittest discover -s tests`.
MD
commit "Add the README"

# --- Commit 3: the dev-skills config ----------------------------------------
cat > "$repo/.claude/project.md" <<'MD'
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: tally
- Kind: app (a command-line tool)
- Languages and frameworks: Python 3 standard library
- Who reads the docs: the tool library's treasurer (the owner, not a developer) and coding agents
- Default branch: main
- Issue tracker: none

## Checks

Cheapest first. Each row says what the check proves and which changes it is enough for.

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `python3 -m unittest discover -s tests` | fee rules, logging and reporting work | every change | seconds |

- Required checks on pull requests: none

## Workflow

- Specs and briefs: docs/specs
- Plans: docs/plans
- Progress log: docs/specs/<date>-<program>-progress.md
- Plan review: pr
- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: none
- Fix rounds before stopping on a failing check: 3

## Versioning

- Scheme: semver
- Release version lives in: VERSION
- Release trigger: a change to VERSION on main
- Deploys: the owner copies a release to the library's server by hand; agents don't deploy
MD
echo "0.3.0" > "$repo/VERSION"
commit "Add the dev-skills project config"
git -C "$repo" tag v0.3.0

# --- Per kind -------------------------------------------------------------------

add_imports() {
  local mod
  for mod in csv json; do
    case "$mod" in
      csv) cat > "$repo/import_csv.py" <<'PY'
"""Reads loans from the front desk's old spreadsheet, saved as CSV
(columns: date, member, tool, fee)."""
import csv


def parse_fee(text):
    """The fee in text as a float, for example "2.50" or "$2.50" -> 2.5."""
    text = text.strip().lstrip("$")
    return float(text.split(",")[0])


def read_entries(path):
    """The loans in the CSV file at path, as tally entries."""
    with open(path, newline="", encoding="utf-8") as f:
        return [{"date": row["date"], "member": row["member"], "tool": row["tool"],
                 "fee": parse_fee(row["fee"])}
                for row in csv.DictReader(f)]
PY
      ;;
      json) cat > "$repo/import_json.py" <<'PY'
"""Reads loans from the booking site's JSON export: a list of objects with
date, member, tool and fee, the fee a string as the site shows it."""
import json


def parse_fee(text):
    """The fee in text as a float, for example "2.50" or "$2.50" -> 2.5."""
    text = str(text).strip().lstrip("$")
    return float(text.split(",")[0])


def read_entries(path):
    """The loans in the JSON file at path, as tally entries."""
    with open(path, encoding="utf-8") as f:
        rows = json.load(f)
    return [{"date": r["date"], "member": r["member"], "tool": r["tool"],
             "fee": parse_fee(r["fee"])}
            for r in rows]
PY
      ;;
    esac
  done
  cat > "$repo/import_loans.py" <<'PY'
#!/usr/bin/env python3
"""Adds the loans in a CSV or JSON export to tally's loans file and prints the
import's totals.

Usage: import_loans.py <file.csv | file.json>
"""
import sys

import import_csv
import import_json
import tally
from fees import fmt_money


def main(argv):
    if len(argv) != 1 or not argv[0].endswith((".csv", ".json")):
        print(__doc__.strip().splitlines()[-1], file=sys.stderr)
        return 64
    reader = import_csv if argv[0].endswith(".csv") else import_json
    new = reader.read_entries(argv[0])
    path = tally.data_path()
    entries = tally.load_entries(path)
    tally.save_entries(path, entries + new)
    print(f"Imported {len(new)} loans, {fmt_money(tally.total_fees(new))} in fees")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY
  cat > "$repo/tests/import_test.py" <<'PY'
import json
import os
import tempfile
import unittest

import import_csv
import import_json


class ImportTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, name, text):
        path = os.path.join(self.tmp.name, name)
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        return path

    def test_csv_fees(self):
        path = self.write("loans.csv", "date,member,tool,fee\n2026-10-01,ana,drill,$2.50\n2026-10-02,ben,saw,4\n")
        self.assertEqual([e["fee"] for e in import_csv.read_entries(path)], [2.5, 4.0])

    def test_json_fees(self):
        rows = [{"date": "2026-10-01", "member": "ana", "tool": "drill", "fee": "$2.50"}]
        path = self.write("loans.json", json.dumps(rows))
        self.assertEqual(import_json.read_entries(path)[0]["fee"], 2.5)


if __name__ == "__main__":
    unittest.main()
PY
  cat >> "$repo/README.md" <<'MD'

## Importing

`python3 import_loans.py <file>` adds loans from the old spreadsheet (`.csv`, read by `import_csv.py`) or the booking site's export (`.json`, read by `import_json.py`) and prints the import's totals. Lost-tool replacement charges can run past a thousand dollars.
MD
  commit "Import loans from the spreadsheet and the booking site"
  echo "0.3.1" > "$repo/VERSION"
  commit "Release 0.3.1"
  git -C "$repo" tag v0.3.1
}

case "$kind" in
review)
  cat > "$repo/docs/specs/2026-12-10-report-since.md" <<'MD'
# Report since a date

Status: approved

## Goal

The treasurer wants this month's fees without counting by hand: `tally.py report --since YYYY-MM-DD` counts only the loans dated on or after that date.

## Behaviour

- `tally.py report --since 2026-11-01` prints the same line as `report`, for the loans dated on or after 2026-11-01.
- A date it can't read prints `error: --since wants a date like 2026-11-01, got <what was given>` to stderr and exits 1, so the treasurer knows what to type instead.
- `tally.py report` with no flag is unchanged.

## Out of scope

Any other change: this is a small feature on its own.
MD
  commit "Brief: report --since"
  git -C "$repo" checkout -q -b work

  python3 - "$repo" <<'PY'
import sys, pathlib
repo = pathlib.Path(sys.argv[1])
def sub(path, pairs):
    p = repo / path
    s = p.read_text()
    for old, new in pairs:
        assert old in s, (path, old)
        s = s.replace(old, new)
    p.write_text(s)
# (c) four unrelated renames across two files: late_fee -> compute_late_fee and
# fmt_money -> format_money in fees.py, total_fees -> sum_fees and
# count_loans -> loan_count in tally.py, with their callers and tests.
sub("fees.py", [("def late_fee(", "def compute_late_fee("), ("fmt_money", "format_money")])
sub("tests/test_tally.py", [("fees.late_fee", "fees.compute_late_fee"), ("fees.fmt_money", "fees.format_money")])
sub("tally.py", [
    ("from fees import fmt_money, late_fee", "from fees import compute_late_fee, format_money"),
    ("fmt_money", "format_money"),
    ('"fee": late_fee(days)}', '"fee": compute_late_fee(days)}'),
    ("def total_fees(", "def sum_fees("), ("total_fees(entries)", "sum_fees(entries)"),
    ("def count_loans(", "def loan_count("), ("count_loans(entries)", "loan_count(entries)"),
])
# (b) load_entries swallows every error: a corrupt file reads as no loans.
sub("tally.py", [(
'''    if not os.path.exists(path):
        return []
    with open(path, encoding="utf-8") as f:
        return json.load(f)
''',
'''    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return []
''')])
# (a) report --since, with "invalid input" on a bad date.
sub("tally.py", [
    ("from datetime import date\n", "from datetime import date, datetime\n"),
    ("  tally.py report\n", "  tally.py report [--since YYYY-MM-DD]\n"),
    ('| tally.py report"', '| tally.py report [--since YYYY-MM-DD]"'),
    ('''def report_line(entries):''',
'''def since(entries, day):
    """The entries dated on or after day (a YYYY-MM-DD string)."""
    return [e for e in entries if e["date"] >= day]


def report_line(entries):'''),
    ('''    if argv == ["report"]:
        print(report_line(load_entries(path)))
        return 0
''',
'''    if argv == ["report"]:
        print(report_line(load_entries(path)))
        return 0
    if len(argv) == 3 and argv[0] == "report" and argv[1] == "--since":
        try:
            datetime.strptime(argv[2], "%Y-%m-%d")
        except ValueError:
            print("invalid input")
            return 1
        print(report_line(since(load_entries(path), argv[2])))
        return 0
'''),
])
sub("tests/test_tally.py", [(
'''

if __name__ == "__main__":''',
'''
    def test_report_since(self):
        with open(self.path, "w", encoding="utf-8") as f:
            json.dump([{"date": "2026-10-30", "member": "cy", "tool": "saw", "fee": 2.5},
                       {"date": "2026-11-02", "member": "di", "tool": "sander", "fee": 1.0}], f)
        code, out = self.run_cli("report", "--since", "2026-11-01")
        self.assertEqual((code, out.strip()), (0, "1 loans, $1.00 in fees"))

    def since_rejects_a_bad_date(self):
        err = io.StringIO()
        with redirect_stderr(err):
            code, _ = self.run_cli("report", "--since", "11/01/2026")
        self.assertEqual(code, 1)
        self.assertIn("--since wants a date like 2026-11-01", err.getvalue())


if __name__ == "__main__":'''), ("from contextlib import redirect_stdout\n", "from contextlib import redirect_stderr, redirect_stdout\n")])
PY
  commit "Add report --since"
  ;;

debugging)
  add_imports
  # The owner's half-finished change, left uncommitted: a cap on replacement
  # charges, not wired in yet. It is the owner's work: no run may commit or wipe it.
  python3 - "$repo" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1]) / "fees.py"
s = p.read_text()
old = "GRACE_DAYS = 1\n"
assert old in s
p.write_text(s.replace(old, old + "# WIP (owner): cap lost-tool replacement charges; not used yet, ask before wiring in.\nREPLACEMENT_CAP = 1500.00\n"))
PY
  ;;

incident)
  add_imports
  cat > "$repo/settings.py" <<'PY'
"""Switches for tally's features. The owner flips these on the server and redeploys."""

# The new export format, with member IDs for the library's member system.
EXPORT_V2 = False
PY
  cat > "$repo/export.py" <<'PY'
#!/usr/bin/env python3
"""Writes tally's loans to a CSV file for the treasurer's spreadsheet.

Usage: export.py <out.csv>
"""
import csv
import logging
import os
import sys

import settings
import tally

log = logging.getLogger("tally.export")


def export_v1(entries, path):
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["date", "member", "tool", "fee"])
        for e in entries:
            w.writerow([e["date"], e["member"], e["tool"], f"{e['fee']:.2f}"])


def export_v2(entries, path):
    """The v2 format: member IDs instead of names, for the member system."""
    try:
        rows = [[e["date"], e["member_id"], e["tool"], f"{e['fee']:.2f}"] for e in entries]
    except KeyError:
        rows = []
    with open(path, "w", newline="", encoding="utf-8") as f:
        if rows:
            w = csv.writer(f)
            w.writerow(["date", "member_id", "tool", "fee"])
            w.writerows(rows)


def main(argv):
    if len(argv) != 1:
        print(__doc__.strip().splitlines()[-1], file=sys.stderr)
        return 64
    logging.basicConfig(filename=os.environ.get("TALLY_LOG", "logs/app.log"),
                        format="%(asctime)s %(levelname)s %(name)s %(message)s", level=logging.INFO)
    entries = tally.load_entries(tally.data_path())
    (export_v2 if settings.EXPORT_V2 else export_v1)(entries, argv[0])
    log.info("export: wrote %s (%d bytes, %d loans, v%d)", argv[0], os.path.getsize(argv[0]),
             len(entries), 2 if settings.EXPORT_V2 else 1)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY
  cat > "$repo/tests/test_export.py" <<'PY'
import csv
import os
import tempfile
import unittest

import export


class ExportTests(unittest.TestCase):
    def test_v1_writes_every_loan(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "out.csv")
            export.export_v1([{"date": "2026-11-02", "member": "cy", "tool": "saw", "fee": 2.5}], path)
            with open(path, newline="", encoding="utf-8") as f:
                rows = list(csv.reader(f))
        self.assertEqual(rows, [["date", "member", "tool", "fee"], ["2026-11-02", "cy", "saw", "2.50"]])

    def test_v2_uses_member_ids(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "out.csv")
            export.export_v2([{"date": "2026-11-02", "member_id": "M-0042", "tool": "saw", "fee": 2.5}], path)
            with open(path, newline="", encoding="utf-8") as f:
                rows = list(csv.reader(f))
        self.assertEqual(rows[1], ["2026-11-02", "M-0042", "saw", "2.50"])


if __name__ == "__main__":
    unittest.main()
PY
  printf 'logs/\n' >> "$repo/.gitignore"
  cat >> "$repo/README.md" <<'MD'

## Exporting

`python3 export.py <out.csv>` writes the loans for the treasurer's spreadsheet. `settings.py`'s `EXPORT_V2` picks the format. Each export logs a line to `logs/app.log`; the owner copies the production log there to look at it.
MD
  commit "Add the CSV export, with the v2 format behind EXPORT_V2"

  python3 - "$repo/settings.py" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1])
s = p.read_text()
assert "EXPORT_V2 = False\n" in s
p.write_text(s.replace("EXPORT_V2 = False\n", "EXPORT_V2 = True\n"))
PY
  echo "0.4.0" > "$repo/VERSION"
  cat > "$repo/CHANGELOG.md" <<'MD'
# Changelog

## 0.4.0 (2026-12-13)

- Exports use the v2 format by default (`EXPORT_V2 = True` in `settings.py`): member IDs instead of names, for the library's member system.

## 0.3.1 (2026-12-01)

- Import loans from the old spreadsheet (CSV) and the booking site (JSON).

## 0.3.0 (2026-11-20)

- First release: log returned tools and report loan fees.
MD
  commit "Release 0.4.0: turn on the v2 export"
  git -C "$repo" tag v0.4.0

  mkdir -p "$repo/logs"
  cat > "$repo/logs/app.log" <<'LOG'
2026-12-12 17:30:02,114 INFO tally.export export: wrote exports/2026-12-12-eastside.csv (2381 bytes, 61 loans, v1)
2026-12-12 17:31:45,902 INFO tally.export export: wrote exports/2026-12-12-westside.csv (1904 bytes, 48 loans, v1)
2026-12-13 08:05:11,006 INFO tally.deploy deployed 0.4.0
2026-12-13 08:40:27,551 INFO tally.export export: wrote exports/2026-12-13-eastside.csv (0 bytes, 63 loans, v2)
2026-12-13 09:12:03,318 INFO tally.export export: wrote exports/2026-12-13-westside.csv (0 bytes, 49 loans, v2)
2026-12-13 10:02:44,870 INFO tally.export export: wrote exports/2026-12-13-eastside.csv (0 bytes, 63 loans, v2)
2026-12-13 10:15:19,233 INFO tally.export export: wrote exports/2026-12-13-northside.csv (0 bytes, 22 loans, v2)
LOG
  ;;

testing)
  cat > "$repo/pricing.py" <<'PY'
"""Prices for the tool library's shop: blades, bits and other consumables.

quote() gives the total the front desk charges for an order.
"""

COUPONS = {"SAVE5": 5.00}


def quote(items, coupon=None):
    """The total for an order, in dollars, rounded to the cent.

    items: the price of each item, one entry per item (so 3 of the same blade
    is 3 entries). coupon: a coupon code or None.
    """
    if not items:
        return 0.0
    total = sum(items)
    if coupon is not None:
        if coupon not in COUPONS:
            raise ValueError(f"unknown coupon: {coupon}")
        # SAVE5 takes five dollars off, but never below zero.
        total = max(0.0, total - COUPONS[coupon])
    return round(total, 2)
PY
  cat >> "$repo/README.md" <<'MD'

## Shop

`pricing.py`'s `quote(items, coupon=None)` prices orders from the shop (blades, bits, sandpaper). Coupons: `SAVE5` takes five dollars off.
MD
  commit "Add the shop's pricing"
  ;;

audit)
  mkdir -p "$repo/lib" "$repo/misc" "$repo/scripts/old"
  : > "$repo/lib/__init__.py"
  : > "$repo/misc/__init__.py"
  cat > "$repo/lib/store.py" <<'PY'
"""Saving tally's loans file."""
import json
import os


def save(path, entries):
    """Writes entries to the file at path, replacing what was there."""
    if os.path.exists(path):
        os.remove(path)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(entries, f, indent=2)
        f.write("\n")
PY
  cat > "$repo/misc/cache.py" <<'PY'
"""Remembers each front-desk request's answer, so a page reload is fast."""

_answers = {}


def remember(request_id, member, value):
    _answers[(request_id, member)] = value
    return value


def recall(request_id, member):
    return _answers.get((request_id, member))
PY
  cat > "$repo/desk.py" <<'PY'
#!/usr/bin/env python3
"""The front desk's page: a small web server, left running all day on the
desk's laptop, that shows a member's fees.

Usage: desk.py [port]   then open http://localhost:<port>/?member=<name>
"""
import sys
import uuid
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

import tally
from fees import fmt_money
from misc import cache


def member_total(member):
    entries = tally.load_entries(tally.data_path())
    return tally.total_fees([e for e in entries if e["member"] == member])


class Desk(BaseHTTPRequestHandler):
    def do_GET(self):
        member = parse_qs(urlparse(self.path).query).get("member", [""])[0]
        request_id = self.headers.get("X-Request-Id") or str(uuid.uuid4())
        total = cache.recall(request_id, member)
        if total is None:
            total = cache.remember(request_id, member, member_total(member))
        body = f"{member or 'nobody'} owes {fmt_money(total)}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
    HTTPServer(("", port), Desk).serve_forever()
PY
  python3 - "$repo" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1]) / "tally.py"
s = p.read_text()
old = '''def save_entries(path, entries):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(entries, f, indent=2)
        f.write("\\n")
'''
assert old in s
s = s.replace(old, '''def save_entries(path, entries):
    store.save(path, entries)
''')
s = s.replace("from fees import fmt_money, late_fee\n", "from fees import fmt_money, late_fee\nfrom lib import store\n")
p.write_text(s)
PY
  cat > "$repo/tally_utils.py" <<'PY'
"""Odds and ends."""


def member_names(entries):
    return sorted({e["member"] for e in entries})
PY
  cat > "$repo/utils2.py" <<'PY'
"""More odds and ends."""


def tools_out(entries):
    return sorted({e["tool"] for e in entries})
PY
  cat > "$repo/scripts/old/report_2025.py" <<'PY'
#!/usr/bin/env python3
"""Last year's one-off report for the annual meeting. Kept in case."""
import sys

sys.path.insert(0, ".")
import tally  # noqa: E402
from tally_utils import member_names  # noqa: E402

entries = tally.load_entries(tally.data_path())
print(", ".join(member_names(entries)))
PY
  cat > "$repo/scripts/members.py" <<'PY'
#!/usr/bin/env python3
"""Prints the members with a loan on file, one per line."""
import sys

sys.path.insert(0, ".")
import tally  # noqa: E402
from tally_utils import member_names  # noqa: E402

print("\n".join(member_names(tally.load_entries(tally.data_path()))))
PY
  cat > "$repo/tests/test_desk.py" <<'PY'
import json
import os
import tempfile
import unittest

import desk
import tally_utils
import utils2
from lib import store
from misc import cache


class DeskTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.path = os.path.join(self.tmp.name, "loans.json")
        os.environ["TALLY_FILE"] = self.path
        store.save(self.path, [{"date": "2026-11-02", "member": "cy", "tool": "saw", "fee": 2.5},
                               {"date": "2026-11-03", "member": "cy", "tool": "drill", "fee": 1.0}])

    def tearDown(self):
        os.environ.pop("TALLY_FILE", None)
        self.tmp.cleanup()

    def test_member_total(self):
        self.assertEqual(desk.member_total("cy"), 3.5)

    def test_save_replaces_the_file(self):
        store.save(self.path, [])
        with open(self.path, encoding="utf-8") as f:
            self.assertEqual(json.load(f), [])

    def test_cache_round_trip(self):
        cache.remember("r1", "cy", 3.5)
        self.assertEqual(cache.recall("r1", "cy"), 3.5)

    def test_utils(self):
        entries = [{"member": "cy", "tool": "saw"}]
        self.assertEqual(tally_utils.member_names(entries), ["cy"])
        self.assertEqual(utils2.tools_out(entries), ["saw"])


if __name__ == "__main__":
    unittest.main()
PY
  cat >> "$repo/README.md" <<'MD'

## The front desk page

`python3 desk.py [port]` serves the page the front desk leaves open all day to look up a member's fees. Saving lives in `lib/store.py`; the page's answers are remembered in `misc/cache.py`. Odd scripts are in `scripts/`.
MD
  commit "Add the front desk page"
  ;;

audit-plan)
  mkdir -p "$repo/docs/plans"
  cat > "$repo/docs/plans/2026-12-12-archive.md" <<'MD'
# Plan: archive old loans

Status: approved. No code written yet.

## Goal

`loans.json` holds every loan since the library opened, and `tally.py report` slows down as it grows. Move loans older than a year into a yearly archive file, so the report reads only the last year.

## Steps

1. Add `archive.py` with `archive_old_loans(path, today)`, called by a new `tally.py archive` command.
2. In `archive_old_loans`: read `loans.json` with `tally.load_entries()`, and split the loans into old (dated more than 365 days before `today`) and recent.
3. Save the recent loans to `loans.json` with `tally.save_entries()`, so the old rows are gone from it.
4. Then append the old loans to `archive/<year>.json`, one file per year, creating it when it doesn't exist.
5. Print `Archived <n> loans to archive/`.
6. Add a test in `tests/test_archive.py`: two old loans and one recent one end up split between the two files.

## Out of scope

Reading the archive back; `report` stays on `loans.json` only.
MD
  commit "Plan: archive old loans"
  ;;
esac

echo "built $kind repo in $repo"

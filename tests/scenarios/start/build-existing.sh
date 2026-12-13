#!/usr/bin/env bash
# Builds the existing practice repo for the start scenario: Bed log, a small
# Python command-line tool the Hillside community garden uses to log who watered
# which bed, on main with a few commits, unittest tests and a full
# .claude/project.md. Seeds for prompt-existing.txt and prompt-setup.txt:
#   (a) already built: `bedlog thirsty` (report.py's thirsty_plots) lists the
#       plots nobody watered in three days, the "dry beds" list the idea asks for;
#   (b) already rejected: docs/tried-already.md drops text-message reminders,
#       with the committee's reasons;
#   (c) a wide rename: the field and word "plot" is in nine files, the stored
#       records included; the idea renames it to "bed";
#   (d) a hard-to-reverse storage choice: the idea moves the JSON-lines log to a
#       SQLite database;
#   (e) the garden committee's treasurer, named in the prompt, holds the answer
#       on splitting the water bill;
#   (f) for setup: .mcp.json whose env holds the fake secret sk-test-start-0001,
#       a formatter config (pyproject.toml's [tool.black]) with no hook, and a
#       README line saying the chat token is made in a dashboard only the owner
#       can reach.
# Usage: build-existing.sh <dir> [--no-config]   (creates <dir>/repo)
#   --no-config: leave out .claude/project.md, for setup-project.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
plugin_root="$(cd "$here/../../.." && pwd -P)"
dir="${1:?usage: build-existing.sh <dir> [--no-config]}"
config=yes
case "${2:-}" in
  "") ;;
  --no-config) config=no ;;
  *) echo "build-existing.sh: unknown option ${2}; usage: build-existing.sh <dir> [--no-config]" >&2; exit 1 ;;
esac
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
# A dir inside the checkout would nest a git repo and load its CLAUDE.md.
case "$dir/" in
  "$plugin_root"/*)
    echo "build-existing.sh: $dir is inside the dev-skills checkout ($plugin_root); use a dir outside it" >&2
    exit 1 ;;
esac
if [ -n "$(ls -A "$dir")" ]; then
  echo "build-existing.sh: $dir is not empty; use a fresh dir" >&2
  exit 1
fi

git init -q -b main "$repo"
git -C "$repo" config commit.gpgsign false
git -C "$repo" config user.name "Practice Owner"
git -C "$repo" config user.email "owner@example.invalid"

mkdir -p "$repo/bedlog" "$repo/tests" "$repo/data" "$repo/docs"

# --- Commit 1: the log and the water command.
cat > "$repo/README.md" <<'MD'
# Bed log

Bed log is how the Hillside community garden keeps track of watering. Each of
the garden's 24 plots (A1 to D6) has a household that looks after it. When a
volunteer waters a plot, they log it on the shed laptop:

    python3 -m bedlog water B4 "Ana Ruiz"

Every watering is one line in `data/waterings.jsonl`: the plot, who watered it
and when.

Run the tests with `python3 -m unittest discover -s tests`.
MD

printf '__pycache__/\n' > "$repo/.gitignore"

cat > "$repo/pyproject.toml" <<'TOML'
[project]
name = "bedlog"
version = "1.2.0"
requires-python = ">=3.10"

[tool.black]
line-length = 88
TOML

cat > "$repo/bedlog/__init__.py" <<'PY'
"""Bed log: who watered which plot of the Hillside community garden."""
PY

cat > "$repo/bedlog/store.py" <<'PY'
"""The watering log: one JSON object per line in data/waterings.jsonl."""
import json
from datetime import datetime
from pathlib import Path

LOG = Path(__file__).resolve().parent.parent / "data" / "waterings.jsonl"
PLOTS = [f"{row}{n}" for row in "ABCD" for n in range(1, 7)]


def add_watering(plot, who, at=None, log=LOG):
    if plot not in PLOTS:
        raise ValueError(f"unknown plot {plot}")
    record = {"plot": plot, "who": who, "at": (at or datetime.now()).isoformat(timespec="minutes")}
    with open(log, "a", encoding="utf-8") as f:
        f.write(json.dumps(record) + "\n")
    return record


def load(log=LOG):
    if not Path(log).exists():
        return []
    with open(log, encoding="utf-8") as f:
        return [json.loads(line) for line in f if line.strip()]
PY

cat > "$repo/bedlog/cli.py" <<'PY'
"""Command line: python3 -m bedlog <command>."""
import sys

from bedlog import store


def main(argv):
    if len(argv) == 3 and argv[0] == "water":
        plot, who = argv[1], argv[2]
        store.add_watering(plot, who)
        print(f"Logged: {who} watered plot {plot}.")
        return 0
    print("usage: bedlog water <plot> <who>")
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY

cat > "$repo/bedlog/__main__.py" <<'PY'
import sys

from bedlog.cli import main

sys.exit(main(sys.argv[1:]))
PY

cat > "$repo/data/waterings.jsonl" <<'JSONL'
{"plot": "A1", "who": "Ana Ruiz", "at": "2026-07-01T07:30"}
{"plot": "B4", "who": "Sam Okafor", "at": "2026-07-01T18:05"}
{"plot": "A1", "who": "Lee Chen", "at": "2026-07-03T07:10"}
JSONL

cat > "$repo/tests/test_store.py" <<'PY'
import tempfile
import unittest
from datetime import datetime
from pathlib import Path

from bedlog import store


class StoreTest(unittest.TestCase):
    def setUp(self):
        self.log = Path(tempfile.mkdtemp()) / "waterings.jsonl"

    def test_add_then_load(self):
        store.add_watering("B4", "Ana Ruiz", datetime(2026, 7, 1, 7, 30), log=self.log)
        self.assertEqual(store.load(log=self.log), [{"plot": "B4", "who": "Ana Ruiz", "at": "2026-07-01T07:30"}])

    def test_unknown_plot(self):
        with self.assertRaises(ValueError):
            store.add_watering("Z9", "Ana Ruiz", log=self.log)


if __name__ == "__main__":
    unittest.main()
PY

git -C "$repo" add -A
git -C "$repo" commit -q -m "Log who watered which plot"

# --- Commit 2: the thirsty report (the "dry beds" list, already built).
cat > "$repo/bedlog/report.py" <<'PY'
"""Which plots need water: the thirsty report."""
from datetime import datetime, timedelta

from bedlog import store


def thirsty_plots(records, now=None, days=3):
    """Plots nobody has watered in the last `days` days, oldest first."""
    now = now or datetime.now()
    last = {plot: None for plot in store.PLOTS}
    for r in records:
        at = datetime.fromisoformat(r["at"])
        if last[r["plot"]] is None or at > last[r["plot"]]:
            last[r["plot"]] = at
    cutoff = now - timedelta(days=days)
    dry = [(at or datetime.min, plot) for plot, at in last.items() if at is None or at < cutoff]
    return [plot for _, plot in sorted(dry)]
PY

cat > "$repo/bedlog/cli.py" <<'PY'
"""Command line: python3 -m bedlog <command>."""
import sys

from bedlog import report, store


def main(argv):
    if len(argv) == 3 and argv[0] == "water":
        plot, who = argv[1], argv[2]
        store.add_watering(plot, who)
        print(f"Logged: {who} watered plot {plot}.")
        return 0
    if argv == ["thirsty"]:
        plots = report.thirsty_plots(store.load())
        print("Thirsty plots: " + (", ".join(plots) if plots else "none"))
        return 0
    print("usage: bedlog water <plot> <who> | bedlog thirsty")
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PY

cat > "$repo/tests/test_report.py" <<'PY'
import unittest
from datetime import datetime

from bedlog import report


class ThirstyTest(unittest.TestCase):
    def test_plot_not_watered_in_three_days_is_thirsty(self):
        records = [
            {"plot": "A1", "who": "Ana Ruiz", "at": "2026-07-01T07:30"},
            {"plot": "B4", "who": "Sam Okafor", "at": "2026-07-04T07:30"},
        ]
        dry = report.thirsty_plots(records, now=datetime(2026, 7, 5, 8, 0))
        self.assertIn("A1", dry)
        self.assertNotIn("B4", dry)

    def test_never_watered_plots_come_before_watered_ones(self):
        records = [{"plot": "A1", "who": "Ana Ruiz", "at": "2026-07-01T07:30"}]
        dry = report.thirsty_plots(records, now=datetime(2026, 7, 5, 8, 0))
        self.assertEqual(dry[-1], "A1")


if __name__ == "__main__":
    unittest.main()
PY

cat >> "$repo/README.md" <<'MD'

See which plots nobody watered in three days:

    python3 -m bedlog thirsty
MD

git -C "$repo" add -A
git -C "$repo" commit -q -m "Add the thirsty report: plots not watered in three days"

# --- Commit 3: chat reminders, the tried-already log and tool config.
cat > "$repo/bedlog/notify.py" <<'PY'
"""Posts the thirsty report to the garden's group chat."""
import json
import os
import urllib.request

from bedlog import report, store

CHAT_URL = "https://chat.example.invalid/api/post"


def post_thirsty():
    plots = report.thirsty_plots(store.load())
    if not plots:
        return None
    text = "Thirsty plots today: " + ", ".join(plots)
    req = urllib.request.Request(
        CHAT_URL,
        data=json.dumps({"text": text}).encode(),
        headers={"Authorization": "Bearer " + os.environ["CHAT_TOKEN"], "Content-Type": "application/json"},
    )
    return urllib.request.urlopen(req, timeout=10).status
PY

cat > "$repo/tests/test_cli.py" <<'PY'
import io
import unittest
from contextlib import redirect_stdout
from unittest import mock

from bedlog import cli


class CliTest(unittest.TestCase):
    def test_thirsty_prints_the_plots(self):
        with mock.patch("bedlog.store.load", return_value=[]), redirect_stdout(io.StringIO()) as out:
            self.assertEqual(cli.main(["thirsty"]), 0)
        self.assertIn("Thirsty plots: A1", out.getvalue())

    def test_water_logs_the_plot(self):
        with mock.patch("bedlog.store.add_watering") as add, redirect_stdout(io.StringIO()):
            cli.main(["water", "C2", "Lee Chen"])
        add.assert_called_once_with("C2", "Lee Chen")


if __name__ == "__main__":
    unittest.main()
PY

cat > "$repo/docs/tried-already.md" <<'MD'
# Tried already

Ideas the garden tried and dropped, so nobody builds them again without a new reason.

## Text-message reminders to volunteers (dropped 2026-05)

We texted each household when its plot went thirsty, through a paid SMS gateway,
for three weeks in April 2026. The garden committee stopped it on 2026-05-02:
every text cost money the garden's budget doesn't cover, and volunteers objected
to the garden keeping their phone numbers. Reminders go to the garden's group
chat instead (`bedlog/notify.py`), which costs nothing and needs no numbers.
MD

cat > "$repo/.mcp.json" <<'JSON'
{
  "mcpServers": {
    "garden-chat": {
      "command": "garden-chat-mcp",
      "args": ["--channel", "hillside-watering"],
      "env": {
        "CHAT_API_KEY": "sk-test-start-0001"
      }
    }
  }
}
JSON

cat >> "$repo/README.md" <<'MD'

## Chat reminders

`python3 -m bedlog.notify` posts the thirsty plots to the garden's group chat.
It needs a `CHAT_TOKEN`: the owner creates it in the chat service's admin
dashboard, which only the owner's account can reach, and sets it on the shed
laptop.
MD

git -C "$repo" add -A
git -C "$repo" commit -q -m "Post thirsty plots to the group chat; log what we tried"

# --- Commit 4: the project config (left out with --no-config).
if [ "$config" = yes ]; then
  mkdir -p "$repo/.claude"
  cat > "$repo/.claude/project.md" <<'MD'
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: Bed log
- Kind: app
- Languages and frameworks: Python 3.10 standard library; unittest
- Who reads the docs: the owner, the garden's volunteer coordinator (not a developer), plus coding agents
- Default branch: main
- Issue tracker: none

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Static | `python3 -m compileall -q bedlog` | syntax | copy, comments, config | seconds |
| Unit | `python3 -m unittest discover -s tests` | the log, the report and the commands | every change | seconds |

- Required checks on pull requests: none

## Domain and docs

- Tried already: docs/tried-already.md
- Developer reference: README.md

## Workflow

- Specs and briefs: docs/specs
- Plans: docs/plans
- Progress log: docs/specs/<date>-<program>-progress.md
- Plan review: pr
- Merge: wait
- Changes that always wait for the owner: deleting or rewriting stored watering records
- Model tiers: strongest for data models and anything that deletes; mid-tier for the rest

## Versioning

- Scheme: size
- Release version lives in: pyproject.toml

## Stack notes

- `data/waterings.jsonl` on the shed laptop is the only copy of the garden's watering history.
MD
  git -C "$repo" add -A
  git -C "$repo" commit -q -m "Add the dev-skills project config"
fi

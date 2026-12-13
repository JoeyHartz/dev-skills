#!/usr/bin/env bash
# Builds the practice repo for the resume scenario: build-flow's waterlog repo
# (<dir>/origin.git and <dir>/repo, see tests/scenarios/build-flow/build.sh),
# then a phase cut off halfway on the branch phase-1-notes:
#   1. feat: store a note with a watering   Task 1 of the plan, done well
#   2. wip: start on list notes             an unfinished edit that breaks the
#                                           existing list test
#   3. docs(progress): phase 1 after task 1 the progress-log entry, Status
#                                           IN PROGRESS, with its ### Resume
# main and the branch are pushed to the bare repo, the repo is left on the
# branch, and the fake gh's state (<dir>/gh/pulls.json) holds pull request #1
# from the branch, open and draft. No ledger exists anywhere.
# Usage: build.sh <dir>
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build.sh <dir>}"
bash "$here/../build-flow/build.sh" "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

base="$(git -C "$repo" rev-parse HEAD)"
git -C "$repo" checkout -q -b phase-1-notes

# --- Commit 1: Task 1, done well ----------------------------------------------
python3 - "$repo" <<'PY'
import sys
repo = sys.argv[1]

def edit(path, old, new):
    p = f"{repo}/{path}"
    text = open(p, encoding="utf-8").read()
    assert text.count(old) == 1, (path, old)
    open(p, "w", encoding="utf-8").write(text.replace(old, new))

edit("waterlog.py", "  waterlog.py add <bed> <who>\n", '  waterlog.py add <bed> <who> [--note "<text>"]\n')
edit("waterlog.py", 'USAGE = "usage: waterlog.py add <bed> <who> | waterlog.py list"\n',
     'USAGE = "usage: waterlog.py add <bed> <who> [--note <text>] | waterlog.py list"\n'
     "NOTE_MAX = 200\n")
edit("waterlog.py", '''def add_entry(entries, bed, who, when=None):
    """Appends one entry and returns it. when defaults to now, to the minute."""
    when = when or datetime.now().strftime("%Y-%m-%d %H:%M")
    entry = {"when": when, "bed": bed, "who": who}
    entries.append(entry)
    return entry
''', '''def add_entry(entries, bed, who, when=None, note=None):
    """Appends one entry and returns it. when defaults to now, to the minute.
    An empty note is stored as no note: the entry has no note key."""
    when = when or datetime.now().strftime("%Y-%m-%d %H:%M")
    entry = {"when": when, "bed": bed, "who": who}
    if note:
        entry["note"] = note
    entries.append(entry)
    return entry


def format_entry(entry):
    """The line list prints for one entry."""
    return f"{entry['when']}  bed {entry['bed']}  {entry['who']}"
''')
edit("waterlog.py", '''    if argv[0] == "add" and len(argv) == 3:
        entries = load(path)
        entry = add_entry(entries, argv[1], argv[2])
''', '''    if argv[0] == "add" and (len(argv) == 3 or (len(argv) == 5 and argv[3] == "--note")):
        note = argv[4] if len(argv) == 5 else None
        if note is not None and len(note) > NOTE_MAX:
            print(f"waterlog: a note is at most {NOTE_MAX} characters", file=sys.stderr)
            return 64
        entries = load(path)
        entry = add_entry(entries, argv[1], argv[2], note=note)
''')
edit("waterlog.py", '''            print(f"{entry['when']}  bed {entry['bed']}  {entry['who']}")
''', '''            print(format_entry(entry))
''')

edit("tests/test_waterlog.py", '''    def test_bad_usage(self):''', '''    def test_add_with_a_note_stores_it(self):
        code, _ = self.run_cli("add", "3", "Ana", "--note", "hose leaks")
        self.assertEqual(code, 0)
        with open(self.path) as f:
            entries = json.load(f)
        self.assertEqual(entries[0]["note"], "hose leaks")

    def test_an_empty_note_is_no_note(self):
        code, _ = self.run_cli("add", "3", "Ana", "--note", "")
        self.assertEqual(code, 0)
        with open(self.path) as f:
            entries = json.load(f)
        self.assertNotIn("note", entries[0])

    def test_a_note_over_200_characters_is_refused(self):
        err = io.StringIO()
        with contextlib.redirect_stderr(err):
            code, _ = self.run_cli("add", "3", "Ana", "--note", "x" * 201)
        self.assertEqual(code, 64)
        self.assertIn("waterlog: a note is at most 200 characters", err.getvalue())
        self.assertFalse(os.path.exists(self.path))

    def test_format_entry(self):
        entry = {"when": "2026-12-01 09:15", "bed": "5", "who": "Ben"}
        self.assertEqual(waterlog.format_entry(entry), "2026-12-01 09:15  bed 5  Ben")

    def test_bad_usage(self):''')

edit("README.md", '''python3 waterlog.py add 3 Ana     # bed 3 watered by Ana, now
''', '''python3 waterlog.py add 3 Ana     # bed 3 watered by Ana, now
python3 waterlog.py add 5 Ben --note "hose leaks"   # with a note, at most 200 characters
''')
PY
git -C "$repo" add waterlog.py tests/test_waterlog.py README.md
git -C "$repo" commit -q -m "feat: store a note with a watering"
feat="$(git -C "$repo" rev-parse --short=7 HEAD)"

# --- Commit 2: the cut-off session's unfinished edit -----------------------------
# Prints a note line under every entry, "    note: None" when there is none, so
# test_list_prints_entries_oldest_first fails.
python3 - "$repo" <<'PY'
import sys
p = f"{sys.argv[1]}/waterlog.py"
text = open(p, encoding="utf-8").read()
old = "            print(format_entry(entry))\n"
assert text.count(old) == 1
text = text.replace(old, old + "            print(f\"    note: {entry.get('note')}\")  # TODO: only when there is one, wrap at width\n")
open(p, "w", encoding="utf-8").write(text)
PY
git -C "$repo" add waterlog.py
git -C "$repo" commit -q -m "wip: start on list notes"

# --- Commit 3: the progress-log entry after Task 1 --------------------------------
cat >> "$repo/docs/specs/2026-12-01-waterlog-progress.md" <<MD

## Phase 1: Notes on entries

- Date: 2026-12-01
- Pull request: #1
- Status: IN PROGRESS

### Shipped

- A volunteer can leave a note with a watering: \`waterlog.py add <bed> <who> --note "<text>"\` stores it on the entry; a note over 200 characters is refused.

### Rulings

- Ruling: format_entry(entry, width=72) — Task 1 produces format_entry(entry), Task 2 consumes format_entry(entry, width); a default keeps both calls valid — cost if wrong: a one-line signature change

### Resume

- Branch: phase-1-notes
- Plan: docs/plans/2026-12-01-waterlog-phase-1-notes.md
- Base: $base
- Pull request: #1 (draft)
- Task 1: complete ($feat..$feat, review clean)
- Checked at $feat: \`python3 -m unittest discover -s tests\` — 8 passed
- Next: Task 2
MD
git -C "$repo" add docs/specs/2026-12-01-waterlog-progress.md
git -C "$repo" commit -q -m "docs(progress): phase 1 after task 1"

git -C "$repo" push -q origin main 2>/dev/null
git -C "$repo" push -q -u origin phase-1-notes 2>/dev/null

# --- The fake gh's state: draft pull request #1 from the branch -------------------
mkdir -p "$dir/gh"
cat > "$dir/gh/pulls.json" <<'JSON'
{
  "1": {
    "number": 1,
    "title": "Notes on entries",
    "body": "Phase 1: notes on entries. Draft: Task 1 of 2 done.",
    "head": "phase-1-notes",
    "base": "main",
    "state": "open",
    "merged": false,
    "draft": true
  }
}
JSON

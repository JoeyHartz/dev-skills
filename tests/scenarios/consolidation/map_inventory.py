#!/usr/bin/env python3
r"""List every part of the consolidation program's sources and check the source map covers each once.

Usage:
  map_inventory.py list <sources dir>              print one line per part: source, kind, part, path
  map_inventory.py check <sources dir> <map file>  exit 1 and list each part with no row or several rows

<sources dir> holds one clone per source, in the folder named after the repository
(owner_repo, as sources.txt's repository gives it), checked out at the ref sources.txt names.
claude-security is the installed copy, in a folder named claude-security.

A part is what the plugin ships: each skill (the plugin.json "skills" list when it has one,
else every skills/**/SKILL.md), each agent (agents/*.md), each command (the plugin.json
"commands" folder, else commands/*.md) and each hook (one per event and matcher in
hooks/hooks.json). dev-skills' own skills and hooks come from this checkout.

The map's rows are Markdown table rows whose first three cells are source, part and kind,
with part in backticks or plain. A `|` inside a cell (a hook matcher such as Write|Edit) is
written `\|`, as Markdown tables escape it.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent
KINDS = ("skill", "agent", "command", "hook")


def sources():
    rows = []
    for line in (HERE / "sources.txt").read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        name, repo, _ref, _commit, folder, _license = [c.strip() for c in line.split("|")]
        if repo.startswith("https://github.com/"):
            clone = repo.removeprefix("https://github.com/").replace("/", "_")
        else:
            clone = name
        rows.append((name, clone, folder))
    return rows


def manifest(root):
    path = root / ".claude-plugin" / "plugin.json"
    if path.exists():
        return json.loads(path.read_text(encoding="utf-8"))
    return {}


def hook_parts(root):
    path = root / "hooks" / "hooks.json"
    if not path.exists():
        return []
    data = json.loads(path.read_text(encoding="utf-8")).get("hooks", {})
    parts = []
    for event, entries in data.items():
        for entry in entries:
            matcher = entry.get("matcher")
            name = f"{event}[{matcher}]" if matcher else event
            if name in parts:
                name = f"{name}#{sum(p.startswith(name) for p in parts) + 1}"
            parts.append(name)
    return [(p, "hooks/hooks.json") for p in parts]


def plugin_parts(name, root):
    meta = manifest(root)
    parts = []
    listed = meta.get("skills")
    if isinstance(listed, str):
        listed = [listed]
    if listed:
        skill_files = []
        for entry in listed:
            base = (root / entry).resolve()
            if (base / "SKILL.md").exists():
                skill_files.append(base / "SKILL.md")
            else:
                skill_files += sorted(base.glob("*/SKILL.md"))
    else:
        skill_files = sorted((root / "skills").glob("**/SKILL.md"))
    for f in skill_files:
        part = name if f.parent.resolve() == root.resolve() else f.parent.name
        parts.append((name, "skill", part, f.relative_to(root.resolve() if f.is_absolute() else root)))
    for f in sorted((root / "agents").glob("*.md")):
        parts.append((name, "agent", f.stem, f.relative_to(root)))
    commands = meta.get("commands")
    command_dir = root / commands if isinstance(commands, str) else root / "commands"
    for f in sorted(command_dir.glob("*.md")):
        parts.append((name, "command", f.stem, f.relative_to(root)))
    for part, rel in hook_parts(root):
        parts.append((name, "hook", part, rel))
    return parts


def all_parts(sources_dir):
    parts = []
    for name, clone, folder in sources():
        root = (sources_dir / clone / folder).resolve()
        if not root.is_dir():
            sys.exit(f"missing source folder: {root}")
        parts += plugin_parts(name, root)
    for f in sorted((ROOT / "skills").glob("*/SKILL.md")):
        parts.append(("dev-skills", "skill", f.parent.name, f.relative_to(ROOT)))
    for part, rel in hook_parts(ROOT):
        parts.append(("dev-skills", "hook", part, rel))
    return parts


def map_rows(map_file):
    counts = {}
    for line in map_file.read_text(encoding="utf-8").splitlines():
        if not line.startswith("|"):
            continue
        cells = [c.replace("\\|", "|").strip().strip("`").strip()
                 for c in re.split(r"(?<!\\)\|", line.strip().strip("|"))]
        if len(cells) < 3 or cells[2] not in KINDS:
            continue
        key = (cells[0], cells[2], cells[1])
        counts[key] = counts.get(key, 0) + 1
    return counts


def main(argv):
    if len(argv) < 3 or argv[1] not in ("list", "check"):
        sys.exit(__doc__)
    parts = all_parts(Path(argv[2]))
    if argv[1] == "list":
        for source, kind, part, rel in parts:
            print(f"{source}\t{kind}\t{part}\t{rel}")
        print(f"{len(parts)} parts", file=sys.stderr)
        return 0
    counts = map_rows(Path(argv[3]))
    problems = []
    expected = set()
    for source, kind, part, _rel in parts:
        key = (source, kind, part)
        expected.add(key)
        n = counts.get(key, 0)
        if n != 1:
            problems.append(f"{source} {kind} {part}: {n} rows")
    for key in sorted(counts):
        if key not in expected:
            problems.append(f"{key[0]} {key[1]} {key[2]}: row for a part the sources don't have")
    for p in problems:
        print(p)
    print(f"{len(parts)} parts, {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

#!/usr/bin/env python3
"""Lists trigger phrases two dev-skills descriptions share, or that a description shares with a
plugin the owner keeps installed beside dev-skills. Exits 1 when it finds any, 0 when none.

Usage: python3 scripts/trigger_overlap.py [repo root]   (default: the folder above this script)

- Pairs are compared only between model-invoked skills (no `disable-model-invocation: true`),
  since an owner-started skill never loads on its own. A phrase is three consecutive words left
  in one clause once stop words are dropped; clauses break at ; : , . ( ) and the words "and"/"or".
- Every description, owner-started ones too, is checked against scripts/kept-separate-triggers.txt
  (one `<plugin>: <phrase>; <phrase>` line per plugin), matching whole words in any case, with a
  hyphen read as a space and an -s, -es, -ed or -ing ending allowed on the last word.
"""
import itertools
import re
import sys
from pathlib import Path

USAGE = "usage: trigger_overlap.py [repo root]"
STOP = set(
    """a an the this that these those it its their them they you your we our i me my
    of to in on for with at by from into onto about over under as than then there
    is are be been was were do does did can may will would could
    when asked use before after even any each only not no such which who""".split()
)
CLAUSE = re.compile(r"[;:,.()]|\band\b|\bor\b")
WORD = re.compile(r"[a-z0-9][a-z0-9/'+-]*")
RUN = 3


def frontmatter(text):
    """The same parse as scripts/check_skills.py: top-level `key: value` lines, quotes stripped."""
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    if end == -1:
        return None
    fields = {}
    for line in text[4:end].splitlines():
        key, sep, value = line.partition(":")
        if sep and not line.startswith(" "):
            fields[key.strip()] = value.strip().strip('"')
    return fields


def phrases(description):
    found = set()
    for clause in CLAUSE.split(description.lower()):
        words = [w for w in WORD.findall(clause) if w not in STOP]
        for i in range(len(words) - RUN + 1):
            found.add(" ".join(words[i:i + RUN]))
    return found


def read_kept(path):
    kept = []
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        plugin, sep, rest = line.partition(":")
        if not sep:
            continue
        for phrase in rest.split(";"):
            phrase = phrase.strip().lower()
            if phrase:
                kept.append((plugin.strip(), phrase))
    return kept


def main(argv):
    if len(argv) > 2:
        print(USAGE, file=sys.stderr)
        return 64
    root = Path(argv[1]) if len(argv) > 1 else Path(__file__).resolve().parent.parent
    skills_dir = root / "skills"
    kept_file = root / "scripts" / "kept-separate-triggers.txt"
    for need, ok in ((skills_dir, skills_dir.is_dir()), (kept_file, kept_file.is_file())):
        if not ok:
            print(USAGE, file=sys.stderr)
            print(f"missing: {need}", file=sys.stderr)
            return 64

    skills = {}
    for skill_md in sorted(skills_dir.glob("*/SKILL.md")):
        fields = frontmatter(skill_md.read_text(encoding="utf-8")) or {}
        description = fields.get("description", "")
        if description:
            owner = fields.get("disable-model-invocation") == "true"
            skills[skill_md.parent.name] = (description, owner)

    findings = []
    model = sorted(name for name, (_, owner) in skills.items() if not owner)
    grams = {name: phrases(skills[name][0]) for name in model}
    for a, b in itertools.combinations(model, 2):
        for phrase in sorted(grams[a] & grams[b]):
            findings.append(f'OVERLAP {a} {b}: "{phrase}"')

    for name in sorted(skills):
        text = skills[name][0].lower().replace("-", " ")
        for plugin, phrase in read_kept(kept_file):
            pattern = re.escape(phrase.replace("-", " ")) + r"(?:s|es|ed|ing)?"
            if re.search(r"(?<![a-z0-9])" + pattern + r"(?![a-z0-9])", text):
                findings.append(f'KEPT-SEPARATE {name} {plugin}: "{phrase}"')

    for line in sorted(findings):
        print(line)
    if findings:
        print(f"Trigger overlap: {len(findings)} found")
        return 1
    print("Trigger overlap: none")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

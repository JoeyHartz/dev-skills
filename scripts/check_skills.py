#!/usr/bin/env python3
"""Hygiene checks for the dev-skills plugin. Exits 1 and lists every problem found.

Checks:
- each skills/<name>/SKILL.md has frontmatter with `name` equal to its folder and a `description`
- the first non-blank line after a skill's first `# ` heading is the house-rules line (HOUSE_RULES_LINE),
  and the line occurs once in the file
- descriptions stay under 1,024 characters; SKILL.md stays under 20,000 bytes
- a model-invoked skill's description starts with "Use when", "Use before" or "Use after";
  a hand-started skill's (`disable-model-invocation: true`) is one line of at most 200 characters
- every relative link in a skill's Markdown files points to a file or folder that exists
- every "Skill tool with `name`" call, and every `/dev-skills:<name>` command, names a skill in skills/
- no skill command puts a placeholder inside a double-quoted -m/--message: the session fills it with
  someone's words, and backticks or $( ) in them run in the shell
- no skill's git command puts a branch placeholder in double quotes: git allows $( ) and backticks
  in a branch name, and double quotes still run them; single quotes never do
- plugin.json and marketplace.json parse and carry the same version
- hook scripts and skill scripts pass `bash -n`
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAX_SKILL_BYTES = 20_000
MAX_DESCRIPTION = 1024
MAX_HAND_DESCRIPTION = 200
HOUSE_RULES_LINE = (
    "House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why."
)
WHEN_TO_USE = re.compile(r"^Use (when|before|after) ")
LINK = re.compile(r"\]\(([^)#\s]+)(?:#[^)]*)?\)")
SKILL_CALL = re.compile(r"(?:Skill tool with `(?:dev-skills:)?|/dev-skills:)([a-z0-9-]+)")
QUOTED_PLACEHOLDER = re.compile(r'(?:\s-m|--message)[ =]"[^"\n]*<[^>"\n]+>[^"\n]*"')
QUOTED_BRANCH = re.compile(r'`git [^`\n]*"[^"`\n]*<[^>"`\n]*branch[^>"`\n]*>[^"`\n]*"')


def frontmatter(text):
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


def house_rules_line_in_place(text):
    """True when the line is the first non-blank line after the first `# ` heading and occurs once."""
    lines = text.splitlines()
    start = 0
    if lines and lines[0] == "---":
        close = next((i for i, line in enumerate(lines[1:], 1) if line == "---"), None)
        start = close + 1 if close is not None else 0
    title = next((i for i in range(start, len(lines)) if lines[i].startswith("# ")), None)
    if title is None or text.count(HOUSE_RULES_LINE) != 1:
        return False
    after = next((line for line in lines[title + 1:] if line.strip()), None)
    return after == HOUSE_RULES_LINE


def check_skills(problems):
    skills = sorted((ROOT / "skills").glob("*/SKILL.md"))
    if not skills:
        problems.append("no skills found under skills/")
    for skill_md in skills:
        folder = skill_md.parent
        text = skill_md.read_text(encoding="utf-8")
        rel = skill_md.relative_to(ROOT)
        fields = frontmatter(text)
        if fields is None:
            problems.append(f"{rel}: missing frontmatter")
            continue
        if fields.get("name") != folder.name:
            problems.append(f"{rel}: name '{fields.get('name')}' does not match folder '{folder.name}'")
        description = fields.get("description", "")
        if not description:
            problems.append(f"{rel}: missing description")
        elif len(description) > MAX_DESCRIPTION:
            problems.append(f"{rel}: description is {len(description)} characters (max {MAX_DESCRIPTION})")
        if description and fields.get("disable-model-invocation") == "true":
            if len(description) > MAX_HAND_DESCRIPTION:
                problems.append(
                    f"{rel}: a hand-started skill's description is one line of at most "
                    f"{MAX_HAND_DESCRIPTION} characters ({len(description)} now)"
                )
        elif description and not WHEN_TO_USE.match(description):
            problems.append(f"{rel}: a model-invoked skill's description starts with 'Use ', saying when to use it")
        if not house_rules_line_in_place(text):
            problems.append(f"{rel}: missing the house-rules line under the title")
        size = len(text.encode("utf-8"))
        if size > MAX_SKILL_BYTES:
            problems.append(f"{rel}: {size} bytes (max {MAX_SKILL_BYTES}); move detail into references/")
        for md in folder.rglob("*.md"):
            for called in SKILL_CALL.findall(md.read_text(encoding="utf-8")):
                if not (ROOT / "skills" / called / "SKILL.md").exists():
                    problems.append(f"{md.relative_to(ROOT)}: calls missing skill '{called}'")
            for number, line in enumerate(md.read_text(encoding="utf-8").splitlines(), 1):
                if QUOTED_PLACEHOLDER.search(line):
                    problems.append(
                        f"{md.relative_to(ROOT)}:{number}: placeholder inside a double-quoted -m; write the "
                        "message to a file outside the repo and pass -F <message file>, or single-quote a fixed value such as a date or sha"
                    )
                if QUOTED_BRANCH.search(line):
                    problems.append(
                        f"{md.relative_to(ROOT)}:{number}: branch placeholder inside double quotes in a git command; "
                        "write '<branch>' in single quotes, with each ' in the name written as '\\''"
                    )
            for target in LINK.findall(md.read_text(encoding="utf-8")):
                if "://" in target or target.startswith("mailto:"):
                    continue
                if not (md.parent / target).exists():
                    problems.append(f"{md.relative_to(ROOT)}: broken link '{target}'")


def check_manifests(problems):
    versions = {}
    for path in (".claude-plugin/plugin.json", ".claude-plugin/marketplace.json", "hooks/hooks.json"):
        try:
            data = json.loads((ROOT / path).read_text(encoding="utf-8"))
        except (OSError, ValueError) as error:
            problems.append(f"{path}: {error}")
            continue
        if path.endswith("plugin.json"):
            versions[path] = data.get("version")
        elif path.endswith("marketplace.json"):
            versions[path] = next((p.get("version") for p in data.get("plugins", []) if p.get("name") == "dev-skills"), None)
    if len(set(versions.values())) > 1:
        problems.append(f"plugin versions differ: {versions}")


def check_hooks(problems):
    scripts = sorted((ROOT / "hooks").glob("*.sh")) + sorted(ROOT.glob("skills/*/scripts/*.sh"))
    for script in scripts:
        result = subprocess.run(["bash", "-n", str(script)], capture_output=True, text=True)
        if result.returncode != 0:
            problems.append(f"{script.relative_to(ROOT)}: {result.stderr.strip()}")


def main():
    problems = []
    check_skills(problems)
    check_manifests(problems)
    check_hooks(problems)
    for problem in problems:
        print(f"FAIL {problem}")
    print(f"{len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())

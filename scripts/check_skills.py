#!/usr/bin/env python3
"""Hygiene checks for the dev-skills plugin. Exits 1 and lists every problem found.

Checks:
- each skills/<name>/SKILL.md has frontmatter with `name` equal to its folder and a `description`
- descriptions stay under 1,024 characters; SKILL.md stays under 20,000 bytes
- a model-invoked skill's description starts with "Use ", saying when to use it; a hand-started
  skill's (`disable-model-invocation: true`) is one line of at most 200 characters
- every numbered step (`## <n>. <name>`) has a "Done when" in its text, ### subheadings included;
  headings and lines inside fenced blocks don't count
- every relative link in a skill's Markdown files points to a file or folder that exists
- every "Skill tool with `name`" call names a skill in skills/
- no skill command puts a placeholder inside a double-quoted -m/--message: the session fills it with
  someone's words, and backticks or $( ) in them run in the shell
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
STEP = re.compile(r"^\d+\.")
LINK = re.compile(r"\]\(([^)#\s]+)(?:#[^)]*)?\)")
SKILL_CALL = re.compile(r"Skill tool with `([a-z0-9-]+)`")
QUOTED_PLACEHOLDER = re.compile(r'(?:\s-m|--message)[ =]"[^"\n]*<[^>"\n]+>[^"\n]*"')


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


def unfenced(text):
    """The text with every fenced block (``` or ~~~) removed, fence lines included."""
    kept, fence = [], None
    for line in text.splitlines():
        marker = line.lstrip()[:3]
        if fence is None and marker in ("```", "~~~"):
            fence = marker
        elif fence is not None:
            if marker == fence:
                fence = None
        else:
            kept.append(line)
    return "\n".join(kept)


def check_steps(rel, text, problems):
    for section in re.split(r"^## ", unfenced(text), flags=re.MULTILINE)[1:]:
        heading, _, body = section.partition("\n")
        if STEP.match(heading) and "Done when" not in body:
            problems.append(f"{rel}: step '{heading.strip()}' has no 'Done when'")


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
        elif description and not description.startswith("Use "):
            problems.append(f"{rel}: a model-invoked skill's description starts with 'Use ', saying when to use it")
        check_steps(rel, text, problems)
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

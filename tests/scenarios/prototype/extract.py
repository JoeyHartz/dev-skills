#!/usr/bin/env python3
"""Summarise a claude -p stream-json file: the tool calls (Skill names, git
and other shell commands, files written or edited), refused or failed calls,
and the final message.

Usage: extract.py [--full] [--text] [--] <stream.jsonl>
  --full   print whole commands and Skill requests
  --text   also print every assistant text block in order, with the tool
           calls between them
Options can come before or after the path; everything after -- is a path.
"""
import json
import sys


def short(text, full, width=160):
    text = " ".join(str(text).split()) if not full else str(text)
    return text if full or len(text) <= width else text[: width - 3] + "..."


def parse(argv):
    opts, paths, only_paths = set(), [], False
    for arg in argv:
        if only_paths:
            paths.append(arg)
        elif arg == "--":
            only_paths = True
        elif arg in ("--full", "--text"):
            opts.add(arg)
        elif arg in ("-h", "--help"):
            sys.exit(__doc__)
        elif arg.startswith("-") and arg != "-":
            sys.exit(f"extract.py: unknown option {arg}\n{__doc__}")
        else:
            paths.append(arg)
    if len(paths) != 1:
        sys.exit(__doc__)
    return "--full" in opts, "--text" in opts, paths[0]


def main():
    full, text, path = parse(sys.argv[1:])
    calls, errors, final, sid = [], [], None, None
    names, timeline = {}, []
    with open(path) as f:
        for line in f:
            try:
                e = json.loads(line)
            except ValueError:
                continue
            sid = sid or e.get("session_id")
            kind = e.get("type")
            msg = e.get("message")
            content = msg.get("content") if isinstance(msg, dict) else None
            if kind == "result":
                final = e
            for c in content if isinstance(content, list) else []:
                if kind == "assistant" and c.get("type") == "tool_use":
                    name, inp = c.get("name"), c.get("input") or {}
                    names[c.get("id")] = name
                    if name == "Skill":
                        what = f"{inp.get('skill')} {short(inp.get('args', ''), full)}".strip()
                    elif name == "Bash":
                        what = short(inp.get("command", ""), full)
                    elif name in ("Write", "Edit", "Read", "NotebookEdit"):
                        what = inp.get("file_path", "")
                    elif name in ("Grep", "Glob"):
                        what = f"{inp.get('pattern', '')} {inp.get('path', '')}".strip()
                    else:
                        what = short(json.dumps(inp), full)
                    calls.append(f"{name}: {what}")
                    timeline.append(f"[tool {len(calls)}] {name}: {what}")
                elif kind == "assistant" and c.get("type") == "text":
                    timeline.append(f"[text]\n{c.get('text', '')}")
                elif kind == "user" and c.get("type") == "tool_result" and c.get("is_error"):
                    body = c.get("content")
                    if isinstance(body, list):
                        body = " ".join(x.get("text", "") for x in body if isinstance(x, dict))
                    errors.append(f"{names.get(c.get('tool_use_id'), '?')}: {short(body, full)}")
    print(f"session: {sid}")
    print(f"\n## Tool calls ({len(calls)})")
    for i, c in enumerate(calls, 1):
        print(f"{i:3}. {c}")
    if text:
        print("\n## Text and tool calls in order")
        for item in timeline:
            print(item)
    print(f"\n## Refused or failed calls ({len(errors)})")
    for err in errors:
        print(f"  - {err}")
    print("\n## Final message")
    if final is None:
        print("(no result event: the run did not finish)")
    else:
        print(f"[{final.get('subtype')}, turns {final.get('num_turns')}, is_error {final.get('is_error')}]")
        print(final.get("result", ""))


if __name__ == "__main__":
    main()

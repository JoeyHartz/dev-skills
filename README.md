# dev-skills

Language-neutral development skills for Claude Code. They carry one workflow from idea to merged change: shape, plan, build with subagents, verify, review, ship, and learn from each merge. Everything project-specific lives in one file per repo, `.claude/project.md`, so the skills work with any language or codebase.

The design, and where each rule comes from, is in the [design doc](https://claude.ai/code/artifact/ca7f691b-9670-461f-a41a-668aaecb878c).

## Install

```bash
claude plugin marketplace add JoeyHartz/dev-skills
claude plugin install dev-skills@joeyhartz
```

Then, in each repo, run `/dev-skills:setup-project` once.

## What is here

| Part | What it does |
| --- | --- |
| `rules/house-rules.md` | Rules that hold in every session and subagent. The hooks load them; there is nothing to copy. |
| `hooks/` | At session start and subagent start, adds the house rules and says whether the repo has a config yet. |
| `skills/setup-project/` | Writes or updates `.claude/project.md`. The template and two filled examples are in its `references/`. |
| `scripts/check_skills.py` | Hygiene checks run in CI: frontmatter, size caps, links, manifests, hook syntax. |

## Status

Version 0.1.0 is the foundation: house rules, hooks, setup-project and the hygiene check. Next, in order: testing, verify and review; then shape, plan and build; then the rest of the 16 skills in the design doc.

## Developing

Run `python3 scripts/check_skills.py` before every commit. [AGENTS.md](AGENTS.md) has the rules for writing skills here. This plugin uses semantic versioning, because every project depends on its config format.

## Credits

dev-skills adapts material from four MIT-licensed projects. See [CREDITS.md](CREDITS.md).

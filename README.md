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
| `skills/testing/` | Decides whether a test should exist, where it goes, and how to make it honest and deterministic. |
| `skills/verify/` | Picks the cheapest checks that are enough, runs them, and reports exactly what ran. |
| `skills/review/` | Independent lens reviewers, then a validator that drops noise; also how to act on review comments. |
| `scripts/check_skills.py` | Hygiene checks run in CI: frontmatter, size caps, links, manifests, hook syntax. |

## Status

Version 0.2.0 adds the quality gates (testing, verify, review) to the foundation (house rules, hooks, setup-project, hygiene check). Next: shape, plan and build; then ship with auto-merge; then the rest of the 16 skills in the design doc.

## Developing

Run `python3 scripts/check_skills.py` before every commit. [AGENTS.md](AGENTS.md) has the rules for writing skills here. This plugin uses semantic versioning, because every project depends on its config format.

## Credits

dev-skills adapts material from four MIT-licensed projects. See [CREDITS.md](CREDITS.md).

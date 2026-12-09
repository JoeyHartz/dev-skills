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
| `rules/skill-routes.md` | The words that make the prompt hook suggest a skill. Edit it to route a new kind of request. |
| `hooks/` | At session start and subagent start, adds the house rules, says whether the repo has a config yet, and names the latest progress-log entry. Before a Bash command runs, blocks force pushes, branch deletion and pull request merges outside ship. Suggests a skill for each prompt that reads like an idea, a bug, a plan, a release, a security audit, a domain docs change, a living docs update, a prototype or a skill change, and refuses to end a build session whose ledger shows work not complete or not verified. |
| `skills/setup-project/` | Writes or updates `.claude/project.md` and, after a yes, protects the default branch. The template and two filled examples are in its `references/`. |
| `skills/testing/` | Decides whether a test should exist, where it goes, and how to make it honest and deterministic. |
| `skills/verify/` | Picks the cheapest checks that are enough, runs them, and reports exactly what ran. |
| `skills/review/` | Independent lens reviewers, then a validator that drops noise; also how to act on review comments. |
| `skills/security-audit/` | Builds a threat model, then reports only exploitable findings, each with an exploit request and a test that fails before the fix. |
| `skills/domain-docs/` | Keeps the glossary, decision records, invariants, locked decisions, shortcut log and tried-already log current, in the project's own formats. |
| `skills/living-docs/` | Keeps doc entries, facts and code notes true to the code they describe: re-reads each stale unit, stamps it, sweeps the prose no check covers, and runs the docs check. |
| `skills/audit/` | Run by hand: a read-only health report of a repo or an area. Fresh reviewers rank findings with concrete cases, and an inventory counts shortcut debt, debt baselines, feature map gaps and invariants nobody keeps. Fixes only the findings you name. Its script is `baseline.sh`. |
| `skills/writing-skills/` | Writes or changes a skill by evidence: runs a fresh agent without the guidance first, picks the form that fits the failure, pressure-tests the wording, and ends with a test record in the commit. Its `references/` hold the rules, the testing recipe and the discipline notes. |
| `skills/shape/` | Grills the owner with the project's docs open, then writes a phased brief and its progress log. |
| `skills/prototype/` | Builds a throwaway prototype on a `prototype/<slug>` branch to answer one design question: variants inside the real page with a switcher, or a self-contained page over a pure state module. The owner picks; the answer goes to plan for a proper rewrite. |
| `skills/plan/` | Turns one phase into a plan: fixed names, shapes and wording, tasks with model tiers, Review Focus and Rulings. |
| `skills/build/` | Runs a plan with one fresh subagent per task, a review after each, a ledger of Rulings, verify, and the pull request. Its `scripts/run-phases.sh` runs a whole brief, one new session per phase. |
| `skills/debugging/` | Reproduces a bug with one command before any fix, tests ranked hypotheses one at a time, and reports a failing CI check in a fixed shape. |
| `skills/ship/` | Bumps the version by the config's rules, writes the pull request description, watches the required checks, fixes failures, and merges through the REST API when the config allows. Its scripts are `watch-checks.sh` and `merge-pr.sh`. |
| `skills/retro/` | Run by hand after a merge: turns the merged pull request's lessons into checks, review standards and rules, proposed as a new pull request. |
| `scripts/check_skills.py` | Hygiene checks run in CI: frontmatter, size caps, step done-whens, description form, links, manifests, script syntax. |
| `tests/` | `bash tests/run.sh` runs every test for the hooks and scripts, with stub `claude` and `gh`; CI runs it too. |

## Status

Version 0.13.0 adds the writing-skills skill, the last of the set. Version 0.12.0 added the prototype skill. Version 0.11.0 added the audit skill. Version 0.10.0 added the living-docs skill. Version 0.9.0 added the domain-docs skill. Version 0.8.0 added the security-audit skill. Version 0.7.0 added the retro skill, the runner's retro step after each merge and the `Review standards` config field. Version 0.6.0 added the git, prompt and stop hooks and setup-project's branch protection step. Version 0.5.0 added the ship skill with automatic versioning; build ends by calling it. Version 0.4.0 added the debugging skill. Before that came the workflow (shape, plan, build and the phase runner), the quality gates (testing, verify, review) and the foundation (house rules, hooks, setup-project, hygiene check).

## Running a program of phases

After `shape` writes a brief and it's merged, run every phase unattended, one fresh session each:

In a Claude Code session, ask to run the brief's phases automatically. The build skill prints the command with the script's installed path; run it in a terminal at the repo root:

```bash
bash <plugin folder>/skills/build/scripts/run-phases.sh docs/specs/<date>-<program>-design.md
```

Each session plans and builds its phase, opens a pull request, writes the progress log entry and prints a status line. The script waits for the pull request to merge, then runs a retro session on the merge, waits for the retro's pull request to merge, and starts the next phase. `--no-retro` skips the retro. It stops when a phase is blocked or needs you; fix that, run it again, and it carries on from the progress log. `--help` lists the options.

## Developing

Run `python3 scripts/check_skills.py` and `bash tests/run.sh` before every commit. [AGENTS.md](AGENTS.md) points to the writing-skills skill, which has the rules. This plugin uses semantic versioning, because every project depends on its config format.

## Credits

dev-skills adapts material from four MIT-licensed projects. See [CREDITS.md](CREDITS.md).

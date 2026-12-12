# dev-skills

Language-neutral development skills for Claude Code. They carry one workflow from idea to merged change: shape (for an idea that changes what people see, with design's Explore and a critiqued prototype), plan, build with subagents, verify (with an accessibility check), review (with a design and accessibility lens), ship, and learn from each merge. Everything project-specific lives in one file per repo, `.claude/project.md`, so the skills work with any language or codebase. The skills are knowledge and a default way of working, not restrictions: an agent that sees a better way for the task takes it and says why. Only safety, data, tests, the owner's decisions and formats other tools read are firm (`rules/house-rules.md`).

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
| `hooks/` | At session start and subagent start, adds the house rules, says whether the repo has a config yet, and names the latest progress-log entry. Before a Bash command runs, blocks force pushes, branch deletion and pull request merges outside ship. Refuses to end a build session whose ledger shows work not complete or not verified. |
| `skills/setup-project/` | Writes or updates `.claude/project.md` and, after a yes, protects the default branch. The template and two filled examples are in its `references/`. |
| `skills/testing/` | Decides whether a test should exist, where it goes, and how to make it honest and deterministic. |
| `skills/verify/` | Picks the cheapest checks that are enough, runs them, and reports exactly what ran. A change to what people see also runs the config's `Accessibility check`. |
| `skills/review/` | Independent reviewers through six lenses (spec, correctness, security and data, reliability and scale, standards and lean, design and accessibility), then a validator that drops noise; also how to act on review comments. |
| `skills/security-audit/` | Builds a threat model, then reports only exploitable findings, each with an exploit request and a test that fails before the fix. |
| `skills/domain-docs/` | Keeps the glossary, decision records, invariants, locked decisions, shortcut log and tried-already log current, in the project's own formats. |
| `skills/living-docs/` | Keeps doc entries, facts and code notes true to the code they describe: re-reads each stale unit, stamps it, sweeps the prose no check covers, and runs the docs check. |
| `skills/audit/` | Run by hand: a read-only health report of a repo or an area. Fresh reviewers rank findings with concrete cases, and an inventory counts shortcut debt, debt baselines, feature map gaps and invariants nobody keeps. Fixes only the findings you name. Its script is `baseline.sh`. |
| `skills/writing-skills/` | Writes or changes a skill by evidence: runs a fresh agent without the guidance first, picks the form that fits the failure, pressure-tests the wording, and ends with a test record in the commit. Its `references/` hold the rules, the testing recipe and the discipline notes. |
| `skills/shape/` | Grills the owner with the project's docs open, then writes a phased brief and its progress log. An idea that changes what people see first runs the design part: design's Set up and Explore, then a required, critiqued prototype, and the brief's `## Design` records the answer. |
| `skills/voice/` | Sets up the project's voice file through an interview, writes and changes the strings people read so they follow it, quoting the rule each one follows, and audits existing copy: it fixes a small revision in place, or writes a copy deck for shape to turn into a brief, and can build a voice check that holds copy to the voice file's mechanical rules. |
| `skills/design/` | Sets up the project's design file through an interview; before UI work, grills the owner on the users, the last time they hit the problem, the job, the flow and every state, and returns a Design section; critiques prototype variants (each round) or a built screen in a fixed shape, marking what it couldn't see as Unproven. System lists the colours, sizes and spacing the code hard-codes, and any drift from the tokens it has, in a token deck that shape turns into a brief. |
| `skills/accessibility/` | Finds the project's accessibility target (the config's, else a design file's, else WCAG 2.2 AA recommended). Audits prototype variants, a built screen or a change in five layers (an axe scan in a browser, a keyboard pass, names and structure, contrast and reflow, a screen reader), each finding ranked P0 to P3 with its WCAG 2.2 criterion and level and what showed it, and anything no tool or run showed listed as Unproven. Builds a project check that scans every page people see, with a baseline of today's problems that may only shrink. Design's Critique calls its audit. |
| `skills/prototype/` | Builds a throwaway prototype on a `prototype/<slug>` branch to answer one design question: variants inside the real page with a switcher, a self-contained page over a pure state module, or, for a new project with no code, two or three visual directions of one key screen, each with its own provisional token set, that design's System turns into a token deck. The owner picks; the answer goes to plan for a proper rewrite, or a direction's to System. |
| `skills/plan/` | Turns one phase into a plan: fixed names, shapes and wording, tasks with model tiers, Review Focus and Rulings. A phase that changes what people see needs a prototype answer first: with the owner there, plan calls shape for the design part; unattended, it writes no plan and commits a NEEDS_OWNER progress log entry. |
| `skills/build/` | Runs a plan with one fresh subagent per task (a plan of three tasks or fewer runs in the session itself), a review after each, a ledger of Rulings, verify, and the pull request. Its `scripts/run-phases.sh` runs a whole brief, one new session per phase. Its `scripts/next-step.sh` picks the next step of a chained run. |
| `skills/debugging/` | Reproduces a bug with one command before any fix, tests ranked hypotheses one at a time, and reports a failing CI check in a fixed shape. |
| `skills/ship/` | Bumps the version by the config's rules, writes the pull request description, watches the required checks, fixes failures, and merges through the REST API when the config allows. Its scripts are `watch-checks.sh` and `merge-pr.sh`. |
| `skills/retro/` | Run by hand after a merge, or with `--retro` in a program: turns the merged pull request's lessons into checks, review standards and rules, proposed as a new pull request. |
| `scripts/check_skills.py` | Hygiene checks run in CI: frontmatter, size caps, step done-whens, description form, links, manifests, script syntax. |
| `tests/` | `bash tests/run.sh` runs every test for the hooks and scripts, with stub `claude` and `gh`; CI runs it too. |

## Status

Version 0.23.0 removed the prompt hook, made retro opt-in, capped review standards at 20 rules, runs small plans in one session and updates living docs once per phase. Version 0.22.0 added review's design and accessibility lens, verify's accessibility check and the design and accessibility routes. Version 0.21.0 added the accessibility skill. Version 0.20.0 made a prototype required for every change to what people see, added the direction prototype and plan's prototype gate. Version 0.19.0 added the design skill's System and the token deck. Version 0.18.0 added the design skill's Explore and Critique. Version 0.17.0 added the design skill (Set up) and the Design file, Accessibility target and Accessibility check config lines. Version 0.16.0 added the voice skill's Audit, the copy deck and the voice check. Version 0.15.0 added the voice skill (Set up and Write). Version 0.14.0 lets cloud sessions start the next phase on their own. Version 0.13.0 added the writing-skills skill, the last of the set. Version 0.12.0 added the prototype skill. Version 0.11.0 added the audit skill. Version 0.10.0 added the living-docs skill. Version 0.9.0 added the domain-docs skill. Version 0.8.0 added the security-audit skill. Version 0.7.0 added the retro skill, the runner's retro step after each merge and the `Review standards` config field. Version 0.6.0 added the git, prompt and stop hooks and setup-project's branch protection step. Version 0.5.0 added the ship skill with automatic versioning; build ends by calling it. Version 0.4.0 added the debugging skill. Before that came the workflow (shape, plan, build and the phase runner), the quality gates (testing, verify, review) and the foundation (house rules, hooks, setup-project, hygiene check).

## Running a program of phases

After `shape` writes a brief and it's merged, run every phase unattended, one fresh session each:

In a Claude Code session, ask to run the brief's phases automatically. The build skill prints the command with the script's installed path; run it in a terminal at the repo root:

```bash
bash <plugin folder>/skills/build/scripts/run-phases.sh docs/specs/<date>-<program>-design.md
```

Each session plans and builds its phase, opens a pull request, writes the progress log entry and prints a status line. The script waits for the pull request to merge, then starts the next phase. A retro after each merge is opt-in: with `--retro`, the script runs a retro session on each merge and waits for the retro's pull request to merge before the next phase. It stops when a phase is blocked or needs you; fix that, run it again, and it carries on from the progress log. `--help` lists the options.

## Running a chained program in the cloud

`run-phases.sh` needs a terminal. A chained run needs none: each cloud session starts the next one when it ends.

Chaining is the default. A cloud session that runs a phase of a program, or the retro after one, chains at its end. To turn it off for one session, put the line `Chain: off` in its prompt. `run-phases.sh` puts that line in its own prompts, since it starts each next session itself. A session without the scheduling tools (`send_later`, `list_triggers`), such as a local terminal session, doesn't chain, and a build of a plan with no brief never does.

To start a chained run, open a cloud session on the repo and paste this, with `<n>`, `<name>`, `<brief>` and `<log>` filled in. `<brief>` is the brief's path; `<log>` is its progress log:

```text
Run phase <n> (<name>) of the program in <brief>.

Chain: on
This is a chained run: when this session ends, it schedules the next step itself (build's step 5).
When your skill list has no dev-skills skills, this session started without the dev-skills plugin. If this repo has a copy of dev-skills at `.dev-skills/`, call that folder DS. Otherwise run `git clone --depth 1 https://github.com/JoeyHartz/dev-skills /tmp/dev-skills` and call /tmp/dev-skills DS; only if that clone fails, attach its repo (https://github.com/JoeyHartz/dev-skills) for reading with the add_repo tool and run it again. Wherever a step says "Call the Skill tool with `<name>`", read DS/skills/<name>/SKILL.md and follow it; that skill's folder is DS/skills/<name>.

Read .claude/project.md, then the brief's How to work section, then the whole progress log at <log>.
Call the Skill tool with `plan` for phase <n>. Then call the Skill tool with `build` with that plan.

You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only for one of build's four stop conditions.

End your final message with build's status line, alone on the last line.
```

The `Chain: on` line changes nothing now that chaining is the default, but this prompt keeps it, and its next line has the fallback for a session without the plugin, which a hand-written prompt lacks. When a chained session ends with a DONE status, it runs `next-step.sh` and schedules a one-time task for five minutes later, named `<program>: phase <n>`, or `<program>: retro after phase <n>` when retros are on. When the task fires, that session starts the next session with `create_session`. The steps are in [skills/build/references/chaining.md](skills/build/references/chaining.md). The chain runs one phase after another to the last phase. To add a retro after each merged phase, put the line `Retro: on` under `Chain: on`; the chain then alternates phase, retro, next phase, and carries the line forward.

**What a chained session gets.** It gets the repo, push access, the scheduling tools and push notifications. It doesn't get the dev-skills plugin, so the prompt has it follow the skill files from a copy of dev-skills: the repo's `.dev-skills/` copy if it has one, else a fresh clone. dev-skills is public, so the clone needs no access and gets the current version. Only when the clone fails does the session attach dev-skills with `add_repo`. Hooks don't run there. A task that starts a fresh session gets no repo and no tools, which is why the chain doesn't use one. A session started by `create_session` begins on the repo's default branch, so keep the allow rules (and any `.dev-skills/` copy) on the default branch.

**Chaining in another repo.** dev-skills is a public repo, so a chained session in any repo clones the current version itself; it uses `add_repo` only when that clone fails, since auto mode refuses `add_repo` in a session another session started. A copy committed at `.dev-skills/` is optional: the prompt reads it before cloning, so it pins the run to that version.

```bash
git clone --depth 1 https://github.com/JoeyHartz/dev-skills .dev-skills && rm -rf .dev-skills/.git
```

The copy doesn't update itself: refresh it by hand the same way when dev-skills changes.

**Allowing the chain's tools.** Setup-project offers to add the tools a chained run calls to `permissions.allow` in the repo's `.claude/settings.json`, so the run doesn't stop at a permission prompt. For a repo set up before this, run setup-project again or add them by hand from its step 4. In a repo with no `.dev-skills/` copy, the entries include the clone and reads of `/tmp/dev-skills`, which the chain uses first, and `add_repo`, its fallback when the clone fails. Auto mode refused `add_repo` in sessions started by another session; whether an allow rule changes that is untested (the test's sessions started on a branch without the rule).

**To stop a run,** delete the pending scheduled task named `<program>: ...`. Nothing else is scheduled.

**What notifies you.** A push notification arrives when the run stops (a status other than DONE), when the last phase is done, when a session can't schedule or start the next one, and when a started session fails. Each new session is a child of the last. The platform allows 8 in a line, so a run stops after about 8 steps with `NEEDS_OWNER` and the prompt to paste. Paste it in a new session to start a fresh line. A session with no push notification tool says so in its last message.

**Carry on after a stop.** Fix what stopped the run, then print the next prompt at the repo root, with the brief, the step that last finished DONE (`phase` or `retro`), its phase number and its pull request (`none` after a retro with no changes):

```bash
bash <dev-skills>/skills/build/scripts/next-step.sh <brief> --after <phase|retro> --phase <n> --status 'STATUS: DONE pr=<n>'
```

Add `--retro` when the run had `Retro: on`.

Paste the lines after `PROMPT:` in a new cloud session, and the chain carries on from there.

## Developing

Run `python3 scripts/check_skills.py` and `bash tests/run.sh` before every commit. [AGENTS.md](AGENTS.md) points to the writing-skills skill, which has the rules. This plugin uses semantic versioning, because every project depends on its config format.

## Credits

dev-skills adapts material from ten projects, eight under the MIT License and two under the Apache License 2.0. See [CREDITS.md](CREDITS.md).

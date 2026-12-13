# dev-skills

Language-neutral development skills for Claude Code. They carry one workflow from idea to merged change: shape (with design questions and an optional prototype for an idea people will see), architecture for a component's technical design, plan, build with subagents, verify (with an accessibility check), review (with a design and accessibility lens), ship, and learn from each merge. Everything project-specific lives in one file per repo, `.claude/project.md`, so the skills work with any language or codebase. The skills are knowledge and a default way of working, not restrictions: an agent that sees a better way for the task takes it and says why. Only safety, data, tests, the owner's decisions and formats other tools read are firm (`rules/house-rules.md`).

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
| `rules/house-rules.md` | Rules that hold in every session and subagent. Every skill carries a one-line summary of the firm list right under its title, so the rules reach a session even without hooks; there is nothing to copy. |
| `hooks/` | At session start and subagent start, a hook points at the house rules and their firm list, and says to load a fitting skill before acting. It also says whether the repo has a config yet and names the latest progress-log entry. A subagent also gets the report contract: lead with the result, cite each claim. Before a Bash command runs, `hooks/bash-guard.sh` blocks force pushes, branch deletion, pull request merges outside ship, and wipes of the root, a home or a system folder, even inside `bash -c`, `eval` or `ssh`. It pauses a git discard once per command, so the session checks `git status` first. It asks the owner before `pkill`, `killall` and a global git config write. |
| `skills/setup-project/` | Writes or updates `.claude/project.md`, from what the repo shows, or from nothing in an empty repo: agree the stack, scaffold, add tests, lint and CI, then record them. It ends with any steps only the owner can do and offers at most two automations the repo's signals suggest. Fields are optional, such as the Versioning section's `Deploys:` line, which says what a merge starts that reaches users, and the Workflow section's `Outside reviewer:` line, a command that sends a diff to another vendor's model; re-run it as the project grows, and `/dev-skills:setup-project check` prints one warning line per problem (missing config or dev-skills block, missing or switched-off hooks) with its fix. The template and examples are in its `references/`. |
| `skills/testing/` | Decides whether a test should exist, where it goes, and how to make it honest and deterministic, test-first by default, with a pin for untested code and a reference for features whose output comes from a model; in a new project, sets up the test runner first. |
| `skills/verify/` | Picks the cheapest checks that are enough for a change, runs them, and reports what ran and what didn't. It checks first whether the outcome already holds, drives a runnable change as its user would on scratch state, and reads each write or outside effect back, a deploy at the running artifact. An infrastructure change is ready only once its dry run is read. For a public site it offers search and speed checks. Use it before a pull request or when build and ship hand over. |
| `skills/review/` | Reviews a change against its spec, the project's review standards, and design and accessibility; generic diff bugs are left to the built-in `/code-review`. Also how to act on review comments. Fresh reviewers read it through lenses, with notes per stack and checks for a schema, migration or query change, an optional outside reviewer from another vendor's model runs only with the owner's yes, and a public site gets search and speed checks. |
| `skills/security-audit/` | Threat-models an area, a new kind of data or a launch and reports exploitable findings, with a reproducer where one can run, a plain-words summary and a list of secrets to rotate. A fresh checker tries to disprove each finding, and nothing probes a live site. The built-in `/security-review` covers a pending diff. |
| `skills/domain-docs/` | Keeps the glossary, decision records, invariants, locked decisions, shortcut log and tried-already log current, in the project's own formats. |
| `skills/living-docs/` | Keeps project docs true to the code. Light docs (README, module notes) by default; per-function entries with hashes, facts and code notes for large codebases that opt in. |
| `skills/audit/` | Run by hand: a read-only health report of a repo or an area, ranked with concrete cases, plus shortcut debt and the project's own baselines. Fixes only the findings you name. It can audit a written plan before its code exists, and a structure finding the owner turns down for good can become a decision record so later audits stop raising it. |
| `skills/writing-skills/` | Writes or changes a skill: one realistic run before and after for a behaviour change, the repo's placement, neutrality and size rules. The built-in skill-creator is fine for authoring and evals. |
| `skills/shape/` | Grills the owner with the project's docs open, each choice offering the smallest option, then writes a phased brief with two or three approaches and a pick, and its progress log. It checks first whether the idea is already built or already rejected, and turns a question only someone else can answer into a questionnaire. For a new project the first phase sets up the stack, tests and CI. A UI idea with open layout questions gets a recommended prototype. |
| `skills/voice/` | Sets up the project's voice file through an interview, writes and changes the strings people read so they follow it, and audits existing copy, with defaults for buttons, errors and labels, a reference for translated text, an optional copy deck for a large rewrite and an optional voice check. |
| `skills/prose/` | Makes writing outside the product plainer, tighter and less like AI, and writes or reviews how it reads: a README, a how-to guide, a pull request description, a changelog entry, a decision record or a project status note. It adds nothing and strengthens nothing, keeps code, tables and links as written, and says what it left alone; review mode returns findings without changing text. Ship, living-docs and voice hand it text a person will read. |
| `skills/design/` | Sets up the project's design file, grills on users, flows and states (loading, empty, ready and error for every container, each with a short key) before UI work, and critiques prototype variants or a built screen to the fidelity shown. It carries component patterns, proposed visual defaults the owner can adopt and notes for mobile platforms. System (on request) turns hard-coded values or a chosen direction into a token deck. |
| `skills/accessibility/` | Finds the project's accessibility target (WCAG 2.2 AA by default), audits screens or changes in layers scoped to what matters, checks focus after actions and reduced motion, and builds a check with a baseline that may only shrink. |
| `skills/prototype/` | Builds a throwaway prototype on a `prototype/<slug>` branch to answer one design question: variants in the real page, a self-contained page over a state module, or, for a new project, a few visual directions from distinct style families, checked against a list of generic looks, with the picked one refined in place. Offered, never required. |
| `skills/plan/` | Turns one phase into a plan: fixed names, shapes and wording, the test seams and the one fact that makes the change safe, tasks with model tiers, the riskiest inputs and Rulings. A wide rename is planned as expand, migrate and contract. A change of one or two sessions needs no plan file. |
| `skills/architecture/` | Designs one component, service, API, data model, pipeline or integration before its code: scope and rough numbers, two or more interface shapes compared, the data model, each dependency's failures, who may act and what to log and alert on. It writes a design document with every choice, what it costs and the signal to revisit it, plus the part that breaks first; a small design fits in one message. Shape and plan call it for a technical design question. |
| `skills/build/` | Runs a plan with one fresh subagent per task and a review after each, or in the session itself for a small, low-risk plan; then verify and ship. Before task 1 it checks that each task consumes what an earlier one produces, and it tags each fact it passes on as verified or a belief. `scripts/run-phases.sh` runs a whole brief, one session per phase; `scripts/next-step.sh` picks a chained run's next step. |
| `skills/debugging/` | Reproduces a bug before fixing it, tests ranked hypotheses one at a time, and reports a failing CI check. When users are being hurt now, it stops the harm with a reversible step first. |
| `skills/ship/` | Bumps the version by the config's rules, writes the pull request description (with a rollback line when the project deploys), watches the required checks, fixes failures, and merges through the REST API when the config allows. After the merge it watches the workflow runs the merge started, reports a failed one as blocked, and sweeps merged branches. A merge conflict is resolved by intent. Its scripts are `watch-checks.sh`, `merge-pr.sh` and `watch-runs.sh`. |
| `skills/retro/` | Run by hand after a merge, or with `--retro` in a program: turns what the merged pull request showed into checks, review standards and rules, proposed as a new pull request. |
| `scripts/check_skills.py` | Hygiene checks run in CI: frontmatter, size caps, step done-whens, description form, links, manifests, script syntax. |
| `scripts/trigger_overlap.py` | Lists any trigger phrase two skill descriptions share, or that a description shares with a plugin kept beside dev-skills (`scripts/kept-separate-triggers.txt`); `tests/run.sh` runs it. |
| `tests/` | `bash tests/run.sh` runs every test for the hooks and scripts, with stub `claude` and `gh`; CI runs it too. |

## Replaces

dev-skills draws on 31 plugins. Every skill, agent, command and hook they ship has a row and a verdict in the [source map](docs/specs/2026-12-12-consolidation-source-map.md), so each plugin can be turned off. Four were read a few versions newer than installed (ui-ux-behaves, reverse-engineering, unslop, anti-ai-writing); their installed versions ship the same parts. What was taken is credited in [CREDITS.md](CREDITS.md).

| Plugin | What dev-skills took | Where it lives now | Turn off? |
| --- | --- | --- | --- |
| superpowers | approaches before the brief, parallel and in-session plan runs, worktree checks, a spec's silence isn't permission | build, shape, review | Yes |
| mattpocock-skills | test seams, expand-migrate-contract, codebase design, triage and research rules, merge conflicts | shape, plan, architecture, build, review, audit, ship, setup-project | Yes |
| supermatt | grilling, ideas and jury rules, codebase design, commit checks, QA, refactoring, PR text, phase handover, dependency vetting | shape, plan, build, audit, verify, review, testing, debugging, architecture, ship, retro, writing-skills, house rules | Yes |
| megapowers | the destructive-command guard, safe effects, the opt-in outside reviewer, prose rules, the subagent report contract; its doctor is now `/dev-skills:setup-project check` | hooks, house rules, build, plan, shape, verify, review, debugging, setup-project, prose, writing-skills | Yes |
| agent-protocols | interface promises, CI check order, rollback plans, README and decision-record rules, translated strings, two house-rules defaults | ship, debugging, prose, shape, architecture, verify, review, audit, plan, design, voice, prototype, security-audit, setup-project, house rules | Yes |
| zizi-skills | service design, integrations, monitoring, plain language and status notes, staged migrations, translation key checks | architecture, plan, design, verify, build, prose, review, debugging, ship, voice, shape, security-audit, testing, setup-project, house rules | Yes |
| agentic-council | shape's engineering lens round, data, cost and failure lenses, threat model, privacy, mobile and embedded notes; its business councils are skipped | architecture, shape, security-audit, design, prose, testing, voice, domain-docs, ship, review | Yes |
| backend-design | design before code, safe retries, failure tables, migration and query review, database plan notes | architecture, review, debugging, audit, security-audit | Yes |
| system-design-skills | the system-design method and its topic references: estimates, caching, storage, scaling, resilience, async work | architecture | Yes |
| securitymaxxing | threat model, route-by-route access checks, secrets in history, predictions before a probe, the launch check, hardening | security-audit, review | Yes |
| claude-security | ideas only: ranking what an attacker reaches first, a fresh disprover per finding, patch checks, asking before stopping processes | security-audit, hooks | Yes |
| reverse-engineering | inspecting your own shipped build as an outsider would | security-audit | Yes |
| ui-ux-behaves | behaviour rules per component (forms, tables, dialogs, dates, charts), the four base states, the walkthrough | design, review, voice | Yes |
| vectorlab-ux-skills | default visual rules (spacing, type, colour, motion), loaders and empty states, button and error wording | design, voice, verify, accessibility | Yes |
| audit-suite | design, developer-experience, UX, performance and production-readiness lenses, per-stack notes, interface polish | review, audit, design | Yes |
| design-superpowers | directions from distinct style families, before-and-after critique, component specs, seeding a design system | design, prototype | Yes |
| design-skills | focus after actions, critique at the fidelity shown, component states, a short usability test, permission copy | design, accessibility, review, prototype, voice | Yes |
| design (Anthropic) | handoff edge cases such as the longest content, buttons named by their outcome | design, voice | Yes |
| ux-superpowers | personas by situation, principles that rule things out, telemetry design, journeys | design, review | Yes |
| superdesign | refining the picked variant in place | prototype | Yes |
| frontend-design | checking each direction against a list of generic generated looks | prototype | Yes |
| humanize-writing | add nothing, strengthen nothing: the backbone of prose | prose | Yes |
| humanizer (blader) | act on strong tells at once and weak ones only in clusters | prose | Yes |
| humanizer (Mycelium) | code, tables and frontmatter left untouched; its install-ping hook is left out | prose | Yes |
| unslop | technical text keeps its words and hedges | prose | Yes |
| anti-ai-writing | review mode: verdict first, each finding quoted | prose | Yes |
| seo-audit | what isn't a search finding, title and robots checks, checking the served page after release | review, audit, verify | Yes |
| seo-aeo-geo-ultimate | canonical, language-alternate, image, structured-data and sitemap checks; a template checked across its routes | review, verify | Yes |
| seo-geo-consultant | link-preview tags and escaping `<` in inline structured data | review | Yes |
| claude-md-management | stale command and path smells in agent files | retro | Yes |
| claude-code-setup | offering at most two automations after setup | setup-project | Yes |

Two small parts never landed: mattpocock-skills' "save research where the repo keeps notes" and supermatt's fresh reviewer that tries to refute each idea before ranking. Whether either is worth adding later is the owner's call.

These 11 plugins stay on beside dev-skills, and no dev-skills description competes with their triggers: active-memory, council (advisory), ai-mentor, education-agent-skills, cloudflare, learn, posthog, product-management, prompt-optimizer, research-superpowers and strategy-frameworks. `scripts/trigger_overlap.py` checks this against their trigger phrases in `scripts/kept-separate-triggers.txt`.

## In the Claude app

The skills are written for Claude Code, where they have a shell, git, hooks and subagents. When the skills are uploaded to the Claude app, where those may be missing, each step says what to do instead:

- **Work fully, as reasoning:** architecture, design, review, prose, debugging and security-audit. Review reads a pasted diff through each lens in turn and says the reviewers weren't independent; debugging hands you one probe at a time and reads back what you paste; security-audit gives reproducers as code with their command, its confidence capped until you paste a failing run.
- **Write downloads for you to take to Claude Code:** shape's brief and progress log, the plan from plan (paths marked provisional), setup-project's config (each command marked unproven), and the design file, voice file and copy deck.
- **Hand over a command or a kickoff:** build writes one task at a time and gives the code as files or a patch; ship gives the version level, the pull request text and the push and pull request commands; verify picks the checks and gives their commands, cheapest first, with every claim unverified until you paste the output. living-docs can't keep hash-stamped docs there; it runs only the light sweep on uploaded docs.

There are no hooks in the app, so the house rules reach it through the line under each skill's title, which carries the firm list and points to `rules/house-rules.md`.

## Status

Versions 0.24.0 to 0.34.0 folded parts of 31 other plugins into dev-skills (see Replaces). 0.24.0 put the house-rules line in every skill and widened the Bash guard. The releases after it covered starting, building, quality, architecture, security, design, writing, the web and continuity, and added the architecture and prose skills. 0.34.0 adds the trigger-overlap check and the Replaces table. Version 0.23.0 removed the prompt and stop hooks, made the skills guidance rather than restrictions, made chaining and prototypes opt-in, light docs the default and setup work in an empty repo, made retro opt-in, capped review standards at 20 rules, runs small plans in one session and updates living docs once per phase. Version 0.22.0 added review's design and accessibility lens, verify's accessibility check and the design and accessibility routes. Version 0.21.0 added the accessibility skill. Version 0.20.0 made a prototype required for every change to what people see, added the direction prototype and plan's prototype gate. Version 0.19.0 added the design skill's System and the token deck. Version 0.18.0 added the design skill's Explore and Critique. Version 0.17.0 added the design skill (Set up) and the Design file, Accessibility target and Accessibility check config lines. Version 0.16.0 added the voice skill's Audit, the copy deck and the voice check. Version 0.15.0 added the voice skill (Set up and Write). Version 0.14.0 lets cloud sessions start the next phase on their own. Version 0.13.0 added the writing-skills skill, the last of the set. Version 0.12.0 added the prototype skill. Version 0.11.0 added the audit skill. Version 0.10.0 added the living-docs skill. Version 0.9.0 added the domain-docs skill. Version 0.8.0 added the security-audit skill. Version 0.7.0 added the retro skill, the runner's retro step after each merge and the `Review standards` config field. Version 0.6.0 added the git, prompt and stop hooks and setup-project's branch protection step. Version 0.5.0 added the ship skill with automatic versioning; build ends by calling it. Version 0.4.0 added the debugging skill. Before that came the workflow (shape, plan, build and the phase runner), the quality gates (testing, verify, review) and the foundation (house rules, hooks, setup-project, hygiene check).

## Running a program of phases

After `shape` writes a brief and it's merged, run every phase unattended, one fresh session each:

In a Claude Code session, ask to run the brief's phases automatically. The build skill prints the command with the script's installed path; run it in a terminal at the repo root:

```bash
bash <plugin folder>/skills/build/scripts/run-phases.sh docs/specs/<date>-<program>-design.md
```

Each session plans and builds its phase, opens a pull request, writes the progress log entry and prints a status line. The script waits for the pull request to merge, then starts the next phase. A retro after each merge is opt-in: with `--retro`, the script runs a retro session on each merge and waits for the retro's pull request to merge before the next phase. It stops when a phase is blocked or needs you; fix that, run it again, and it carries on from the progress log. `--help` lists the options.

## Running a chained program in the cloud

`run-phases.sh` needs a terminal. A chained run needs none: each cloud session starts the next one when it ends.

Chaining is opt-in. A cloud session that runs a phase of a program, or the retro after one, chains at its end only when its prompt has the line `Chain: on`; the prompts the chain writes carry it forward. `run-phases.sh` puts `Chain: off` in its own prompts, since it starts each next session itself. A session without the scheduling tools (`send_later`, `list_triggers`), such as a local terminal session, doesn't chain, and a build of a plan with no brief never does.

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

The `Chain: on` line turns chaining on, and its next line has the fallback for a session without the plugin, which a hand-written prompt lacks. When a chained session ends with a DONE status, it runs `next-step.sh` and schedules a one-time task for five minutes later, named `<program>: phase <n>`, or `<program>: retro after phase <n>` when retros are on. When the task fires, that session starts the next session with `create_session`. The steps are in [skills/build/references/chaining.md](skills/build/references/chaining.md). The chain runs one phase after another to the last phase. To add a retro after each merged phase, put the line `Retro: on` under `Chain: on`; the chain then alternates phase, retro, next phase, and carries the line forward.

**What a chained session gets.** It gets the repo, push access, the scheduling tools and push notifications. It doesn't get the dev-skills plugin, so the prompt has it follow the skill files from a copy of dev-skills: the repo's `.dev-skills/` copy if it has one, else a fresh clone. dev-skills is public, so the clone needs no access and gets the current version. Only when the clone fails does the session attach dev-skills with `add_repo`. Hooks don't run there. A task that starts a fresh session gets no repo and no tools, which is why the chain doesn't use one. A session started by `create_session` begins on the repo's default branch, so keep the allow rules (and any `.dev-skills/` copy) on the default branch.

**Chaining in another repo.** dev-skills is a public repo, so a chained session in any repo clones the current version itself; it uses `add_repo` only when that clone fails, since auto mode refuses `add_repo` in a session another session started. A copy committed at `.dev-skills/` is optional: the prompt reads it before cloning, so it pins the run to that version.

```bash
git clone --depth 1 https://github.com/JoeyHartz/dev-skills .dev-skills && rm -rf .dev-skills/.git
```

The copy doesn't update itself: refresh it by hand the same way when dev-skills changes.

**Allowing the chain's tools.** Setup-project offers to add the tools a chained run calls to `permissions.allow` in the repo's `.claude/settings.json`, so the run doesn't stop at a permission prompt. For a repo set up before this, run setup-project again or add them by hand from its closing optional question. In a repo with no `.dev-skills/` copy, the entries include the clone and reads of `/tmp/dev-skills`, which the chain uses first, and `add_repo`, its fallback when the clone fails. Auto mode refused `add_repo` in sessions started by another session; whether an allow rule changes that is untested (the test's sessions started on a branch without the rule).

**To stop a run,** delete the pending scheduled task named `<program>: ...`. Nothing else is scheduled.

**What notifies you.** A push notification arrives when the run stops (a status other than DONE), when the last phase is done, when a session can't schedule or start the next one, and when a started session fails. Each new session is a child of the last. The platform allows 8 in a line, so a run stops after about 8 steps with `NEEDS_OWNER` and the prompt to paste. Paste it in a new session to start a fresh line. A session with no push notification tool says so in its last message.

**Carry on after a stop.** Fix what stopped the run, then print the next prompt at the repo root, with the brief, the step that last finished DONE (`phase` or `retro`), its phase number and its pull request (`none` after a retro with no changes):

```bash
bash <dev-skills>/skills/build/scripts/next-step.sh <brief> --after <phase|retro> --phase <n> --status 'STATUS: DONE pr=<n>'
```

Add `--retro` when the run had `Retro: on`.

Paste the lines after `PROMPT:` in a new cloud session, and the chain carries on from there.

A phase cut off mid-build restarts the same way: build writes the phase's progress-log entry after each task, marked `IN PROGRESS` with a `### Resume` section, and a new session on the pushed branch carries on from that entry.

## Developing

Run `python3 scripts/check_skills.py` and `bash tests/run.sh` before every commit. [AGENTS.md](AGENTS.md) points to the writing-skills skill, which has the rules. This plugin uses semantic versioning, because every project depends on its config format.

## Credits

[CREDITS.md](CREDITS.md) lists the 31 projects dev-skills adapts material from: PostHog, ponytail and the plugins in Replaces (the three from anthropics/claude-plugins-official share one entry). 24 are under the MIT License and six under the Apache License 2.0; Anthropic's claude-security allows its ideas only, which dev-skills uses in its own words.

# dev-skills: the rest of the set

Status: approved
Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md

## Goal

dev-skills 0.3.0 has the foundation (house rules, hooks, setup-project), the quality gates (testing, verify, review) and the workflow (shape, plan, build, the phase runner). This program adds the rest of the 16-skill set from the design doc (README.md links it), so a change can go from idea to merged pull request, version bump and retro with no step done by hand, and so the superpowers and mattpocock plugins can be removed. After phase 3, superpowers can go; after the last phase, mattpocock can go.

## Decisions already made

Joey's decisions. A plan or a builder never reopens these; a conflict with the code is a question for Joey.

1. **No pull request review by a person.** A pull request merges when every required check passes. The session that opened it watches the checks, fixes failures and merges.
2. **Fix rounds:** three rounds on a failing check, then stop and tell Joey rather than looping. The number comes from the config's Workflow section.
3. **A retro runs after each merge,** in a fresh session, and proposes its changes as a separate pull request that goes through the same loop.
4. **Versioning is automatic,** decided by the config's scheme. Size scheme (Joey's sites): major touches every aspect of the release; minor is a substantial change to a feature, a new feature, a substantial interface or backend change, or a substantial security or bug fix (triggers: a new screen, new stored data, a new email or notification, a new route or endpoint, any security fix); patch is any small change. Semver (dev-skills, the job board's feeds): major breaks, minor adds, patch fixes. The pull request states the level and the trigger it matched.
5. **Features stand alone,** each with its own source paths, end-to-end specs and version in the config's feature map. The release version moves by the largest bump among features changed since the last release.
6. **Changes that always wait for Joey,** whatever the merge policy: changes to CI workflows and branch protection, and the config's own "always wait" list.
7. **Five hooks, no more:** session start, subagent start (both exist), prompt submit (suggests a skill, never blocks), before a git or GitHub command (blocks force pushes, branch deletion and merges outside the ship skill), and session stop (refuses to end a build session whose ledger shows work not verified).
8. **The set is named dev-skills,** lives in JoeyHartz/dev-skills, and each project keeps its config at `.claude/project.md`.
9. **living-docs is generic.** Joey's careers-industry-wp docs system is the model, with everything WordPress- or toolchain-specific moved into the config.
10. **The CI change in phase 1 is approved here:** phase 1 may change `.github/workflows/check.yml` to run the new test runner. Later workflow changes wait for Joey.
11. **Joey merges phases 1 and 2 by hand.** From phase 3 on, ship merges, and this repo's config says `Merge: auto`.
12. **When ship can't merge, the session stops and says so.** Checks still failing after the last fix round: `STATUS: BLOCKED`. A change on the "always wait" list, or `Merge: wait`: `STATUS: NEEDS_OWNER`, naming the pull request. `STATUS: DONE pr=<n>` means merged, or merge-ready under `Merge: wait` only while phases 1 and 2 run.
13. **ship merges by watching, then merging.** It polls the required checks through the REST API and calls the REST merge route when all pass. It doesn't use GitHub's auto-merge switch (cloud sessions can't turn it on); branch protection is the backstop that refuses a merge with failing checks.
14. **The required checks come from the config's "Required checks on pull requests" line.** A config with no required checks listed means ship stops with NEEDS_OWNER rather than merging unchecked.
15. **The runner waits for each retro's pull request to merge** before starting the next phase, so each phase works under the rules the last retro added. Retro prints a status line like build's.
16. **Phase 7's scenario runs in careers-industry-wp on a local throwaway branch,** with a copy of the example config, never pushed.

## Builder's calls

1. How the git hook tells a merge by the ship skill from any other merge, as long as an agent can't trigger it by accident. The hook blocks pull request merges only (`gh pr merge`, the REST merge route); local `git merge` and `git pull` stay allowed, because build merges parallel worktrees locally.
2. File layout inside each skill's `references/` and `scripts/`.
3. Which upstream passages to adapt for each skill, within the sources each phase names.
4. Whether a small skill's guidance lives in SKILL.md or a reference, within the 20,000-byte cap.

## Anti-goals

1. No skill names a language, framework or repo. Those facts live in a project's `.claude/project.md` or in the setup-project examples.
2. No general-purpose code indexer or doc-site generator. living-docs uses the commands a project's config names.
3. No hooks beyond the five in Decision 7, and none that runs on every tool call except the git hook, which matches git and GitHub commands only.
4. No skill force-pushes, deletes a branch, edits a test to make a check pass, or weakens a required check.
5. No real GitHub calls or network in tests: stub `claude` and `gh`.

## How to work

Each phase is one session and one pull request, run in a Claude Code cloud session with this repo attached. Joey starts each session by hand with the kickoff prompt; `run-phases.sh` needs a terminal that stays open, which cloud sessions don't keep. Cloud sessions can't use GitHub's GraphQL API or delete branches, and may be refused branch protection changes: when an API call is refused, give Joey the exact settings to change in GitHub's web settings instead. In order:

1. **Plan.** Call the Skill tool with `plan` for the phase. The plan names this brief as its Spec, copies Global constraints word for word, and reads the progress log's "For the next phase" first. Read the code as built: earlier phases may have changed names.
2. **Read the sources.** Each phase names its upstream sources. Clone them once into a scratch folder outside the repo (`git clone --depth 1 https://github.com/<owner>/<repo>`); for PostHog, a sparse checkout of `.agents/` is enough. Read the named files in full before planning the skill. Adapt; don't copy wholesale.
3. **Build.** Call the Skill tool with `build` with the plan. Subagents write the skill; the session coordinates, reviews and verifies.
4. **Test the skill** the way 0.3.0 was tested: a scenario run with a fresh subagent or `claude -p --plugin-dir .` on a small practice repo, then fix what the run shows. The pull request says what the run did and what changed after it.
5. **Finish.** Open the pull request, write the progress log entry, and print build's status line. From phase 2 on, ship does this.

Sizing: one task is one reviewable change (a SKILL.md, a reference, a script with its test, a hook with its test). Each task names the exact files, the frontmatter description and the "done when" of each step.

If a session runs long: past about 70% of the context before the final review, finish the task in progress, open the pull request as a draft, and write the progress log entry so the next session can resume.

## Domain words

Terms the skills already use, kept as they are: **brief**, **phase**, **plan**, **ledger**, **Ruling**, **progress log**, **status line**, **feature map**, **smoke specs**, **shared paths**, **house rules**. New in this program:

| Word | Meaning | Changes to existing entries |
| --- | --- | --- |
| **Fix round** | One push of a fix for a failing check, then one wait for the checks. | New. |
| **Release version** | The version a release ships under, in the files the config's Versioning section names. | New; feature versions live in the feature map. |
| **Retro** | A session after a merge that turns its lessons into proposed checks and rules. | New. |

## Phases

In order; each builds on the ones before.

1. **debugging, and a test runner.** A `debugging` skill: no fix until a fast, repeatable command reproduces the symptom; ranked hypotheses tested one at a time; after three failed fixes, question the design rather than try a fourth; a human-in-the-loop script for repros only a person can do; a fixed report shape for a failing CI check (the check, the first real error, the cause, the fix, the evidence). It hands flaky tests to the testing skill's reference. Also `tests/run.sh`: runs every test script in `tests/` with stub `claude` and `gh` on PATH, and exits non-zero on any failure. Move the hook test out of the workflow into `tests/`, add the phase runner's stub tests (two phases in a row, BLOCKED, no status line, a closed pull request, a pull request not merged in time, a dirty tree, nothing to run, bad arguments) and tests for `task-brief.sh` and `review-package.sh`, and make the workflow run `bash tests/run.sh`. Sources: mattpocock `skills/engineering/diagnosing-bugs`; superpowers `skills/systematic-debugging` and `tests/systematic-debugging`; PostHog `.agents/skills/debugging-ci-failures`.
   - This is the largest phase. If it runs long, ship the skill and the test runner with the hook test, and leave the remaining script tests for the next session as the brief's "runs long" rule says.
   - Done when: a scenario run on a planted bug reproduces it before any fix and names the root cause; `bash tests/run.sh` passes locally and in CI, and fails when one runner behavior is broken on purpose.
2. **ship, with automatic versioning.** A `ship` skill that takes a finished branch to a merged pull request. It writes the description (the problem first in about 150 words; what changed for a person; what was not checked; one-way or two-way door and blast radius). It bumps the version by the config's scheme, in the same pull request, stating the level and the trigger it matched, and only when the branch's version doesn't already differ from the base branch's; with a feature map, it bumps each touched feature's version and moves the release version by the largest bump. It watches the required checks through the REST API, and on a failure calls the Skill tool with `debugging`, pushes a fix and watches again, up to the config's fix rounds. It merges when every required check passes and the change isn't on the "always wait" list: GitHub auto-merge when the repo allows it, otherwise a REST merge after the checks pass. It never merges with a failing or missing required check, and it stops and says why. It removes a worktree only after the merge. build's step 5 calls ship instead of opening the pull request itself, and prints the status line after ship finishes. setup-project's template and both examples gain anything ship needs from the config. This repo's config switches to `Merge: auto` in this phase's pull request, taking effect once Joey merges it. Sources: PostHog `.agents/skills/writing-pr-descriptions`; mattpocock `skills/engineering/pr`; superpowers `skills/finishing-a-development-branch`.
   - Done when: a scenario run against a stub `gh` merges a passing pull request with the right version bump, runs a fix round on a failing check, stops after three failed rounds, and stops for a change on the "always wait" list.
3. **The git, prompt and stop hooks, and branch protection.** Add the three hooks Decision 7 lists that don't exist yet, each with tests in `tests/`: before a git or GitHub command (blocks `push --force` and `-f`, branch deletion locally and remotely, and merges not made by ship, with a message saying what to do instead); prompt submit (one line naming the skill a new idea, a bug, a plan or a release should use, from a routing table in `rules/`); session stop (refuses to end when the most recently changed build ledger has a task dispatched but not complete, or no `Verify:` line, and says which; it lets the session end once a BLOCKED or NEEDS_OWNER status line is printed, and never refuses twice in a row, using the Stop event's `stop_hook_active`). build gains a `Verify: <one line of verify's result>` ledger line in this phase. Session start also names the current phase and its last status from the progress log, when there is one. setup-project gains a branch protection step: it shows the exact settings (required checks from the config, auto-merge allowed, no force pushes, no deletions) and the `gh api` command, and applies them only after the owner says yes. Sources: mattpocock `skills/misc/git-guardrails-claude-code`; Claude Code's hooks documentation (PreToolUse, UserPromptSubmit and Stop events).
   - Done when: the hook tests pass in CI; a session with the plugin can't force-push or delete a branch; ending a build session with an unverified task is refused; and the setup-project scenario shows the protection settings and waits for a yes. After this phase, superpowers can be removed.
4. **retro, run after each merge.** A `retro` skill (started by hand, and by the runner): it reads the merged pull request, the progress log entry, the ledger and the session's review findings; traces each lesson to a moment in the work; turns mechanical lessons into checks and judgment lessons into reviewer standards or house rules; keeps AGENTS.md and CLAUDE.md to pointers, so they shrink; and opens its proposals as a separate pull request. `run-phases.sh` runs a retro session after each merged phase, before the next phase (a `--no-retro` option skips it), and ship's final message names the retro as the next step when no runner is running. Sources: mattpocock `skills/engineering/retro`; PostHog `.agents/skills/editing-agents-md`.
   - Done when: a retro scenario on a merged practice pull request proposes at least one check and one standard, each traced to its moment, as a pull request; the runner's tests cover the retro step and `--no-retro`.
5. **security-audit.** Threat-model a change or an area, then report only exploitable findings: threats first, then assessment; each finding with a specific request that exploits it and a confidence of 3/5 or higher; a test that fails before any fix. A new-data-type checklist: export, erase, and every exit channel (pages, APIs, feeds, email, CSV, calendar files) probed for leaks and injection. Stack catalogs as optional references, named by the config's languages; the first catalogs are WordPress, Python and Cloudflare Workers. review's Security lens points here for a full audit. Sources: PostHog `.agents/skills/security-audit`.
   - Done when: a scenario run on a practice repo with a planted leak finds it with an exploit request and a failing test, and reports nothing it can't exploit.
6. **domain-docs.** Keep the glossary, decision records and invariants current: one meaning per glossary term; a decision record only when the choice is hard to reverse, surprising and a real trade-off; old records amended in place with a dated banner, not piled up; invariants with "kept by" and "limit"; a locked-decisions list; a shortcut log (the `shortcut:` markers) and a tried-already log. shape calls it when terms settle. Sources: mattpocock `skills/engineering/domain-modeling` and `skills/in-progress/perfect-docs`; PostHog's invariants, locked decisions, COMPROMISES and tried-already pages (search the repo for them).
   - Done when: a scenario run adds a glossary term and a decision record in a practice repo's own formats, and declines to write a record for an easy-to-reverse choice.
7. **living-docs.** The generic version of Joey's careers-industry-wp docs system, as the design doc's "The living-docs skill" section describes: index units with a hash per unit; one doc entry per unit carrying the hash it was checked against; facts per unit; code notes for disagreements (open, intended, fixed), never bending prose to what the code seems meant to do; coverage of missing, orphan and stale entries with a strict switch; stamp per unit only after re-reading it; sweep the prose no hash covers; generate an agent reference and say coverage is partial. It runs the commands the config's Domain and docs section names, and fixes the eight problems the design doc lists as guidance for new setups. An adoption reference says how to start in a repo with no docs system. verify and review already ask for the docs commands; check they still match. Sources: careers-industry-wp `AGENTS.md`, `docs/site/WRITING.md` and `docs/site/scripts/`.
   - The session attaches careers-industry-wp alongside this repo.
   - Done when: a scenario run in careers-industry-wp, on a branch that changes one function, lists the stale entry, updates and stamps it, and sweeps the prose, using only the config's commands.
8. **audit.** A read-only health report, started by hand: priority order correct, safe, holds under load, tested, fast, lean; at most 20 findings, each with a concrete case; "empty is healthy"; the deletion test for shallow modules; the `shortcut:` debt list; shrink-only baselines for known debt. Joey's batch method: parallel area reviewers, Confirmed versus Plausible, a "done well" section, and a status table through the fix loop. It checks the feature map: every source file belongs to a feature or to the shared paths, and every spec to a feature. Sources: ponytail `skills/ponytail-audit` and `skills/ponytail-debt`; mattpocock `skills/engineering/improve-codebase-architecture` and `skills/engineering/codebase-design`.
   - Done when: a scenario run on a practice repo returns a ranked report of at most 20 findings with concrete cases and flags a file missing from the feature map.
9. **prototype.** Throwaway prototypes to settle a design question: a prototype that needs tests is no longer a prototype; show variants inside the real page, not an empty route; rewrite the winner properly through plan and build. shape offers it when a question is easier to see than to answer. Sources: mattpocock `skills/engineering/prototype`.
   - Done when: a scenario run answers a layout question with two variants in a practice page and ends by handing the winner to plan.
10. **writing-skills.** Rules for writing and testing these skills, so the set can grow without the design doc: the description says when to use the skill; match the form to the failure (prohibitions only for discipline failures, recipes for output shape); test a prohibition against a no-guidance control first; pressure scenarios; size caps and the hygiene check; credit sources. AGENTS.md's "Writing a skill" section becomes a pointer to it. A last task checks the whole set against it and fixes what it finds. Sources: superpowers `skills/writing-skills` and `tests/writing-skills`; mattpocock `skills/productivity/writing-for-agents`; PostHog's skill handbook (search `.agents/` for it).
    - Done when: a scenario run writes a new practice skill that passes the hygiene check and comes with a control run and a pressure run; every existing skill passes the new rules. After this phase, mattpocock can be removed.

## Global constraints

Every phase plan copies this section word for word into its Global Constraints, and every task review checks against it.

1. Skills stay language-neutral: no language, framework, tool or repo is named in a skill as a fact. Project facts go in `.claude/project.md`; stack-specific guidance goes in an optional reference named by the config's languages.
2. Follow AGENTS.md's "Writing a skill": one folder per skill, `name` matching the folder, a description that says when to use it, SKILL.md under 20,000 bytes, a checkable "done when" on every step, positive targets with prohibitions only for hard limits, and skills calling each other with "Call the Skill tool with `<name>`".
3. Every phase bumps the minor version in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`, adds a CHANGELOG entry, credits its sources in CREDITS.md, and updates README.md's table and status. `python3 scripts/check_skills.py` reports 0 problems.
4. Every script and hook has tests in `tests/` that run in CI with stub `claude` and `gh`; no test calls GitHub or the network.
5. Scripts and skills reach GitHub through `gh api` (the REST API), not GraphQL commands such as `gh pr view` or `gh pr checks`.
6. Nothing in the set force-pushes, deletes a branch, edits a test or snapshot to make a check pass, or weakens a required check. Changes to CI workflows and branch protection stop for the owner (Decision 10 is the one exception).
7. A new config field goes in `skills/setup-project/references/project-template.md` and both examples, with a default that keeps existing configs working.
8. Each new skill is tested before its pull request with a scenario run, and the pull request says what the run did and what changed because of it.
9. Words a person reads (skill text, messages, pull request descriptions) are plain, short sentences in the voice of the existing skills.

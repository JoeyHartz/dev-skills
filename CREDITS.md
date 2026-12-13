# Credits

dev-skills adapts ideas and wording from these projects, each under the MIT License unless the table names another. Each skill that copies material lists its sources at the end of its own credits section as it is added.

| Project | Copyright | What dev-skills takes |
| --- | --- | --- |
| [PostHog](https://github.com/PostHog/posthog) (outside `ee/`) | PostHog Inc. | Test value gate, review validator, path-scoped rules, enforcement tags, untrusted-text rules, ratchet baselines, default copy rules |
| [ponytail](https://github.com/DietrichGebert/ponytail) | Dietrich Gebert | Smallest-complete-change rules, the `shortcut:` marker, injecting rules into subagents |
| [superpowers](https://github.com/obra/superpowers) | Jesse Vincent | Evidence before claims, planning and subagent-driven build, skill-testing method, session-start hook pattern, approaches with a pick before the brief; parallel agents for unrelated failures, a labelled self-review with no subagents, the harness's worktree tool and the commit a worktree starts from |
| [mattpocock/skills](https://github.com/mattpocock/skills) | Matt Pocock | Per-repo setup config, grilling, specs and slices, domain glossary and ADRs, writing for agents, the owner's setup checklist, test seams named before the tasks, the already-built and already-rejected check, primary sources for outside facts, questionnaires for someone else, a destination and a not-yet-specified list; code smells reported with their cost, the hunk-by-intent method for merge conflicts |
| [VectorLabAU/skills](https://github.com/VectorLabAU/skills) | VectorLab | Recommended-first setup interview; the Unproven rule |
| [lsdimi/design-superpowers](https://github.com/lsdimi/design-superpowers) | Dimitrios Arapis | Announcing the design system's maturity; review report rules |
| [cuellarfr/design-skills](https://github.com/cuellarfr/design-skills) | Carlos C. | Context-first critique and its feedback formula, "last time" interview questions, jobs-to-be-done grilling, the five-layer WCAG 2.2 audit |
| [anthropics/knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins) (Apache License 2.0) | Anthropic | The critique's first-impression pass |
| [superdesigndev/superdesign-skill](https://github.com/superdesigndev/superdesign-skill) | Superdesign | Design-system fidelity in prototypes; reproducing the current screen before varying it |
| [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) `frontend-design`, `claude-code-setup` and `claude-md-management` (Apache License 2.0) | Anthropic | Self-review of a design against its brief; one or two automations offered from repo signals; retro's smells for dead commands or paths and for generic advice |
| [megapowers](https://github.com/lawzava/megapowers) | lawzava | Safe effects: the owner's yes for that exact target, and reading back the real result; the subagent report contract; the Bash guard's rules (deny-destructive rules and case table, the once-per-command discard pause); tool config read as keys, never values, and one re-login; the one fact that makes a change safe, and where the caller search stops; classing each claim by its evidence; taking the next step instead of announcing it, an item blocked after three tries, long output saved to a file, a lane's report as a claim to check, a verified no-op, a readback for an outside effect, error ownership, bounded concurrency and retries safe to repeat as review checks |
| [agent-protocols](https://github.com/arneesh/agent-protocols) | Arneesh Aima | Source-driven development: the installed version, then its own docs; karpathy-guidelines: every changed line traces to the request; each direction's bet and its cheapest test; "should" and "might" as decisions; the spike's question, evidence, timebox and proceed, pivot or stop; rollback steps and the signal to take them, data changes that stay compatible during a rollout, what was deliberately left untouched, a browser check of a change people see, replacement first and zero use before a removal, CI gates cheapest first, a removal date for a feature flag |
| [zizi-skills](https://github.com/ziazon/zizi-skills) | Zia Saidi | Source-driven development (which zizi-skills adapts from [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills), Addy Osmani); recording a missing config fact in the same session; checking an earlier decision against what shipped since; each direction's bet and its cheapest test; facts tagged verified or belief, sweeping merged branches after a merge, expand and contract for a stored shape |
| [agentic-council](https://github.com/dtsong/agentic-council) (Apache License 2.0) | dtsong | The lens round's lenses, from its engineering agents with every persona removed; time-boxed prior art; the three-view quick take; a rollback named for each release, additive changes before removals |
| [supermatt](https://github.com/svyatov/supermatt) | Matt Pocock and Leonid Svyatov | Dependency vetting: the install name from upstream, not a registry search; expand, migrate and contract for a wide change; checked claims in a task; the smallest option in every choice, a checkable basis for every idea, "what would you do", one contract for sides that deploy apart, the smallest version first, the lens round's independent positions and single challenge round; each parallel worker's own ports and databases, a secrets read before a commit, watching the runs a merge started, QA that reads each write back on scratch state, one contract checked with real responses, applying only an option recommended in words; the adversarial and validator passes, known bug classes and the pattern of failed guesses, characterization tests, never deleting a test's only guard, refactoring only under tests, files moved only for friction, retro's steering contradictions, resolving merge conflicts |
| [Recusive/Orbit-plugin](https://github.com/Recusive/Orbit-plugin) (the audit suite) | Recusive | Review notes for React and Rust, the state, first-timer and error-message readings, a plan audited before its code, questions for long sessions and safe-rollout order |
| claude-security (Anthropic's terms; ideas only, no wording) | Anthropic | The guard's ask rules: stopping processes and changing git settings outside the project |

The foundation release uses:

- `rules/house-rules.md`: ponytail (smallest change, never-cut list, `shortcut:` marker, closing risk line), superpowers (evidence before claims), PostHog (untrusted text, comments say why).
- `hooks/`: superpowers (session start) and ponytail (subagent start).
- `skills/setup-project/`: mattpocock (setup-matt-pocock-skills: explore, then ask with a recommended answer).

The 0.2.0 skills use:

- `skills/testing/`: PostHog (writing-tests gate, determinism rules, tests that guard nothing; fixing-flaky-tests; maintaining-python-tests), superpowers (writing-good-tests: name the break, independent expected values, mock checks, mutation check), mattpocock (tdd: tautological tests, vertical slices, mock at system boundaries).
- `skills/verify/`: superpowers (verification-before-completion: the claim-to-evidence table), PostHog (verifying-changes: cheapest sufficient layer, mixed diffs take the highest layer).
- `skills/review/`: mattpocock (code-review: spec axis, parallel fresh reviewers, 400-word briefs), ponytail (ponytail-review: concrete case for every finding, four-part findings, verdict line), PostHog (qa-team independence; review-hog lenses and validation criteria, precision over recall), superpowers (task reviewer: missing, extra, misunderstood; receiving-code-review).

The 0.3.0 skills use:

- `skills/shape/`: mattpocock (grill-with-docs and grilling: frontier rounds with a recommended answer, facts found rather than asked, glossary and ADRs updated as terms settle; to-spec: the brief's sections), superpowers (brainstorming: the builder-check prompt).
- `skills/plan/`: superpowers (writing-plans: a plan is the decisions the implementer can't make alone, Global Constraints, Interfaces, the self-review), mattpocock (to-tickets: vertical slices, expand and contract).
- `skills/build/`: superpowers (subagent-driven-development: the ledger, Rulings, stop conditions, implementer statuses, files instead of pasted history, explicit models, task brief and review package scripts, the fix loop and scoped re-review).

The 0.4.0 skills use:

- `skills/debugging/`: mattpocock (diagnosing-bugs: the feedback loop first, ranked ways to build it, shrink the repro, three to five falsifiable hypotheses, tagged debug logs, the correct seam for a regression test, the human-in-the-loop script), superpowers (systematic-debugging: root cause before any fix, one change per probe, three failed fixes question the design, root-cause tracing, boundary logging, finding a polluting test; its pressure scenarios shaped the scenario run), PostHog (debugging-ci-failures: rule out an outage, the first meaningful failure, classification, a base rate before calling a failure transient, the report shape).

The 0.5.0 skills use:

- `skills/ship/`: PostHog (writing-pr-descriptions: lead with the need from a source and never invent one, about 150 words above collapsed blocks, one fact per bullet, state what wasn't checked, keep the repo's template headings), mattpocock (pr: evidence before and after, merge danger as a one-way or two-way door and its blast radius), superpowers (finishing-a-development-branch: run the checks on the tree you integrate, never force-push a rejected push, remove only worktrees you made and never with `--force`, leave the branch).

The 0.6.0 hooks use:

- `hooks/bash-guard.sh` (then `git-guard.sh`): mattpocock (git-guardrails-claude-code: a PreToolUse hook on Bash that blocks dangerous git commands with exit 2).
- `hooks/` and `skills/setup-project/`: the Claude Code hooks documentation (PreToolUse input and output).

The 0.7.0 skills use:

- `skills/retro/`: mattpocock (retro: improve the environment, not the code; mechanical lessons become checks, judgment lessons go to the reviewer; AGENTS.md as pointers), PostHog (editing-agents-md: the rung ladder, the six smells, invariants with a trigger, the file gets shorter).

The 0.8.0 skill uses:

- `skills/security-audit/`: PostHog (security-audit: threat model before assessment, source-to-sink trace, exploit request, confidence scale and the 3/5 floor, the not-a-finding list, severity rubric, reproducer tests that fail before the fix).

The 0.9.0 skills use:

- `skills/domain-docs/`: mattpocock (domain-modeling: glossary rules, the three record tests; perfect-docs: one home per fact, one sense per term), PostHog (invariants page shape, locked decisions, COMPROMISES, things already tried).

The 0.10.0 skill uses:

- `skills/living-docs/`: careers-industry-wp (the owner's docs system: units and hashes, one entry per unit, facts, code notes, coverage with strict, stamp after re-reading, the prose sweep, the agent reference).

The 0.11.0 skill uses:

- `skills/audit/`: ponytail (ponytail-audit: the ranked report, a concrete case for every finding, the lean kinds, the verdict; ponytail-debt: the shortcut marker inventory and its upgrade triggers), mattpocock (improve-codebase-architecture and codebase-design: module, interface, depth, seam, locality, leverage and the deletion test), PostHog (ratchet baselines: shrink-only counts of known debt).

The 0.12.0 skill uses:

- `skills/prototype/`: mattpocock (prototype: throwaway code that answers one question, UI variants on the real page with a switch and a floating bar, the logic demo over a pure module, keep the prototype on a branch out of main).

The 0.13.0 skill uses:

- `skills/writing-skills/`: superpowers (writing-skills: test before writing, match the form to the failure, micro-tests against a no-guidance control, pressure scenarios and pressure types, the rationalization table and red flags, descriptions that say when and never summarize), mattpocock (writing-for-agents: context pointers, the information hierarchy and progressive disclosure, completion criteria, leading words, negation, pruning no-ops; skill mechanics: model-invoked vs user-invoked), PostHog (the skill handbook: how many skills is too many, docs or skill, focused skills with references).

The 0.14.0 change uses:

- `skills/build/scripts/` and `skills/build/references/chaining.md`: no outside source. The scheduling and session tools are the platform's, used as their own descriptions say.

The 0.15.0 skill uses:

- `skills/voice/`: PostHog (writing-user-facing-copy: sentence case, one direct tone, plain language, no editorializing, no punchy or clever lines, no em-dashes, errors that say what to do next, feature names as people see them).

The 0.17.0 skill uses:

- `skills/design/`: VectorLabAU (the setup interview: facts first, each question with its recommended answer first), lsdimi (design-superpowers: announcing the design system's maturity before design work).

The 0.18.0 skill uses:

- `skills/design/`: cuellarfr (design-critique: context before judging and the feedback formula of what's wrong, the principle, why it matters to the user and a fix; ux-research: "tell me about the last time" story questions; ux-strategy: jobs to be done), anthropics knowledge-work-plugins (design: the reuse-first "why it's not enough" line for each new component; design-critique: the first-impression pass), VectorLabAU (a visual claim nobody saw is Unproven, never a pass), lsdimi (design-superpowers: review report rules), Nielsen's usability heuristics as NN/g publishes them (Jakob Nielsen).

The 0.19.0 skill uses:

- `skills/design/` (System): no outside source; the token deck follows the voice skill's Audit and copy deck.

The 0.20.0 skills use:

- `skills/prototype/`: superdesign-skill (variants use the project's own design system; reproduce the current screen before drafting variants), claude-plugins-official frontend-design (check each design against the brief before handing it over).

The 0.21.0 skills use:

- `skills/accessibility/`: cuellarfr (design-skills: the five-layer WCAG 2.2 audit), VectorLabAU (a visual or interaction claim nobody saw is Unproven, never a pass). Deque's axe-core is only a tool the guidance runs in a browser, not adapted material.

The 0.22.0 change uses:

- `skills/review/` and `skills/verify/`: no outside source. The lens and the check apply the design and accessibility skills' own rules.

The 0.24.0 release uses:

- `rules/house-rules.md`: megapowers (safe-effects: a deploy, a message, a payment or a remote delete needs the owner's yes for that exact target; read back the real result), agent-protocols and zizi-skills (source-driven-development: read the installed version and that version's own docs, say what you could not verify), agent-protocols (karpathy-guidelines: every changed line traces to the request; mention unrelated problems instead of fixing them), supermatt (dependency-vetting: take the install name from the upstream project, not a registry search).
- `hooks/context.sh`: megapowers (subagent report contract).
- `hooks/bash-guard.sh`: megapowers (deny-destructive rules and case table, the once-per-command discard pause), claude-security (ideas only: ask before pkill, killall and global git config).

The 0.25.0 release uses:

- `skills/setup-project/`: megapowers (mcp-setup: report tool config keys, never values; one re-login, then the exact error and the owner's action), mattpocock (wizard: an exact ordered checklist for steps only the owner can do, and no invented menu paths), zizi-skills (project-config: verify a fact the config lacks and record it in the same session), claude-plugins-official (claude-code-setup's claude-automation-recommender: one or two automations from repo signals, none built without a yes).
- `skills/plan/`: mattpocock (to-spec: name the test seams first, existing and higher, as few as possible; to-tickets: a wide rename or retype goes expand, migrate in batches, contract), supermatt (to-tickets: the same three kinds of task, contract once no caller remains; triage: every claim about current code names the check that proved it, behaviour and interfaces where a path may move), megapowers (design-and-plan: the one fact that makes the change safe, and where the caller search stops), zizi-skills (planning: before acting on an earlier decision, check whether what shipped since changes its effect, and bring it back as a question).
- `skills/shape/`: superpowers (brainstorming: two or three approaches with trade-offs and a pick, ending with what you'd build), mattpocock (triage: look for the idea by concept before asking, already built or already rejected; research: primary sources, each claim cited; wayfinder: the destination first and a not-yet-specified list; to-questionnaire: who it goes to and what they need back, one-idea questions, most important first), supermatt (grilling: the smallest option in every choice; ideate: a checkable basis for every idea raised; research: facts kept apart from inferences; to-questionnaire, as mattpocock's; to-spec: one authoritative contract between sides that deploy apart; wayfinder: the smallest version, and whether building it shows more than planning; what-would-you-do: each option's cost and reversibility, then one recommendation), megapowers (evidence-research: stated, observed, sourced or inferred, and only the first three support a decision), agent-protocols (idea-refine: each direction's bet and its cheapest test; spec-analyst: each "should" or "might" is a decision or a deferral), zizi-skills (idea-refine, as agent-protocols'), agentic-council (council-scout: time-boxed prior art and maintained libraries; brainstorm command: three short views ending in one next step).
- `skills/prototype/`: agent-protocols (research-spike-and-poc: a spike writes its question, evidence and timebox first and ends in proceed, pivot or stop).
- `skills/shape/references/lens-round.md`: agentic-council (Apache License 2.0, dtsong; council-architect, -advocate, -operator, -skeptic and -strategist: the systems, user, operations, risk and scope checklists and their blind spots, with every persona removed and no vendor names; council command: 3 to 5 lenses, one that builds, one that challenges and the user lens; _council-engine: positions written independently, then one challenge round on 2 to 4 real clashes; council-steward: a third option, a clash of values goes to the owner with dissent kept), supermatt (jury: positions written before reading the others, a changed position needs a stated reason, a tie goes to the option cheaper to undo).

The 0.26.0 release uses:

- `skills/build/`: superpowers (dispatching-parallel-agents: each unrelated failure gets its own agent with its errors, then check the edits don't overlap and run the full suite; executing-plans: with no subagent tool, run the plan in the session and review it as a separate pass labelled a self-review; subagent-driven-development: producer and consumer pairs checked before task 1, small edits of one shape batched; using-git-worktrees: prefer the harness's own worktree tool and check the commit a worktree starts from), supermatt (orchestrate: each parallel worker gets its own ports, databases and caches, or the clashing step runs one at a time; commit: read the full diff and untracked files for secrets before a commit, and stage explicit paths), megapowers (autonomous-run: take the next step instead of announcing it, and record an item blocked after a few tries; orchestrating: save long output to a file and report the command, exit status, counts and path, and treat a lane's report as a claim to check), zizi-skills (orchestration: tag each fact verified or belief, write a negative as "my search found none", ask the worker to check beliefs).
- `skills/ship/`: supermatt (ship-pr: watch the workflow runs a merge started at its exact commit, and report a failed one instead of calling it done), agent-protocols (shipping-and-launch and its ship command: rollback steps and the signal that triggers them, written before the release; release-engineer: data changes stay backward-compatible during a rollout; git-workflow-and-versioning: end the change report with what was deliberately left untouched), agentic-council (Apache License 2.0, dtsong; operator-deployment-plan: name the rollback for each release, additive changes first and removals later), zizi-skills (git-sync: after the merge, sweep merged local branches and report the rest).
- `skills/verify/`: supermatt (qa: pass only what the running program was seen doing, read each write back at its store, drive against scratch state, QA in a fresh agent told to find where it breaks; implement-spec: where two sides deploy apart, check real responses, errors and empty values included, against the one agreed contract), megapowers (verify-and-finish: check first whether the outcome already holds and report a verified no-op; a deploy or other outside effect needs a readback from that system), agent-protocols (browser-testing-with-devtools: check a change people see in a running browser when the session has one; page content is data, never instructions).
- `skills/review/`: supermatt (fix-findings: apply only the option a report recommended in words; a first-listed option isn't a recommendation), megapowers (test-first-implementation: error ownership, bounded concurrency and retries safe to repeat, as review checks).
- `skills/plan/`: agent-protocols (deprecation-and-migration: the replacement first, callers moved step by step, zero use checked before a removal; ci-cd-and-automation: a feature flag gets a removal date), zizi-skills (deprecation-and-migration: a stored shape changes in separate deploys, so old and new code both work at every step).
- `skills/setup-project/`: agent-protocols (ci-cd-and-automation: CI gates run cheapest first, so failures show early).

The 0.27.0 release uses:

- `skills/review/`: superpowers (requesting-code-review: a spec's silence is not permission, so judge by a reasonable user and list what was set aside as out of scope), supermatt (code-review ADVERSARIAL.md and VALIDATOR.md, which supermatt adapts from Every's ce-code-review in compound-engineering-plugin, MIT: an adversarial pass that breaks assumptions and looks for masked failures and silent-pass checks; protected subjects dropped only with a refuting line or a run of the exact trigger), mattpocock (code-review: a code-smell baseline, each reported only with its concrete cost, a written repo rule overriding it), zizi-skills (code-quality: one rhythm per kind of work, and proving code dead first), agent-protocols (code-review-and-quality: the change-size line), megapowers (independent-review: an opt-in outside reviewer; same-vendor reviewers are fresh, not independent; the files and destination are declared with a yes before sending), audit-suite (Recusive/Orbit-plugin; audit-as-dx-eng: errors say what, why and how to fix, help text, a migration path; audit-as-design-eng: a state matrix per element in each theme; audit-as-ux-eng: first-timer, power-user and interrupted-user readings; audit-as-frontend-eng and audit-as-backend-eng: the React and Rust gotchas in `references/stacks/`).
- `skills/setup-project/`: megapowers (independent-review: the optional `Outside reviewer:` config line).
- `skills/audit/`: audit-suite (full-audit: audit a written plan before code, run only the relevant areas and say why others were skipped, raise an issue two areas share; audit-as-perf-eng: what grows and never shrinks, work on every keystroke, independent calls run one after another; audit-as-prod-readiness: write new data before deleting old, a temp file then a rename, old code reading new data after a rollback), supermatt (refactor: default verdict clean, refactor only under covering tests in small commits, revert a red step; improve-file-structure: move files only for friction, paths can be contracts), agent-protocols (code-simplification: find why code exists before removing it, a simplification that needs a test edited changed behavior).
- `skills/testing/`: supermatt (tdd characterization.md: pin untested code by asserting a known-wrong value and copying the actual in, break the code to prove coverage; improve-tests: never delete the only guard of a behavior, test our data and not the library), zizi-skills (tdd-skill: a green baseline first, restore a mutated file from a copy, never `git checkout -- <file>` on uncommitted work), agentic-council (Apache License 2.0, dtsong; craftsman-e2e-testing: sign in and seed through the API, drive only the journey under test; skeptic-edge-case-enumeration: edge cases by kind; oracle-ai-evaluation: a versioned example set, scoring methods and a regression check, in `references/llm-features.md`).
- `skills/debugging/`: agent-protocols (incident-response-and-postmortems: stop the harm with a reversible step, save logs and state, then find the cause), zizi-skills (debugging-and-error-recovery: check the instrument on a known-good case, a theory must explain every observation), megapowers (systematic-debugging: check outside a sandbox before calling a dependency broken, test sibling paths that share the cause), supermatt (diagnosing-bugs: known bug classes as first hypotheses, uncommitted work as a suspect, what each pattern of failed guesses points to).
- `skills/retro/`: supermatt (retro: steering contradictions outrank stale ones, trace a file's source before editing it), claude-plugins-official (claude-md-management's claude-md-improver, Apache License 2.0, Anthropic: smells for dead commands or paths and for generic advice).
- `skills/ship/` and `skills/build/`: supermatt and mattpocock (resolving-merge-conflicts: read why each side changed, keep both intents, invent nothing, run the checks, in `references/merge-conflicts.md`).
- `skills/plan/`: zizi-skills (adversarial-review: a point both reviewers agree on and a check confirms is settled; the owner is asked only the real choices).

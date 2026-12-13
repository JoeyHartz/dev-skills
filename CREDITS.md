# Credits

dev-skills adapts ideas and wording from these projects, each under the MIT License unless the table names another. Each skill that copies material lists its sources at the end of its own credits section as it is added.

| Project | Copyright | What dev-skills takes |
| --- | --- | --- |
| [PostHog](https://github.com/PostHog/posthog) (outside `ee/`) | PostHog Inc. | Test value gate, review validator, path-scoped rules, enforcement tags, untrusted-text rules, ratchet baselines, default copy rules |
| [ponytail](https://github.com/DietrichGebert/ponytail) | Dietrich Gebert | Smallest-complete-change rules, the `shortcut:` marker, injecting rules into subagents |
| [superpowers](https://github.com/obra/superpowers) | Jesse Vincent | Evidence before claims, planning and subagent-driven build, skill-testing method, session-start hook pattern, approaches with a pick before the brief |
| [mattpocock/skills](https://github.com/mattpocock/skills) | Matt Pocock | Per-repo setup config, grilling, specs and slices, domain glossary and ADRs, writing for agents, the owner's setup checklist, test seams named before the tasks, the already-built and already-rejected check, primary sources for outside facts, questionnaires for someone else, a destination and a not-yet-specified list |
| [VectorLabAU/skills](https://github.com/VectorLabAU/skills) | VectorLab | Recommended-first setup interview; the Unproven rule |
| [lsdimi/design-superpowers](https://github.com/lsdimi/design-superpowers) | Dimitrios Arapis | Announcing the design system's maturity; review report rules |
| [cuellarfr/design-skills](https://github.com/cuellarfr/design-skills) | Carlos C. | Context-first critique and its feedback formula, "last time" interview questions, jobs-to-be-done grilling, the five-layer WCAG 2.2 audit |
| [anthropics/knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins) (Apache License 2.0) | Anthropic | The critique's first-impression pass |
| [superdesigndev/superdesign-skill](https://github.com/superdesigndev/superdesign-skill) | Superdesign | Design-system fidelity in prototypes; reproducing the current screen before varying it |
| [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) `frontend-design` and `claude-code-setup` (Apache License 2.0) | Anthropic | Self-review of a design against its brief; one or two automations offered from repo signals |
| [megapowers](https://github.com/lawzava/megapowers) | lawzava | Safe effects: the owner's yes for that exact target, and reading back the real result; the subagent report contract; the Bash guard's rules (deny-destructive rules and case table, the once-per-command discard pause); tool config read as keys, never values, and one re-login; the one fact that makes a change safe, and where the caller search stops; classing each claim by its evidence |
| [agent-protocols](https://github.com/arneesh/agent-protocols) | Arneesh Aima | Source-driven development: the installed version, then its own docs; karpathy-guidelines: every changed line traces to the request; each direction's bet and its cheapest test; "should" and "might" as decisions; the spike's question, evidence, timebox and proceed, pivot or stop |
| [zizi-skills](https://github.com/ziazon/zizi-skills) | Zia Saidi | Source-driven development (which zizi-skills adapts from [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills), Addy Osmani); recording a missing config fact in the same session; checking an earlier decision against what shipped since; each direction's bet and its cheapest test |
| [agentic-council](https://github.com/dtsong/agentic-council) (Apache License 2.0) | dtsong | The lens round's lenses, from its engineering agents with every persona removed; time-boxed prior art; the three-view quick take |
| [supermatt](https://github.com/svyatov/supermatt) | Matt Pocock and Leonid Svyatov | Dependency vetting: the install name from upstream, not a registry search; expand, migrate and contract for a wide change; checked claims in a task; the smallest option in every choice, a checkable basis for every idea, "what would you do", one contract for sides that deploy apart, the smallest version first, the lens round's independent positions and single challenge round |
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

The unreleased changes use:

- `skills/setup-project/`: megapowers (mcp-setup: report tool config keys, never values; one re-login, then the exact error and the owner's action), mattpocock (wizard: an exact ordered checklist for steps only the owner can do, and no invented menu paths), zizi-skills (project-config: verify a fact the config lacks and record it in the same session), claude-plugins-official (claude-code-setup's claude-automation-recommender: one or two automations from repo signals, none built without a yes).
- `skills/plan/`: mattpocock (to-spec: name the test seams first, existing and higher, as few as possible; to-tickets: a wide rename or retype goes expand, migrate in batches, contract), supermatt (to-tickets: the same three kinds of task, contract once no caller remains; triage: every claim about current code names the check that proved it, behaviour and interfaces where a path may move), megapowers (design-and-plan: the one fact that makes the change safe, and where the caller search stops), zizi-skills (planning: before acting on an earlier decision, check whether what shipped since changes its effect, and bring it back as a question).
- `skills/shape/`: superpowers (brainstorming: two or three approaches with trade-offs and a pick, ending with what you'd build), mattpocock (triage: look for the idea by concept before asking, already built or already rejected; research: primary sources, each claim cited; wayfinder: the destination first and a not-yet-specified list; to-questionnaire: who it goes to and what they need back, one-idea questions, most important first), supermatt (grilling: the smallest option in every choice; ideate: a checkable basis for every idea raised; research: facts kept apart from inferences; to-questionnaire, as mattpocock's; to-spec: one authoritative contract between sides that deploy apart; wayfinder: the smallest version, and whether building it shows more than planning; what-would-you-do: each option's cost and reversibility, then one recommendation), megapowers (evidence-research: stated, observed, sourced or inferred, and only the first three support a decision), agent-protocols (idea-refine: each direction's bet and its cheapest test; spec-analyst: each "should" or "might" is a decision or a deferral), zizi-skills (idea-refine, as agent-protocols'), agentic-council (council-scout: time-boxed prior art and maintained libraries; brainstorm command: three short views ending in one next step).
- `skills/prototype/`: agent-protocols (research-spike-and-poc: a spike writes its question, evidence and timebox first and ends in proceed, pivot or stop).
- `skills/shape/references/lens-round.md`: agentic-council (Apache License 2.0, dtsong; council-architect, -advocate, -operator, -skeptic and -strategist: the systems, user, operations, risk and scope checklists and their blind spots, with every persona removed and no vendor names; council command: 3 to 5 lenses, one that builds, one that challenges and the user lens; _council-engine: positions written independently, then one challenge round on 2 to 4 real clashes; council-steward: a third option, a clash of values goes to the owner with dissent kept), supermatt (jury: positions written before reading the others, a changed position needs a stated reason, a tie goes to the option cheaper to undo).

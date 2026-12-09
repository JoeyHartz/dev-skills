# dev-skills: design and accessibility

Status: approved
Progress log: docs/specs/2026-12-09-design-skills-progress.md

## Goal

dev-skills carries an idea from shape to a merged change, but nothing in it asks who the users are, holds a screen to the project's design system or an accessibility standard, or makes the owner see a design before it is built. Prototypes are only recommended, so most UI is decided by whoever builds it. In careers-industry-wp, for example, no prototype was ever made and briefs leave "the look" to the builder. This program adds two skills, `design` and `accessibility`, and changes shape, prototype, plan, review and verify. Design work then happens before plan and build: the owner is grilled about users and motives, sees a prototype of every change to what people see, critiques it and iterates on it, and the build is checked against the same standard. Fixing a design in a prototype is cheaper than fixing it in code.

## Decisions already made

Joey's decisions. A plan or a builder never reopens these; a conflict with the code is a question for Joey.

1. **Two new skills: `design` and `accessibility`.** Voice is the model: one skill, several jobs, one project file named in the config.
   - `design` has four jobs:
     - *Set up* writes or updates the project's design file through an interview.
     - *Explore* grills the owner about the users, their jobs, motives, flows and states before any UI work.
     - *Critique* reviews prototype variants and built screens.
     - *System* makes or repairs the design system's tokens (Decision 22).
   - `accessibility` holds the target, audits a prototype, screen or change against it, and builds an automated check in the project's own tooling.

   Accessibility gets its own skill because design, review and verify all call it, the way review calls security-audit.
2. **A prototype is required for every change to what people see.** That means any change that adds or changes a screen, layout, component or flow a person sees. Three kinds of change are exempt, and the brief's Design section names the exemption that applies:
   - changes to copy only (voice handles them);
   - a bug fix that restores the approved design;
   - changes with no UI.

   Logic prototypes (a state model or rules, nothing visible) stay optional. Shape still recommends one when a state model or flow is in doubt.
3. **The design work happens inside shape.** When an idea touches what people see, shape works in this order:
   1. It calls `design` Set up first when the project has no design file.
   2. It calls `design` Explore.
   3. It calls `prototype` (now required, not recommended).
   4. It calls `design` Critique on every round of variants.

   The owner answers the critique's questions, then picks a variant or asks for another round, and that round gets its own critique. There is no cap on rounds: the owner decides when to stop. The brief records the pick and why. With no one to answer (a headless run), shape prints the questions it has, each with its recommended answer, writes no brief and stops. Answers and a pick written in the prompt, or passed on by a caller, count as the owner's (Decision 17).
4. **The brief gets a required Design section for UI ideas.** Shape's brief template adds `## Design`. It holds:
   - the users and their jobs;
   - the "last time" stories the owner told;
   - the motive and what triggered the idea now;
   - what must not change;
   - the success measure;
   - the flow;
   - every state: empty, loading, error, partial, full, no permission, plus any the idea adds;
   - the components reused, with a "why it's not enough" line for each new one;
   - the prototype answer with its `Kept on:` line;
   - each critique round's findings and the owner's answers.

   An idea with nothing to see writes `none` and its exemption (Decision 2). Plans copy the section, and review checks against it.
5. **Plan stops a UI change that has no prototype answer.** This covers a one-session change with no brief, and a brief written before this program.
   - With the owner there, plan calls shape for the Design section and the prototype, then plans (Decision 18).
   - Unattended (a chained or headless run), plan writes no plan. It appends a progress log entry with `Status: NEEDS_OWNER` and commits it on the branch, so a chained run can resume. It ends with build's status line shape (`skills/build/SKILL.md` step 5): `STATUS: NEEDS_OWNER prototype: <the change> has no prototype answer`.
   - Plan decides by the files the phase's tasks change: a phase that changes files people see is a UI phase. An exemption counts only when the Design section names it. A brief with no Design section and a UI phase stops (Decision 19).
6. **Users live in the design file, under the voice file's names.** The design file's Users section uses the same audience names as the voice file. For each audience it adds:
   - jobs (functional, emotional, social);
   - motives;
   - context (device, setting, how often);
   - abilities and the assistive tech they use.

   Tone stays in voice. Each audience has one name across both files.
7. **The design file points to the design system and never copies it.**
   - It names where the tokens, components and patterns live (one source of truth) and the rules for using them. It never copies token values, so it can't drift.
   - A project with no system yet says so. Prototypes then flag every value they invent as provisional instead of silently inventing a system, and design's System job turns them into tokens (Decision 22).
   - Prototype variants use the project's own tokens and components, and differ in structure, not style.
8. **Taste comes from the project, not from dev-skills.** dev-skills holds the process and no rules of visual taste, so it stays neutral across projects. Taste comes from the project's design file. When the `frontend-design` plugin is installed, Explore and prototype also use it for aesthetic direction.
9. **Every critique has a fixed shape**, in this order:
   1. The context it judged against: the user, the job, where in the flow.
   2. At least three things that work.
   3. Findings ranked P0 to P3. Each finding gives what's wrong, the principle or WCAG criterion it breaks, why it matters to that user, and a fix.
   4. A root cause shared by several findings, listed once.
   5. The Unproven list.
   6. Questions for the owner, each with a recommended answer, in shape's question format.
10. **Critique proves visual claims by looking.** When a browser is available, critique screenshots each variant at the design file's viewports and themes. A visual or interaction row it couldn't see is marked `Unproven`, never `pass`, and the owner gets the list. Reading the code alone never passes a visual row.
11. **The default accessibility target is WCAG 2.2 AA.** A project can raise it or name its own. The accessibility skill's references cite WCAG 2.2 by criterion number and level, and avoid two errors found in the source skills:
    - target size at AA is 2.5.8 (24 by 24 CSS px); 2.5.5 (44 px) is AAA;
    - 2.4.11 is Focus Not Obscured; Focus Appearance is 2.4.13, at AAA.
12. **Three new config fields** go in `.claude/project.md`'s Domain and docs section, after `Voice check`:
    - `Design file: <path, or none>`
    - `Accessibility target: <for example WCAG 2.2 AA, or none>`
    - `Accessibility check: <the command that checks the target, or none>`

    A config without them still works: each skill treats a missing field as unknown, finds the answer and proposes the line under `For the owner:`. Neither skill edits `.claude/project.md`. setup-project writes the lines, and shape adds the lines the owner said yes to in its step 5 commit, as it does for voice's lines. With no `Design file` line, Set up writes `docs/design.md`, as voice writes `docs/voice.md`. This is a minor version (a new config field).
13. **Review and verify hold built UI to the same standard.**
    - Review gets a sixth lens, `Design and accessibility`, which reads the diff against:
      - the design file: tokens only, an existing component reused, every state the brief's Design section lists;
      - the accessibility target: keyboard, focus, names, contrast.
    - The lens only flags. A full audit calls the `accessibility` skill, as the Security lens points to security-audit.
    - Verify runs the config's `Accessibility check` for any change to what people see.
14. **This program changes only dev-skills.** careers-industry-wp has no design file, and the `tokens.json` that its `tokens.css` says it comes from is not in the repo. Those gaps wait: after release, Joey runs setup-project and design's Set up there.
15. **Six phases, as a chained run**, in a new program with this brief and its own progress log. Joey starts phase 1 with the chained kickoff prompt in README.md's "Running a chained program in the cloud". Each phase then starts the next, with a retro between.
16. **Sources are adapted with credit, never copied with their vendor ties.** CREDITS.md credits each project whose material a phase adapts:
    - VectorLabAU/skills (MIT): the Unproven rule, the anti-pattern matrix and the recommended-first setup interview.
    - lsdimi/design-superpowers (MIT): announcing maturity and flagging values as provisional, the review report rules, variants from distinct families. Its Nielsen heuristics come with NN/g's credit to Jakob Nielsen.
    - cuellarfr/design-skills (MIT): the context-first critique and feedback formula, "last time" interview questions, the jobs-to-be-done grilling (what the user is trying to get done) and the five-layer WCAG 2.2 audit.
    - anthropics/knowledge-work-plugins `design` (Apache 2.0): the reuse-first "why it's not enough" table and the critique's first-impression pass.
    - superdesigndev/superdesign-skill (MIT): design-system fidelity for variants, reproducing the current screen before varying it.
    - anthropics/claude-plugins-official `frontend-design` (Apache 2.0): self-review against the brief before building.

    Their tool ties (Figma, PluginOS, Tailwind, the superdesign CLI) and fixed pixel values stated as law stay out.
17. **A pick in the prompt counts as the owner's.** In prototype, as in voice's Set up, a winner named in the prompt or passed on by a caller is the owner's pick, and the run goes on to step 5. With no pick, a headless run still stops at the hand-over. Prototype's hard limit that the skill never picks the winner stands.
18. **A small UI change keeps its Design section in the plan.** When plan calls shape for a change with no brief, shape runs only its design part (Set up when needed, Explore, prototype, Critique) and returns a `## Design` block. It writes no brief, opens no `Brief:` pull request and doesn't call plan back. Plan puts the block in the plan's Spec, and review reads it there.
19. **Briefs from before this program stop at their first UI phase.** They have no Design section, so plan can't prove an exemption. Plan stops as Decision 5 says until the owner runs shape's design part for that phase.
20. **Screenshots stay in the scratch folder.** Critique saves screenshots in the session's scratch or temp folder outside the repository, cites them by path and shows them to the owner. They are never committed to a brief, a plan or a `prototype/<slug>` branch, because variants show the page's real data and a pushed branch may deploy a public preview.
21. **The accessibility check runs in a browser, with a static fallback.** The phase 5 practice repo's check runs axe in the browser the session has (cloud sessions have Chromium and Playwright installed). The skill also teaches a static fallback for projects with no browser, which reads markup and stylesheets, and says what that fallback can't see. When a nested run can't launch the browser, the phase records it under `Not tested:`.
22. **design's System job makes and repairs the design system.** It works like voice's Audit and copy deck.
    - **It starts from one of four places:**
      - Code with no system: an inventory of the colours, sizes, spacing, radii, shadows, fonts and motion values hard-coded in the code, grouped into proposed tokens, with every place each is used.
      - A system with gaps or drift: the same inventory, compared with the tokens. It lists hard-coded values that should use a token, near-duplicates and tokens nobody uses.
      - A prototype winner's provisional values (Decision 7).
      - No code yet (Decision 23).
    - **It writes a token deck:** proposed tokens in tiers (raw values, then the roles they play, then component tokens where the project needs them). Each token has its name, value, source and the places it replaces, plus a list of decisions for the owner to confirm.
    - **Facts are found, decisions are asked.** The inventory and the drift are facts. Token names, scales and colour choices are the owner's, each question with a recommended answer. When the `frontend-design` plugin is installed, its aesthetic direction informs the recommendations. dev-skills still holds no taste rules (Decision 8).
    - **Tokens go in the project's own format.** That is whatever the platform reads (CSS custom properties, `theme.json`, a platform theme file), with one named source of truth. When the project already has a tokens source, System extends it.
    - **System writes no code.** The approved deck goes to shape, which turns it into a brief whose phases make the tokens and swap the hard-coded values for them through plan and build. The deck is that brief's spec, as a copy deck is. The design file then points to the new source (Decision 7).
23. **A brand-new project chooses its visual direction on purpose.** With no code, System works in three steps.
    - **Find the facts first:** whether the organization has a brand guide or a published design system, whether the platform has its own system, and whether a component library is already chosen. These are looked up, the way voice's Set up looks up a style guide.
    - **Ask one decision, adopt or build,** with a recommended answer.
      - *Adopt:* use an existing system (the organization's, the platform's, or an open-source one the owner picks). The design file points to it, and System adds only the project's own role tokens on top.
      - *Build:* System calls prototype for a **direction prototype**. It holds two or three visually distinct directions, each with its own provisional token set (palette, type, spacing, shape), shown on the key screen from Explore. Each round gets a critique, and the owner picks or iterates. When `frontend-design` is installed, it shapes the directions.
    - **Then the deck as usual:** System writes the token deck from the adopted system or the winning direction. The brief shape writes from it makes the token source its first phase, before any screen is built.

    A direction prototype is the one prototype allowed a standalone page, since a new project has no host page. It says so in its header line. Every other rule of prototype still holds.

## Builder's calls

1. How `design`'s SKILL.md and its references divide the three jobs, within writing-skills' size rules (as voice's do).
2. The Set up interview's rounds and questions, as long as facts are found and only decisions are asked (Constraint 3). The facts to find include where the tokens, components and patterns live, the platforms, the themes, the viewports and any existing accessibility check.
3. The design file template's headings. It holds at least: Users (Decision 6), Platforms and viewports, Themes, Design system (Decision 7), Principles, Standing design decisions, and Open questions that agents ask instead of guessing.
   - The accessibility target lives only in the config's `Accessibility target`; the design file points to it.
   - Each rule lives in one place.
4. The accessibility audit's layers, its severity mapping onto P0 to P3, and how it reports what it couldn't run (a screen reader pass, say) as Unproven.
5. How the accessibility check is built for each stack. It reuses an existing check when the project has one (for example an axe spec in its end-to-end suite), and its baseline may only shrink, as the voice check's does. Stack-specific guidance goes in a reference keyed to the config's languages.
6. The route rows' words, as phrases only (writing-skills' route rule): no bare "design", "layout", "accessible" or "contrast", which are code terms too.
7. The practice repo and fixtures for each scenario, under `tests/scenarios/<skill>/`.

## Anti-goals

1. No visual taste rules in dev-skills: no palettes, type scales, spacing values or banned-style lists (Decision 8). System proposes values found in the project or asked of the owner, never defaults of its own.
2. No vendor tie: no Figma, PluginOS, Tailwind or design CLI is required. A connected tool may add evidence, but never gates a step.
3. No user research with real participants: no recruiting, no surveys. Explore grills the owner, who speaks for the users.
4. No change to any repo but dev-skills (Decision 14).
5. Prototype code still never reaches the working branch or the default branch, and the skill still never picks the winner.
6. No copy rules in the design skills: words people read stay with voice.
7. Logic prototypes don't become required (Decision 2).

## How to work

This program is a chained run (Decision 15). Start it with the chained kickoff prompt in README.md, pointed at this brief. Each phase is one session and one pull request, and each later session is started by the one before. In order:

1. **Plan.** Call the Skill tool with `plan` for the phase. The plan names this brief as its Spec, copies Global constraints word for word, and reads the progress log's "For the next phase" first.
2. **Build.** Call the Skill tool with `build` with the plan. Subagents write the skills; the session coordinates, reviews and verifies. Every task that writes or changes a skill calls `writing-skills` and ends with its test record.
3. **Finish.** Write the progress log entry; build calls ship, which opens the pull request, watches the checks and merges; end with build's status line, alone on the last line.

Sizing: one task is one reviewable change (a reference, a SKILL.md section, a config field, a route row, a scenario). Each task lists the exact file names, headings, labels and wording it creates, starts with a failing check (`scripts/check_skills.py`, a `tests/` test, or a control run), and updates README.md, CHANGELOG.md and CREDITS.md for what it changed.

If a session runs long: past about 70% of the context before the final review, finish the task in progress, write the progress log entry, and build hands the branch to ship, which opens the pull request as a draft, so the next session can resume.

## Domain words

This repo has no glossary; these are the skills' own words, defined in the skills that own them.

| Word | Meaning | Changes to existing entries |
| --- | --- | --- |
| **Design file** | The project's file of design rules: users, platforms, themes, where the design system lives, principles and standing decisions. The config's `Design file` line names it. | New. |
| **Change to what people see** | A change that adds or changes a screen, layout, component or flow a person sees. It needs a prototype unless an exemption in Decision 2 applies. | New. |
| **Critique** | A fixed-shape review of prototype variants or built screens (Decision 9), ending in questions for the owner. | New. |
| **Unproven** | A visual or interaction claim nobody could see in a screenshot or a run; never counted as a pass. | New. |
| **Accessibility target** | The standard and level a project's UI must meet; WCAG 2.2 AA by default. | New. |
| **Accessibility check** | A project command that tests built UI against the target, with a baseline that only shrinks. | New. Its baseline is separate from the config's Debt baselines. |
| **Token deck** | A table of proposed tokens (name, value, source, places it replaces) and decisions to confirm, for the owner to approve before a system is built or repaired. | New. |
| **Design section** | The brief's `## Design`, filled by Explore, prototype and Critique for an idea with something to see. | New. |

## Phases

In order; each builds on the ones before.

1. **The design skill: Set up.**
   - `skills/design/SKILL.md` has entry points for the four jobs and the full steps for Set up. Explore and Critique say "phase 2" and System says "phase 3" until they exist.
   - References: the interview, the design file template (Builder's call 3), and a filled example of the structure only, with no rules.
   - The three config fields (Decision 12) go in `skills/setup-project/references/project-template.md` and both examples. setup-project step 1 finds the design system, viewports, themes and any accessibility check. Step 2 offers design's Set up when `Design file` is none and the repo has a UI.
   - README.md's skill table, CHANGELOG.md, CREDITS.md, and the next minor version (read it from `.claude-plugin/plugin.json` on main; 0.17.0 if nothing else has released).
   - Done when: `python3 scripts/check_skills.py` and `bash tests/run.sh` report 0 problems, and a scenario run on a practice repo is given scripted answers. That practice repo is a small web app with a tokens file, two components, a voice file and no design file. The run must:
     - write a design file in the template's shape;
     - use the voice file's audience names in its Users section;
     - point to the tokens file without copying a value;
     - print all three config lines under `For the owner:`.
2. **design's Explore and Critique.**
   - design's Explore step: the grilling (users, the last time they hit the problem, the job, motives, what triggered it now, what must not change, the success measure, the flow, every state), each question in shape's format.
   - design's Critique step, with a reference for the critique's shape (Decision 9), the Unproven rule (Decision 10) and screenshots in scratch (Decision 20).
   - Both called alone and by a caller; with a caller they return their block, as voice returns its report.
   - CHANGELOG.md, CREDITS.md and the next minor version.
   - Done when: the checks report 0 problems, and on the phase 1 practice repo (Set up already run):
     - an Explore run given a scripted idea for a new screen asks its questions in shape's format and, given scripted answers, returns a Design block with every state;
     - a Critique run on two committed variant files prints a critique in the fixed shape, with at least three things that work and an Unproven list when it has no browser.
3. **design's System.**
   - design's System step (Decision 22) and its No-code-yet start up to the adopt-or-build question (Decision 23; the direction prototype is phase 4), with references for the inventory (what counts as a hard-coded value, how near-duplicates group) and the token deck's shape.
   - The deck's path and naming, beside voice's copy deck in the config's specs folder. System calls shape with the deck, as voice's Audit does. Shape's step 2 treats a token deck as it treats a copy deck: its decisions join the frontier and the deck is the brief's spec.
   - CHANGELOG.md, CREDITS.md and the next minor version.
   - Done when: the checks report 0 problems, and these runs pass:
     - On a practice repo with no tokens and about 20 hard-coded colours and spacing values (several near-duplicates), a System run writes a token deck that groups the near-duplicates, lists every place each token replaces, and calls shape.
     - On the phase 1 practice repo, a run lists a hard-coded value that matches an existing token as drift.
4. **The required prototype.**
   - shape's step 2: a UI idea calls Set up when there's no design file, then Explore, prototype and Critique each round, as Decision 3 orders. Its brief template gets the Design section (Decision 4). The plan-as-caller case (Decision 18).
   - prototype's UI variants use the design file's system and flag provisional values (Decision 7). The direction prototype for a new project, on a standalone page (Decision 23), with System's No-code-yet start calling it. Before each hand-over, prototype calls design's Critique and puts its questions in the hand-over. A pick in the prompt counts (Decision 17).
   - plan's gate (Decisions 5 and 19).
   - CHANGELOG.md and the next minor version.
   - Done when: the checks report 0 problems, and on the practice repo:
     - given a scripted idea for a new screen, scripted answers and a scripted pick, shape runs Explore, builds a prototype on `prototype/<slug>`, prints a critique in the fixed shape, and writes a brief whose Design section holds the pick, the states and the critique;
     - on an empty repo given a scripted idea and the answer "build", System calls a direction prototype with two or three directions, each with its own provisional token set; given a scripted pick, it writes a token deck from the winner and calls shape;
     - an unattended run asking plan to plan a UI change with no prototype answer writes no plan, commits a `NEEDS_OWNER` progress log entry, and ends with `STATUS: NEEDS_OWNER prototype: ...`.
5. **The accessibility skill.**
   - `skills/accessibility/SKILL.md` covers the target (Decision 11), the audit (Builder's call 4) and building the check (Builder's call 5).
   - Its references: the WCAG 2.2 criteria it audits, by number and level, and platform guidance keyed to the config's languages.
   - design's Critique calls it for its accessibility findings.
   - CHANGELOG.md, CREDITS.md and the next minor version.
   - Done when: the checks report 0 problems, and the criteria reference gives 2.5.8 at 24 CSS px for AA and 2.4.11 as Focus Not Obscured. On the practice repo, given a screen with a missing label, a contrast failure and a keyboard trap, an audit run reports each with its criterion and a P-rank, and lists the screen reader pass as Unproven. The check the run builds fails on a new problem, fails when a fixed problem stays in the baseline, and passes after the baseline shrinks.
6. **Review, verify, routes and the whole flow.**
   - review's `Design and accessibility` lens (Decision 13) goes in `skills/review/references/lenses.md`.
   - verify's row for the `Accessibility check`.
   - Route rows for `design` and `accessibility` in `rules/skill-routes.md` (Builder's call 6), with `tests/test-prompt-route.sh` cases.
   - README.md's flow, CHANGELOG.md and the next minor version.
   - Done when: the checks report 0 problems, and these hold:
     - The route tests show "grill me on the users for this screen" routed to design, "run an accessibility audit" routed to accessibility, and "the layout function crashes" routed to debugging.
     - A review run on a practice-repo diff that hard-codes a colour and drops a focus style reports both under the new lens.
     - An end-to-end scenario passes: shape with a UI idea, then prototype with critique, the pick, the brief, plan and build of one task, then review. The progress log names each step it saw.

## Global constraints

Every phase plan copies this section word for word into its Global Constraints, and every task review checks against it.

1. The design and accessibility skills hold no fact about one project and no rule of visual taste. Users, platforms, design systems, targets and commands live in each project's design file and config.
2. The skills' own text follows writing-skills' `references/rules.md`; every SKILL.md and reference change goes through `writing-skills` and ends with its test record.
3. Facts are found, decisions are asked: the skills look up the design system, platforms, existing checks and screens, and ask the owner only about users, motives, goals, priorities and which variant wins, each question with a recommended answer in shape's format.
4. A config without `Design file`, `Accessibility target` or `Accessibility check` keeps working with every skill.
5. No skill other than design, accessibility, setup-project, shape, prototype, plan, review and verify changes in this program, except README.md, CHANGELOG.md, CREDITS.md and `rules/skill-routes.md`.
6. Every WCAG criterion a skill names carries its number and level as WCAG 2.2 defines them.
7. No visual or interaction claim passes without a screenshot or a run that shows it; otherwise it is Unproven.
8. Every change passes `python3 scripts/check_skills.py` and `bash tests/run.sh` with 0 problems, and both manifests carry the same new version.

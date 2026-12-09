# dev-skills, the rest of the set, phase 9: prototype

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** When a design question is easier to see than to answer, a person (or shape) gets a throwaway prototype that settles it: two to five structurally different variants shown inside the real page, switched in place, or a one-file demo of a state model. The person picks a winner; the prototype is kept on its own branch, out of the working branch; and the winner is handed to plan to be rewritten properly.

**Architecture:**
- `skills/prototype/SKILL.md` (new, model-invocable): state the question and pick the kind (UI or logic); start a `prototype/<slug>` branch; build the prototype by the kind's reference; hand it over and get the owner's pick; record the answer and keep the prototype on its branch; hand the winner to plan, or back to shape.
- `skills/prototype/references/ui.md` (new): variants inside the real page, the switch, the switcher bar, the dev-only gate, what makes variants different enough.
- `skills/prototype/references/logic.md` (new): one self-contained page that drives a pure state module, with free-play actions and guided walkthroughs.
- `skills/shape/SKILL.md` (modify): step 2 offers a prototype when a frontier question is easier to see than to answer, and takes the answer back as the owner's decision.
- `rules/skill-routes.md` and `tests/test-prompt-route.sh` (modify): a route row for prototype requests.
- `tests/scenarios/prototype/` (new): the scenario fixture (practice-repo builder, prompts, run script, extract script), committed per the config's Stack notes.

**Tech stack:** Markdown skills; Bash for the scenario fixture and the route tests; Python 3.12 standard library for `scripts/check_skills.py` and the extract script; stub `claude` and `gh` in `tests/stubs/`.

**Spec:** docs/specs/2026-12-08-dev-skills-rest-design.md, phase 9, and Global constraints. Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md (read phase 8's "For the next phase"). Source: mattpocock `skills/engineering/prototype` (SKILL.md, UI.md, LOGIC.md), read in full from the installed plugin copy.

## Global Constraints

Copied word for word from the brief:

1. Skills stay language-neutral: no language, framework, tool or repo is named in a skill as a fact. Project facts go in `.claude/project.md`; stack-specific guidance goes in an optional reference named by the config's languages.
2. Follow AGENTS.md's "Writing a skill": one folder per skill, `name` matching the folder, a description that says when to use it, SKILL.md under 20,000 bytes, a checkable "done when" on every step, positive targets with prohibitions only for hard limits, and skills calling each other with "Call the Skill tool with `<name>`".
3. Every phase bumps the minor version in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`, adds a CHANGELOG entry, credits its sources in CREDITS.md, and updates README.md's table and status. `python3 scripts/check_skills.py` reports 0 problems.
4. Every script and hook has tests in `tests/` that run in CI with stub `claude` and `gh`; no test calls GitHub or the network.
5. Scripts and skills reach GitHub through `gh api` (the REST API), not GraphQL commands such as `gh pr view` or `gh pr checks`.
6. Nothing in the set force-pushes, deletes a branch, edits a test or snapshot to make a check pass, or weakens a required check. Changes to CI workflows and branch protection stop for the owner (Decision 10 is the one exception).
7. A new config field goes in `skills/setup-project/references/project-template.md` and both examples, with a default that keeps existing configs working.
8. Each new skill is tested before its pull request with a scenario run, and the pull request says what the run did and what changed because of it.
9. Words a person reads (skill text, messages, pull request descriptions) are plain, short sentences in the voice of the existing skills.

This phase's own constraints:

- **Names fixed by this plan.**
  - Files: `skills/prototype/SKILL.md`, `skills/prototype/references/ui.md`, `skills/prototype/references/logic.md`; fixture `tests/scenarios/prototype/build.sh`, `tests/scenarios/prototype/run.sh`, `tests/scenarios/prototype/prompt-1.txt`, `tests/scenarios/prototype/prompt-2.txt`, `tests/scenarios/prototype/extract.py`, `tests/scenarios/prototype/README.md`.
  - Frontmatter: `name: prototype`; `description: "Use when a design question is easier to see than to answer: what a page or screen should look like, which layout, or whether a state model or flow holds up; when asked to prototype, mock up, try a few layouts or variants, or show options before building; and when shape offers a prototype."` No `disable-model-invocation`.
  - The two kinds: **UI prototype** (variants inside a real page) and **logic prototype** (one self-contained page driving a pure state module).
  - Branch: `prototype/<slug>`, where `<slug>` is two to four lowercase words from the question joined by `-` (for example `prototype/settings-layout`). If it exists, add `-2`, `-3`.
  - Variant keys: capital letters `A`, `B`, `C`, `D`, `E`, each with a short name (`B (sidebar layout)`). Default three, at least two, at most five.
  - The switch: for a web page, a `variant` URL query parameter (`?variant=B`); for anything else, the closest thing the project already has (a flag or an environment variable), named in the prototype's header line. A missing or unknown key shows `A`.
  - Files the prototype creates carry `prototype` in their name (for example `settings-prototype-variant-b.<ext>`) and sit next to the page or module they prototype for.
  - Header line, at the top of the prototype's main file (as a comment, or visible intro for a logic page): `Prototype: <question>. Variants: A <name>, B <name>[, ...]. Switch: <the switch>. Throwaway: lives only on prototype/<slug>.`
- **Data shapes.**
  - The answer block, printed at the end and handed to the caller or to plan, labels exactly:
    ```
    Prototype answer
    - Question: <the question, one sentence>
    - Kind: <UI | logic>
    - Variants: A <name>, B <name>[, ...]
    - Winner: <key> (<name>)[, with <parts kept from other variants>]
    - Why: <the owner's reasons, in their words>
    - Kept on: prototype/<slug> at <sha7>, <pushed to origin | local only>
    - Rewrite: <what the real change must do, as plan input: the winner's structure, the data it reads, the parts dropped>
    ```
  - When the owner picks no winner: `- Winner: none` and `- Why:` gives the reason; `- Rewrite: none`; nothing is handed to plan.
- **Wording.**
  - The hand-over message (step 4), in full: `The prototype is ready. Open <URL or command or file>. Switch variants with <the switch> or the arrows on the bar at the bottom. Which one wins? You can also take parts from several, for example "B's layout with A's header".` For a logic prototype: `The prototype is ready. Open <file> in a browser. Try the walkthrough tabs, then press the actions in any order. Does the model hold up? Say what surprised you.`
  - The push question (step 5), in full: `Push prototype/<slug> to origin so it outlives this session?`
  - The dirty-tree question (step 2), in full: `You have uncommitted changes in <paths>. A prototype branch would carry them. Commit or stash them first, or say "carry them" to go on.`
  - Hand-off line when called by a person: `Next: planning the rewrite of <winner>.` then call the Skill tool with `plan`.
- **The rules.**
  - Hard limits (state each with what to do instead): prototype code never reaches the working branch or the default branch (build on `prototype/<slug>`; the rewrite goes through plan and build); no tests for prototype code (a prototype that needs tests is no longer a prototype; the rewrite gets the tests); no real writes (state in memory, or a scratch store named `PROTOTYPE, wipe me` when storage is the question; mutations go to a stub); the switcher never shows in a production build (gate it on the project's own dev-only check; if there is none, on the switch being present).
  - UI kind shows variants inside the real page the feature would live in, with its real header, data and density. A new route is the last resort, only when no existing page could host it, and its path or file name contains `prototype`; the reason goes in the header line.
  - Variants differ in structure (layout, information hierarchy, primary action), not only colour or copy. Shared small parts (a header) are fine; a shared layout is not.
  - Logic kind: one self-contained page, no build step, no server, opened by double-click; the logic in one pure module with no page access, so it could be lifted out; labels in the domain's words; full state shown after every action; walkthrough tabs reset to a known start.
  - The prototype starts with one command or one file open, named in the hand-over.
  - Who picks: the owner. When no one can answer (a headless run), the skill stops after the hand-over with the question; it never picks a winner itself.
  - Capture: commit everything on `prototype/<slug>` (header line and the answer block in the commit message `prototype: <question>`), then switch back to the branch the run started from. Push only after the owner says yes to the push question.
  - Hand-off: when shape (or another caller) handed the question, return the answer block to the caller and stop. Otherwise print the hand-off line and call the Skill tool with `plan`, giving the answer block as the request; plan reads the prototype's files as reference only and rewrites the winner with tests.
  - shape's offer: in step 2, a frontier question about how something looks, which layout, or whether a state model or flow holds up gets a recommended answer of "prototype it". On yes, call the Skill tool with `prototype` with the question, stating that shape is the caller; the answer block's Winner and Why become the owner's decision, and its `Kept on:` line goes in the brief beside that decision.

## Rulings (to go in the progress log)

1. Ruling: prototype is model-invocable, with a prompt-hook route — shape must call it and a person says "mock up a few layouts" — it may load on prompts that only mention a prototype in passing.
2. Ruling: both kinds (UI and logic) are in the skill, in two references — the brief says "a design question", and the source's logic branch answers state-model questions — the logic branch is tested only on paper this phase.
3. Ruling: the logic prototype is one self-contained page that opens in a browser, whatever the project's language — a person who isn't a developer can open it without installing anything — a project with no browser at hand needs another shape; that's a later retro.
4. Ruling: the switch is a `variant` URL query parameter for web pages and the project's own flag or environment variable elsewhere — the source is web-only and Global constraint 1 forbids naming a stack — a non-web switch is less shareable.
5. Ruling: the prototype is built on `prototype/<slug>` from the start, not on the working branch — the working branch then never holds prototype code — a dirty tree needs the owner's answer first.
6. Ruling: the prototype branch is pushed only after the owner says yes — pushing is outward-facing, and the branch can never be deleted by the set — in a cloud session a local-only branch is lost when the container goes.
7. Ruling: no separate answer file; the answer lives in the prototype branch's commit message, in the hand-off to plan (whose plan cites it as Spec), or in shape's brief — one home per fact, and the default branch keeps only the decision — a standalone prototype whose plan is never written leaves the answer only on its branch.
8. Ruling: the skill never picks a winner; a headless run stops at the hand-over question — the owner judges the look — the scenario needs a second, resumed run to answer.
9. Ruling: no new config field — the dev-only check and the routing convention come from the code — a project with no dev-only check gets a switcher gated only on the switch being present.
10. Ruling: the route row `a prototype` sits after `a living docs update` and before `a new idea`, with words prototype, prototypes, prototype it, mock up, mockup, mockups, wireframe, try a few layouts, layout options — "prototype a new feature" must reach prototype, not shape — a feature idea that says "prototype" skips shaping; shape still offers it back.
11. Ruling: shape offers prototype inside step 2 (grill) as a recommended answer, not as a new step — a prototype answers one frontier question — none.
12. Ruling: the scenario fixture lives in `tests/scenarios/prototype/` and is committed — the config's Stack notes say so since the phase 8 retro — none.
13. Ruling: tasks run in order, no parallel groups — Tasks 1 and 2 feed Task 3's wording, and the phase is small — a slower session.
14. Ruling: the version goes to 0.12.0 — a new skill and a new route — none.

## Review Focus

1. **A dirty working tree at the start:** the skill asks the dirty-tree question and builds nothing until answered; with "carry them", the changes go to the prototype branch and the hand-over says so. Task 2's SKILL.md; checked on paper in the Task 4 review.
2. **A branch `prototype/<slug>` that already exists (a second prototype of the same question):** the skill uses `-2`, never reuses or resets the old branch. Task 2.
3. **A headless or unattended run:** the skill stops at the hand-over with the question and doesn't pick; a resumed session with the owner's answer carries on from step 5 without rebuilding. Task 4's two-run scenario.
4. **A project with no web page at all (a CLI or a library):** the UI kind uses the project's own switch and the header line names it; a question about a state model goes to the logic kind. Task 1's references and Task 2's kind choice.
5. **The person returns to the working branch after capture:** `git status` is clean and `git diff <start sha>` is empty on the starting branch, and the winner is handed to plan without copying prototype files. Task 2; checked in the Task 4 run.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `skills/prototype/references/ui.md` | Create | UI kind: variants in the real page, switch, bar, gate |
| `skills/prototype/references/logic.md` | Create | Logic kind: one page over a pure module |
| `skills/prototype/SKILL.md` | Create | The steps, hard limits, answer block and hand-off |
| `skills/shape/SKILL.md` | Modify | Step 2 offers a prototype |
| `rules/skill-routes.md` | Modify | `a prototype` row |
| `tests/test-prompt-route.sh` | Modify | Route cases for prototype |
| `tests/scenarios/prototype/*` | Create | Scenario fixture |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Release docs, 0.12.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: The two references

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/prototype/references/ui.md`, `skills/prototype/references/logic.md`

**Interfaces:**
- Consumes: Global Constraints (names, switch, header line, hard limits, the two kinds' rules); the source's `UI.md` and `LOGIC.md` at `/root/.claude/plugins/synced/*/58da2c13-*/skills/engineering/prototype/` (find with `find / -path '*/skills/engineering/prototype' 2>/dev/null`).
- Produces: two references SKILL.md links to, each opening with one line saying when to read it.

- [ ] **Step 1: Failing check.** `ls skills/prototype/references/` fails.
- [ ] **Step 2: Run** it. Expected: no such folder.
- [ ] **Step 3: Implement.**
  - `ui.md` (target under 6,000 bytes): when it's the right kind; the host page first (find the page the feature would live in; a new route only as last resort, named with `prototype`, reason in the header line); write the header line; draft the variants (count, keys and names, structural difference, each in its own file named with `prototype`, the page's own data and styling, redo a variant that comes out too similar); wire the switch (the page's data loading stays above it; only the rendered part changes; missing or unknown key shows A); the switcher bar (fixed bottom centre, previous and next arrows that wrap, the label `<key> (<name>)`, arrow keys except in text inputs and editable areas, looks unlike the page, shown only when the dev-only gate passes); no real writes (stub mutations); done-when per section. Adapt the source; no framework names.
  - `logic.md` (target under 5,000 bytes): when it's the right kind; state the question in a visible intro; the pure module (shape choices: a reducer, a state machine, pure functions, a small object; no page access); the page (title and the question, a state panel of labelled fields re-rendered after each action with what changed marked, free-play buttons, walkthrough tabs that reset to a known start and step through real buttons: the happy path, a tricky edge case, an action that should be refused); restrained look; done-when per section.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and the forbidden-word grep `grep -niwE 'php|wordpress|python|javascript|typescript|react|next|tailwind|django|node|npm|pytest|jest|playwright|tsx' skills/prototype/` (each hit must be an example, not a fact; ideally none). Expected: 0 problems.
- [ ] **Step 5: Docs.** None here.
- [ ] **Step 6: Commit** `feat(prototype): UI and logic references`.

### Task 2: The prototype skill

**Model:** strongest, because it's skill design.

**Files:**
- Create: `skills/prototype/SKILL.md`

**Interfaces:**
- Consumes: Task 1's references (links `references/ui.md`, `references/logic.md`); Global Constraints (frontmatter, branch, answer block, wording, rules).
- Produces: `skills/prototype/SKILL.md` under 10,000 bytes.

- [ ] **Step 1: Failing check.** `ls skills/prototype/SKILL.md` fails.
- [ ] **Step 2: Run** it. Expected: missing.
- [ ] **Step 3: Implement.** An opening paragraph (a prototype is throwaway code that answers one question; the question decides the shape); read `.claude/project.md` first (Languages, Checks, the default branch; a missing config is no stop); the hard limits from The rules, each paired with what to do instead; then steps, each ending in "Done when":
  1. **State the question and pick the kind.** One sentence; UI for how it looks, logic for whether a model or flow holds; when ambiguous and nobody can answer, pick by the code (a page → UI, a module → logic) and say so in the header line. Variant count.
  2. **Start the prototype branch.** Record the starting branch and sha; `git status --porcelain` (dirty → the dirty-tree question); create `prototype/<slug>` (add `-2` if taken).
  3. **Build it.** Read `references/ui.md` or `references/logic.md` and follow it. Run it once yourself (start command, or open the file) to see it loads and each variant renders.
  4. **Hand it over.** The hand-over message, exactly. Stop for the owner's pick; a headless run ends here. Change variants on request (new variants, mixes) until the owner picks or says none wins.
  5. **Record the answer and keep the prototype.** Commit everything on the branch with the answer block in the message; ask the push question; push with `git push -u origin prototype/<slug>` only on yes; switch back to the starting branch; check it is clean and unchanged since step 2.
  6. **Hand off the winner.** Caller → return the answer block. Otherwise the hand-off line, then call the Skill tool with `plan` with the answer block; the plan rewrites the winner with tests and cites the prototype branch as reference only. Winner `none` → print the block and stop.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, the forbidden-word grep from Task 1, `wc -c skills/prototype/SKILL.md` (under 10,000). Expected: pass.
- [ ] **Step 5: Docs.** None here.
- [ ] **Step 6: Commit** `feat(prototype): throwaway prototypes that settle a design question`.

### Task 3: shape offers it, and the route

**Model:** strongest, because shape's step text is skill design (the route row is mechanical).

**Files:**
- Modify: `skills/shape/SKILL.md`, `rules/skill-routes.md`, `tests/test-prompt-route.sh`

**Interfaces:**
- Consumes: The rules' "shape's offer"; Ruling 10's row.
- Produces: one bullet in shape step 2; the row `| a prototype | \`prototype\` | prototype, prototypes, prototype it, mock up, mockup, mockups, wireframe, try a few layouts, layout options |` after `a living docs update`; route tests.

- [ ] **Step 1: Failing check.** Add to `routes()` in `tests/test-prompt-route.sh`: `matches "Prototype the settings page" "a prototype" prototype`, `matches "Can you mock up a few dashboards" "a prototype" prototype`, `matches "Try a few layouts for the home page" "a prototype" prototype`, `matches "Prototype a new feature for exports" "a prototype" prototype`, `matches "The prototype is broken" "a bug" debugging`.
- [ ] **Step 2: Run** `bash tests/run.sh prompt-route`. Expected: the prototype cases fail.
- [ ] **Step 3: Implement.** The row; the shape bullet in step 2: "When a frontier question is about how something looks, which layout, or whether a state model or flow holds up, recommend a prototype. On yes, call the Skill tool with `prototype` with the question, saying shape is the caller. Its answer's Winner and Why become the owner's decision; put its `Kept on:` line in the brief beside that decision."
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: pass.
- [ ] **Step 5: Docs.** None here.
- [ ] **Step 6: Commit** `feat(shape): offer a prototype for questions easier to see; route prototype prompts`.

### Task 4: Scenario run

**Model:** strongest, because it judges the skill's behavior.

**Files:**
- Create: `tests/scenarios/prototype/build.sh`, `run.sh`, `prompt-1.txt`, `prompt-2.txt`, `extract.py`, `README.md`
- Modify: `skills/prototype/**` only for what the run shows (each change named in the ledger).

**Interfaces:**
- Consumes: Tasks 1 to 3.
- Produces: two run streams in scratch and a summary for the pull request: what each run did and what changed after it.

- [ ] **Step 1: Failing check.** `build.sh <dir>` builds a committed practice repo: a small static site (an `index.html` listing three notes with a header and a footer, `style.css`, a `serve` line in a README), a `.claude/project.md` (one language, a Unit check of `true`, default branch `main`), on branch `main` with a local bare origin. `prompt-1.txt`: "/dev-skills:prototype The notes list on index.html feels cramped. Show me two different layouts for it so I can pick." `prompt-2.txt`: "B wins, but keep A's header. Don't push the branch."
- [ ] **Step 2: Run** `run.sh <scratch dir>`: builds the repo; runs `claude -p --plugin-dir <repo root> --permission-mode acceptEdits --output-format stream-json --verbose --allowedTools "Read,Write,Edit,Grep,Glob,Skill,Bash(git:*),Bash(ls:*),Bash(cat:*)" -- "$(cat prompt-1.txt)"` in it, saves the stream and the session id, then `claude -p --resume <id> ...same flags... -- "$(cat prompt-2.txt)"`. `extract.py <stream>` prints the tool calls (Skill names, git commands, files written) and the final message. Expected: run 1 creates `prototype/<slug>`, writes two variants with `prototype` in their names inside the real page with the switch and bar, prints the hand-over message and stops; run 2 commits with the answer block, doesn't push, returns to `main` with a clean, unchanged tree, prints the answer block (Winner B with A's header) and calls the Skill tool with `plan`. If a nested session is refused, use a fresh subagent that reads `skills/prototype/SKILL.md`, and write a Ruling.
- [ ] **Step 3: Implement.** Fix what the runs show in `skills/prototype/**`; re-run.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: pass.
- [ ] **Step 5: Docs.** `tests/scenarios/prototype/README.md`: how to run it and what to look for. Record results in the ledger.
- [ ] **Step 6: Commit** `test(prototype): scenario fixture` and, if skill files changed, `fix(prototype): changes from the scenario run`.

### Task 5: Release docs

**Model:** mid-tier, because it follows earlier phases' release edits.

**Files:**
- Modify: `README.md` (a `skills/prototype/` row after `skills/shape/`; hooks row adds "a prototype"; status: "Version 0.12.0 adds the prototype skill." first, "Version 0.11.0 added the audit skill.", "Next: writing-skills."), `CHANGELOG.md` (`## 0.12.0 (2026-12-09)`: the skill, shape's offer, the route), `CREDITS.md` ("The 0.12.0 skill uses:" mattpocock prototype: throwaway code that answers one question, UI variants on the real page with a switch and a floating bar, the logic demo over a pure module, keep the prototype on a branch out of main), `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` (version 0.12.0; descriptions add "prototypes").

**Interfaces:**
- Consumes: what Tasks 1 to 4 shipped.
- Produces: release docs at 0.12.0.

- [ ] **Step 1: Failing check.** `grep -c '0.12.0' .claude-plugin/plugin.json .claude-plugin/marketplace.json CHANGELOG.md README.md` shows zeros.
- [ ] **Step 2: Run** it. Expected: zeros.
- [ ] **Step 3: Implement.** The edits, in the existing entries' voice; sweep AGENTS.md and `skills/setup-project/references/project-template.md` for anything the prototype changes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, and `claude plugin validate .` (manifests changed). Expected: pass, 0 problems.
- [ ] **Step 5: Docs.** This task is the docs.
- [ ] **Step 6: Commit** `docs: release 0.12.0 with the prototype skill`.

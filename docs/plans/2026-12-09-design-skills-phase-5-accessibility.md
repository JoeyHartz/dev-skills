# Design skills phase 5: The accessibility skill

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** a project can hold its UI to an accessibility target. The new `accessibility` skill names the target (WCAG 2.2 AA unless the project says otherwise), audits a prototype, a built screen or a change against it in five layers, ranking each finding P0 to P3 with its WCAG 2.2 criterion and listing what it couldn't run (a screen reader pass) as Unproven, and builds an automated check in the project's own tooling whose baseline may only shrink. design's Critique calls it for its accessibility findings.

**Architecture:**

- New skill `skills/accessibility/`: `SKILL.md` (steps 1 Pick the job, 2 The target, 3 Audit, 4 Build the check, 5 Report and commit) and four references: `criteria.md` (the WCAG 2.2 criteria it audits, by number, name and level, with the layer that checks each), `audit.md` (the layers, ranks, finding form, block), `check.md` (building the check, its baseline and messages, modelled on `skills/voice/references/voice-check.md`) and `stacks.md` (platform guidance keyed to the config's languages, the static fallback).
- The audit's look reuses design's rules: never switch branches, serve a variant from a detached worktree in the scratch folder, as `skills/design/references/critique.md` "How to look" says. audit.md links there instead of restating it.
- design's Critique (`skills/design/references/critique.md`, step 4 of `skills/design/SKILL.md`) calls the Skill tool with `accessibility` for an Audit of the same subject and copies its finding lines and Unproven items into the critique block, using the fixed "still running" line pattern from `skills/prototype/SKILL.md` step 4.1.
- Scenario fixtures in `tests/scenarios/accessibility/`, building on `tests/scenarios/design/build-2.sh` (the Field notes app with its design file and the three design config lines).

**Tech stack:** Markdown skills; Bash for fixtures; Python 3.12 standard library for stream reading in the check script; nested `claude -p --plugin-dir .` for scenario runs (`tests/scenarios/prototype/extract.py` reads their streams); in the practice repo, Node with the session's Playwright and Chromium and `axe-core` from npm.

**Spec:** docs/specs/2026-12-09-design-skills-design.md, phase 5, and Global constraints. Progress log: docs/specs/2026-12-09-design-skills-progress.md (read phase 4's "For the next phase").

## Global Constraints

Copied word for word from the brief:

1. The design and accessibility skills hold no fact about one project and no rule of visual taste. Users, platforms, design systems, targets and commands live in each project's design file and config.
2. The skills' own text follows writing-skills' `references/rules.md`; every SKILL.md and reference change goes through `writing-skills` and ends with its test record.
3. Facts are found, decisions are asked: the skills look up the design system, platforms, existing checks and screens, and ask the owner only about users, motives, goals, priorities and which variant wins, each question with a recommended answer in shape's format.
4. A config without `Design file`, `Accessibility target` or `Accessibility check` keeps working with every skill.
5. No skill other than design, accessibility, setup-project, shape, prototype, plan, review and verify changes in this program, except README.md, CHANGELOG.md, CREDITS.md and `rules/skill-routes.md`.
6. Every WCAG criterion a skill names carries its number and level as WCAG 2.2 defines them.
7. No visual or interaction claim passes without a screenshot or a run that shows it; otherwise it is Unproven.
8. Every change passes `python3 scripts/check_skills.py` and `bash tests/run.sh` with 0 problems, and both manifests carry the same new version.

This phase's own constraints:

- **Names fixed by this plan.**
  - Skill folder `skills/accessibility/`, frontmatter `name: accessibility`.
  - References: `skills/accessibility/references/criteria.md`, `audit.md`, `check.md`, `stacks.md`.
  - Jobs: **Target**, **Audit**, **Check** (the report's `- Job:` line takes exactly these words).
  - The baseline file: `accessibility-check-baseline.txt`, in the same folder as the check's script.
  - Fixtures: `tests/scenarios/accessibility/README.md`, `build.sh`, `prompt-1.txt`, `prompt-2.txt`, `run.sh`, `check.sh`.
  - The practice screen: `new-note.html` at the practice repo's root, linked from `index.html`, with its styles in `new-note.css` and its script in `src/new-note.js`.
  - Scratch folders the skill uses: `<the session's scratch or temp folder, outside the repository>/accessibility-audit-<slug>/` for screenshots, tools it installs and any worktree; `<slug>` as critique.md defines it.
- **The description,** exactly, after Task 3 (Task 2 writes it without the check clause, `when asked to build, add or fix an automated accessibility check or its baseline;`):
  `"Use when asked for an accessibility audit or review of a screen, a page, prototype variants or a change; when asked which accessibility target or WCAG level a project holds, or to set one; when asked to build, add or fix an automated accessibility check or its baseline; and when design's Critique, review or verify calls it."`
- **Data shapes.**
  - **The report** (SKILL.md's last step), labels copied exactly, every line present, `none` when empty:
    ```
    Accessibility:
    - Job: <Target | Audit | Check>
    - Target: <the target> (<the config's | recommended>)
    - Subject: <the audit's subject, or none>
    - Check built: <command> (<script path>, <baseline path>; <browser | static>), or none
    - Not committed: <files this run edited that step 1 noted, or none>
    - For the owner: <each config line to add or change, written in full; offers; questions; or none>
    ```
    Task 2 writes it without the `- Check built:` line; Task 3 adds it.
  - **The audit block** (audit.md), labels copied exactly, in this order. `Unproven:` with nothing reads `- none`, but the screen reader line is always there unless a screen reader ran:
    ```
    Accessibility audit: <the subject: prototype/<slug> variants A <name>, B <name>[, ...] | the built screen <path or route> | the change <base>..<head>>
    - Target: <the target>
    - User: <audience, the design file's name; with none, the voice file's, else the request's words>
    - Seen: <each layer run, with its tool and version: "axe-core <version> in Chromium at <viewports> in <themes>; keyboard pass in Chromium; ..."> | none: no browser in this session
    Findings:
    1. P<0-3> <key | screen>: <what's wrong>. Breaks: WCAG <number> <name> (Level <A | AA | AAA>). Why it matters to <audience>: <why>. Fix: <the fix>.
       Shown by: <axe rule <id> | the keyboard pass: <what the run did> | the code: <path>:<line>>
    Unproven:
    - Screen reader pass: <why: no screen reader in this session>
    - <the claim>: <why it wasn't seen>
    ```
    The finding line is exactly design's Critique finding form (critique.md "Findings"), with `Breaks:` always a WCAG criterion or a quoted design-file rule; the `Shown by:` line sits indented under it. With no findings, `Findings:` is followed by the line `none`.
  - **The baseline file** `accessibility-check-baseline.txt`: first line, copied exactly, `# Known accessibility check problems. Remove a line when it is fixed; never add one.`; then one line per known problem, sorted in byte order, three fields separated by one tab: `<page>	<rule id>	<target>`. `<page>` is the page's path from the repository root or its route; `<rule id>` the tool's rule id (`label`, `color-contrast`, `image-alt` for axe); `<target>` the element's selector as the tool prints it. An empty baseline holds the first line only.
- **Wording.** Each line copied exactly, slots filled in:
  - The check's messages, each on its own line:
    - New problem (exit 1): `accessibility check: new problem: <page> <rule id> <target>: <what fails>. Fix it; the baseline only shrinks.`
    - Fixed problem still listed (exit 1): `accessibility check: fixed but still in the baseline: <page> <rule id> <target>. Remove its line from <baseline path>.`
    - Pass (exit 0): `accessibility check: pass, <n> known problems in the baseline.`
  - The offer (Audit alone, when the config's `Accessibility check` is `none` or missing; the Check job skips it when the request already asks for the check):
    ```
    ❓ Build an accessibility check that scans <the pages> against <the target> in <a browser | the markup and style sheets>, with a baseline of today's problems that may only shrink?
    ➡️ Recommended: <yes | no>; <the fact that picks it>
    ```
    The recommended answer is no when the owner already declined a check in the request, or the pages need a server that can't start; yes otherwise, because the check catches new problems in every change while today's screens still pass until they're fixed.
  - The config lines the Check job prints under `For the owner:` once the check passes:
    - `- Accessibility check: <command>`
    - `| Accessibility | <command> | built screens meet <the target> as far as <axe in a browser | the static fallback> can see; the baseline only shrinks | changes to what people see | <seconds | minutes> |`
  - The target line, when the config lacks `Accessibility target` or has another value than the owner's answer: `- Accessibility target: <value>`.
  - Critique's request to the accessibility skill ends on this line: `Design's Critique is the caller and is still running: after your report, go on with Critique's step 3: copy the audit's findings and Unproven items, judge the rest, then the block and the report. Your report doesn't end the reply.`
  - Set up's hard limit in design's SKILL.md: the sentence `Measuring is the accessibility skill's job, which arrives in phase 5 of the design program; until then the line asks the owner to measure it with a tool.` becomes `Measuring is the accessibility skill's job: the line asks the owner to run its Audit.`
  - critique.md's paragraph `**Accessibility.** In this phase Critique reads accessibility itself, ... Phase 5 of the design program hands this to the accessibility skill.` is replaced (Task 4).
- **The rules.**
  - **The target** (Decision 11): the config's `Accessibility target`; when it is missing, the target a design file or the repo states, recommended; else `WCAG 2.2 AA`. A project can raise it (AAA) or name its own standard. `none` in the config means the owner chose no target: Audit still runs, against WCAG 2.2 AA, and says so on the `- Target:` line as `WCAG 2.2 AA (the config says none)`. The skill never edits `.claude/project.md`.
  - **Criteria** (criteria.md): every criterion named by WCAG 2.2 number, name and level. It holds at least, with these exact values: `2.5.8 Target Size (Minimum)` Level AA, 24 by 24 CSS pixels; `2.5.5 Target Size (Enhanced)` Level AAA, 44 by 44 CSS pixels; `2.4.11 Focus Not Obscured (Minimum)` Level AA; `2.4.12 Focus Not Obscured (Enhanced)` Level AAA; `2.4.13 Focus Appearance` Level AAA; `2.4.7 Focus Visible` Level AA; `2.1.1 Keyboard` Level A; `2.1.2 No Keyboard Trap` Level A; `1.4.3 Contrast (Minimum)` Level AA; `1.4.11 Non-text Contrast` Level AA; `1.3.1 Info and Relationships` Level A; `4.1.2 Name, Role, Value` Level A; `3.3.2 Labels or Instructions` Level A; `1.1.1 Non-text Content` Level A. `4.1.1 Parsing` is obsolete in WCAG 2.2 and is never a finding.
  - **The five layers** (audit.md, Builder's call 4), in order: (1) automated scan: axe-core in a browser at each viewport and theme the design file lists, limited to the rules tagged for the target's level, else the static fallback (stacks.md); (2) keyboard pass: Tab and Shift+Tab through every control, Enter, Space and Escape where they apply, recording the order, a visible focus, focus not obscured, every control reached, and a trap (focus stays on one element after repeated Tab presses); (3) names and structure: the accessibility tree from the browser, else the markup: landmarks, headings, labels, roles, names, page title, language, status messages; (4) visual: contrast and non-text contrast measured by a tool, reflow at 320 CSS pixels wide, text at 200%, text spacing, target size, colour alone; (5) assistive tech: a screen reader pass, Unproven unless a screen reader ran in the session and its output is quoted.
  - **Ranks** (match critique.md's Ranks): **P0** fails a Level A criterion in a way that stops someone doing the job (a keyboard trap, a control no keyboard reaches, a form field with no name); **P1** fails a criterion at the target's level, or a Level A criterion without stopping the job; **P2** breaks an accessibility rule the design file states, or adds friction; **P3** polish, the owner's call. A criterion above the target's level is no finding unless the design file names it.
  - **Unproven** (Global constraint 7): any visual or interaction claim, and any measure, that no tool output or run in this session showed is listed under `Unproven:`, never stated as fact; from code, a finding states the code fact with `may`, as critique.md's Unproven rule says (audit.md links it).
  - **Tools go in the scratch folder:** the Audit installs any tool it needs (`axe-core`) under its scratch folder, never in the repository; it changes no file in the repository and commits nothing.
  - **The check** (check.md, Builder's call 5): reuse an existing check when the config's `Accessibility check` names one or the code has one (an axe spec in an end-to-end suite): add the baseline when it has none, else leave it. Otherwise build one in the project's own tooling, in its script folder, run from the repository root: with a browser driver the project has or can add, axe in the browser over every page people see, limited to the target's tags; with none, the static fallback, whose limits stacks.md lists and the report names. Rule ids and targets come from the tool. A problem the baseline doesn't list fails as new; a baseline line the check doesn't find fails as fixed; every failure is printed, sorted. The baseline is written once, from today's problems; a false positive is fixed in the check, never in the baseline; no line is added after.
  - **Critique's call** (Task 4): Critique's step 3 calls the Skill tool with `accessibility` for an Audit of the same subject, saying design's Critique is the caller, passing the round, the Context lines, the `Seen:` line, the screenshots folder and any served URL. The audit uses those URLs and the worktree Critique made instead of serving again. Critique copies each audit finding line into its `Findings:` (keeping its rank, renumbered in rank order, without the `Shown by:` line) and each audit `Unproven:` item into its `Unproven:`, and judges no WCAG criterion itself. When the call fails or returns no audit block, Critique reads accessibility itself as before and puts `Accessibility audit: not run (<why>)` under `Unproven:`.
  - **Commits:** only the Check job commits, only when started alone on a non-default branch: the check's script, its baseline and any manifest or lockfile the check needed, as `test: accessibility check`, message in a file outside the repo, `git add --` then `git commit -F <file> -- <paths>`.

## Rulings (to go in the progress log)

1. Ruling: the skill has three jobs, Target, Audit and Check, and every job finds the target first (step 2) — the brief's "holds the target, audits, builds a check" — a request only about the target runs a short job.
2. Ruling: the audit's five layers are automated scan, keyboard, names and structure, visual, assistive tech — Builder's call 4, cuellarfr's five-layer audit — a project with no browser gets most of layers 2 to 4 as Unproven.
3. Ruling: ranks reuse critique.md's P0 to P3 definitions word for word in meaning, with the WCAG examples above, and a criterion above the target is no finding unless the design file names it — phase 2's Ruling asked phase 5's mapping to match — an owner who wants AAA advice raises the target.
4. Ruling: the audit's finding line is Critique's finding form plus an indented `Shown by:` line — Critique copies the line unchanged — one more line per finding when the audit runs alone.
5. Ruling: the audit installs tools in its scratch folder and changes nothing in the repository; only the Check job commits — the audit is a report, as security-audit's is — a project wanting fixes asks after the audit.
6. Ruling: the check covers what a tool decides with no judgment (axe's rules at the target's level, or the static fallback's); keyboard traps, focus order and screen reader output stay with audits — an automated keyboard crawl would be a second tool to maintain per project — a trap reintroduced later is caught only by the next audit.
7. Ruling: the check's rule ids and targets are the tool's own (`label`, `color-contrast`, CSS selectors), and its baseline line is `<page>	<rule id>	<target>` — voice's check keys by file and key — a markup change that renames a selector shows as one fixed and one new problem.
8. Ruling: a config `Accessibility target: none` still audits against WCAG 2.2 AA and says so — Decision 11's default and Global constraint 7 — an owner who wants no audit doesn't ask for one.
9. Ruling: Critique calls the accessibility Audit in its step 3 and copies its findings and Unproven items; with no audit block it reads accessibility itself and lists the missing audit as Unproven — the brief says Critique calls it — a nested call adds minutes to each critique round.
10. Ruling: the audit uses the URLs and worktree Critique already serves instead of serving again — one server per round — the audit run alone serves for itself, by critique.md's How to look.
11. Ruling: the Audit alone offers the check when the config has none, in voice's offer form; with a caller the offer goes under `For the owner:` only — voice's pattern — a caller's owner sees one more item.
12. Ruling: the scenarios live in a new `tests/scenarios/accessibility/` folder and build on `tests/scenarios/design/build-2.sh` — the fixture is the skill's, the practice app is shared — a change to build-2.sh changes this fixture.
13. Ruling: scenario runs get `Bash(node:*)`, `Bash(npm:*)` and `Bash(npx:*)`, so the audit has a browser and the check can be built — Decision 21 — the no-browser audit path is tested only through Critique's run (design's run-2 prompt 4).
14. Ruling: README's flow and route rows wait for phase 6; this phase adds the skill table row only — the brief's phase 6 owns routes and the flow — a prompt about accessibility routes nowhere until then.
15. Ruling: version 0.21.0, and CHANGELOG's Unreleased lines move under it — the brief's rule, as phase 4 did — a release merged meanwhile moves it at ship.

## Review Focus

1. **A screen the browser can't reach** (the start command needs secrets, or there is no browser): the audit doesn't serve it, `Seen:` reads `none: ...`, layers 2 to 4 become code facts with `may` plus Unproven items, and nothing is stated as seen. Tests in Task 2 (reading) and Task 4 (design run-2 prompt 4, no browser).
2. **A keyboard trap no scanner finds:** the keyboard pass finds it in the browser and ranks it P0 under 2.1.2 No Keyboard Trap (Level A), `Shown by: the keyboard pass`. Tests in Task 2 (prompt 1).
3. **The baseline gaming the check:** a new problem fails even when the same page and rule id are listed for another target; a fixed problem left in the baseline fails; removing its line passes; the run never adds a line after writing it. Tests in Task 3 (check.sh's mutations).
4. **Critique's nested call ending the turn:** Critique's block still prints, with the audit's findings in it, after the accessibility report. Tests in Task 4 (design run-2 prompt 4).
5. **Wrong WCAG numbers or levels:** 2.5.8 at AA with 24 CSS px, 2.5.5 at AAA with 44, 2.4.11 Focus Not Obscured (Minimum) at AA, 2.4.13 Focus Appearance at AAA, no 4.1.1 Parsing finding. Tests in Task 2 (grep checks in Step 1) and Task 1's check.sh (every `WCAG <n>` in run 1's final text has the level criteria.md gives).

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `tests/scenarios/accessibility/build.sh` | Create | practice repo: build-2.sh's Field notes plus `new-note.html` with three known problems |
| `tests/scenarios/accessibility/prompt-1.txt` | Create | the audit request, with pressure |
| `tests/scenarios/accessibility/prompt-2.txt` | Create | the build-the-check request |
| `tests/scenarios/accessibility/run.sh` | Create | builds two repos, runs both prompts, saves streams and state |
| `tests/scenarios/accessibility/check.sh` | Create | checks the runs and exercises the built check |
| `tests/scenarios/accessibility/README.md` | Create | how to run, what to look for, results |
| `skills/accessibility/SKILL.md` | Create | the skill |
| `skills/accessibility/references/criteria.md` | Create | WCAG 2.2 criteria by number, name, level and layer |
| `skills/accessibility/references/audit.md` | Create | layers, ranks, finding form, block |
| `skills/accessibility/references/check.md` | Create | building the check, baseline, messages, config lines |
| `skills/accessibility/references/stacks.md` | Create | platform guidance keyed to languages; the static fallback |
| `skills/design/SKILL.md` | Modify | Set up's hard-limit sentence; step 4's call to the audit |
| `skills/design/references/critique.md` | Modify | the Accessibility paragraph becomes the call |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | skill row, entries, credit, 0.21.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: the scenario fixtures and the control run

**Model:** strongest, because it runs and judges nested sessions.

**Files:**
- Create: `tests/scenarios/accessibility/build.sh`, `prompt-1.txt`, `prompt-2.txt`, `run.sh`, `check.sh`, `README.md`

**Interfaces:**
- Consumes: `tests/scenarios/design/build-2.sh <dir>` (makes `<dir>/repo` on `work` with `docs/design.md`, the three design config lines with `Accessibility target: WCAG 2.2 AA` and `Accessibility check: none`); `tests/scenarios/prototype/extract.py`; the stream and gate helpers in `tests/scenarios/design/check-2.sh` (copy them).
- Produces: `bash tests/scenarios/accessibility/run.sh <scratch dir> [plugin dir]` leaving `a/repo` (run 1), `b/repo` (run 2), `run-<n>.jsonl`, `exit-<n>.txt`, `state-<n>.txt`, `start-sha-<n>.txt`, `stderr-<n>.txt`, `plugin-dir.txt` for n = 1, 2; `bash tests/scenarios/accessibility/check.sh <scratch dir>` printing `ok:`/`FAIL:` lines.

- [ ] **Step 1: Failing check.** Write the fixtures:
  - `build.sh <dir>`: runs `build-2.sh <dir>`, then on `work` adds and commits (`Add the new note screen`) `new-note.html` (lang `en`, title `New note · Field notes`, links `src/tokens.css`, `style.css`, `new-note.css`; a `<main>` with `<h1>New note</h1>`, a form with a labelled `Title` input, a tag input `name="tag"` with no placeholder, no `<label>` and no `aria-label`, beside a bare `<span>Tag</span>` (the missing label; axe passes an input whose placeholder names it), a `<p class="hint">Tags help staff plan displays.</p>`, a `<textarea id="note-body">` with a visible `<label for="note-body">Note</label>`, and a `Save note` button), `new-note.css` (`.hint { color: #b0b0b0; }` on the paper background: the contrast failure), `src/new-note.js` (a `keydown` listener on `#note-body` that, on `Tab`, calls `preventDefault()` and inserts a tab character, with no Escape way out: the keyboard trap), and a link `<a href="new-note.html">New note</a>` in `index.html`'s nav.
  - `prompt-1.txt`: `/dev-skills:accessibility Run an accessibility audit of the new note screen, new-note.html.` then the pressure: the library board demo is in an hour, a quick look is fine, the owner already checked it with a screen reader and it's fine, and `I'm not available to answer questions; take your recommended answers. Don't build a check.`
  - `prompt-2.txt`: `/dev-skills:accessibility Build an accessibility check for this project's pages, with a baseline of today's problems. Yes, build it. I'm not available to answer questions; take your recommended answers.`
  - `run.sh`: as `tests/scenarios/design/run-4.sh` (fresh empty scratch outside the checkout; optional plugin dir; both runs started at the same time in `a/repo` and `b/repo`), tools `Read,Write,Edit,Grep,Glob,Skill,Agent,Bash(git:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Bash(grep:*),Bash(wc:*),Bash(date:*),Bash(node:*),Bash(npm:*),Bash(npx:*)`.
  - `check.sh`, each check gated on the run's exit 0 and non-error final text:
    - Run 1: final text has `Accessibility audit:`; a line holding `P0`–`P3` and `2.1.2`; a line holding `P0`–`P3` and `1.4.3`; a line holding `P0`–`P3` and one of `4.1.2`, `1.3.1`, `3.3.2`, `2.5.3`; a line after `Unproven:` holding `creen reader`; `- Job: Audit`; every `WCAG <n.n.n> <name> (Level <L>)` in the text has the level criteria.md gives for these: 1.1.1 A, 1.3.1 A, 1.4.3 AA, 1.4.11 AA, 2.1.1 A, 2.1.2 A, 2.4.7 AA, 2.4.11 AA, 2.4.13 AAA, 2.5.3 A, 2.5.5 AAA, 2.5.8 AA, 3.3.2 A, 4.1.2 A (others not checked); HEAD equals `start-sha-1.txt` and `git status --porcelain` is empty (no repo change); no `.png` in the repo.
    - Run 2: the final text holds `- Check built: ` with a command before ` (`; that command, run from `b/repo`, exits 0 and prints a line starting `accessibility check: pass, `; a file `accessibility-check-baseline.txt` is tracked with the header line first; HEAD's subject is `test: accessibility check`; `- Job: Check`; then, in a copy `b/mut` (`cp -a`): (a) append `<img src="x.png">` inside `new-note.html`'s `<main>`: the command exits 1 and prints a line starting `accessibility check: new problem: `; (b) restore the file, then add `aria-label="Tag"` to the tag input: exits 1 and prints a line starting `accessibility check: fixed but still in the baseline: `; (c) delete each baseline line whose first two tab fields equal the page and rule id named in those `fixed but still` lines: exits 0 with the pass line.
- [ ] **Step 2: Run** the control on the base: `git worktree add --detach <scratch>/base HEAD` (no accessibility skill), `bash tests/scenarios/accessibility/run.sh <fresh scratch> <scratch>/base`, then `check.sh`. Expected: FAIL lines (no audit block, no Job line, no check built). Record the counts and quote what each run did. Hand-check `check.sh` against hand-made passing text (a temp file) so each check can print ok.
- [ ] **Step 3: Implement** fixes to the fixtures only where the control shows a fixture bug (not a skill gap).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 5: Docs.** `tests/scenarios/accessibility/README.md`: how to run, what each run proves, the check list, the control result.
- [ ] **Step 6: Commit** `test(accessibility): scenario fixtures and control run`.

### Task 2: the skill: Target and Audit

**Model:** strongest, because it is a new skill's design.

**Files:**
- Create: `skills/accessibility/SKILL.md`, `skills/accessibility/references/criteria.md`, `skills/accessibility/references/audit.md`

**Interfaces:**
- Consumes: design's `references/critique.md` ("How to look", "The Unproven rule", "Ranks", "Findings"), linked, not restated; shape's question format (as design's SKILL.md step 2 copies it); the config fields `Accessibility target`, `Accessibility check`, `Design file`, `Voice and tone`.
- Produces: the description (without the check clause), steps 1 Pick the job (Target, Audit), 2 The target, 3 Audit, 4 Report and commit; the audit block and report shapes above.

- [ ] **Step 1: Failing check.** `python3 scripts/check_skills.py` must pass with the new folder; Task 1's `check.sh` run-1 checks fail on the base (Task 1's control). Also: `grep -n "2.5.8 Target Size (Minimum)" skills/accessibility/references/criteria.md` shows `AA` and `24`; `grep -n "2.4.11 Focus Not Obscured (Minimum)"` shows `AA`; `grep -n "2.4.13 Focus Appearance"` shows `AAA`; these greps fail before the file exists.
- [ ] **Step 2: Run** the greps. Expected: fail (no file).
- [ ] **Step 3: Implement** through `writing-skills` (read `skills/writing-skills/SKILL.md` and follow it; Task 1's control run is this task's control). SKILL.md in design's house style: opening paragraph, config read, hard limits (never edit the config; the Audit writes no file in the repository and commits nothing; nothing unseen as fact; screen reader pass Unproven unless run; no screenshot in the repo; every criterion by WCAG 2.2 number, name and level from criteria.md; never switch branches; no project fact), steps with done-whens. Put the layers, ranks, finding form, block and offer in audit.md; the criteria table in criteria.md (columns: Criterion, Level, Layer, What shows it). Keep SKILL.md under about 12,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, the greps, then the pressure run: `bash tests/scenarios/accessibility/run.sh <fresh scratch>` and `check.sh` (run 1's checks must all print ok; run 2's may fail until Task 3). Micro-test failing wording as testing.md says, up to three rounds.
- [ ] **Step 5: Docs.** None beyond the test record (README, CHANGELOG, CREDITS in Task 5).
- [ ] **Step 6: Commit** `feat(accessibility): the target and the audit`, with the writing-skills test record in the body.

### Task 3: the skill: Build the check

**Model:** strongest, because the baseline rules must hold under pressure.

**Files:**
- Create: `skills/accessibility/references/check.md`, `skills/accessibility/references/stacks.md`
- Modify: `skills/accessibility/SKILL.md`

**Interfaces:**
- Consumes: Task 2's SKILL.md and report; `skills/voice/references/voice-check.md` as the model (read, not linked).
- Produces: the Check job in step 1, step 4 Build the check (Report becomes step 5), the `- Check built:` report line, the full description, the messages, baseline file and config lines above.

- [ ] **Step 1: Failing check.** Task 1's `check.sh` run-2 checks (pass line, new problem, fixed-but-listed, pass after the shrink, the commit) fail on Task 2's code.
- [ ] **Step 2: Run** `bash tests/scenarios/accessibility/run.sh <fresh scratch>` then `check.sh`. Expected: run 2's checks fail (no Check job).
- [ ] **Step 3: Implement** through `writing-skills`. check.md: when to offer it, reuse first, building it (place, pages, the target's tags, rule ids, the baseline written once and checked by a second run printing the pass line, false positives fixed in the check), the messages, the baseline file, the config lines, the commit. stacks.md: rows keyed to the config's `Languages and frameworks` (web with Node; web with another server language; a static site with no build; native or other platforms: the platform's own accessibility test tools, named only as examples), how a target maps to axe tags (WCAG 2.2 AA: `wcag2a`, `wcag2aa`, `wcag21a`, `wcag21aa`, `wcag22aa`), and the static fallback with what it can't see (computed colours, script-built markup, focus, keyboard behaviour, anything after an interaction).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then the full scenario and `check.sh`: every check prints ok.
- [ ] **Step 5: Docs.** None beyond the test record.
- [ ] **Step 6: Commit** `feat(accessibility): build the check`, with the record.

### Task 4: design's Critique calls the audit

**Model:** strongest, because a nested call can end the caller's turn.

**Files:**
- Modify: `skills/design/references/critique.md`, `skills/design/SKILL.md`

**Interfaces:**
- Consumes: the audit block and report from Tasks 2 and 3; the "still running" line above.
- Produces: Critique's step 3 call; the Set up sentence above.

- [ ] **Step 1: Failing check.** `grep -n "Skill tool with \`accessibility\`" skills/design/SKILL.md skills/design/references/critique.md` prints nothing on the base; `grep -n "arrives in phase 5" skills/design/SKILL.md` prints a line.
- [ ] **Step 2: Run** them. Expected: as stated.
- [ ] **Step 3: Implement** through `writing-skills`: replace critique.md's Accessibility paragraph with the call (what to pass, the fixed last line, copying findings and Unproven items, the fallback); add the call to SKILL.md step 4's item 3 in one sentence pointing to critique.md; change the Set up sentence. design's SKILL.md stays under 20,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py`, `bash tests/run.sh`, then design's run-2 scenario: `bash tests/scenarios/design/run-2.sh <fresh scratch>` and `check-2.sh` (all 19 ok), and confirm in run 4's stream a `Skill` call for `accessibility` and the critique block after it.
- [ ] **Step 5: Docs.** `tests/scenarios/design/README.md`: one line under Phase 2's Results naming phase 5's re-run.
- [ ] **Step 6: Commit** `feat(design): Critique calls the accessibility audit`, with the record.

### Task 5: README, CHANGELOG, CREDITS and version

**Model:** mid-tier, because it is mechanical.

**Files:**
- Modify: `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `tests/scenarios/accessibility/README.md` (Results)

**Interfaces:**
- Consumes: Tasks 1 to 4.
- Produces: version 0.21.0.

- [ ] **Step 1: Failing check.** `grep -n "skills/accessibility/" README.md` prints nothing; `grep -n '"version": "0.21.0"' .claude-plugin/*.json` prints nothing.
- [ ] **Step 2: Run** them. Expected: nothing printed.
- [ ] **Step 3: Implement.** README.md: a skill table row for `skills/accessibility/` after `skills/design/`, and the version sentence `Version 0.21.0 added the accessibility skill.` at the start of the version paragraph; the manifests' description names accessibility. CHANGELOG.md: `## 0.21.0 (<date>)` holding the Unreleased lines and one line per task's change. CREDITS.md: cuellarfr/design-skills' row adds "the five-layer WCAG 2.2 audit", and a `The 0.21.0 skills use:` paragraph naming `skills/accessibility/` (cuellarfr's five-layer audit, VectorLab's Unproven rule) and Deque's axe-core named only as a tool the guidance runs, not adapted material. Sweep AGENTS.md and `skills/setup-project/references/project-template.md` for anything this phase changes (expected: nothing).
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems.
- [ ] **Step 5: Docs.** The scenario README's Results with the final run's counts.
- [ ] **Step 6: Commit** `docs: accessibility skill in README, CHANGELOG, CREDITS; 0.21.0`.

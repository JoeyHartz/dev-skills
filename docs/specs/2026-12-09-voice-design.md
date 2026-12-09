# dev-skills: the voice skill

Status: approved
Progress log: docs/specs/2026-12-09-voice-progress.md

## Goal

Every project that people use has words they read: labels, messages, emails, pages. dev-skills reads a project's voice file before writing them, but nothing in the set makes that file, writes copy against it, or revises copy that has drifted. This program adds one skill, `voice`, that does all three in any language or codebase. It replaces the PostHog `writing-user-facing-copy` plugin and turns the process Joey used for the Careers & Industry site (an interview, a voice file, a copy deck, a phased revision) into a repeatable one.

## Decisions already made

Joey's decisions. A plan or a builder never reopens these; a conflict with the code is a question for Joey.

1. **One skill, named `voice`, with three jobs.** *Set up* writes or updates the project's voice file through an interview. *Write* drafts or changes strings a person reads, following the voice file. *Audit* lists a project's existing copy, compares it with the voice file and proposes revisions. One skill, because the three share the voice file and the same rules; splitting them would make every caller pick.
2. **It replaces the PostHog `writing-user-facing-copy` plugin.** Its general rules (sentence case, plain language, no editorializing, no punchy or clever lines, no em-dashes, errors that say what to do next, feature names as people see them) become the default rules the Set up interview proposes, not rules the skill enforces on its own. Its PostHog-only rule (how to name Wizard) is dropped: a project's naming rules belong in its own voice file. CREDITS.md credits PostHog. Joey uninstalls the plugin after phase 1 ships.
3. **The voice file is the project's; the skill holds no project facts.** The skill finds the file through the config's `Voice and tone` line, and a project with no file gets one from Set up. Anything about one project (its audiences, names, style guide, wording) goes in that project's voice file, never in the skill.
4. **Set up follows the interview Joey did for the Careers & Industry site.** It runs in rounds, each question with a recommended answer, in shape's question format. Round order:
   1. Who the audiences are, who is speaking ("we", the organization, a person), the formality baseline, the house style guide, and the one reader to write for.
   2. The style guide's concrete rules that apply (looked up, not asked: the skill finds the organization's published guide and summarizes what it changes), and the order of priority when audiences share a screen.
   3. For each audience: the main action, what they should feel or believe, the tone, and what to never do.
   4. Follow-ups the answers open: names to keep consistent, standing wording to reuse word for word, the reading level, a visual convention in text (such as an accent word in headings).

   Success measures per audience are asked only when the owner wants them. When the session can't reach the web or finds no published style guide, Set up says so in one line and asks which guide to follow, recommending the closest common one for the project's country and language (AP style for American English).
5. **The voice file has a fixed shape.** Sections, in order: Who is speaking; The baseline; Editorial style; Names to keep consistent; When audiences share a page; Audiences (a table: audience, main action, what they should feel or believe, tone, never); Standing wording; Examples (instead of, write); and Measures only when the owner asked for them. The skill's template carries this shape. The filled example is `docs/specs/2026-12-09-voice-example.md`: Joey's careers-industry-wp voice file, trimmed for this public repo (no names, email addresses, campus or program details), with the first line `Example from one project. Copy its structure, never its rules.` Phase 1 copies it into the skill's references word for word; it never copies from careers-industry-wp itself.
6. **Write applies to any string a person reads.** Labels, buttons, messages, errors, empty states, emails, notifications, page copy and help text. It doesn't apply to code comments, commit messages, logs, identifiers or the project's own docs for developers. Before writing, it reads the voice file; after writing, it checks each string against the file and fixes it. In a project with no voice file, Write uses the default rules (Decision 2) for the change in hand, says so, and offers Set up afterwards; it never starts the interview before a small change.
7. **Small fixes happen now; big revisions go through shape.** Both limits hold: at most one screen and at most 20 strings, Write or Audit changes them in the current task. More than one screen, more than 20 strings, or a change to the voice file that changes rules existing copy follows: Audit writes a copy deck and calls `shape`, which turns it into a brief with phases.
8. **A copy deck is drafted where the owner can edit it, then saved in the repo.** When the session has Claude Docs tools, the deck is drafted in a Claude Doc so the owner can edit and comment. Otherwise it's a markdown file. The approved deck is saved in the config's specs folder as `<date>-copy-<scope>.md`, and the brief names it as its spec. A deck has: how to read it; a checklist of facts and decisions to confirm; then, screen by screen, a table of Field, Current and Proposed listing only fields that change, each field named the way the project keys it.
9. **Two new config fields,** in `.claude/project.md`'s "Domain and docs" section, after `Voice and tone`:
   - `Copy lives in: <where the strings people read are defined, and how each is keyed; or scattered>`
   - `Voice check: <the command that checks copy against the voice file, or none>`

   A config without them still works: voice reads a missing field as unknown, finds the answer, and proposes the line to the owner. Voice never edits `.claude/project.md` itself: it prints each new or changed config line under `For the owner:` in its report, as domain-docs does, and setup-project writes it. This is a minor version (a new config field).
10. **Voice offers a mechanical voice check when copy lives in one place.** When `Copy lives in` names files or one store rather than `scattered`, Set up or Audit offers a check, built in the project's own language and tooling, that scans the stored copy for the voice file's mechanical rules (banned words, banned punctuation, time and date formats, all-caps labels and the like) with a baseline of known failures that may only shrink. Its command goes in `Voice check` and in its own row of the config's Checks table, in the Static layer, labelled `Static (voice)`, so the Static row's existing command is unchanged. Where copy is scattered, voice offers no check; reviews read the voice file as now.
11. **Voice is called automatically.** Its description tells agents to call it before writing or changing any string a person reads. The prompt hook routes copy requests to it through a new row in `rules/skill-routes.md`, placed above the `debugging` row so a wording request about an error message reaches voice. The row holds wording phrases only, never a phrase a bug report would use, so "the error message shows a stack trace" still reaches debugging.
12. **setup-project and shape call voice.** setup-project, when `Voice and tone` is none and the repo has strings people read, offers to run Set up. shape, when its frontier has wording and the project has no voice file, or the idea adds an audience the file doesn't name, calls voice's Set up before writing the brief's wording. plan, build's task review and review keep reading the voice file as they do now.
13. **Two phases**, in a new program with its own brief and progress log.
14. **A chained run.** The program runs as a chained run (the rest program's Decisions 17 to 21): Joey starts phase 1 with the chained kickoff prompt, and phase 1, its retro, phase 2 and its retro then start themselves.  Chaining shipped in 0.14.0 (the rest program's phase 11); README.md's "Running a chained program in the cloud" has the kickoff prompt.

## Builder's calls

1. The route row's words, as long as no bare word that also means something else in code is on the list (for example "copy" alone, which also means copying a file) and no phrase a bug report would use ("error message" alone). Phrases such as "user-facing copy", "microcopy", "wording", "voice and tone", "reword the error message", "error message wording", "button label" and "copy deck" are fine.
2. How SKILL.md and its references divide the three jobs, within writing-skills' size rules.
3. The practice repo for the scenario runs: a small throwaway app with strings in one file and a few scattered in code, built by a fixture script in `tests/scenarios/voice/`.
4. How the voice check spec reference phrases each mechanical rule, as long as every rule names what fails and the message it prints.

## Anti-goals

1. No translation or internationalization: voice writes one language's copy and creates no locale files.
2. No marketing or brand design: no campaigns, taglines, logos or visual identity. Product and site copy only.
3. Not dev-skills' own skill text: skills keep following writing-skills' `references/rules.md`.
4. Voice never changes more than one screen or 20 strings without a copy deck and a brief the owner approved.
5. Voice never renames how a string is looked up (its key, id or label in code) as part of a wording change.

## How to work

This program is a chained run (Decision 14). Start it with the chained kickoff prompt in README.md, pointed at this brief. Each phase is one session and one pull request, and each later session is started by the one before. In order:

1. **Plan.** Call the Skill tool with `plan` for the phase. The plan names this brief as its Spec, copies Global constraints word for word, and reads the progress log's "For the next phase" first.
2. **Build.** Call the Skill tool with `build` with the plan. Subagents write the skill; the session coordinates, reviews and verifies. Every task that writes or changes a skill calls `writing-skills` and ends with its test record.
3. **Finish.** Write the progress log entry; build calls ship, which opens the pull request, watches the checks and merges; end with build's status line, alone on the last line.

Sizing: one task is one reviewable change (a reference, a SKILL.md section, a config field, a route row, a scenario). Each task lists the exact file names, headings, labels and wording it creates, starts with a failing check (`scripts/check_skills.py`, a `tests/` test, or a control run), and updates README.md, CHANGELOG.md and CREDITS.md for what it changed.

If a session runs long: past about 70% of the context before the final review, finish the task in progress, write the progress log entry, and build hands the branch to ship, which opens the pull request as a draft, so the next session can resume.

## Domain words

This repo has no glossary; these are the skills' own words, defined in the voice skill.

| Word | Meaning | Changes to existing entries |
| --- | --- | --- |
| **Copy** | Any string a person reads in the product: labels, buttons, messages, emails, pages, help text. | New. |
| **Voice file** | The project's file of rules for copy, named in the config's `Voice and tone` line. | Was used by shape, plan, review and the house rules without a definition. |
| **Copy deck** | A screen-by-screen table of current and proposed copy for the owner to approve before a revision is built. | New. |
| **Voice check** | A project check that scans stored copy for the voice file's mechanical rules, with a baseline that only shrinks. | New. Its baseline is separate from the config's Debt baselines. |

## Phases

In order; each builds on the ones before.

1. **The voice skill: Set up and Write.** `skills/voice/SKILL.md` with the three jobs' entry points, and full steps for Set up and Write. References: the interview rounds (Decision 4), the voice file template (Decision 5), the default rules adapted from PostHog (Decision 2), and the filled example copied from `docs/specs/2026-12-09-voice-example.md` (Decision 5). The two config fields (Decision 9) in `skills/setup-project/references/project-template.md` and both examples; setup-project step 1 finds where copy lives, and step 2 offers voice when there's no voice file (Decision 12). shape's step 2 calls voice (Decision 12). The route row (Decision 11). README.md's skill table, CREDITS.md (PostHog's writing-user-facing-copy), CHANGELOG.md, and the next minor version (read it from `.claude-plugin/plugin.json` on main; 0.15.0 if nothing else has released). Audit's entry point says "phase 2" until it exists.
   - Done when: `python3 scripts/check_skills.py` and `bash tests/run.sh` report 0 problems; a scenario run on the practice repo with no voice file, given scripted answers, produces a voice file in the template's shape and prints both new config lines under `For the owner:` (a nested run can't edit `.claude/`); a second run, asked to add an error message, writes it to the voice file's rules and quotes the rule it followed; and `tests/test-prompt-route.sh` shows "fix the wording on the sign-up page" and "reword the error message" routed to voice, and "the error message shows a stack trace" routed to debugging.
2. **Audit, the copy deck and the voice check.** Audit's full steps: list the copy from `Copy lives in` (or by search when scattered), compare it with the voice file, fix it directly under the threshold (Decision 7), otherwise draft the copy deck (Decision 8) and call shape. A reference for the deck's shape, and one for the voice check: its rules, the baseline's format and its two failure messages (a new problem; a fixed problem still in the baseline). Set up and Audit offer the check (Decision 10). CHANGELOG.md, and the next minor version after phase 1's.
   - Done when: the checks report 0 problems; a scenario run on the practice repo with 25 strings that break the voice file, spread across two screens, produces a copy deck listing only the changed fields and a call to shape; a run with 5 such strings on one screen fixes them directly with no deck; and in the practice repo, the voice check the run built fails on a new banned word, fails when a fixed problem stays in the baseline, and passes after the baseline shrinks.

## Global constraints

Every phase plan copies this section word for word into its Global Constraints, and every task review checks against it.

1. The voice skill holds no fact about one project. Audiences, names, style guides and wording live in each project's voice file and config.
2. The skill's own text follows writing-skills' `references/rules.md`; every SKILL.md and reference change goes through `writing-skills` and ends with its test record.
3. Facts are found, decisions are asked: the skill looks up style guides, existing copy and where strings live, and asks the owner only about audiences, goals, tone and wording choices, each question with a recommended answer.
4. A config without `Copy lives in` or `Voice check` keeps working with every skill.
5. No skill other than voice, setup-project and shape changes in this program, except README.md, CHANGELOG.md, CREDITS.md and `rules/skill-routes.md`.
6. Every change passes `python3 scripts/check_skills.py` and `bash tests/run.sh` with 0 problems, and both manifests carry the same new version.

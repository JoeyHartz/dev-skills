# Rules

Read this at step 1 to place the change, at step 3 as you write, and at step 4 to check the skill against the rules here.

Each line says what should be true of a new or changed skill. A rule tagged `[check]` is one a hygiene check can enforce. The hygiene check is the command in the config's Checks section, Static row. When that check doesn't cover a `[check]` rule, or the project has none, run the by-hand command beside the rule. Read every untagged rule against the skill yourself.

## Placement

- A new skill has a trigger no existing skill's description covers. Existing skills include those installed from other plugins, not only the repo's own. Read every description before you add one.
- When an installed skill outside the repo already covers the target, write no skill; say which skill covers it. When the project needs that skill's rule held more firmly, the fix is the config value that installed skill reads (for example, a row in the config's Checks), not the procedure itself. When it covers only part, write only the part it doesn't cover.
- More detail on a job one of the repo's own skills already does goes in that skill or its `references/`, not in a new skill.
- A fact about one project (a command, a path, a value) goes in that project's config, and the skill reads it from there.
- A procedure a session must follow is a skill, even when its paths and tools are one project's; the Neutral group says when the skill may name them.
- `[check]` Each skill is one folder holding a `SKILL.md`, and its frontmatter `name` matches the folder: `grep -m1 '^name:' <folder>/SKILL.md`.

## Description

- `[check]` The frontmatter has a `description`, under 1,024 characters: `sed -n 's/^description: *//p' <SKILL.md> | head -1 | tr -d '"\n' | wc -c`.
- `[check]` A model-invoked skill's description starts with `Use when`, `Use before` or `Use after`: `grep -m1 '^description:' <SKILL.md>`.
- It lists the situations and the words a person would say, one trigger per distinct case. Synonyms for one case are one trigger.
- It says when to use the skill and never summarizes the steps: an agent that reads a summary of the steps follows the summary instead of the skill.
- `[check]` A hand-started skill (`disable-model-invocation: true`) has a one-line, human-facing description of at most 200 characters, measured with the same `wc -c` command.

## Body

- Each step is a numbered heading, `## <n>. <name>`.
- A `Done when` is optional. Add one only where it's genuinely unclear when a step is finished, keep it short, and make it something the session leaves behind (a file, a commit, a command's output). Don't add one that restates the step.
- Each piece of guidance is in the form its failure calls for (SKILL.md step 3's table): steps for a step nobody stated, a suggested shape for the wrong shape or a missing part, a conditional for behaviour that depends on a condition.
- No nuance clauses ("don't X unless it matters"). A real exception is its own conditional, keyed to something the session can observe.
- Guidance is a default, not a restriction: it says why, so an agent can tell when a better way fits the case in front of it. A firm rule is only for what the house rules list as firm: safety, data, tests and checks, the owner's decisions, evidence, and formats a script parses. Name it briefly or point to the house rules rather than restating it.
- The owner's explicit choices win. No clause overrides one ("even when the owner says…").
- `[check]` A skill calls another by name: "Call the Skill tool with `<name>`", and the named skill exists: `` grep -rno 'Skill tool with `[a-z0-9-]*`' <folder> ``, then `ls` each named skill's `SKILL.md`.
- Only a format on the house rules' list, or a label another skill looks up by name, is written "exactly". Every other report is a suggested shape or a short description of what to report.
- A rule stated in both SKILL.md and a reference says the same thing in both.
- A step that commits named paths stages each file it created with `git add -- <path>` before `git commit -- <paths>`: committing an untracked path by name fails.
- `[check]` No command puts a placeholder inside a double-quoted `-m` or `--message`; the message goes in a file outside the repo, passed with `-F`: `grep -rnE '(-m|--message)[ =]"[^"]*<[^>"]+>' <folder>`.
- State the behaviour you want rather than the one you ban: a prohibition names the act and makes it likelier. Keep bans for the house rules' firm list.
- It reads in plain, short sentences, in the voice of the project's existing skills.

## Size

- `[check]` SKILL.md is under 20,000 bytes: `wc -c <SKILL.md>`. Aim for about 12,000.
- Detail only some runs need sits in `references/`, behind a pointer that says when to read it.
- `[check]` Every relative link points to a file that exists: `grep -oE '\]\([^)#]+' <file>` for each Markdown file in the folder, then `ls` each target from that file's folder, skipping web links.
- No sentence restates what an agent already does by default. Delete the whole sentence.
- Each rule lives in one place; other places point to it.
- A rule that must block something belongs in a check or a hook, where prose can't be skipped. Keep a line only when its absence caused a failure (SKILL.md's testing list says the same of a longer skill).

## Neutral

- A shipped skill works in a brand-new, empty repo too: where it depends on checks, a config field, a file or code that may not exist yet, it says what to do then (usually set it up as part of the first change, or skip the step).
- In a skill that ships to other projects (a plugin's), no language, framework, tool or repo is named as a fact. Project facts come from the config; stack-specific guidance goes in a reference the config's languages name. A skill in a project's own skills folder may name that project's paths and commands.

## Scripts

- Each script is called through its interpreter (`bash <path>`), never by bare path: packaging can strip the executable bit.
- Each script has a test file where the project keeps its tests.

## Credit

- A skill that adapts another project's material credits it where the repo keeps credits: its credits file, or a Credits section at the end of SKILL.md when there is none.

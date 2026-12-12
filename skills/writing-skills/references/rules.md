# Rules

Read this at step 1 to place the change, at step 4 as you write, and at step 5 to check the skill against every rule here.

Each line says what must be true of a new or changed skill. A rule tagged `[check]` is one a hygiene check can enforce. The hygiene check is the command in the config's Checks section, Static row. When that check doesn't cover a `[check]` rule, or the project has none, run the by-hand command beside the rule. Read every untagged rule against the skill yourself.

## Placement

- A new skill has a trigger no existing skill's description covers. Existing skills include those installed from other plugins, not only the repo's own. Read every description before you add one.
- When an installed skill outside the repo already covers the target, write no skill: stop with a `No skill change:` line naming that skill. When the project needs that skill's rule held more firmly, the fix is the config value that installed skill reads (for example, a row in the config's Checks), never the procedure itself.
- When an installed skill outside the repo covers only part of the target, write only the part it doesn't cover, and add the line `Overlap: <skill> covers <part>` to the notes file.
- More detail on a job one of the repo's own skills already does goes in that skill or its `references/`, not in a new skill.
- A fact about one project (a command, a path, a value) goes in that project's config, and the skill reads it from there.
- A procedure a session must follow is a skill, even when its paths and tools are one project's; the Neutral group says when the skill may name them.
- `[check]` Each skill is one folder holding a `SKILL.md`, and its frontmatter `name` matches the folder: `grep -m1 '^name:' <folder>/SKILL.md`.
- A route row, when the project keeps a route table, uses phrases wherever a single word is also a code or tool term (prototype, mock, layout), so prompts about code don't route to the skill.

## Description

- `[check]` The frontmatter has a `description`, under 1,024 characters: `sed -n 's/^description: *//p' <SKILL.md> | head -1 | tr -d '"\n' | wc -c`.
- `[check]` A model-invoked skill's description starts with `Use when`, `Use before` or `Use after`: `grep -m1 '^description:' <SKILL.md>`.
- It lists the situations and the words a person would say, one trigger per distinct case. Synonyms for one case are one trigger.
- It says when to use the skill and never summarizes the steps: an agent that reads a summary of the steps follows the summary instead of the skill.
- `[check]` A hand-started skill (`disable-model-invocation: true`) has a one-line, human-facing description of at most 200 characters, measured with the same `wc -c` command.

## Body

- Each step is a numbered heading, `## <n>. <name>`.
- `[check]` Each step ends on a `Done when`: compare `grep -n '^## [0-9]' <SKILL.md>` with `grep -n 'Done when' <SKILL.md>`; each step's line range holds one, ignoring lines inside fenced blocks.
- A `Done when` is met by something the session leaves behind: a file, a commit, a command's output or a tool call.
- "Print X" just before a tool call in the same step is a target, not a `Done when`: headless runs go straight to the tool call.
- A `Done when` or loop that depends on an optional config line says what done means when that line is `none`.
- Each piece of guidance is in the form its failure calls for: a prohibition for a rule the agent knows and skips, including a pressure run that still skips a recipe's step; a recipe for a step nobody stated (the steps in order, each with its done-when) or for the wrong shape (the parts in order); a template slot for a missing part; a conditional for behavior that depends on a condition.
- A prohibition answering a shape failure is replaced by a recipe that states the parts in order.
- No nuance clauses ("don't X unless it matters"). A real exception is its own conditional, keyed to something the session can observe.
- Guidance is a default, not a restriction: it says why, so an agent can tell when a better way fits the case in front of it. A hard limit is only for safety, data loss, weakening a test or check, the owner's decisions, or a format a script or another skill reads. Hard limits sit in one section, each paired with what to do instead.
- `[check]` A skill calls another by name: "Call the Skill tool with `<name>`", and the named skill exists: `` grep -rno 'Skill tool with `[a-z0-9-]*`' <folder> ``, then `ls` each named skill's `SKILL.md`.
- Report labels and fixed strings are written out in full, and the step says to copy them exactly.
- A rule stated in both SKILL.md and a reference says the same thing in both.
- A step that commits named paths stages each file it created with `git add -- <path>` before `git commit -- <paths>`: committing an untracked path by name fails.
- `[check]` No command puts a placeholder inside a double-quoted `-m` or `--message`; the message goes in a file outside the repo, passed with `-F`: `grep -rnE '(-m|--message)[ =]"[^"]*<[^>"]+>' <folder>`.
- It reads in plain, short sentences, in the voice of the project's existing skills.

## Size

- `[check]` SKILL.md is under 20,000 bytes: `wc -c <SKILL.md>`. Aim for about 12,000.
- Detail only some runs need sits in `references/`, behind a pointer that says when to read it.
- `[check]` Every relative link points to a file that exists: `grep -oE '\]\([^)#]+' <file>` for each Markdown file in the folder, then `ls` each target from that file's folder, skipping web links.
- No sentence restates what an agent already does by default. Delete the whole sentence.
- Each rule lives in one place; other places point to it.

## Neutral

- In a skill that ships to other projects (a plugin's), no language, framework, tool or repo is named as a fact. Project facts come from the config; stack-specific guidance goes in a reference the config's languages name. A skill in a project's own skills folder may name that project's paths and commands.

## Scripts

- Each script is called through its interpreter (`bash <path>`), never by bare path: packaging can strip the executable bit.
- Each script has a test file where the project keeps its tests.

## Credit

- A skill that adapts another project's material credits it where the repo keeps credits: its credits file, or a Credits section at the end of SKILL.md when there is none.

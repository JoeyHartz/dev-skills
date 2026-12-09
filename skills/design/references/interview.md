# The Set up interview

Read this at Set up. Facts are found, decisions are asked: look up what the repo can tell you, and ask the owner only about users, motives, goals, priorities and which rules hold.

## Facts to find first

Find these before round 1, and write each down with where it came from (a file and line, or a command and its output):

- **An existing design file:** at the config's `Design file` path, at `docs/design.md`, or a file found by its name (design, UI or style guide for screens, not for code). SKILL.md step 2's "Which file" says which file that is, when one found by name is adopted, and when to ask before rewriting it. Read it: what it says counts as answered, so ask only about what it lacks or what the owner wants changed.
- **The voice file's audience names:** in the file the config's `Voice and tone` names, or `docs/voice.md`. Copy each name word for word; the Users table uses them.
- **The design system:** where tokens live and how they are named (a prefix such as `--color-`, a theme object's keys, a token file's groups), where components live, and where patterns live. Note the path and the naming, never a value. From these, the maturity: `no system yet` (no tokens, even with components; the Components bullet still names their path), `tokens only`, or `tokens and components`.
- **The platforms:** web, a native app, a desktop app, email, from the README, the build files and the folders.
- **The viewports:** the breakpoints in the code (media queries, a breakpoint map, a layout config), each in the project's own units.
- **The themes:** each theme and how it is switched (a media query, a class, a setting).
- **An existing accessibility check and a stated target:** an axe spec, an accessibility lint rule, a script, a CI step; a target named in the README, the config or a policy.

Report a fact as found. A gap you notice while looking is not a fact for the file: it goes under `For the owner:` as SKILL.md's hard limits say, stating the code fact and marking any measure no tool or run took `Unproven`.

## The question format

Ask in rounds, in the order below, each question in shape's format, copied:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

One decision per question. Word each so "yes" accepts your recommended answer. Base each recommendation on the facts you found. Skip a question the prompt, a caller or an existing design file already answers.

After each round, wait for the answers. When no one is there to answer, never wait: SKILL.md's step 2 says what to write and report.

## Round 1: users

- Confirm the audiences: the voice file's names, main audience first. With no voice file, ask who the audiences are.
- For each audience, one question each:
  - Its jobs: functional (what they need done), emotional (how they want to feel), social (how they want to be seen, or what they share).
  - Its motives: why they come.
  - Its context: the device, the setting, how often.
  - Its abilities and assistive tech: for example larger text, a screen reader, keyboard only, voice control.

## Round 2: platforms, viewports and themes

- Confirm the platforms you found.
- Confirm the viewports you found, and which must be supported.
- Confirm the themes you found, and which must be supported.

## Round 3: the design system, principles and decisions

- The rules for using the design system: for example where every colour and spacing must come from, and where new components go. Recommend the rule the code already follows.
- The principles: each in the owner's words, with a one-line why.
- The standing design decisions: each with its why and when it was decided (a date, or `before this file`).

## Round 4: accessibility and open questions

- The accessibility target. Recommend the target the repo or an existing design file states; with none stated, WCAG 2.2 AA.
- The open questions: what agents should ask the owner instead of guessing.

## Where each answer goes

| Answer | Design file section |
| --- | --- |
| What the file covers and doesn't | the paragraph under `# Design` |
| Each audience's jobs, motives, context, abilities and assistive tech | `## Users` (`\| Audience \| Jobs \| Motives \| Context \| Abilities and assistive tech \|`), one row per audience |
| The platforms, and the viewports with their widths and why | `## Platforms and viewports` (bullets, then `\| Viewport \| Width \| Why \|`) |
| The themes and how each is switched | `## Themes` |
| The maturity, the tokens' path and naming, the components' and patterns' paths, the rules for using them | `## Design system` |
| The accessibility target and check | the config, through `For the owner:`; the file holds only the fixed line in `## Accessibility` |
| An existing design file's other accessibility rules | `## Principles` or `## Standing design decisions`, in the file's own words |
| The principles, each with its why | `## Principles` |
| The standing decisions | `## Standing design decisions` (`\| Decision \| Why \| Decided \|`) |
| The open questions | `## Open questions` |

Fill the file only from the owner's answers and the facts you found. A slot no answer fills (a principle, a rule, a decision of your own) stays out of the file; put its question, with your recommended answer, under `For the owner:`.

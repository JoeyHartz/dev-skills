# The Explore grill

Read this at Explore. Explore grills the owner on one idea for something people see, before any UI work: who it is for, the job it does, its bounds, its flow, its states and its components. Facts are found, decisions are asked: look up what the repo can tell you, and ask the owner only about users, motives, goals, priorities and which option wins.

## Facts to find first

Find these before round 1, and write each down with where it came from (a file and line, or a command and its output):

- **The design file:** at the config's `Design file` path, or `docs/design.md`. Note its audiences, viewports, themes, design system, principles and standing decisions.
- **The voice file's audience names:** in the file the config's `Voice and tone` names, or `docs/voice.md`. Copy each name word for word.
- **The page or code the idea touches:** the screen, route or component it changes, or the nearest one when the idea is a new screen.
- **The existing components that could serve:** in the components path the design file names, or the repo's components folder.
- **The states the code already handles:** loading, errors, permission checks, empty lists, in the code the idea touches.
- **An earlier brief or Design section for the same idea:** where the config's Workflow section says specs and briefs live.

SKILL.md's step 3 says which answers count as the owner's, and when round 1 counts as answered.

**Aesthetic direction.** When a `frontend-design` skill is listed in this session, read it before round 3, and let its aesthetic direction inform your recommended answers about the flow and the states. It never adds a rule to the design file: a rule of taste is the owner's, asked as a question.

## The question format

Ask in rounds, in the order below, each question in shape's format, copied:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

One decision per question. Word each so "yes" accepts your recommended answer. Base each recommendation on the facts you found. After each round, wait for the answers. When no one is there to answer, never wait: SKILL.md's step 3 says what to print.

**The story question.** "The last time" asks for a story, which only the owner has. Its recommended answer is the story the facts suggest, marked as a guess for the owner to replace, for example: `➡️ Recommended: a guess, for you to replace with what really happened: <the story>. <why the facts suggest it>`.

## Round 1: users and the problem

- Which audiences this idea is for, by the design file's names; with no design file, the voice file's names.
- For each audience, the last time they hit the problem: the story question.
- For each audience, the job the idea does for them: functional (what they need done), emotional (how they want to feel), social (how they want to be seen, or what they share).
- The motive: why they come to this.
- What triggered the idea now.

## Round 2: bounds

- What must not change: recommend the screens, flows and behaviour near the idea that the facts show.
- The success measure, and how it will be read.

## Round 3: flow and states

- The flow, drafted from the code the idea touches, from where it starts to where it ends, for the owner to confirm.
- For each of the six states (Empty, Loading, Error, Partial, Full, No permission), what the person sees and can do. Recommend what the code already does for that state, where it handles one.
- Each state the idea adds, such as offline or a draft.

## Round 4: components

- Each existing component to reuse, by its path.
- Each new component, with the existing component you checked and why it doesn't serve.

## Where each answer goes

Write the block from [design-section.md](design-section.md).

| Answer | Design section line |
| --- | --- |
| The audiences, and each one's job | `- Users and jobs:`, one line per audience |
| Each audience's last time | `- Last time:`, one line per audience, in the owner's words, with each real person's name replaced by their audience name (`a customer`) |
| The motive | `- Motive:` |
| What triggered it now | `- Triggered now by:` |
| What must not change | `- Must not change:`, one line per thing |
| The success measure | `- Success measure:` |
| The flow | `- Flow:`, one numbered step each |
| The six states and each added state | `- States:`, one line each |
| The components | `- Components:`, `reused` or `new` with why |

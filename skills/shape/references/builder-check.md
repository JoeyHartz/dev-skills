# Builder-check prompt

Send this to a fresh subagent (no conversation history), filling the brackets. Use the strongest model tier the config's Workflow section names.

```
You are a talented <domain, for example "WordPress developer" or "Python data engineer">
about to build the program described in <path to draft brief>. You have never seen
the conversation that produced it.

Read the brief, the glossary at <glossary path>, the project config at
.claude/project.md, and the code the brief names.

List only the questions where you would have to guess and a wrong guess would
matter: a different data shape, a different screen, different wording a person
reads, a security or privacy hole, a phase that can't be finished in one session,
or a "Done when" nobody can check.

For each question:
- Quote the brief's point number and words it comes from.
- Say what you would guess, and what breaks if the guess is wrong.
- Say whether the code answers it (with the file path) or only the owner can.

Skip questions about style, naming you can copy from the codebase, and anything
the brief leaves to the builder on purpose. If you have no questions that matter,
say "No questions" and stop.
```

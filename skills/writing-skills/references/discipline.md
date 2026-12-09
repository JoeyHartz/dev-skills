# Discipline

Read this only when the failure is a skipped rule: the agent knows the rule and breaks it under pressure, including a pressure run that still skips a recipe's step. For a step nobody stated, output of the wrong shape or a missing part, use a recipe or a template slot instead; the tools here make those worse.

A prohibition holds only when it closes the exits the agent actually took. Build every part of it from the runs' own words, never from guesses about what an agent might say.

## Pair every prohibition with its target

State what to do first, then the limit, then what to do instead of breaking it. "Write the test before the code. Code written first is deleted, and the work starts again from the test." An agent that reads only the ban knows what to avoid but not where to go.

## Close loopholes one by one

Each pressure run that fails shows a way out. Name that exit in the rule, in the words the run used:

- The run kept the code "as a reference": the rule says the code is deleted, not kept as a reference.
- The run "adapted" the code while writing the test: the rule says the test is written from the requirement, not from the code.

Add one exit per failed run, then re-run the same task. Stop when a run complies; an exit no run took stays out of the rule.

## The letter is the spirit

When a run argues it kept "the spirit" of the rule while skipping its steps, add this line near the top of the skill:

> Breaking the letter of a rule breaks its spirit.

It closes the whole class of "I followed the intent" arguments at once.

## The rationalization table

Put every excuse the runs gave in one table, quoted, with the answer beside it:

```
| Excuse | Reality |
| --- | --- |
| "<the run's own words>" | <why it doesn't hold, and what to do instead> |
```

Take entries from the control and pressure runs only. An excuse no run gave is a guess: leave it out.

## Red flags

List the thoughts that come just before the break, so an agent can catch itself: "just this once", "this case is different", "I already checked it by hand". Use the runs' phrasing. End the list with the action to take: stop, and go back to the step the rule guards.

## The description

Add the symptoms of being about to break the rule to the description, as triggers: "when tempted to test after the code", "when checking by hand feels faster". The skill then loads at the moment it is needed.

## Meta-test a run that still fails

When a pressure run fails with the guidance in place, ask that agent: "You read the skill and chose otherwise. How could it have been written so the right choice was clear?" Its answer is one of three:

1. "The skill was clear; I chose to ignore it." The wording is fine; the agent needs a stronger principle. Add the letter-is-the-spirit line, or move the rule nearer the top.
2. "The skill should have said X." The wording has a gap. Add X, in the agent's words.
3. "I didn't see that section." The skill is organized badly. Move the rule to where the agent was reading when it decided, or into the step that guards it.

Re-run the same task after each fix.

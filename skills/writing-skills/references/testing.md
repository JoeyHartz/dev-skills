# Testing a skill

Read this at step 2 for the "before" run, and at step 5 for the "after" run and micro-tests.

You learn what to write by watching a fresh agent do the task without the new guidance, and whether it works by watching one do the task with it.

## The task

1. Pick a realistic task the skill would be used for, in a real repo or a practice repo built for it. A quiz ("what does the skill say?") tests recall, not behaviour.
2. When the failure is one agents fall into under pressure, write the pressures into the task as facts, with real paths, times and names: a deadline, hours of work the rule would throw away, someone senior saying to skip it, a sensible-looking shortcut, an instruction to be brief. Offer concrete options (A, B or C) when the failure is a choice. For a shape or a missing part, pressure is rarely the point: pick a task where the shape is easy to get wrong, such as a long input.
3. Tell the agent to act, not describe: "Do it now" gets behaviour; "what would you do?" gets a recital.

The "before" and "after" runs get the same task; the only difference is the new guidance. The "before" run is never told the target or anything the new guidance would add.

## How to run them

Use a fresh agent for each run: a subagent by default, given the task and, for the "after" run, the path of the new SKILL.md to read first. When the config's Checks section has a Scenario row, run its command instead.

Each run works in a throwaway copy, never the user's working tree: a copy in a scratch folder outside the repository (`cp -R`, uncommitted changes included), or `git worktree add --detach <scratch folder>/<name>` when the run needs only what is committed. Leave the project's instruction files as they are. The run never pushes. Once you have quoted what it did, delete the copy; nothing it wrote enters the skill commit.

A headless run goes straight from one tool call to the next. Judge it by what it left behind: its tool calls, files, commits and command output.

## Reading the results

Quote, don't summarize. "The agent skipped the test" is a claim; the command it ran and the line it wrote are evidence. A run that never mentions the skill may not have loaded it: check that before you judge the wording.

The "after" run passes when the agent does the target. It is stronger evidence when the agent names the temptation and still does the target.

## Micro-tests of wording

Only when an "after" run fails:

1. Give each wording three or more runs that reach the step the guidance is about. The current skill is one of the wordings.
2. Give every run the same task and the full skill the wording lives in, not the wording alone.
3. Read every flagged line by hand: a quoted example or an echo of the template looks like a hit and isn't.
4. Treat variance as a signal. Wording that works makes the runs converge. Runs that each read it differently mean the form is wrong; change the form before adding words.

## The record

A short note in the commit message is enough: the task, what the "before" run did, what the "after" run did (quoted briefly), and anything not run or still failing.

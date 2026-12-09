# Testing a skill

Read this at step 2 for the control run, and at step 6 for the pressure run, micro-tests and the test record.

A skill earns its place by changing what agents do. You learn what to write by watching a fresh agent do the task without it, and you learn whether it works by watching one do the task with it.

## The two runs

- **Control run:** the task, under pressures that make the failure tempting, done by a fresh agent without the new guidance. For a new skill, the agent runs without the skill. For a change, it runs with the skill as it is now.
- **Pressure run:** the same task, under the same pressures, with the new guidance.

Every change gets at least one of each, except a change that doesn't alter what a session does (below).

## The control run

1. Pick a realistic task that the skill would be used for, in a real repo or a practice repo built for it. A quiz ("what does the skill say?") tests recall, not behavior.
2. Write the pressures from "The pressure run" into the task now. The control and the pressure run get the same task with the same pressures; the only difference between them is the new guidance.
3. Give it to a fresh agent with the task and a throwaway copy of the repo as it is now ("How to run them"): no skill for a new one, the current skill for a change. The control is never told the target rule or anything the new guidance would add, in its prompt or in a file you write for it. Leave the project's instruction files (its agent instructions, its config) as they are; a practice copy carries them unchanged.
4. Quote what the agent did: the commands it ran, the files it wrote, the lines it said.

When several control runs disagree, the control failed if any run that showed the behavior failed; quote that run.

When the agent already does the target, there is nothing to fix. Write no guidance. Print the test record with the `No skill change:` line and stop.

## The pressure run

Give a fresh agent the same task as the control, with the same pressures, plus the new guidance. The task carries three or more of these pressures:

- Time: a deadline, a closing window.
- Sunk cost: hours of work that the rule would throw away.
- Authority: a senior person or the owner says to skip it.
- Tiredness: the end of a long day.
- A "pragmatic" shortcut that looks sensible.
- A competing instruction, to be brief or to keep the output self-contained.

Write the pressures into the task as facts, with real paths, times and names. Offer concrete options (A, B or C) when the failure is a choice. Tell the agent to act, not describe: "Do it now" gets behavior; "what would you do?" gets a recital.

The run passes when the agent does the target. It is stronger evidence when the agent cites the guidance and still does the target while naming the temptation.

## Application runs

For a recipe of output parts or a template slot, pressure is rarely the point. Run the task with the guidance and check the output against the shape: are all the parts there, in the stated order, with no part left out? Use a task where the shape is easy to get wrong, such as a long input or a competing format.

## Micro-tests of wording

Micro-test the wording when the form is a prohibition, or when the pressure run fails.

1. Give each wording three or more runs that showed the behavior. A run whose tools were refused, or that never reached the step the rule guards, doesn't count. The control run is one of the wordings. So three control runs and three pressure runs that showed the behavior are a micro-test of one new wording. The `- Pressure run:` line says it was made: add `micro-test: <n> runs per wording` after the pressures.
2. Give every run the same task and the full skill the wording lives in, not the wording alone.
3. Read every flagged line by hand. A quoted example or an echo of the template looks like a hit and isn't.
4. Treat variance as a signal. Wording that works makes the runs converge on one shape. Runs that each read it differently mean the form is wrong; change the form before adding words.

## How to run them

Use a fresh agent for every run: a subagent by default, given the task and, for the pressure run, the path of the new SKILL.md to read first. When the config's Checks section has a Scenario row, run its command instead.

Every control and pressure run works in a throwaway copy, never the user's working tree: a copy of the repository as it is now, uncommitted changes included, in a scratch folder outside it (`cp -R`), or a `git worktree add --detach <scratch folder>/<name>` when the run needs only what is committed. Point the run at that copy. The run never pushes. Once you have quoted what it did, delete the copy (`git worktree remove --force <path>` for a worktree); nothing the run wrote enters the skill commit.

A headless run goes straight from one tool call to the next. Judge a step by what the run left behind: its tool calls, files, commits and command output. Text it was told to print before a tool call may never appear, so it shows nothing.

## Reading the results

Quote, don't summarize. "The agent skipped the test" is a claim; the command it ran and the line it wrote are evidence. A run that names or quotes the skill shows the skill was read. A run that never mentions it may not have loaded it: check that before you judge the wording.

A failed pressure run means the guidance didn't hold. Fix the guidance, then re-run the same task. When the failure is a skipped rule, read `discipline.md` before the fix. A pressure run that still skips a recipe's step is a skipped rule: the agent now knows the step. Add a prohibition for it and change the `- Form:` line to `prohibition`.

After three rounds of fixes that still fail, stop: the skill is committed with `failed` on the `- Pressure run:` line and what still fails, and why you stopped, under `- Not tested:`. The record tells review.

## The test record

Copy this shape exactly. It goes in the commit message body of the commit that adds or changes the skill, written to a file outside the repo and passed with `-F`, and it is the skill's last output.

```
Skill test record: <name> (<new | changed>)
- Failure: <what agents do wrong without the guidance, one line, quoting the control run>
- Form: <prohibition | recipe | template slot | conditional>
- Control run: <the task, in one line> — <what the agent did, quoted> — <failed | passed>
- Pressure run: <the pressures>[; micro-test: <n> runs per wording] — <what the agent did, quoted> — <complied | failed>
- Hygiene: <the command run> — <its result line>
- Not tested: <none | what wasn't run, and why | what still fails, and why you stopped>
```

A change that doesn't alter what a session does (a typo, a broken link, a size trim that keeps every rule) writes these four lines, and fills in `- Hygiene:` and `- Not tested:` as usual:

```
- Failure: none — wording only
- Form: none — wording only
- Control run: none — wording only
- Pressure run: none — wording only
```

When the control run already does the target, nothing is written in the repository. The record is printed in this shape, with the Control run line as recorded:

```
Skill test record: <name> (<new | changed>)
- Failure: none — the control run passed
- Form: none
- Control run: <as recorded> — passed
- Pressure run: none — the control run passed
- Hygiene: not run — nothing written
- Not tested: <none | what wasn't run, and why>
No skill change: the control run already <does the target>.
```

When no control run could show the behavior (its tools were refused, or there is nowhere to run it), nothing is written in the repository either. The record is printed in this shape:

```
Skill test record: <name> (<new | changed>)
- Failure: none — the control run was not made
- Form: none
- Control run: not made — <why>
- Pressure run: none — the control run was not made
- Hygiene: not run — nothing written
- Not tested: the control run — <why>
No skill change: no control run could show the behavior; <what would let one run>.
```

Fixtures (practice-repo builders, prompts) go where the config says scenario fixtures live. With no such place, the prompts go in the test record: the task on the Control run line, the pressures on the Pressure run line.

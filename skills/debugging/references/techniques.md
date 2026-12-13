# Techniques for when a probe doesn't narrow it

Read this when step 1 of the debugging skill finds uncommitted work, when step 4 ranks hypotheses, after several failed fixes, or when a probe in step 5 didn't narrow the cause: the prediction neither came true nor failed clearly, or the bug sits somewhere the hypotheses can't reach. Each technique still runs the reproducing command from step 2; none of them replaces it.

## Rule out uncommitted work first

Uncommitted changes that can reach the failing code are the newest and least tested change, so suspect them before committed code.

1. When `git status` lists such changes, add a worktree of the last commit in a scratch folder outside the repository: `git worktree add --detach <scratch folder> HEAD`. Set it up as the main tree is (dependencies, build). With no commit yet there is nothing to compare against: skip this.
2. Run the reproducing command there. A worktree leaves the uncommitted work untouched; stashing it or checking files out puts it at risk.
3. Passes there and fails in the main tree: the uncommitted change is the cause. Fix it in the main tree, name it to the owner, and leave it out of your commit, since it is their work (house rules, Data). Fails in both: it's ruled out.
4. Remove the worktree: `git worktree remove --force <scratch folder>`. `--force` is fine here because the run may leave files in this scratch copy, and nothing in it is anyone's work.

## Read the pattern after several failed guesses

When two or three hypotheses have died, or three fixes have failed, the misses usually share a pattern, and the pattern says what is wrong with the picture:

| The misses | Suspect | Next |
| --- | --- | --- |
| Hypotheses point at different parts of the system | A design problem, not a local bug | Stop and take the findings to the owner, as SKILL.md's Defaults say |
| The evidence contradicts itself | The model of the code is wrong, or the instrument is | Re-read the path from its entry point, assuming nothing, and recheck the instrument (step 2) |
| It works locally and fails in CI or production | An environment difference | Compare config, dependency versions, data and timing |
| A fix works, but its prediction didn't come true | The fix hides the symptom; the cause is still there | Undo it and keep looking |

On a hunt this long, write a short running summary after each probe: what is known, what is ruled out, and the next probe with its prediction. The owner, or anyone else, can then pick it up from there, and a hypothesis that already died doesn't get tested twice.

## Match the symptom against known bug classes

Many symptoms fit a class that says where to look first. A match is a cheap first hypothesis in step 4, with its own prediction like any other.

- **Time and time zones:** off by hours near midnight or a clock change; seconds mixed with milliseconds; local time where UTC was meant.
- **Encoding and locale:** garbled characters; byte length taken for character length; a byte-order mark that breaks a parser; a thousands or decimal separator read the wrong way.
- **Numbers and boundaries:** floats that should be equal and aren't; overflow; the empty list, the first or last item, inclusive against exclusive ranges.
- **Caching:** right after a change, wrong later, fixed by a restart or a flush.
- **Permissions:** works for one user or role and not another, or only without the auth layer.
- **Environment drift:** works on one machine only: a lockfile out of step with the manifest, another runtime version, a case-sensitive file system, other path separators.
- **Ordering and shared state:** passes alone or in order, fails in parallel or shuffled; the state changed between a check and the action that relied on it; a later setter replaced the whole state.
- **Test pollution:** passes alone, fails in the full run. See "Find which test leaves state behind" below.
- **Fixed waits:** a sleep before an assert, passing locally and failing under load. Wait for the condition instead, with a timeout.

## Trace a value back up the call chain

A bug often surfaces deep in the code: a file written in the wrong folder, a record saved with an empty field. The line where it fails is rarely the line that's wrong.

1. Name the bad value at the point of failure.
2. Find the code that used it there, and the caller that passed it in.
3. Ask what value that caller had, and where it came from. Keep going up.
4. Stop at the first place the value goes wrong: an empty default, a field read before it was set, a wrong argument order. Fix it there.

When you can't follow the chain by reading, log the value and the call stack just before the failing operation (tagged `[debug-<4 letters or digits>]`), run the command once, and read which caller passed it.

Done when you can name the line where the value first goes wrong.

## Log at each boundary of a multi-part system

When the symptom crosses parts (a workflow calls a build script that calls a signing tool; a request goes through a service to a database), find which part breaks before guessing inside one.

1. At each boundary, log what goes in and what comes out: the values, the settings and environment each part sees, the state it reads.
2. Run the command once.
3. Read the logs in order. The first boundary where good input becomes bad output is the broken part.

Then investigate only that part.

Done when you can name the one part whose output is wrong while its input is right.

## Find which test leaves state behind

When a test passes alone but fails in the full run, or the run leaves a file, a record or a setting behind, another test is the cause.

1. Name the leftover state you can check for: a file that exists, a row in a table, a setting that changed.
2. Start from a clean state. Run the tests one at a time, in the order the failing run used.
3. After each, check for the leftover state. The first test after which it appears is the polluter.

When there are many tests, halve the list instead: run the first half, check, and keep the half that leaves the state behind.

Done when you can name the test that leaves the state behind and the state it leaves.

## Bisect between a good and a bad commit

When the bug appeared between a commit where it was absent and one where it is present, let version control find the commit.

1. Write a script that runs the reproducing command and exits 0 when the bug is absent and 1 when it is present. When a commit can't be built or tested at all, exit 125 so bisect skips it.
2. Check the script by hand: it exits 0 on the good commit and 1 on the bad one.
3. Run `git bisect start <bad> <good>`, then `git bisect run <script>`.
4. Read the commit it names, then `git bisect reset`.

The same works between two versions of a dependency, two data sets, or two settings: anything you can step between.

Done when bisect names one commit and its diff contains a change that can explain the symptom.

## Performance

For "it got slow", logs usually mislead. Measure instead.

1. Pick a measurement that shows the symptom: the time of one operation, a profile, the count of queries, the plan for one query. Run it several times and record the spread, so a later change can be told apart from noise. Compare warm runs with warm runs and cold with cold. When this session can't measure (no access to the slow system, no data like production's), say what to measure and how, and give no number you didn't read: a guessed number gets acted on like a measured one.
2. Bisect with that measurement, as above, using a threshold between the good and bad numbers as the exit code.
3. Check the fix against the same measurement, run the same way, and report the numbers before and after. Change one thing between measurements, so each gain has one known cause and a change that did nothing can be dropped.

Done when the slow commit or code path is named, and the fix's before-and-after numbers come from the same measurement.

## Validate at each layer, after the fix

Once the root cause is fixed, a bad value that caused real damage (data written in the wrong place, a destructive command run in the wrong folder) can be made harder to repeat. Where the codebase already validates input, add the same kind of check at each layer the value passed through: where it enters, where the operation uses it, and a guard that refuses the dangerous operation in the wrong context.

Add these only where the codebase already validates, and only after the root cause is fixed at its source: a check is not a substitute for the fix. Each check gets its own test that tries to pass the bad value past the layer before it.

Done when each new check matches a pattern the codebase already uses, and each has a test that fails without it.

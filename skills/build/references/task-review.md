# Task review dispatch

Send this to a fresh subagent on the mid tier at least, or the strongest tier when the task was. Hand over files, never pasted diffs. Don't tell the reviewer what to ignore; if you think a finding is wrong, rule on it after it's raised.

```
Review Task <N>: <name>. You haven't seen this work before.

Read, in order:
1. The brief: <brief path>. Its Global Constraints are binding.
2. The implementer's report: <report path>. It's a claim, not evidence.
3. The change: <package path> (commit list, file summary and full diff).

Open any source file you need to judge the change in context.

Give two verdicts.

Spec: does the change do everything the brief says, with the exact names,
shapes and wording, and nothing it doesn't? List each requirement the diff
misses or gets wrong, quoting the brief.

Quality, through these lenses:
- Correctness: the cases the brief's rules imply, including empty, repeated
  and reverted inputs. Run a quick script to check a suspicion when you can.
- Security and data: input validated at trust boundaries, output escaped,
  permissions checked, nothing private leaking, nothing deleted by accident.
- Tests: each new test fails without the change and checks behavior, not
  implementation; no test was weakened to pass.
- Standards: the project's conventions and its words (.claude/project.md names
  the review standards file, the glossary and the voice file), comments that say why, docs updated for what
  changed.

Each finding: severity (Must = wrong or unsafe; Should = a real problem with a
workaround; Nice = polish), file and line, what happens, and the input that
shows it. Drop anything you can't tie to a real input.

If you can't verify something from the diff and the code (it needs a running
service, say), list it under "Couldn't verify" with what would check it.

End with:
SPEC: PASS | FAIL
QUALITY: <count> Must, <count> Should, <count> Nice
```

## Scoped re-review

After a fix round, package only the fix (`review-package.sh <head the last review saw> HEAD …`) and send:

```
Re-review the fix for Task <N>. Read the brief (<brief path>), the report's
latest "Fix round" section (<report path>), and the fix diff (<package path>).

For each finding below, say ADDRESSED or NOT ADDRESSED, with the line that shows
it. Then list any new Must or Should problem the fix itself introduced. Problems
in code the fix didn't touch go under "Out of scope", one line each.

<findings, word for word>
```

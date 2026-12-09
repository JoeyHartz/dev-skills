# Review standards

Reviewers hold every change to these rules. Each one says what must be true, then the trigger that shows a change is in its scope. A rule a check could enforce belongs in a check instead.

- A script reads its options wherever they appear, before, between or after its positional arguments; after `--`, every word is positional; and its test file runs at least one option placed after a positional argument. Trigger: a new or changed option loop (`while [ $# -gt 0 ]`, `case $1 in`) in a script or hook.
- A rule a skill states in both its SKILL.md and one of its references says the same thing in both places. Trigger: a diff that changes a rule sentence in a skill's SKILL.md or its `references/`, without changing the matching sentence in the other file.
- A skill step that commits named paths stages each file it created with `git add -- <path>` before `git commit -- <paths>`, because `git commit -- <path>` fails on an untracked file. Trigger: a new or changed step that commits by path, or a step that can create a file it later commits.
- Every loop, "Done when" and caller's stop condition can be met when an optional config line it depends on is `none`: it says what done means when that step is skipped. Trigger: a new or changed "Done when", repeat-until loop or caller bound that names a config line a project may leave out.
- A git command that compares with the default branch (`diff`, `log`, `rev-list`, `merge-base` against `<default>`) works in a fresh clone that has no local `<default>` branch: it uses `origin/<default>`, or falls back to it. Trigger: a new or changed command, in a script or a skill step, that names the default branch.

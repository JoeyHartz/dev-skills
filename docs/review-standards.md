# Review standards

Reviewers hold every change to these rules. Each one says what must be true, then the trigger that shows a change is in its scope. A rule a check could enforce belongs in a check instead.

- A script reads its options wherever they appear, before, between or after its positional arguments; after `--`, every word is positional; and its test file runs at least one option placed after a positional argument. Trigger: a new or changed option loop (`while [ $# -gt 0 ]`, `case $1 in`) in a script or hook.
- A rule a skill states in both its SKILL.md and one of its references says the same thing in both places. Trigger: a diff that changes a rule sentence in a skill's SKILL.md or its `references/`, without changing the matching sentence in the other file.

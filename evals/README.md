# Trigger evals

These cases check that a prompt loads the dev-skills skill it should, and that small tasks load none. Each case is a folder: `prompt.md` (the prompt), `graders/` (a `tool_used: Skill` check) and `case.yaml`, whose `scaffold.sh` builds the Corner Shop fixture from `_fixture/` in the run's workspace, so the agent finds real files instead of an empty folder.

- `loads-<skill>`: the prompt must load that skill. One per skill the model can call; `audit`, `retro` and `setup-project` run only by hand. Extra `loads-<skill>-<topic>` cases cover a second way people ask. `not-<skill>` graders check that a nearby skill stays out, so an overlap between two descriptions shows up as a failure.
- `none-*`: a question or a one-line fix loads no dev-skills skill.
- `small-change-*`: a one-session change loads no shape, plan, build, ship or retro.

## Run

```bash
claude plugin eval . --scaffold --ablation none --trust-plugin --no-publish -j 8
```

Each case runs 3 times and passes only if all 3 load the right skill. The full suite is 90 runs and costs about $6.50; `--case loads-voice` runs one case, `--runs 1` a quick pass. `--scaffold` is needed for the fixture. `--ablation none` skips the run without the plugin, which a trigger check doesn't need. Results go to `evals/results/` (ignored by git).

Run it after changing a skill's description, the house rules or the session-start hook, and compare with the baseline below. `bash tests/run.sh` checks only that every skill the model can call has a case; it never calls the model.

## Baselines, newest first

- 0.35.2 (the guard reads `su -c`; design's references gain a `none:` line and point to voice for confirm wording): 30 cases, 90 runs, $6.53; every case passed 3 of 3 but `loads-design-critique`, 2 of 3 (the miss loaded no skill). Re-run alone 6 times it passed 6 of 6; design's description didn't change, so read as variance. Run on a `git archive` copy.
- 0.35.1 (the audit fixes: accessibility's description, the Bash guard, and graders that name every skill and count bare names): 30 cases, 90 runs, $6.47; every case passed 3 of 3. Run on a `git archive` copy.
- 0.33.0 plus the retire-and-release phase (design leaves "how a screen should look" to prototype; the new `loads-debugging-incident` case, a 30th): 30 cases, 90 runs, $6.53; every case passed 3 of 3 but `loads-debugging-incident`, 0 of 3 (each run read files until its turn limit, loading no skill). debugging's description then gained "in production" and "a release broke something users are hitting now"; re-run alone, `loads-debugging-incident`, `loads-debugging`, `loads-testing`, `loads-architecture`, `loads-verify`, `none-typo`, `none-git-question` and `small-change-flag` each passed 3 of 3. After review, `loads-design-states` gained a `not-prototype` grader, `loads-prototype` a `not-design` grader and the incident case a `not-security-audit` grader; with retro's reworded description, those three and `loads-design` passed 3 of 3. Run on a `git archive` copy.
- 0.30.0 plus the prose phase (the new `loads-prose` case, a 29th): 29 cases, 87 runs, every case passed 3 of 3, `loads-prose` included; `loads-voice` and `loads-writing-skills` still load their own skill. Run once on a `git archive` copy of 9550420.
- 0.28.0 plus the security phase (a changed security-audit description and the new `loads-security-audit-launch` case): 28 cases, 84 runs, every case passed 3 of 3, including both security-audit cases. No re-runs were needed. The harness refuses a plugin inside `.git/`, so the run used a `git archive` copy of the branch outside it.
- 0.28.0 (the new architecture skill and its `loads-architecture` case): 27 cases; every case passed 3 of 3 but `loads-debugging`, 2 of 3. Re-run six times, it loaded debugging 5 of 6 on the branch and 6 of 6 on the base; each miss loaded no skill, so architecture took nothing from it. The debugging description didn't change; read as variance, to watch in the next run.

- 0.24.0: the session start stopped pasting the whole house rules. Without them, `loads-debugging` fell from 7 of 9 runs to 0 of 12; the session start now says to load a fitting skill before acting, and it loads 3 of 3 again. All 26 cases then passed 3 of 3. Across the two suite runs after the change, `loads-voice-copy-review` missed once in 6 runs, the same run-to-run variance as before. Every run loaded one skill, the right one; no case loaded a near neighbour.

- 0.23.1: testing and voice load on small tasks (0 and 1 of 3 before).
- 0.23.2: review, shape and design load on plain wording: "is it ready to merge?" (1 of 3 before), "let's think through how this should work" (0 of 3) and "how should the screen behave when…" (0 of 3).

## Adding a case

Copy a case folder, change `name` in `prompt.md` and `case.yaml`, and write the prompt as a person would, about the fixture's files. Add any file the prompt needs to `_fixture/project/`. A case's scaffold must live inside its own folder, so each `scaffold.sh` calls the shared `_fixture/scaffold.sh`.

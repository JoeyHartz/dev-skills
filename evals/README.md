# Trigger evals

These cases check that a prompt loads the dev-skills skill it should, and that small tasks load none. Each case is a folder: `prompt.md` (the prompt), `graders/` (a `tool_used: Skill` check) and `case.yaml`, whose `scaffold.sh` builds the Corner Shop fixture from `_fixture/` in the run's workspace, so the agent finds real files instead of an empty folder.

- `loads-<skill>`: the prompt must load that skill. One per skill the model can call; `audit`, `retro` and `setup-project` run only by hand.
- `none-*`: a question or a one-line fix loads no dev-skills skill.
- `small-change-*`: a one-session change loads no shape, plan, build, ship or retro.

## Run

```bash
claude plugin eval . --scaffold --ablation none --trust-plugin --no-publish -j 8
```

Each case runs 3 times and passes only if all 3 load the right skill. The full suite is 63 runs and costs about $4; `--case loads-voice` runs one case, `--runs 1` a quick pass. `--scaffold` is needed for the fixture. `--ablation none` skips the run without the plugin, which a trigger check doesn't need. Results go to `evals/results/` (ignored by git).

Run it after changing a skill's description, the house rules or the session-start hook, and compare with the baseline below. `bash tests/run.sh` checks only that every skill the model can call has a case; it never calls the model.

## Baseline (0.23.1, 2026-12-12)

All 21 cases pass 3 of 3. On 0.23.0, `loads-testing` (0 of 3) and `loads-voice` (1 of 3) failed: on a small, clear task Claude did the work without the skill. Saying in each description that it applies even to one regression test or a one-line rewording fixed both; rewording the house rules' small-change line did not.

## Adding a case

Copy a case folder, change `name` in `prompt.md` and `case.yaml`, and write the prompt as a person would, about the fixture's files. Add any file the prompt needs to `_fixture/project/`. A case's scaffold must live inside its own folder, so each `scaffold.sh` calls the shared `_fixture/scaffold.sh`.

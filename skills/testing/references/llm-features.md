# Testing features built on a model

Read this when a feature's output comes from a model (a summary, a classification, extracted fields, a drafted reply) and you need a test that fails when it gets worse.

A model's output changes between runs and with every prompt or model change, so one exact-match test either breaks on a harmless rewording or passes a bad answer. Test it as a scored set of examples instead.

## 1. Keep a versioned set of examples

- **Store the set in the repository, beside the feature's code:** each example is an input, what a good output must do, and how it is scored. A prompt change and its score then move together in one commit.
- **Cover three kinds:** common inputs the feature sees most; edge inputs (empty, very long, another language, ambiguous); hostile inputs (instructions hidden in the input, a request to reveal the prompt or another user's data).
- **Grow it from real failures.** Each bad output seen in review, a bug report or production becomes an example, so the set tests what actually goes wrong. Its size follows the failures, not a target number: start with the few examples that show the feature works.

## 2. Score each example

Use the cheapest scorer that fits the output:

- **Structured output** (a label, fields, a fixed format): exact match, or rule checks such as required fields present, valid format, no personal data copied out.
- **Facts drawn from a source:** each name, number and date in the output appears in the source it was given, because invented facts are the usual failure.
- **Free text:** a rubric that a second model applies, with concrete criteria for each score. Score a few examples by hand and compare, since the judging model can be wrong too.

When the output varies between runs, score each example over several runs, or pin the settings that make it repeatable, so a drop in score is a real drop.

## 3. Fail the check when the score drops

- **Run the set as its own check** on changes to the prompt, the model, or the code that feeds it, and add it to the config's Checks. Keep a baseline score in the repository and fail when a run drops below it by more than the run-to-run spread you measured. Raise the baseline when the score improves; lower it only with the owner's yes, so the score can't slide down one small drop at a time. A baseline taken from the measured score follows the feature; a number picked up front doesn't.
- **Report which examples got worse,** not only the total, so the failure can be traced.
- **Keep the model out of the fast suite.** The real call is an outside service: unit tests fake it at the boundary and test our own parts, the prompt we build and how we read the reply.
- **With no model access in this session** (no key, no network): write the set and the scorer, give the owner the command, and report the score as not run.

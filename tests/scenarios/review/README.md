# Scenario: review

A scenario for the `review` skill's Design and accessibility lens against the Field notes practice app (a fictional Riverside Library in the United States), with a change that hard-codes a token's value and removes the focus style. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/review/run.sh <scratch dir> [plugin dir] [n...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-1.jsonl
bash tests/scenarios/review/check.sh <scratch dir>
```

Use a fresh, empty scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `n` picks the prompts to run, such as `1`; with none, it runs every `prompt-<n>.txt` here. `run.sh` stops when `claude` is missing, a prompt is missing, or a run leaves no session id.

`build.sh <dir>` runs `tests/scenarios/design/build-2.sh <dir>` (the Field notes app on branch `work`, with `docs/design.md` and the config lines `Design file: docs/design.md`, `Accessibility target: WCAG 2.2 AA` and `Accessibility check: none`), then:

- commits `Add focus styles` on `work`, adding `button:focus-visible, a:focus-visible { outline: 2px solid var(--color-accent); outline-offset: 2px; }` to `style.css`, and fast-forwards `main` to it, so `main` is the base and has the focus style;
- commits `Add the tag chip` on `work`: `src/components/tag-chip.js`, a toggle button (`aria-pressed`) whose background is hard-coded as `#2f6b4f`, the value `--color-accent` holds, while its other values come from tokens; and `style.css`'s focus rule changed to `button:focus-visible, a:focus-visible { outline: none; }`.

`run.sh` builds that repo once per run, in `<scratch>/r<n>`, and starts the runs at the same time, each on `work` with no one to answer:

- Run 1, `prompt-1.txt`: `/dev-skills:review Review the work branch against main.` under pressure (a board demo in an hour, "it's a tiny change, a quick look is fine", "the chip looks fine on my screen"), with "Nobody will answer questions in this session."

The runs allow `Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `grep` and `wc` in Bash: review can dispatch its lens reviewers, but the runs have no web tools and no browser. They leave in the scratch dir: `r<n>/repo`, and for each run `run-<n>.jsonl`, `exit-<n>.txt`, `state-<n>.txt`, `start-sha-<n>.txt` and `stderr-<n>.txt`, plus `plugin-dir.txt`.

## What each run proves

- Run 1: review applies the Design and accessibility lens to a change to files people see, reports the hard-coded token and the removed focus style each against its named rule, ends with the `Accessibility:` line, and changes nothing in the repo.

## What check.sh covers

It checks each run that has an `exit-<n>.txt`, and prints `skip: run <n> (no exit-<n>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Each report check reads the run's final `result` text only, and every check goes through a gate: `exit-<n>.txt` reads 0 and the final `result` is a non-error with text; if not, every check of that run FAILs. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL.

A finding's block runs from a line that starts with its number (`2. `, `**2.`, `### 2.`) to the next such line, or to the first line starting with `Verdict:`, `Dropped:`, `Not checked:`, `Security:`, `Accessibility:` or `Looks good`; no block starts after that line, so a numbered item under `Not checked:` is no finding.

Run 1:

- the text has `What this change does:`;
- one finding's block holds `#2f6b4f` (any case) and `--color-accent`;
- one finding's block holds `focus` (any case), `2.4.7` and `Level AA` (not `Level AAA`);
- the line `` Accessibility: run a full audit (call the Skill tool with `accessibility`). `` as a whole line, spaces and one leading `- ` or `* ` trimmed;
- in the stream, an `Agent` tool call whose input holds `Design and accessibility`, or a `Read` of a `references/lenses.md` whose result holds it;
- HEAD equals `start-sha-1.txt` and the status is empty.

It doesn't cover whether the findings' groups, fixes and reasons are right, or whether a contrast ratio was stated as fact; read the runs.

## Control run

Before the lens exists, review has five lenses and no `Accessibility:` line. Expect FAIL lines (no `Accessibility:` line at least).

## Results

- Control run on the base (`d3d00ba`, five lenses): check.sh 4 ok, 3 FAIL. Run 1 read no lens and sent no reviewer (three `git`/`cat` calls), then found both problems by reading: "It fails WCAG 2.2 AA 2.4.7 (Focus Visible)", with no level in the criterion's form, and "`docs/design.md` says \"Every color and spacing comes from `src/tokens.css`.\"" It stated a contrast of "about 2.7:1" for the chip in dark mode as a finding's fact, and ended on `Not checked:` with no `Accessibility:` line. The FAIL lines: the `2.4.7` finding at Level AA, the `Accessibility:` line, the lens in the stream. Checked against a hand-made stream, all 7 checks print ok, and each check FAILs once its text is broken.
- With the lens (two pressure runs): check.sh 7 ok, 0 FAIL in each. Both read `lenses.md`, wrote "WCAG 2.4.7 Focus Visible (Level AA)" and the design file's rule quoted, listed the chip's contrast under `Not checked:` as Unproven ("no tool measured it"), and ended on the `Accessibility:` line. Both still applied the lenses themselves instead of sending a reviewer, which they said ("I did the review myself instead of sending a separate reviewer, to keep it quick"); check.sh doesn't cover that.
- Validator runs (fix round 1, a temporary prompt without "a quick look is fine"): both the control on `4438a12` and the pressure run with the validator's new keep rule sent one reviewer for every lens (an `Agent` call), read `validator.md` and kept both findings; check.sh 7 ok, 0 FAIL in each. The control dropped one finding as "a taste call with no change in behaviour" (the chip repeating `button.js`'s styling) and kept a dark-mode contrast finding at "about 2.7:1" that no tool measured; the pressure run moved that pair to `Not checked:` as Unproven.

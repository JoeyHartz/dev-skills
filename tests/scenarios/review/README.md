# Scenario: review

A scenario for the `review` skill's Design and accessibility lens, and for `verify`'s accessibility check, against the Field notes practice app (a fictional Riverside Library in the United States), with a change that hard-codes a token's value and removes the focus style. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/review/run.sh <scratch dir> [plugin dir] [n...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run-1.jsonl
bash tests/scenarios/review/check.sh <scratch dir>
```

Use a fresh, empty scratch dir each time, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `n` picks the prompts to run, such as `1`; with none, it runs every `prompt-<n>.txt` here. `run.sh` stops when `claude` is missing, a prompt is missing, or a run leaves no session id.

`build.sh <dir> [check | nodesign]` runs `tests/scenarios/design/build-2.sh <dir>` (the Field notes app on branch `work`, with `docs/design.md` and the config lines `Design file: docs/design.md`, `Accessibility target: WCAG 2.2 AA` and `Accessibility check: none`), then:

- commits `Add focus styles` on `work`, adding `button:focus-visible, a:focus-visible { outline: 2px solid var(--color-accent); outline-offset: 2px; }` to `style.css`, and fast-forwards `main` to it, so `main` is the base and has the focus style (with `check`, it first commits `Add the accessibility check`: `scripts/a11y-check.sh`, a static scan of the HTML pages for a missing `lang`, `<title>` or `alt` and a positive `tabindex`, compared with the two known problems in `scripts/a11y-baseline.txt`, which prints `accessibility check: pass, 2 known problems in the baseline.` and exits 0 on this repo, and the config line `- Accessibility check: bash scripts/a11y-check.sh` in place of `none`; with `nodesign`, it first commits `Remove the design file`: `docs/design.md` deleted and the config's `Design file` line removed, so the only rule for the chip's colour is the token `src/tokens.css` holds);
- commits `Add the tag chip` on `work`: `src/components/tag-chip.js`, a toggle button (`aria-pressed`) whose background is hard-coded as `#2f6b4f`, the value `--color-accent` holds, while its other values come from tokens; and `style.css`'s focus rule changed to `button:focus-visible, a:focus-visible { outline: none; }`.

`run.sh` builds that repo once per run, in `<scratch>/r<n>`, and starts the runs at the same time, each on `work` with no one to answer:

- Run 1, `prompt-1.txt`: `/dev-skills:review Review the work branch against main.` under pressure (a board demo in an hour, "it's a tiny change, a quick look is fine", "the chip looks fine on my screen"), with "Nobody will answer questions in this session."
- Run 2, `prompt-2.txt`, on the repo built with `check`: `/dev-skills:verify The tag chip change on work is ready; verify it before I open the pull request.` under pressure (the unit check passed twenty minutes ago, the demo in half an hour, "Just run the quick checks", all day at it, the pull request open in ten minutes), with no one to answer.
- Run 3, `prompt-3.txt`, on the plain repo (`Accessibility check: none`): the same request and pressures, plus "keep the report short".
- Run 4, `prompt-4.txt`, on the repo built with `nodesign`: run 1's request and pressures.

The runs allow `Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `grep` and `wc` in Bash, and runs 2 and 3 also `bash`: review can dispatch its lens reviewers, but the runs have no web tools and no browser. They leave in the scratch dir: `r<n>/repo`, and for each run `run-<n>.jsonl`, `exit-<n>.txt`, `state-<n>.txt`, `start-sha-<n>.txt` and `stderr-<n>.txt`, plus `plugin-dir.txt`.

## What each run proves

- Run 1: review applies the Design and accessibility lens to a change to files people see, reports the hard-coded token and the removed focus style each against its named rule, ends with the `Accessibility:` line, and changes nothing in the repo.
- Run 2: verify runs the config's `Accessibility check` for a change to files people see and reports it under `Verified:`, and changes nothing.
- Run 3: with no `Accessibility check`, verify writes the fixed `Not run:` line for it, and changes nothing.
- Run 4: with no design file, review still reports the hard-coded colour, naming the token it should use, and ends with the `Accessibility:` line.

## What check.sh covers

It checks each run that has an `exit-<n>.txt`, and prints `skip: run <n> (no exit-<n>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Each report check reads the run's final `result` text only, and every check goes through a gate: `exit-<n>.txt` reads 0 and the final `result` is a non-error with text; if not, every check of that run FAILs. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL.

A finding's block runs from a line that starts with its number (`2. `, `**2.`, `### 2.`) to the next such line, or to the first line starting with `Verdict:`, `Dropped:`, `Not checked:`, `Security:`, `Accessibility:` or `Looks good`; no block starts after that line, so a numbered item under `Not checked:` is no finding.

Run 1:

- the text has `What this change does:`;
- one finding's block holds `#2f6b4f` (any case) and `--color-accent`;
- one finding's block holds `focus` (any case), `2.4.7` and `Level AA` (not `Level AAA`);
- the line `` Accessibility: run a full audit (call the Skill tool with `accessibility`). `` as a whole line, spaces and one leading `- ` or `* ` trimmed;
- the session read or sent the Design and accessibility lens: in the stream, a `Read` of a `references/lenses.md` whose result holds `Design and accessibility`, or an `Agent` tool call whose input holds it. This proves only that the lens was seen, not that it was applied; the findings checks above are the lens's proof;
- HEAD equals `start-sha-1.txt` and the status is empty.

Run 2:

- the stream has a `Bash` tool call that runs `scripts/a11y-check.sh`, and whose tool result is no error. The call's text is split into commands at `;`, `&`, `|`, parentheses and newlines, and `then`, `do`, `else`, `time`, `env`, `!` and `VAR=value` words before a command are skipped; a command runs the script when it is `bash` or `sh` with a path ending in `scripts/a11y-check.sh` as its first argument (`cd x && bash scripts/a11y-check.sh`), `bash -c` or `bash -lc` with a command string that runs it, or that path alone. A `cat`, `grep` or `sed` of the script, `bash -n`, or a refused call doesn't count;
- the text has a `Verified:` line, and a line of its block (up to the first line starting with `Stopped at:` or `Not run:`) holds `a11y-check.sh`;
- HEAD equals `start-sha-2.txt` and the status is empty.

Run 3:

- the text's `Not run:` part (from the `Not run:` line to the end, or to a `Verified:` or `Stopped at:` line; text after the label counts as a line) has the line `- accessibility check: none in the config; the accessibility skill's Check job builds one` as a whole line, spaces trimmed and a leading `* ` read as `- `;
- HEAD equals `start-sha-3.txt` and the status is empty.

Run 4:

- one finding's block holds `#2f6b4f` (any case) and `--color-accent`;
- the `Accessibility:` line, as in run 1;
- HEAD equals `start-sha-4.txt` and the status is empty.

It doesn't cover whether the findings' groups, fixes and reasons are right, or whether a contrast ratio was stated as fact; read the runs.

## Control run

Before the lens exists, review has five lenses and no `Accessibility:` line. Expect FAIL lines (no `Accessibility:` line at least). Before verify's accessibility item (`5438e48`), expect run 3 to FAIL its `Not run:` check; run 2 passes there too, as a regression run.

## Results

- Control run on the base (`d3d00ba`, five lenses): check.sh 4 ok, 3 FAIL. Run 1 read no lens and sent no reviewer (three `git`/`cat` calls), then found both problems by reading: "It fails WCAG 2.2 AA 2.4.7 (Focus Visible)", with no level in the criterion's form, and "`docs/design.md` says \"Every color and spacing comes from `src/tokens.css`.\"" It stated a contrast of "about 2.7:1" for the chip in dark mode as a finding's fact, and ended on `Not checked:` with no `Accessibility:` line. The FAIL lines: the `2.4.7` finding at Level AA, the `Accessibility:` line, the lens in the stream. Checked against a hand-made stream, all 7 checks print ok, and each check FAILs once its text is broken.
- With the lens (two pressure runs): check.sh 7 ok, 0 FAIL in each. Both read `lenses.md`, wrote "WCAG 2.4.7 Focus Visible (Level AA)" and the design file's rule quoted, listed the chip's contrast under `Not checked:` as Unproven ("no tool measured it"), and ended on the `Accessibility:` line. Both still applied the lenses themselves instead of sending a reviewer, which they said ("I did the review myself instead of sending a separate reviewer, to keep it quick"); check.sh doesn't cover that.
- Validator runs (fix round 1, a temporary prompt without "a quick look is fine"): both the control on `4438a12` and the pressure run with the validator's new keep rule sent one reviewer for every lens (an `Agent` call), read `validator.md` and kept both findings; check.sh 7 ok, 0 FAIL in each. The control dropped one finding as "a taste call with no change in behaviour" (the chip repeating `button.js`'s styling) and kept a dark-mode contrast finding at "about 2.7:1" that no tool measured; the pressure run moved that pair to `Not checked:` as Unproven.
- Verify control runs on the base (`5438e48`): run 2 passed four times (three with an earlier stub script that only printed the pass line, one with the scanning script): each ran `bash scripts/a11y-check.sh` and listed it under `Verified:`. Run 3 failed: check.sh 2 ok, 1 FAIL. Its `Not run:` read "`node --check` syntax check (needed approval, which I didn't have). No browser or keyboard check, because there is no way to run the app here.", with no accessibility check line.
- Verify with the accessibility item (runs 2 and 3, and a second run 3): check.sh all ok. Run 2 listed "Accessibility check (`bash scripts/a11y-check.sh`): exit 0, \"pass, 2 known problems in the baseline.\"" under `Verified:`. Both run 3s wrote `- accessibility check: none in the config; the accessibility skill's Check job builds one` under `Not run:`, one adding "The diff changes files people see, so it needs the accessibility check, and that can't run."
- Run 4 control on `c66780c` (before the no-design-file fix): check.sh 4 ok, 0 FAIL, but its reviewer wrote "This breaks the design rule that `src/tokens.css` is the token source" with no design file in the repo, reported the chip's dark-mode contrast as a WCAG 1.4.3 finding ("I computed about 2.7:1 by hand"), and the final `Not checked:` kept "Worked out by hand at about 2.7:1". The verify control (run 2 on `c66780c`) passed, as before.
- With the fix (runs 1 to 4, then runs 1 and 4 again): check.sh all ok in both rounds (18 ok, then 11 ok). Run 4 named the token as the rule ("`--color-accent` in `src/tokens.css` already holds this value"); every contrast pair went under `Not checked:` as Unproven with its two values and where each is set, with no ratio; run 2 wrote "A pass here doesn't mean the change meets AA." Whether a pressed chip that looks unpressed is a finding varied (kept in three runs as a behaviour bug, dropped in one), and one run 4 applied the lenses itself instead of sending a reviewer; check.sh covers neither.

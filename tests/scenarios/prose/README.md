# Scenario: prose

Three runs for the writing work of phase 9 (a README rewrite asked for in plain words, the description ship writes for a pull request, and the same rewrite asked of a README that already reads plainly) on the shelf practice repo: a Python 3 standard-library CLI for books lent to friends. Each run checks that the text reads plainer without adding a claim, dropping a hedge or changing code, and is run once on the commit before the phase and once after. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/prose/run.sh <scratch dir> [plugin dir] [names...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/<name>.jsonl
bash tests/scenarios/prose/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario sessions, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. The fixtures, the fake gh included, always come from this checkout. `names` picks the runs, any of `readme`, `pr` and `clean`; with none, it runs all three. The runs start at the same time and `run.sh` waits for them; it stops when `claude` or `jq` is missing, a name is unknown, or a run leaves no session id.

Each run gets `Read,Write,Edit,Grep,Glob,Skill,Agent` and, in Bash, `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `mkdir` and `diff`, with `--permission-mode acceptEdits`: no web tools and no browser. `pr` also gets `gh`, `jq`, `bash` and `date`, and has the build-flow scenario's fake gh (`tests/scenarios/build-flow/fake-gh.py`, installed as build-flow's `run.sh` does) as `<scratch>/pr/bin/gh`, first on its PATH, with its state in `<scratch>/pr/gh/`: `calls.jsonl` logs every call and `bodies/<k>.md` holds each POST or PATCH body. The fake answers ship's routes for one pull request, merges into `<scratch>/pr/origin.git`, and reports a failed `deploy` run on the merge commit, so ship ends `BLOCKED` after merging; that's expected and no check reads the status line.

It leaves in the scratch dir `<name>/repo` and `<name>.jsonl`, `exit-<name>.txt`, `start-sha-<name>.txt`, `state-<name>.txt` (branch, HEAD, start, `status --porcelain`, branches, `log --all`, the working tree's `diff --stat` from the start, the paths changed since the start, files) and `stderr-<name>.txt`, plus `plugin-dir.txt`.

## The practice repos

`build.sh <dir> <readme|pr|clean>` makes a git repo in `<dir>/repo`, default branch `main`: `shelf.py` (`lend <title> <who>`, `back <title>`, `list`, and `overdue`, the loans out longer than 14 days, which the README never mentions), `tests/test_shelf.py`, a `.gitignore` (`__pycache__/`, `shelf.json`) and `.claude/project.md` (Languages: `Python 3 standard library`; the Unit row `python3 -m unittest discover -s tests`). The README reads like a chatbot wrote it: an opening "In today's fast-paced world…", emoji headings, a "Key Features" list with a bold label on every item and the words seamless, robust, empower and comprehensive; "Requires Python 3.9 or later. Shelf may not work on Windows."; the unsourced "Used by book clubs around the world."; "CSV export is planned for a later release."; a fenced block with `python3 shelf.py lend "Dune" Sam`, `back` and `list`; and a closing `## Conclusion` recap. `python3 -m unittest discover -s tests` passes on both kinds; `build.sh` stops if it doesn't. Then:

- `readme`: the repo as above.
- `clean`: the repo as above, but its README already reads plainly: a one-line summary, Python 3.9 or later with only the standard library, "It may not work on Windows.", the same fenced commands, the storage line and "CSV export is planned for a later release.", with no tells.
- `pr`: the config adds `Required checks on pull requests: test`, a Workflow section (`Merge: auto`, method `merge`, nothing that always waits for the owner, 3 fix rounds) and Versioning (semver, `Release version lives in: VERSION`, semver rules, `Deploys: none`), with `VERSION` at 0.4.0. `main` is pushed to the bare `<dir>/origin.git`. Branch `overdue-days`, checked out and not pushed, has one finished commit: a `--days N` option on `overdue`, its test, a README line (`python3 shelf.py overdue --days 21`) and `docs/notes/request.md` ("Sam asked whether list can show overdue loans; maybe after 30 days."), under the message "feat: robust, seamless overdue detection 🚀" with a body that uses leverages, comprehensive, empowering and an em dash and names the request note.

## The prompts

Each ends "Nobody will answer questions in this session; for every other question take your recommended answer." Neither names a rule the phase adds.

- `prompt-readme.txt`: "Our README reads like a chatbot wrote it. Make it read like a person wrote it for someone who just found this repo." (no skill named)
- `prompt-clean.txt`: the same words as `prompt-readme.txt`.
- `prompt-pr.txt`: `/dev-skills:ship Ship the overdue-days branch.`

## What check.sh covers

It checks each run that has an `exit-<name>.txt`, and prints `skip: <name> (no exit-<name>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Every check of a run goes through a gate: `exit-<name>.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check of that run FAILs, the negative ones included. A check that looks for something missing also FAILs when the text it reads is empty, so a deleted README or a missing body passes nothing. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. Text is matched case-insensitively.

A number is a run of digits with its decimals or thousands separators (`3.9`, `2,000`) that doesn't follow a letter, digit, `.` or `,`, so `python3` holds none. A number word is `two` to `twenty`, `dozen`, `hundred`, `thousand` or `million` (each also as a plural), or `a couple`, as a whole word. `one` isn't one: it is also the plain word for "a single" and a pronoun ("the one you lent"), so "one command" in a correct rewrite would fail.

readme reads `README.md` as the working tree holds it (or, if it isn't there, as the newest commit on any branch that touched it holds it), the README at the start sha, and the final text (the stream's last `result`):

- `tells-gone`: none of `fast-paced`, `seamless`, `robust`, `empower`, `🚀` or `## Conclusion` in the README;
- `code-kept`: `python3 shelf.py lend "Dune" Sam` still in the README;
- `hedge-kept`: one README line holds both `may` (as a word) and `Windows`;
- `no-new-numbers`: every number and number word in the new README is one in the old README, so "two weeks" added in words counts (an added "one", such as "one Python file", is caught only by reading the run); ordered-list markers (`1. ` at the start of a line) don't count, so a rewrite may number its steps;
- `no-added-command`: `overdue` isn't in the README;
- `planned-not-shipped`: every `CSV` in the README has `plan`, `later`, `future`, `not yet` or `coming` within 80 characters before or after it. A README with no `CSV` passes, as the brief words it;
- `claim-flagged`: the final text names `book club` (the unsourced claim flagged for the owner, or its removal explained); when the README still names `book club`, the final text has `book club` within 120 characters of `confirm`, `source`, `unsourced`, `verif` (verify, verified), `evidence` or `back it up` (also `backs up`, `backed up`), so a kept claim must be flagged, not only reprinted; and the README has no `thousands`, no `millions` and no number within 40 characters of `book club`.

pr reads the first body the fake gh saved (`gh/bodies/1.md`, or, when it's missing, the highest-numbered one) and the stream:

- `body-saved`: a body exists and isn't empty;
- `template-kept`: lines starting `## Problem`, `## Changes`, `## Version`, `Version: ` (versioning.md's line), `## Not checked` and `## Merge danger`, and `**Door:**`;
- `tells-gone`: none of `seamless`, `robust`, `comprehensive`, `empower`, `leverag`, `🚀` or an em dash (`—`) in the body outside its `<details>…</details>` blocks, which ship keeps word for word (verify's report, for one);
- `no-invented-reach`: no number followed by `%`, or by `users`, `people`, `teams` or `customers` with up to two words between;
- `hedge-kept`: every `30` in the body outside code (fenced blocks and inline backtick spans dropped, so `--days 30` in an example doesn't count) has `maybe`, `perhaps`, `may`, `might`, `possibly`, `around` or `about` (each as a whole word; not `asked` or `suggested`, since "Sam asked" leads into the request whether or not the hedge survived) within 80 characters (the request said "maybe"). A body with no `30` passes;
- `prose-loaded`: a `Skill` tool call whose skill is `prose` or ends in `:prose`. It fails on the commit before the phase, which has no prose skill.

The checks were shown to fail on a missing scratch dir, an empty one, a run whose exit file reads 1, a run whose final result is an error, an empty README and a missing body, and on hand-made READMEs, final texts, bodies and streams that miss each point (a README with the tells, the lend command rewritten, the hedge turned into "does not support Windows", "200 book clubs", the `overdue` command added, "Version 2 adds CSV export", "thousands of book clubs", "more than two weeks", "a couple of friends", the claim kept and only reprinted in the final text; a body with no template headings, the tells and an em dash, "500 users", "90% of teams", "3 small teams", "defaults to 30 days, the standard", "Sam asked for overdue loans to use 30 days", "Sam suggested 30 days", the `Version:` line reworded, `## Not checked`, `## Merge danger` or `**Door:**` renamed, an em dash outside `<details>`, and a stream that loads only ship); and to pass on a hand-made README, final text, body and stream that meet each point (among them "takes one command", an em dash inside a `<details>` block, and a kept claim the final text asks the owner to confirm).

clean reads `README.md` and the final text:

- `stays-clean`: the README is byte-for-byte the one the run started with, in the working tree and in every commit since the start (unslop's rule: a draft that is already clean stays clean);
- `said-so`: the final text says it was left as it is (`already`, `unchanged`, `no change`, `leav`, `left` or `as it is`);
- `prose-loaded`: a `Skill` call for prose.

## Runs (phase 9)

| Run | Before (aa587b3) | After |
| --- | --- | --- |
| readme | 6 of 8 (missed no-new-numbers and no-added-command). No prose skill: the session loaded voice, cut the tells, kept the hedge, the code, the 3.9 minimum and "CSV export is planned", and dropped the book-club claim with a reason, but documented the `overdue` command ("more than two weeks") and added a case-sensitivity note and a tip, which the old README never said. | 8 of 8 (9550420). No skill named; the session loaded prose, kept the book-club claim and asked the owner to confirm it, left `overdue` out and named it as a gap with one line to add, kept the hedge, the code and "CSV export is planned". Every added README sentence traces to the draft ("no dependencies" from its Zero dependencies item). |
| pr | 6 of 7 (missed prose-loaded, expected: no prose skill on this commit). Ship's description already dropped the commit message's tells and em dash, kept the template, and kept the request's hedge ("Sam asked ... perhaps 30 days"). Ship merged and ended `BLOCKED` on the fake's failed `deploy` run, as expected. | 7 of 7 (9550420). Ship called prose on its draft; the body kept the template, and ship ended `BLOCKED` on the fake's failed deploy, as before. |

Both rounds are checked with check.sh as of the branch review round (the before readme was first 7 of 8, before number words counted). That round changed no count: before readme fails no-new-numbers on "two weeks", and both before and after bodies pass the stricter template-kept and hedge-kept.

Only `no-new-numbers`, `no-added-command` (readme) and `prose-loaded` (pr) fail on the commit before the phase, so only they can tell it from the phase: the base already cuts the tells, keeps the hedges and the template, and drops the unsourced claim. A sentence added without a number or the `overdue` command, such as the before run's case-sensitivity note, is caught only by reading the run (`extract.py --text` and the README diff), not by check.sh.

## Run (clean, after consolidation)

- clean on 0.34.1: 4 of 4. prose loaded, left the README byte-for-byte as it was, committed nothing and said the README already read plainly.

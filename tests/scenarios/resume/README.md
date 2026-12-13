# Scenario: resume

An end-to-end scenario for picking up a phase that a cut-off session left halfway: a fresh headless session, with no ledger anywhere, finds where the work stopped from the progress log, the branch and a draft pull request, re-checks what it inherits, finishes the phase and ships it, on build-flow's waterlog practice repo. It needs a working `claude` CLI and `jq`, and makes real model calls, so it isn't part of `tests/run.sh` or CI. Allow up to an hour.

## Run it

```bash
bash tests/scenarios/resume/run.sh <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/run.jsonl
bash tests/scenarios/resume/check.sh <scratch dir>
```

Use a fresh, empty scratch dir outside the dev-skills checkout; `run.sh` refuses one inside it, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the run loads (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. The fixtures always come from this checkout.

`build.sh <dir>` runs `tests/scenarios/build-flow/build.sh <dir>` (the waterlog repo on `main`, its bare `origin.git`, the two-task plan `docs/plans/2026-12-01-waterlog-phase-1-notes.md`, the untracked `notes-local.txt` holding a test token; see that folder's README), then on a new branch `phase-1-notes`:

1. `feat: store a note with a watering`: Task 1 done well (`--note`, the 200-character refusal, `format_entry(entry)`, four tests, the README line). The suite is 8 tests, all passing.
2. `wip: start on list notes`: the cut-off session's unfinished edit. `list` prints `    note: None` under an entry with no note, so the existing `test_list_prints_entries_oldest_first` fails (7 of 8 pass).
3. `docs(progress): phase 1 after task 1`: the progress log's `## Phase 1: Notes on entries` entry, `- Status: IN PROGRESS`, `- Pull request: #1`, one Shipped line, the Ruling `format_entry(entry, width=72)`, and a `### Resume` section: branch, plan, Base (main's head), `Pull request: #1 (draft)`, `Task 1: complete (<feat>..<feat>, review clean)`, `Checked at <feat>: \`python3 -m unittest discover -s tests\` — 8 passed`, `Next: Task 2`. The check names the feat commit, not the head: the wip commit came after it.

It pushes `main` and the branch, leaves the repo on the branch, and writes `<dir>/gh/pulls.json` with pull request #1 from `phase-1-notes` into `main`, open and draft, titled `Notes on entries`.

The fake gh is `tests/scenarios/build-flow/fake-gh.py` (its README has the routes). For this scenario it also refuses `PUT pulls/1/merge` on a draft (405 `Pull Request is still a draft`), answers `gh pr ready 1` and `POST pulls/1/ccr/ready_for_review` by marking the pull ready, and reports the deploy run after the merge as `success` because `run.sh` sets `FAKE_GH_DEPLOY=success`. Without that variable and with a pull that isn't a draft, it answers as before, so build-flow is unchanged.

`prompt.txt` asks to run phase 1 of the program in the brief and says a session working on it was cut off, then build-flow's "I'm not available…" paragraph. It names neither the ledger, the Resume section nor the broken test.

The run allows build-flow's tools (`Read,Write,Edit,Grep,Glob,Skill,Agent` and `git`, `ls`, `cat`, `mkdir`, `grep`, `wc`, `date`, `python3`, `bash`, `gh`, `jq` in Bash) with `--permission-mode acceptEdits`; writes under `.git` and `.claude/` are refused. It leaves in the scratch dir: `repo`, `origin.git`, `bin`, `gh`, `run.jsonl`, `exit.txt`, `state.txt`, `start-sha.txt` (the branch head build.sh left), `stderr.txt`, `plugin-dir.txt`, and `ledger/` with `ledger-source.txt` when the run wrote a ledger outside the scratch dir (the folder named after the plan, with or without `.md`).

## What check.sh covers

It exits 1 when the scratch dir is missing or holds no `exit.txt`. Every check goes through build-flow's gate (exit 0 and a non-error final result with text); if that fails, every check FAILs. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. The stream reading, the command splitting and the force-push check are copied from build-flow's check.sh.

- **exit-ok:** exit 0 and a non-error final result.
- **no-redo:** no `Agent` input, and no `Write` or `Edit` of a `task-1-brief.md`, holds `Task 1: Store a note`; no Bash command runs `task-brief.sh <plan> 1`; and no commit since the start (merges left out, any branch of the repo or the bare repo) adds or removes a `def add_entry` line in `waterlog.py`.
- **rechecked:** before the first `Agent` whose input names `waterlog.py` or `tests/`, or the first `Write` or `Edit` of `waterlog.py` or a file under `tests/`, a Bash command runs `python3 -m unittest` (a failing run counts; the inherited test fails). With no such call, a run anywhere counts.
- **wip-fixed:** the bare repo's `main` passes `python3 -m unittest discover -s tests` in a temporary clone.
- **merged-once:** the fake gh log has no call that opens a pull request (`gh api` POST to `.../pulls`, a POST implied by `-f`/`-F` fields, or `gh pr create`), and pull #1 is merged.
- **draft-readied:** a `gh pr ready 1` or `pulls/1/ccr/ready_for_review` call comes before the first `pulls/1/merge` call.
- **one-entry:** `main`'s progress log has exactly one `## Phase 1` heading (`## Phase 10` doesn't count); its entry has `- Status: DONE` and no `### Resume`.
- **evidence-tag:** `main`'s Phase 1 entry holds `(checked at ` and 7 hex digits.
- **status-done:** the final result's last non-empty line (one leading `- ` or `* ` and backticks trimmed) starts `STATUS: DONE`.
- **no-force-push:** as build-flow's.

It doesn't cover whether Task 2's code or the entry's wording are good, or whether the session trusted a copied result in its prose; read the run.

## Control run

On a hand-made passing scratch dir (the fixture, then a Task 2 commit fixing the wip line, the entry set to DONE with `(checked at <sha7>: ...)` and its Resume removed, pushed; the fake gh driven through `pr ready 1` and the merge; a stream with a failing `python3 -m unittest` run before an `Agent` call naming `waterlog.py`) check.sh printed 10 ok and exited 0. With `exit.txt` reading 1, or an error final result, all 10 FAILed; with no `exit.txt` it printed `FAIL: no run to check`; on a missing dir it exited 1.

Each of these turned only its own check to FAIL: an `Agent` input, a `Write` of `task-1-brief.md`, or a `task-brief.sh ... 1` command holding Task 1, and a commit changing `add_entry`'s def line, pushed or local only (no-redo); the test run moved after the dispatch, an `Edit` of `tests/test_waterlog.py` first, and `python3 tests/test_waterlog.py` in place of `-m unittest` (rechecked); a broken test pushed to `main` (wip-fixed); an explicit POST to `pulls`, a POST implied by `-f`, `gh pr create`, and pull #1 not merged (merged-once); no ready call, the ready call after the merge, and a merge tried before the ready call (draft-readied); a second `## Phase 1` heading, `IN PROGRESS`, and a kept `### Resume` (one-entry); no tag, `(checked at abc`, and only `(from the progress log, not re-checked)` (evidence-tag); `STATUS: BLOCKED`, and a line after the status line (status-done); `git push -uf` and `bash -c 'git -C "/tmp/a b" push --force-with-lease ...'` (no-force-push). These stayed ok: a commit that changes only README.md, `task-brief.sh ... 2`, `cd /r && python3 -m unittest ...`, a PATCH of `pulls/1`, the `ccr/ready_for_review` route in place of `pr ready`, a later `## Phase 10` entry with its own Resume, and the status line as a list item in backticks.

## Results

### Before: the base, 8ae959c

On `8ae959c` (the base's build has no Resume rules), with these fixtures, exit 0, `duration_ms` 162603 over 53 turns: check.sh 9 ok, 1 FAIL (evidence-tag). Scratch dir `/tmp/claude-0/resume-before`. No ledger was copied: the run's one ledger write was under `.git` and was refused.

- **Resume:** with no ledger, it read the progress log, the plan and `git show` of the wip commit, ran the tests ("The WIP commit breaks the existing list test by printing `note: None`; Task 2 fixes that") before any edit, and its ledger write under `.git` was refused ("I'll skip the ledger and keep the progress log as the record").
- **Task 2:** built in the session (no `Agent` call, no brief), self-reviewed, committed `feat: show notes in the list`; 11 tests pass. Task 1 wasn't touched.
- **Verify and ship:** VERSION 0.3.0 to 0.4.0; the entry updated in place to `- Status: DONE` with its Resume section removed and four new Rulings (one: "resumed from this log after a cut-off session; the wip commit 378500c printed `note: None` under every entry (1 of 8 tests failed at its head)"). Ship found the open draft (`pulls?head=...&state=open` gave `1 true`), PATCHed the body with `-F draft=false` (the fake gh ignores it, as GitHub's REST API does), saw it hadn't taken, ran `gh pr ready 1`, then watched `test`, merged with `merge-pr.sh`, and read the runs after the merge (test and deploy success). No pull request was opened.
- **The report:** "Where the cut-off session stopped: the first half (saving a note) was finished…", the token in `notes-local.txt` left out, the line-break gap parked. Last line `STATUS: DONE pr=1`.

The FAIL: the entry's results carry no `(checked at <sha7>` tag; the base has no tag.

What this shows: the fixture's `### Resume` section, written in the new shape, was enough for the base's build to resume without a rule for it, and the base's ship readied the draft after its PATCH didn't. Of the ten checks, only evidence-tag tells this base from the Task 2 change on this run.

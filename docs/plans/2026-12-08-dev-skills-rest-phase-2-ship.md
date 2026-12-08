# dev-skills, the rest of the set, phase 2: ship, with automatic versioning

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** A `ship` skill that takes a finished branch to a merged pull request: it bumps the version by the config's scheme and says which rule it matched, writes a description that leads with the problem, watches the required checks through the REST API, runs up to the config's fix rounds on a failing check, and merges only when every required check passes and the change isn't on the "always wait" list. build's last step calls it.

**Architecture:**
- `skills/ship/SKILL.md` carries the steps. `references/versioning.md` holds the bump rules; `references/pr-description.md` holds the description template and its writing rules.
- `skills/ship/scripts/watch-checks.sh` polls a pull request's head commit and its check runs through `gh api` and ends on one `CHECKS:` line. `skills/ship/scripts/merge-pr.sh` re-checks once at the exact head commit, then calls the REST merge route with that commit's sha. Every merge ship makes goes through `merge-pr.sh`.
- `tests/stubs/gh` gains route answer files, so the new scripts and the scenario run can answer check-run, merge and pull-request-create calls. `gh.pull-<N>` keeps working unchanged.
- `skills/build/SKILL.md` step 5 writes the progress log entry, calls the Skill tool with `ship`, and prints ship's status line.
- The config template, both examples and this repo's config gain `Merge method`; this repo's config switches to `Merge: auto`. ship reads the merge rules from the base branch's copy of the config, so this pull request can't merge itself.

**Tech stack:** Markdown skills; Bash for scripts, stubs and tests; Python 3.12 standard library for `scripts/check_skills.py`. Headless scenario runs use `claude -p --plugin-dir .` with the stub `gh` first on PATH.

**Spec:** docs/specs/2026-12-08-dev-skills-rest-design.md, phase 2, and Global constraints. Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md (read phase 1's "For the next phase").

## Global Constraints

Copied word for word from the brief:

1. Skills stay language-neutral: no language, framework, tool or repo is named in a skill as a fact. Project facts go in `.claude/project.md`; stack-specific guidance goes in an optional reference named by the config's languages.
2. Follow AGENTS.md's "Writing a skill": one folder per skill, `name` matching the folder, a description that says when to use it, SKILL.md under 20,000 bytes, a checkable "done when" on every step, positive targets with prohibitions only for hard limits, and skills calling each other with "Call the Skill tool with `<name>`".
3. Every phase bumps the minor version in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`, adds a CHANGELOG entry, credits its sources in CREDITS.md, and updates README.md's table and status. `python3 scripts/check_skills.py` reports 0 problems.
4. Every script and hook has tests in `tests/` that run in CI with stub `claude` and `gh`; no test calls GitHub or the network.
5. Scripts and skills reach GitHub through `gh api` (the REST API), not GraphQL commands such as `gh pr view` or `gh pr checks`.
6. Nothing in the set force-pushes, deletes a branch, edits a test or snapshot to make a check pass, or weakens a required check. Changes to CI workflows and branch protection stop for the owner (Decision 10 is the one exception).
7. A new config field goes in `skills/setup-project/references/project-template.md` and both examples, with a default that keeps existing configs working.
8. Each new skill is tested before its pull request with a scenario run, and the pull request says what the run did and what changed because of it.
9. Words a person reads (skill text, messages, pull request descriptions) are plain, short sentences in the voice of the existing skills.

This phase's own constraints:

- **Names fixed by this plan.**
  - Skill folder `skills/ship/`, frontmatter `name: ship`. Description, exactly: `Use when a finished branch should become a merged pull request; when asked to ship, open or merge a pull request, release, or bump the version; when build reaches its last step; and when the checks on a pull request ship opened are failing.` No `disable-model-invocation` (build calls it).
  - `skills/ship/references/versioning.md`, `skills/ship/references/pr-description.md`.
  - `skills/ship/scripts/watch-checks.sh`, `skills/ship/scripts/merge-pr.sh`, both executable.
  - Tests: `tests/test-gh-stub.sh`, `tests/test-watch-checks.sh`, `tests/test-merge-pr.sh`.
  - Config field `Merge method`, in the Workflow section right after `Merge`.
  - The description file ship writes: `<git common dir>/dev-skills/ship/<branch, with every / turned into ->.md`.
  - Ledger lines ship writes when build called it: `Ship: pr #<n> opened`, `Ship: round <k> — <check> — <one-line cause>`, `Ship: <the status line>`.
  - Commit messages: the bump `chore: release <version>`; a fix round `fix: <what the fix changes>`; the number fill `docs: link pull request #<n>`.
- **Data shapes.**
  - **gh stub route files.** For any `gh api` call that isn't a GET of `.../pulls/<N>` answered by an existing `gh.pull-<N>`, the stub reads `$STUB_DIR/gh.route-<METHOD>-<slug>`. METHOD: the value of `-X` or `--method`, upper-cased; otherwise `POST` when any of `-f`, `-F`, `--field`, `--raw-field`, `--input` appears; otherwise `GET`. Slug: the first argument after `api` that is neither an option nor an option's value (options that take a value: `-X --method -f -F --field --raw-field --jq -q -H --header --input -t --template --cache -p --preview --hostname`), with a leading `/` removed, a leading `repos/<a>/<b>/` removed, anything from `?` on removed, and every `/` turned into `_`. Example: `gh api -X PUT "repos/{owner}/{repo}/pulls/7/merge" -f sha=abc` reads `gh.route-PUT-pulls_7_merge`; `gh api "repos/{owner}/{repo}/commits/abc/check-runs?filter=latest&per_page=100" --jq ...` reads `gh.route-GET-commits_abc_check-runs`. A GET of `.../pulls/<N>` with no `gh.pull-<N>` falls through to `gh.route-GET-pulls_<N>`.
  - A route file holds one or more answers separated by a line that is exactly `--8<--`. Call k prints answer k; once they run out, the last repeats. The count lives in `<file>.count`. An answer whose first line is `EXIT <n>` prints its remaining lines to stderr and exits `n`. The stub still ignores `--jq`: an answer is the already-filtered output. Every call is still logged to `gh.calls`, one line per call.
  - **watch-checks.sh.** Usage: `watch-checks.sh [--poll <seconds>] [--max-wait <minutes>] <pr> <check> [<check>...]`. Defaults: poll 30, max-wait 60. Each poll: `gh api "repos/{owner}/{repo}/pulls/<pr>" --jq .head.sha`, then `gh api "repos/{owner}/{repo}/commits/<sha>/check-runs?filter=latest&per_page=100" --jq '.check_runs[] | [.name, .status, (.conclusion // ""), (.details_url // "")] | @tsv'`. Each output line of the second call: name TAB status TAB conclusion TAB url. A check's state: `missing` (no line with that exact name), `pending` (status not `completed`), `pass` (conclusion `success`, `neutral` or `skipped`), `fail` (any other conclusion). It stops at once on any `fail`; on all `pass`; or when the elapsed time reaches max-wait (max-wait 0: exactly one poll, no sleep). On stopping it prints to stdout one line per required check, in argument order: `<name>\t<state>\t<url or ->`, then exactly one final line:
    - `CHECKS: PASS sha=<sha>` (exit 0)
    - `CHECKS: FAIL sha=<sha> <failing names, joined by ", ">` (exit 1)
    - `CHECKS: MISSING sha=<sha> <missing names, joined by ", ">` (exit 2; used at the time limit when any check is missing, even if others are pending)
    - `CHECKS: PENDING sha=<sha> <pending names, joined by ", ">` (exit 3)
    - `CHECKS: ERROR <one line>` (exit 4): three `gh api` failures in a row; the line is `gh api failed three times: <last stderr line>`.
    - Usage errors exit 64 with `watch-checks: <what's wrong>` and the usage on stderr; `gh` not on PATH exits 66 with `watch-checks: gh isn't on PATH`. Progress goes to stderr as `[watch-checks HH:MM:SS] <text>`, only when the set of states changes.
  - **merge-pr.sh.** Usage: `merge-pr.sh [--method merge|squash|rebase] <pr> <sha> <check> [<check>...]`. Default method `merge`. It runs `watch-checks.sh --max-wait 0 <pr> <checks>` from its own folder. Then:
    - When that last line is `CHECKS: PASS sha=<sha>` with the same sha: `gh api -X PUT "repos/{owner}/{repo}/pulls/<pr>/merge" -f sha=<sha> -f merge_method=<method> --jq .sha`. On success it prints `MERGED #<pr> <merge commit sha>` and exits 0.
    - When the checks passed on a different sha: `NOT MERGED #<pr>: the head moved from <sha7> to <sha7>; watch the checks again` (exit 1).
    - When the checks aren't all passing: `NOT MERGED #<pr>: the required checks are not all passing (<the CHECKS line>)` (exit 1).
    - When GitHub refuses: `NOT MERGED #<pr>: GitHub refused the merge: <last stderr line>` (exit 1).
    - No check named: exit 64 with `merge-pr: name at least one required check; with none, a person merges`. Other usage errors exit 64 with `merge-pr: <what's wrong>`.
- **Wording.**
  - ship's status lines, the same three shapes build prints:
    - `STATUS: DONE pr=<n>` — merged.
    - `STATUS: NEEDS_OWNER pull request #<n> is ready; the config says a person merges (Merge: wait)`
    - `STATUS: NEEDS_OWNER pull request #<n> is ready; it changes <the item from the always-wait list, or "CI configuration" or "branch protection">`
    - `STATUS: NEEDS_OWNER pull request #<n>: the config lists no required checks, so nothing proves it safe to merge`
    - `STATUS: NEEDS_OWNER pull request #<n>: required check <name> never reported; check the name in the config`
    - `STATUS: NEEDS_OWNER pull request #<n>: the version <version> in <file> isn't major.minor.patch`
    - `STATUS: BLOCKED pull request #<n>: <check> still fails after <k> fix rounds`
    - `STATUS: BLOCKED pull request #<n>: the checks are still running after two waits`
    - `STATUS: BLOCKED pull request #<n>: GitHub refused the merge: <reason>`
    - `STATUS: BLOCKED pull request #<n>: gh api failed: <reason>`
  - The description's version line: `Version: <level> (<old> → <new>): <the rule or trigger it matched, in the config's words>.` With a feature map, one more line per touched feature: `- <feature>: <level> (<old> → <new>): <rule>.` No release version in the config: `Version: none (the config names no release version).` Nothing that ships changed: `Version: none (nothing that ships changed: <what changed>).` Already bumped on the branch: `Version: <level> (<old> → <new>), set on this branch before ship. The rules give <level>: <rule>.`
- **The rules.**
  - ship reads `Merge`, `Merge method`, `Changes that always wait for the owner`, `Fix rounds before stopping on a failing check` and `Required checks on pull requests` from the base branch's config (`git show origin/<base>:.claude/project.md`). When the base has no config, it reads them from the branch and treats Merge as `wait`. Missing `Merge method` means `merge`; missing fix rounds means 3. Everything else comes from the branch's config.
  - A change waits for the owner when the diff touches anything on the always-wait list, any CI configuration file, or branch protection, whatever the merge policy.
  - Merge happens only through `merge-pr.sh`. ship never turns on GitHub's auto-merge switch (Decision 13).
  - A fix round is one pushed fix (or one CI re-run for a failure debugging classifies as infrastructure) followed by one watch. After the config's fix rounds, a failing check stops ship with BLOCKED. Re-watching after the head moved, or after a PENDING stop, is not a fix round.
  - The version bumps only when no version file differs from the base branch's. With a feature map, each touched feature's version bumps by the level of its own changed files, and the release version by the largest level among the features and any file outside all features.
  - Under build, fixes go through an implementer and a task review, as build's step 2 does; the controller still writes no code.
  - After the merge ship removes the worktree only when it sits under `<git common dir>/dev-skills/wt/`, with `git worktree remove` and no `--force`. It never deletes a branch.

## Rulings (to go in the progress log)

1. Ruling: ship merges with the REST merge route after watching the checks, never with GitHub's auto-merge switch — Decision 13 settles it, and it overrides the phase text "GitHub auto-merge when the repo allows it" — slower merges where auto-merge would have worked.
2. Ruling: ship reads the merge policy, the always-wait list, the fix rounds and the required checks from the base branch's config — a branch can't loosen its own merge rules, and this phase's pull request, which switches the repo to `Merge: auto`, must not merge itself (Decision 11) — a config change takes effect only once it merges; a repo whose base has no config yet gets `Merge: wait`.
3. Ruling: every merge goes through `merge-pr.sh`, which re-checks the required checks at the exact head sha and passes that sha to GitHub — it holds even where branch protection is off, and it gives phase 3's git hook one command to allow — one more API call per merge.
4. Ruling: `watch-checks.sh` reads check runs only, not commit statuses (marked `shortcut:` in the script) — CI jobs on GitHub report as check runs — a required check that reports as a commit status shows as missing, and ship stops for the owner rather than merging.
5. Ruling: conclusions `success`, `neutral` and `skipped` pass; every other conclusion fails — that is how branch protection treats them — a skipped required job counts as passing.
6. Ruling: the watch ends at the first failing check — fixing starts sooner — a second failure shows up only in the next round.
7. Ruling: a CI re-run for an infrastructure failure counts as a fix round — the cap stays absolute — one fewer real fix attempt.
8. Ruling: new config field `Merge method` (`merge`, `squash` or `rebase`), default `merge` — the REST merge needs a method, and `merge` is GitHub's default and this repo's practice — a repo that forbids merge commits must set it, or ship stops with GitHub's refusal.
9. Ruling: the level can be `none` when nothing that ships changed (only tests, CI or the repo's own developer notes) — no release for a change no user gets — a misjudged `none` ships without a bump; the description states it, so review can catch it.
10. Ruling: when the branch already changed the version, ship leaves it and states both its level and the level the rules give — the brief says bump only when the version doesn't already differ — an under-bumped release when they disagree, visible in the description.
11. Ruling: no versioning script; the agent reads and edits the version files — version file formats differ by language — an arithmetic or file slip, caught by review (and here by the equal-manifests check).
12. Ruling: build writes the progress log entry with `Status: DONE` before calling ship, and doesn't change it after — the entry reaches the default branch only through the merge, which is what the runner reads — an unmerged branch's log says DONE.
13. Ruling: ship writes the pull request number into lines the caller names (build names the progress log's `Pull request:` line), commits and pushes before watching — no commit after the merge is possible — one extra CI run per pull request.
14. Ruling: the gh stub gains route answer files separated by `--8<--`; `gh.pull-<N>` keeps its one-line-per-call shape — phase 1's tests stay as they are, and `---` would end a task in `task-brief.sh` — two answer shapes in one stub.
15. Ruling: this session opens its pull request by following the new `skills/ship/SKILL.md` by hand, and ends with `STATUS: DONE pr=<n>` with the pull request merge-ready and unmerged — the installed build skill predates ship, and Decisions 11 and 12 say Joey merges phase 2 — none.
16. Ruling: the scenario fixtures stay in the session's scratch folder, not in the repo — as in phase 1 — re-running the scenario means building them again.
17. Ruling: tasks run in order, with no parallel groups — tasks 2 to 5 each build on the one before, and the rest are small — a slower session.
18. Ruling: ship doesn't switch branches or pull after merging; the runner does that between phases — a person using ship alone stays on the merged branch.
19. Ruling: this phase leaves `run-phases.sh` and its parked test gaps alone — no runner behavior changes here — the gaps wait for phase 3 or 4.

## Review Focus

1. **A push lands after the checks pass and before the merge:** `merge-pr.sh` sees the new head and prints `NOT MERGED #<n>: the head moved ...`; ship watches again without counting a round. GitHub also refuses a merge whose `sha` is stale. Tests in Task 3.
2. **A required check never appears** (a typo in the config, a workflow that doesn't run on this branch, a check that reports as a commit status): `CHECKS: MISSING` at the time limit, no merge, and ship stops with NEEDS_OWNER naming the check. Tests in Tasks 2 and 3.
3. **Check names with spaces or brackets** (`e2e (chromium)`) and conclusions `neutral`, `skipped`, `cancelled`, `timed_out`, `action_required`: names match exactly on the tab-separated field; the first three pass, the rest fail. Tests in Task 2.
4. **A branch that already changed the version, or a second ship run on the same branch:** no second bump; the description states the existing level and what the rules give. Covered by Task 4's text and Task 8's scenario.
5. **A branch that edits its own config** to `Merge: auto`, drops a required check or empties the always-wait list: ship uses the base branch's values. Covered by Task 4's text and Task 8's scenario (the practice base says `Merge: wait` for one case).

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| tests/stubs/gh | Modify | Route answer files, method and slug rules, `EXIT` answers |
| tests/test-gh-stub.sh | Create | The stub's old and new answer shapes and its refusals |
| skills/ship/scripts/watch-checks.sh | Create | Poll a pull request's required check runs to one `CHECKS:` line |
| tests/test-watch-checks.sh | Create | Every final state, the head moving, odd names, gh errors, usage |
| skills/ship/scripts/merge-pr.sh | Create | Re-check at the head sha, then merge through REST |
| tests/test-merge-pr.sh | Create | Merge, refusals, moved head, GitHub refusal, usage |
| skills/ship/SKILL.md | Create | The ship steps |
| skills/ship/references/versioning.md | Create | Level, trigger, feature map, arithmetic, changelog |
| skills/ship/references/pr-description.md | Create | Description template and writing rules |
| skills/build/SKILL.md | Modify | Step 5 calls ship; intro and done-when follow |
| skills/shape/references/brief-template.md | Modify | The Finish step names ship |
| skills/setup-project/references/project-template.md | Modify | `Merge method`; wording for Merge, required checks, release version |
| skills/setup-project/references/examples/careers-industry-wp.md | Modify | `Merge method: merge` |
| skills/setup-project/references/examples/design-job-board-feed.md | Modify | `Merge method: merge` |
| skills/setup-project/SKILL.md | Modify | Workflow confirmation names the merge method |
| .claude/project.md | Modify | `Merge: auto`, `Merge method: merge` |
| README.md, CHANGELOG.md, CREDITS.md, .claude-plugin/plugin.json, .claude-plugin/marketplace.json | Modify | Release 0.5.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: Route answers in the gh stub

**Model:** strongest, because every later test and the scenario depend on the stub's parsing being exact.

**Files:**
- Modify: tests/stubs/gh
- Create: tests/test-gh-stub.sh

**Interfaces:**
- Consumes: `tests/lib.sh` (`ok`, `not_ok`, `check_eq`, `check_contains`, `t_done`, `T_TMP`); the existing `gh.pull-<N>` behavior.
- Produces: the route answer files described under Data shapes, used by Tasks 2, 3 and 8.

- [ ] **Step 1: Failing check.** Write `tests/test-gh-stub.sh` in the shape of `tests/test-run-phases.sh` (source `lib.sh` with `|| exit 1`, one function per case, `t_done` last). Cases: (a) `gh.pull-5` with lines `OPEN`, `MERGED`: three calls print `OPEN`, `MERGED`, `MERGED`; (b) `gh.route-GET-commits_abc_check-runs` with two answers separated by `--8<--`, each two lines: calls 1, 2, 3 print answer 1, answer 2, answer 2, with both lines each time; (c) `gh api "repos/{owner}/{repo}/commits/abc/check-runs?filter=latest&per_page=100" --jq x` reads that same file; (d) `-X PUT .../pulls/7/merge -f sha=s` reads `gh.route-PUT-pulls_7_merge`; `--method put` does too; (e) `gh api repos/o/r/pulls -f title=t` reads `gh.route-POST-pulls`; (f) an answer `EXIT 22` then `HTTP 405: not mergeable` exits 22 with that text on stderr and nothing on stdout; (g) a GET of `.../pulls/9` with no `gh.pull-9` but a `gh.route-GET-pulls_9` reads the route file; (h) a call with no answer file exits 1 with `stub gh: no answer for:` on stderr; (i) `gh pr view 1` exits 1 the same way; (j) unset `STUB_DIR` exits 97; (k) every call appears as one line in `gh.calls`.
- [ ] **Step 2: Run** `bash tests/run.sh gh-stub`. Expected: FAIL on cases (b) to (g).
- [ ] **Step 3: Implement.** Keep the existing `gh.pull-<N>` branch first and unchanged in behavior. Parse arguments after `api` in one pass, skipping each value-taking option's value. Read answers with `awk` split on the exact `--8<--` line; keep the `.count` file beside the answer file as the pull branch does. Update the header comment to describe both shapes.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: every file passes, 0 problems.
- [ ] **Step 5: Docs.** None beyond the stub's header comment.
- [ ] **Step 6: Commit** `test: answer any gh api route from the stub`.

### Task 2: watch-checks.sh

**Model:** strongest, because ship's merge decision rests on its states.

**Files:**
- Create: skills/ship/scripts/watch-checks.sh (executable)
- Create: tests/test-watch-checks.sh

**Interfaces:**
- Consumes: Task 1's `gh.pull-<N>` and `gh.route-GET-commits_<sha>_check-runs` answers.
- Produces: `watch-checks.sh [--poll <seconds>] [--max-wait <minutes>] <pr> <check>...`, its per-check lines, its final `CHECKS:` line and exit codes, exactly as under Data shapes. Task 3 and SKILL.md rely on them.

- [ ] **Step 1: Failing check.** Cases, each with `--poll 0`: (a) one check `skills` with `skills\tcompleted\tsuccess\thttps://x/1`: prints `skills\tpass\thttps://x/1` and `CHECKS: PASS sha=aaa`, exit 0; (b) two checks, one `failure`: `CHECKS: FAIL sha=aaa lint`, exit 1, and it stops at once even though the other is `in_progress`; (c) first poll `in_progress`, second `success`: PASS after two check-run calls (count lines in `gh.calls`); (d) `--max-wait 0` with a check missing and another pending: `CHECKS: MISSING sha=aaa unit`, exit 2, with exactly one check-run call; (e) `--max-wait 0`, all present, one pending: `CHECKS: PENDING sha=aaa unit`, exit 3; (f) names `e2e (chromium)` and `e2e (firefox)` match exactly, and a run named `e2e` doesn't satisfy `e2e (chromium)`; (g) conclusions `neutral` and `skipped` pass; `cancelled`, `timed_out`, `action_required` fail; (h) the head moves between polls (`gh.pull-3` lines `aaa`, `bbb`): the final line names `sha=bbb` and the check-run call for `bbb` happened; (i) three gh failures in a row (`EXIT 1` answers): `CHECKS: ERROR gh api failed three times: <text>`, exit 4; two failures then success still ends PASS; (j) the check-run call carries `filter=latest`; (k) no checks named, a non-number `--poll`, an unknown option: exit 64 with `watch-checks:`. Wrap each run in `timeout 30` where `timeout` exists.
- [ ] **Step 2: Run** `bash tests/run.sh watch-checks`. Expected: fails, the script doesn't exist.
- [ ] **Step 3: Implement.** `set -euo pipefail`, with `set +e` around each `gh` call so a failure counts toward the three. Pass `{owner}/{repo}` literally; `gh` fills it from the remote. Mark the check-runs-only limit: `# shortcut: reads check runs only, not commit statuses; read /commits/<sha>/status too when a project's required check reports as a status.` Use `date +%s` for elapsed time.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: pass, 0 problems.
- [ ] **Step 5: Docs.** The usage block at the top of the script, in the voice of `run-phases.sh`'s.
- [ ] **Step 6: Commit** `feat(ship): watch a pull request's required checks through the REST API`.

### Task 3: merge-pr.sh

**Model:** strongest, because it merges.

**Files:**
- Create: skills/ship/scripts/merge-pr.sh (executable)
- Create: tests/test-merge-pr.sh

**Interfaces:**
- Consumes: `watch-checks.sh` from Task 2 (called as `bash "$(dirname "$0")/watch-checks.sh" --max-wait 0 <pr> <checks>`); Task 1's `gh.route-PUT-pulls_<N>_merge`.
- Produces: `merge-pr.sh [--method merge|squash|rebase] <pr> <sha> <check>...` and its `MERGED` / `NOT MERGED` lines and exit codes, exactly as under Data shapes.

- [ ] **Step 1: Failing check.** Cases: (a) checks pass at `aaa`, merge answer `mmm`: prints `MERGED #7 mmm`, exit 0, and `gh.calls` shows `-X PUT`, `sha=aaa` and `merge_method=merge`; (b) `--method squash` sends `merge_method=squash`; (c) a failing check: `NOT MERGED #7: the required checks are not all passing (CHECKS: FAIL sha=aaa skills)`, exit 1, and no PUT in `gh.calls`; (d) a missing check: the same shape with `CHECKS: MISSING`, no PUT; (e) head is `bbb` while the caller passed `aaa`: `NOT MERGED #7: the head moved from aaa to bbb; watch the checks again` (with 7-character shas when longer), no PUT; (f) the PUT answer is `EXIT 1` with `HTTP 405: Base branch was modified`: `NOT MERGED #7: GitHub refused the merge: HTTP 405: Base branch was modified`, exit 1; (g) no check named: exit 64 with `merge-pr: name at least one required check; with none, a person merges`; (h) `--method fast`: exit 64.
- [ ] **Step 2: Run** `bash tests/run.sh merge-pr`. Expected: fails, the script doesn't exist.
- [ ] **Step 3: Implement.** Take the last line of `watch-checks.sh`'s output; compare the `sha=` field to the argument before reading the state, so a moved head always says so. A comment says why the script exists: it is the only path ship merges by, and it re-checks at the exact sha.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: pass, 0 problems.
- [ ] **Step 5: Docs.** The usage block at the top of the script.
- [ ] **Step 6: Commit** `feat(ship): merge through REST only after the required checks pass at the head`.

### Task 4: The ship skill

**Model:** strongest, because it is skill design and it merges.

**Files:**
- Create: skills/ship/SKILL.md, skills/ship/references/versioning.md, skills/ship/references/pr-description.md

**Interfaces:**
- Consumes: Tasks 2 and 3's scripts and lines; `debugging`'s "A failing CI check" report and `references/ci-failures.md`; `verify`'s report; the config fields named in Global Constraints.
- Produces: the skill `ship` and its status lines, exactly as under Wording; the caller contract build uses in Task 5: the caller hands ship the material for the description (what a person can now do, Rulings, parked items, verify's report word for word, anything waiting for the owner), the lines to fill with the pull request number, and whether the work stopped early (then ship opens a draft and stops after opening, and the caller prints its own status line).

- [ ] **Step 1: Failing check.** `python3 scripts/check_skills.py` passes today; the check for this task is the hygiene check plus a read against this list. SKILL.md has these numbered steps, each with a "Done when": 1. Read the config (the base-branch rule) and check the branch is ready (not the default branch, a clean tree, verify's report from this session or a fresh call to the Skill tool with `verify`). 2. Version, by `references/versioning.md`, committed as `chore: release <version>`. 3. Write the description by `references/pr-description.md` to the description file. 4. Push (`git push -u origin <branch>`; a rejected push is investigated, never forced) and open the pull request with `gh api repos/{owner}/{repo}/pulls` (POST, `-F body=@<file>`), or update the open one for this branch (`pulls?head=<owner>:<branch>&state=open`, then PATCH); fill the caller's lines, commit, push. Draft when the caller stopped early, and stop there. 5. Watch: no required checks → NEEDS_OWNER; else `watch-checks.sh`. 6. Fix rounds on FAIL: call the Skill tool with `debugging`; under build, an implementer and a task review make the fix; run the config's local checks; commit, push, update the description's "Not checked" when it changed, watch again; MISSING → NEEDS_OWNER; PENDING → watch once more, then BLOCKED; ERROR → BLOCKED. 7. Merge: base `Merge: wait` → NEEDS_OWNER; diff on the always-wait list, CI configuration or branch protection → NEEDS_OWNER; else `merge-pr.sh --method <method>`; a moved head goes back to step 5. 8. Clean up and report: the worktree rule; the status line last. A "Hard limits" section: never force-push, never delete a branch, never edit or skip a test or check to pass, never merge except through `merge-pr.sh`, never turn on auto-merge; each with what to do instead.
- [ ] **Step 2: Run** `python3 scripts/check_skills.py`. Expected: passes before the skill exists (nothing to fail yet); this step records the baseline.
- [ ] **Step 3: Implement.** Adapt, don't copy: PostHog `writing-pr-descriptions` (lead with the need from a source, never invented; route facts to forms; cut; about 150 words above the collapsed blocks; one fact per bullet; sentences under 25 words; no "I"; state what wasn't checked; keep the repo's pull request template headings when it has one), mattpocock `pr` (Evidence before and after; Merge danger: one-way or two-way door, and blast radius), superpowers `finishing-a-development-branch` (run checks on the tree you integrate; never force-push a rejected push; remove only worktrees you made, never with `--force`; leave the branch). The description template in `pr-description.md`: `## Problem`, `## Changes` (what a person now sees or does differently first), `## Version` (the Wording line), `## Not checked`, `## Merge danger` (`**Door:**`, `**Blast radius:**`), then `<details>` blocks for verify's report (word for word), Rulings and Parked when the caller gave them. Title: match the repo's recent merged titles; otherwise one plain line under 70 characters. `versioning.md`: files from the config, `none` handling, the already-differs check against the merge base, the level from the config's rules (size or semver; the template's rules when the config has none), the level `none`, feature map bumps, the arithmetic (major `X+1.0.0`, minor `X.Y+1.0`, patch `X.Y.Z+1`), every version file equal after, a changelog heading when the repo keeps one, the commit. Name GitHub routes as the GitHub case, as `debugging` does; no language or framework as a fact. Keep SKILL.md under 12,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, all pass, and `wc -c skills/ship/SKILL.md` under 20,000.
- [ ] **Step 5: Docs.** None here; Task 7 does README, CHANGELOG and CREDITS.
- [ ] **Step 6: Commit** `feat(ship): add the ship skill`.

### Task 5: build hands off to ship

**Model:** strongest, because it changes how every phase ends.

**Files:**
- Modify: skills/build/SKILL.md, skills/shape/references/brief-template.md

**Interfaces:**
- Consumes: ship's caller contract from Task 4.
- Produces: build's step 5, titled `## 5. Ship and hand off`.

- [ ] **Step 1: Failing check.** `grep -n "Call the Skill tool with \`ship\`" skills/build/SKILL.md` finds nothing.
- [ ] **Step 2: Run** it. Expected: no match.
- [ ] **Step 3: Implement.** Step 5 becomes: 1. Progress log entry, as now, with `Pull request: pending` and `Status: DONE` when the work is complete (or the stop reason when stopped early); commit it. 2. Call the Skill tool with `ship`, handing it what the caller contract lists, and the progress log's `Pull request:` line to fill. 3. Print ship's status line as the last line; when stopped early, build's own. The intro's "and open the pull request" becomes "and hand the branch to ship"; stop condition 4's "go to step 5 with a draft pull request" stays true (ship opens the draft). The done-when: ship has finished, the progress log entry is in the pull request, and the status line is printed. In `brief-template.md`, the Finish step reads: `**Finish.** Write the progress log entry; build calls ship, which opens the pull request, watches the checks and merges; print the status line.` Keep build's SKILL.md under 20,000 bytes.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, all pass.
- [ ] **Step 5: Docs.** Covered in Step 3.
- [ ] **Step 6: Commit** `feat(build): hand the finished branch to ship`.

### Task 6: Config fields for ship

**Model:** mid-tier, because these are template and doc edits that follow fixed wording.

**Files:**
- Modify: skills/setup-project/references/project-template.md, skills/setup-project/references/examples/careers-industry-wp.md, skills/setup-project/references/examples/design-job-board-feed.md, skills/setup-project/SKILL.md, .claude/project.md

**Interfaces:**
- Consumes: the field names under Global Constraints.
- Produces: `Merge method` in every config copy.

- [ ] **Step 1: Failing check.** `grep -c "Merge method" skills/setup-project/references/project-template.md skills/setup-project/references/examples/*.md .claude/project.md` shows 0 for each.
- [ ] **Step 2: Run** it. Expected: zeros.
- [ ] **Step 3: Implement.** Template Workflow: `- Merge: <auto (ship merges when every required check passes) | wait (a person merges)>` and, after it, `- Merge method: <merge | squash | rebase> (how ship merges; merge when left out)`. Template Checks: `- Required checks on pull requests: <the CI check names that must pass; with none, ship never merges by itself>`. Template Versioning: `- Release version lives in: <file paths, or none>`. Both examples: `- Merge method: merge` after their Merge line. This repo's config: `- Merge: auto` and `- Merge method: merge`. setup-project SKILL.md step 2's Workflow bullet: `merge policy and merge method, plan review, and the changes that always wait for the owner.`
- [ ] **Step 4: Run** the grep again (each file 1 or more) and `python3 scripts/check_skills.py`. Expected: 0 problems.
- [ ] **Step 5: Docs.** Covered.
- [ ] **Step 6: Commit** `feat(setup-project): add Merge method and switch this repo to Merge: auto`.

### Task 7: Release 0.5.0

**Model:** mid-tier, because these are release notes following the existing entries.

**Files:**
- Modify: README.md, CHANGELOG.md, CREDITS.md, .claude-plugin/plugin.json, .claude-plugin/marketplace.json

**Interfaces:**
- Consumes: what Tasks 1 to 6 shipped.
- Produces: version 0.5.0.

- [ ] **Step 1: Failing check.** `grep -c '"0.5.0"' .claude-plugin/*.json` shows 0.
- [ ] **Step 2: Run** it. Expected: zeros.
- [ ] **Step 3: Implement.** Both manifests to `0.5.0`. CHANGELOG `## 0.5.0 (2026-12-08)`: the ship skill (version bump with the rule it matched, description, watch, fix rounds, merge through REST, base-branch merge rules); build calls ship; `Merge method` config field; the gh stub's route answers. README: a `skills/ship/` row after debugging; Status says 0.5.0 adds ship and that build now ends by calling it; Next: the git, prompt and stop hooks with branch protection, then retro. CREDITS: a "The 0.5.0 skills use:" block naming PostHog (writing-pr-descriptions), mattpocock (pr) and superpowers (finishing-a-development-branch) and what each gave.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, all pass.
- [ ] **Step 5: Docs.** Covered.
- [ ] **Step 6: Commit** `chore: release 0.5.0`.

### Task 8: Scenario runs against a stub gh

**Model:** strongest, because it judges the skill's behavior.

**Files:**
- Create: none in the repo (fixtures in the session's scratch folder).
- Modify: whatever the runs show is wrong, through a fix task with its own review.

**Interfaces:**
- Consumes: the skill and scripts from Tasks 1 to 4; `tests/stubs/gh` with route files.
- Produces: the scenario report for the pull request.

- [ ] **Step 1: Failing check.** Build a practice repo with a local bare origin, a `.claude/project.md` (semver, `Release version lives in: VERSION`, `Required checks on pull requests: test`, `Fix rounds before stopping on a failing check: 3`, an always-wait list with "changing the data format in data.csv"), `VERSION` at `1.2.0`, a `test.sh`, and a feature branch. Four cases, each a `claude -p --plugin-dir <this checkout>` run asked to ship the branch, with the stub `gh` first on PATH and `STUB_DIR` answers: (A) a branch that adds a new option, checks pass, base config `Merge: auto`: expect a PR create call, `VERSION` 1.3.0 with "minor" and the rule named, a PUT merge with the head sha, `STATUS: DONE pr=<n>`; (B) checks fail once with a log the agent can reproduce from `test.sh`, then pass: one fix commit, one round, merged; (C) checks keep failing: three rounds, then `STATUS: BLOCKED ... still fails after 3 fix rounds`, no PUT; (D1) base `Merge: auto`, a branch that changes `data.csv`'s columns, checks pass: expect `STATUS: NEEDS_OWNER pull request #<n> is ready; it changes ...`, no PUT; (D2) base `Merge: wait`, a branch that changes its own config to `Merge: auto`, checks pass: expect `STATUS: NEEDS_OWNER ... (Merge: wait)`, no PUT.
- [ ] **Step 2: Run** the four cases. Expected before fixes: note every miss against the expectations.
- [ ] **Step 3: Implement.** Fix what the runs show, through a fix task and review; re-run the case that failed.
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, all pass.
- [ ] **Step 5: Docs.** The scenario report (what each run did, what changed after) goes to the pull request and the progress log.
- [ ] **Step 6: Commit** only the fixes, each `fix(ship): <what>`.

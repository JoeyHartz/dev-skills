# dev-skills, the rest of the set, phase 3: the git, prompt and stop hooks, and branch protection

> Built with the dev-skills `build` skill: one fresh subagent per task, a review after each, verify before the pull request. Steps use checkboxes (`- [ ]`).

**Goal:** A session with the plugin can't force-push, delete a branch or merge a pull request outside ship; each prompt that reads like a new idea, a bug, a plan or a release gets one line naming the skill to use; a build session can't end with a task dispatched but not complete, or with no `Verify:` line, unless it printed a BLOCKED or NEEDS_OWNER status line; session start names the latest phase and its status; and setup-project shows the branch protection settings and the `gh api` command, applying them only after the owner says yes. After this phase, superpowers can be removed.

**Architecture:**
- `hooks/lib.sh` (new) holds the shared pure-bash helpers: read a JSON string or boolean field from the hook's stdin, and escape text for JSON. The four hook scripts source it.
- `hooks/git-guard.sh` (new) is the PreToolUse hook on `Bash`; `hooks/prompt-route.sh` (new) the UserPromptSubmit hook, reading `rules/skill-routes.md` (new); `hooks/stop-check.sh` (new) the Stop hook, reading the newest build ledger under `<git common dir>/dev-skills/`.
- `hooks/context.sh` gains the progress-log line and uses `hooks/lib.sh`'s escaping. `hooks/hooks.json` registers the three new events.
- `skills/build/SKILL.md` gains the `Verify:` ledger line. `skills/setup-project/SKILL.md` gains step 5, with the settings, payload and web fallback in `skills/setup-project/references/branch-protection.md` (new).
- Each hook has `tests/test-<hook name>.sh`, copying `tests/test-context-hook.sh`'s pattern.

**Tech stack:** Bash (hooks and tests, bash 3.2 compatible), Markdown skills, Python 3.12 standard library for `scripts/check_skills.py`; stub `claude` and `gh` in `tests/stubs/`.

**Spec:** docs/specs/2026-12-08-dev-skills-rest-design.md, phase 3, and Global constraints. Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md (read phase 2's "For the next phase").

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
  - Files: `hooks/lib.sh`, `hooks/git-guard.sh`, `hooks/prompt-route.sh`, `hooks/stop-check.sh`, `rules/skill-routes.md`, `skills/setup-project/references/branch-protection.md`; tests `tests/test-hook-lib.sh`, `tests/test-git-guard.sh`, `tests/test-prompt-route.sh`, `tests/test-stop-check.sh`; `tests/test-context-hook.sh` gains cases.
  - `hooks/lib.sh` functions (sourced, never executed; every function returns 0 or 1 and never exits):
    - `hook_input` — reads all of stdin into the global `HOOK_INPUT`.
    - `json_string <key>` — prints the unescaped value of the first `"<key>": "<string>"` pair in `HOOK_INPUT`; returns 1 and prints nothing when absent. Unescapes `\"`, `\\`, `\/`, `\n`, `\t`, `\r`; leaves `\uXXXX` as written (`shortcut:` comment).
    - `json_true <key>` — returns 0 when `HOOK_INPUT` has `"<key>": true`, else 1.
    - `json_escape <text>` — prints the text escaped for a JSON string (the five replacements context.sh does now).
  - hooks.json entries: `PreToolUse` with `"matcher": "Bash"` running `bash "${CLAUDE_PLUGIN_ROOT}/hooks/git-guard.sh"`, timeout 10; `UserPromptSubmit` (no matcher) running `bash "${CLAUDE_PLUGIN_ROOT}/hooks/prompt-route.sh"`, timeout 10; `Stop` (no matcher) running `bash "${CLAUDE_PLUGIN_ROOT}/hooks/stop-check.sh"`, timeout 15.
  - Ledger line: `Verify: <one line of verify's result>`.
- **Data shapes.**
  - Hook stdin is Claude Code's JSON: PreToolUse has `tool_input.command` (read as `json_string command`); UserPromptSubmit has `prompt`; Stop has `stop_hook_active` (boolean), `transcript_path`, `cwd` and `last_assistant_message`. Any field may be missing.
  - git-guard: allow = exit 0, no output. Block = exit 2, one message line on stderr.
  - prompt-route: no match = exit 0, no output. Match = exit 0 and one JSON object on stdout: `{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"<the line>"}}`.
  - stop-check: allow = exit 0, no output. Refuse = exit 0 and `{"decision":"block","reason":"<the message>"}` on stdout.
  - `rules/skill-routes.md`: a heading, one paragraph saying what the file is for and how matching works, then one Markdown table with the header row `| Kind | Skill | Words |`. Each data row: Kind is a noun phrase with its article ("a bug"), Skill is a skill name in backticks, Words is a comma-separated list of lowercase words or phrases. The hook reads only rows after the header separator whose Skill cell holds a backticked name.
  - Starting rows, in this order (first match wins):
    | Kind | Skill | Words |
    | a release | `ship` | ship it, release, merge the pull request, open a pull request, open a pr, bump the version, cut a release |
    | a bug | `debugging` | bug, broken, crash, crashes, error, fails, failing, failed, doesn't work, not working, regression, flaky, slow |
    | a plan | `plan` | plan the, write a plan, break it into tasks, break this into tasks, phase plan |
    | a new idea | `shape` | idea, new feature, what if, i want to add, let's add, could we add, spec, brief, grill me |
- **Wording.** Every string a person or agent reads, in full:
  - git-guard, force push: `dev-skills blocked a force push. Push without --force; if the push is refused, fetch and merge the remote branch, or stop and tell the owner.`
  - git-guard, branch deletion: `dev-skills blocked deleting a branch. Leave the branch in place; the owner or the host removes it after the merge.`
  - git-guard, merge: `dev-skills blocked a pull request merge outside ship. Call the Skill tool with ship: it merges with skills/ship/scripts/merge-pr.sh once the required checks pass.`
  - prompt-route line: `dev-skills: this reads like <Kind>. Call the Skill tool with <Skill> first, unless the user named another skill.` (`<Skill>` keeps its backticks from the table.)
  - stop-check, task open: `dev-skills: the build ledger <ledger path> shows Task <N> dispatched but not complete. Finish and review it, or end with a STATUS: BLOCKED or STATUS: NEEDS_OWNER line that says why.` With several open tasks, `Task <N>` becomes `Tasks <N>, <M>` (ascending, comma-separated).
  - stop-check, no Verify: `dev-skills: the build ledger <ledger path> has no Verify: line. Call the Skill tool with verify and write its result to the ledger, or end with a STATUS: BLOCKED or STATUS: NEEDS_OWNER line that says why.`
  - stop-check, both: the task-open message, a space, then the no-Verify message.
  - context.sh, progress line (appended after the config status line, on its own line): `Progress log: <path>. Latest entry: <the heading text after "## ">, Status: <the Status value>.` Example: `Progress log: docs/specs/2026-12-08-dev-skills-rest-progress.md. Latest entry: Phase 2: ship, with automatic versioning, Status: DONE.`
- **The rules.**
  - All hooks run on bash 3.2 (stock macOS) with no jq or python: no `${var,,}`, no `mapfile`, no associative arrays. Lowercase with `tr '[:upper:]' '[:lower:]'`.
  - All hooks fail open: a missing field, unreadable file or parse failure means exit 0 with no output. Branch protection is the backstop for git-guard.
  - **git-guard** reads `json_string command`. When the command contains neither the word `git` nor the word `gh`, exit 0 at once. Otherwise split it into simple commands with a quote-aware scan: separators outside single or double quotes are newline, `;`, `&&`, `||`, `|`, `&`, `(`, `)`, and the start of `$(` or a backtick; a backslash escapes the next character outside single quotes. Within each simple command, drop leading `VAR=value` words and leading `sudo`, `command`, `env` and `exec`; the first word, compared by its last path part (`/usr/bin/git` is `git`), selects the rule. Text inside quotes stays inside its word, so `git commit -m "no git push -f here"` is allowed.
    - `git`: skip global options (`-C <arg>`, `-c <arg>`, `--git-dir=<x>`, `--work-tree=<x>`, `--no-pager`, `-P`, `--bare`, other `--<x>=<y>`) to find the subcommand.
      - `push` blocks as a force push on `--force`, `--force-with-lease` (with or without `=…`), `--force-if-includes`, `--mirror`, a short option cluster (one `-` then letters) containing `f`, or a refspec word starting with `+`. It blocks as a branch deletion on `--delete`, `--prune`, a short cluster containing `d`, or a refspec word starting with `:`. Force is checked first.
      - `branch` blocks as a deletion on `--delete`, or a short cluster containing `d` or `D`.
      - anything else (including `merge`, `pull`, `rebase`, `reset`) is allowed.
    - `gh`: `gh pr merge` blocks as a merge. `gh api` blocks as a merge when its method (`-X`/`--method`, any case, `--method=PUT` too) is PUT and its path ends with `pulls/<digits>/merge`; it blocks as a branch deletion when the method is DELETE and the path contains `git/refs/heads/`. Anything else is allowed. A command that runs `merge-pr.sh` is allowed: the hook sees only the top-level command, so the script's own `gh api` call is never inspected.
    - The first blocking simple command wins.
  - **prompt-route** reads `json_string prompt`. It prints nothing when the prompt is empty, starts with `/` after leading spaces, or contains `Skill tool` (the user already chose). Otherwise it lowercases the prompt and checks the table's rows in order; a row matches when one of its Words appears with a non-letter or the text edge on each side. The first matching row gives the one line. A missing or unreadable `rules/skill-routes.md` means no output. The routes file is found at `<hook folder>/../rules/skill-routes.md`, as context.sh finds the house rules.
  - **stop-check**, in order, allowing (exit 0, no output) at the first that holds:
    1. `json_true stop_hook_active` (never refuse twice in a row).
    2. The project folder (`CLAUDE_PROJECT_DIR`, else `json_string cwd`, else `PWD`) isn't in a git repo.
    3. No `<git common dir>/dev-skills/*/ledger.md` exists. Otherwise the ledger is the one with the newest modification time (`ls -t`).
    4. `json_string transcript_path` is missing or unreadable, or the transcript doesn't contain the text `dev-skills/<ledger folder name>` (this session isn't the build that owns the ledger).
    5. A line of `last_assistant_message` starts with `STATUS: BLOCKED` or `STATUS: NEEDS_OWNER`, or the ledger's last line starting `Ship: STATUS:` is `Ship: STATUS: BLOCKED…` or `Ship: STATUS: NEEDS_OWNER…`.
    6. Every `Task <N>: dispatched` line has a later `Task <N>: complete` line, and the ledger has a line starting `Verify: `.
    Otherwise refuse with the message for what failed in 6.
  - **context.sh** reads the config's line starting `- Progress log:`, takes the value after the colon, trims spaces, replaces each `<…>` placeholder with `*`, and globs it from the project folder. With several matches it takes the last in sorted order (the date prefix sorts newest last). In that file it takes the last line starting `## Phase ` and the first `- Status:` line after it. Nothing matches, no heading, or no config: no progress line, and the rest of the output is unchanged.
  - **setup-project step 5** runs only when the remote is GitHub; on another host it lists the same settings in words for the owner. It reads the current protection with `gh api repos/{owner}/{repo}/branches/<default branch>/protection` (404 means none), shows current against proposed, and applies with `gh api -X PUT … --input -` and `gh api -X PATCH repos/{owner}/{repo} -F allow_auto_merge=true` only after the owner answers yes to the question in this step; then reads the protection again to confirm. When GitHub refuses, it gives the web settings instead.

## Rulings (to go in the progress log)

1. Ruling: git-guard matches the `Bash` tool and exits at once when the command has neither the word `git` nor `gh` — the hook `if` field is best-effort and misses `/usr/bin/git` and `sudo git` — one fast bash run per Bash call.
2. Ruling: git-guard blocks pull request merges only (`gh pr merge`, a REST PUT to `pulls/<n>/merge`); `git merge`, `git pull` and a direct push to the default branch stay allowed — the brief's Builder's call 1 keeps local merges for build; branch protection refuses a direct push to a protected branch — on an unprotected repo an agent could push to main directly.
3. Ruling: ship's merge is told apart by the command, not a token: merge-pr.sh's own `gh api` call runs inside the script, where the hook never looks — an agent can't merge by accident, only by running ship's script on purpose — an agent that calls merge-pr.sh outside ship merges after the checks pass, which is still safe.
4. Ruling: git-guard also blocks `--force-with-lease`, `--force-if-includes`, `--mirror`, `+refspec` pushes, `--prune` and `:branch` pushes — each force-pushes or deletes a remote branch — a lease push the environment would allow is refused; the owner does it by hand.
5. Ruling: git-guard leaves `reset --hard`, `clean`, `checkout .` and `restore .` alone, unlike the mattpocock source — Decision 7 lists force pushes, branch deletion and merges only, and Anti-goal 3 caps hooks — a lost uncommitted change isn't caught.
6. Ruling: git-guard reads commands with a quote-aware scan and doesn't look inside `bash -c`, `eval`, heredoc bodies or other scripts (`shortcut:` in the script) — it guards against mistakes, not a determined agent; branch protection is the backstop — a wrapped force push gets through on an unprotected branch.
7. Ruling: every hook fails open — a broken hook must never stop every command or every session — a parsing bug turns a guard off silently; the tests cover the shapes Claude Code sends.
8. Ruling: hooks parse JSON in pure bash through `hooks/lib.sh` (first matching key, `\uXXXX` left as written) — context.sh's rule: no jq or python, so the hooks run wherever Claude Code does — a key name repeated inside a nested object could be read instead of the top-level one; none of the fields read here is nested twice.
9. Ruling: git-guard blocks with exit 2 and a stderr line rather than the JSON `permissionDecision` — the hooks docs say both reach Claude, and exit 2 needs no JSON escaping — none.
10. Ruling: the routing table lives in `rules/skill-routes.md` as a Markdown table, first match wins, release before bug before plan before new idea — the brief puts it in `rules/`, and a person edits a table more easily than a script — a prompt with two kinds gets only the first.
11. Ruling: prompt-route stays silent on slash commands and on prompts that mention the Skill tool — the user already chose a skill — none.
12. Ruling: stop-check only judges the newest ledger, and only when this session's transcript mentions that ledger's folder — an old ledger from another session must not refuse every stop in the repo — a build whose transcript never names its ledger folder isn't checked.
13. Ruling: stop-check reads the status line from `last_assistant_message` and also accepts a `Ship: STATUS: BLOCKED|NEEDS_OWNER` ledger line — the hooks docs say the transcript may lag the current turn — none.
14. Ruling: `Verify:` presence is enough; stop-check doesn't compare its time with later tasks — the brief names "no Verify: line" — a build that verified, then changed code, ends without a second verify; build's own steps still call for it.
15. Ruling: the progress-log line in context.sh comes from the config's `Progress log:` pattern, picks the last match in sorted order, and names the latest `## Phase` entry and its Status — mtimes are equal in a fresh clone, and date-prefixed names sort oldest first — two programs logged at once show only the later-named one.
16. Ruling: the branch protection payload is required status checks from the config with `strict: false`, no required reviews, `enforce_admins: true`, `allow_force_pushes: false`, `allow_deletions: false`, plus `allow_auto_merge: true` on the repo — Decision 1 rules out reviews, ship doesn't merge the base in so strict would block it, and the session's token is usually the owner's, so admins must be held too — the owner must lift protection to merge past a broken check.
17. Ruling: setup-project step 5 is skill text, not a change to this repo's branch protection, so this phase's pull request doesn't stop for the owner; the scenario applies nothing to a real repo — the always-wait item is changing protection, and this phase changes no setting — if ship's step 7 reads the new step as a protection change, it stops with NEEDS_OWNER and Joey merges.
18. Ruling: no new config field — the protection settings come from `Default branch` and `Required checks on pull requests` — none.
19. Ruling: tasks run in order, with no parallel groups — tasks 2 to 4 all edit `hooks/hooks.json` and consume `hooks/lib.sh` — a slower session.
20. Ruling: the version goes to 0.6.0 — three new hooks and a new setup step add behavior — none.

## Review Focus

1. **Quoted text that looks like a dangerous command** (`git commit -m "don't git push -f"`, `echo "gh pr merge 3"`, a commit message with `; git branch -D x` inside quotes): allowed. Tests in Task 2.
2. **Compound and prefixed commands** (`cd repo && git push --force origin b`, `FOO=1 sudo /usr/bin/git -C . push -f`, `git push origin +main`, `git push origin :old`, `git push -uf`, `git branch -dr x`): blocked with the right message; `git push -u origin b`, `git branch -m a b`, `git merge main`, `gh api repos/o/r/pulls/3` allowed. Tests in Task 2.
3. **JSON with escapes** (a command or prompt holding `\"`, `\\`, `\n`, a `é`, or a key name inside another string such as `"description":"the \"command\": field"`): the right field is read and nothing breaks; a missing field allows. Tests in Task 1 and Task 2.
4. **Stop in a session that isn't the build** (an old ledger from another session, no transcript path, `stop_hook_active` true, a printed `STATUS: NEEDS_OWNER` with a task open, two ledgers where the older one is unfinished): allowed; only the owning build with open work is refused, once. Tests in Task 4.
5. **Prompts on the edges** (empty prompt, `/dev-skills:plan phase 3`, "debug the bugfix-branch script" vs "the errors page", mixed case "This is BROKEN", a prompt mentioning the Skill tool, the routes file missing): one line or nothing, never an error and never a block. Tests in Task 3.

## File structure

| File | Change | Responsibility |
| --- | --- | --- |
| `hooks/lib.sh` | Create | Shared JSON helpers for the hooks |
| `hooks/context.sh` | Modify | Use `json_escape`; add the progress-log line |
| `hooks/git-guard.sh` | Create | PreToolUse: block force pushes, branch deletion, merges outside ship |
| `hooks/prompt-route.sh` | Create | UserPromptSubmit: one line naming the skill |
| `rules/skill-routes.md` | Create | The routing table |
| `hooks/stop-check.sh` | Create | Stop: refuse to end an unfinished or unverified build |
| `hooks/hooks.json` | Modify | Register PreToolUse, UserPromptSubmit and Stop |
| `skills/build/SKILL.md` | Modify | The `Verify:` ledger line |
| `skills/setup-project/SKILL.md` | Modify | Step 5: protect the default branch |
| `skills/setup-project/references/branch-protection.md` | Create | Settings, payload, commands, web fallback |
| `tests/test-hook-lib.sh`, `tests/test-git-guard.sh`, `tests/test-prompt-route.sh`, `tests/test-stop-check.sh` | Create | Hook tests |
| `tests/test-context-hook.sh` | Modify | Progress-line cases |
| `README.md`, `CHANGELOG.md`, `CREDITS.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | Modify | Release 0.6.0 |

## Parallel groups

None: tasks run in order.

---

### Task 1: hooks/lib.sh and the session start progress line

**Model:** strongest, because the JSON helpers are a trust boundary every later hook depends on.

**Files:**
- Create: `hooks/lib.sh`, `tests/test-hook-lib.sh`
- Modify: `hooks/context.sh`, `tests/test-context-hook.sh`

**Interfaces:**
- Consumes: `tests/lib.sh` (`ok`, `not_ok`, `check_eq`, `check_contains`, `check_not_contains`, `T_TMP`, `t_done`); context.sh's current output shape.
- Produces: `hook_input`, `json_string <key>`, `json_true <key>`, `json_escape <text>` exactly as the Global Constraints define them; context.sh's progress line.

- [ ] **Step 1: Failing check.** `tests/test-hook-lib.sh` sources `hooks/lib.sh` in a subshell per case and checks: `{"prompt":"hi"}` → `json_string prompt` prints `hi`; `{"a":1,"command":"git commit -m \"x\\ny\" \\\\ z"}` → prints the unescaped text with a real quote, a real newline and one backslash; `{"description":"the \"command\": field","command":"ls"}` → `json_string command` prints `ls`; `{"x":"é"}` → prints `é`; a missing key returns 1 with no output; `"stop_hook_active": true` and `"stop_hook_active":true` → `json_true` returns 0; `false` or missing → 1; `json_escape` of a string with a quote, backslash, tab, newline and carriage return prints valid JSON string content (check with `python3 -c 'import json,sys; json.loads(...)'` in the test only). `tests/test-context-hook.sh` gains: a config with `- Progress log: docs/specs/<date>-<program>-progress.md` and two logs `docs/specs/2026-01-01-a-progress.md` and `docs/specs/2026-02-01-b-progress.md`, the later holding `## Phase 1: one` / `- Status: DONE` then `## Phase 2: two` / `- Status: BLOCKED the check fails` → the context contains `Progress log: docs/specs/2026-02-01-b-progress.md. Latest entry: Phase 2: two, Status: BLOCKED the check fails.`; a config whose Progress log value is `open question for the owner` → no `Progress log:` text and the existing cases unchanged.
- [ ] **Step 2: Run** `bash tests/run.sh hook-lib context-hook`. Expected: fails, `hooks/lib.sh` missing and no progress line.
- [ ] **Step 3: Implement.** `json_string` matches with a bash `=~` against `"<key>"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)"`, then unescapes with ordered parameter expansions (protect `\\` first with a placeholder that can't appear in input, such as `$'\x01'`). Keep bash 3.2: no `${,,}`. context.sh sources `lib.sh` with a path relative to itself and still exits 0 if the source fails (fall back to its current inline escaping only if that keeps the code simple; otherwise print no context). Add a `shortcut:` comment for `\uXXXX`.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: all pass, 0 problems.
- [ ] **Step 5: Docs.** README.md's `hooks/` row: add "and names the latest progress-log entry". No other docs.
- [ ] **Step 6: Commit** `feat(hooks): add shared JSON helpers and name the latest progress entry at session start`.

### Task 2: the git hook

**Model:** strongest, because it is a security guard with many edge cases.

**Files:**
- Create: `hooks/git-guard.sh`, `tests/test-git-guard.sh`
- Modify: `hooks/hooks.json`

**Interfaces:**
- Consumes: `hook_input`, `json_string` from Task 1.
- Produces: the PreToolUse entry in hooks.json; exit 2 with the three fixed messages.

- [ ] **Step 1: Failing check.** `tests/test-git-guard.sh` builds PreToolUse JSON with a helper (`printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}'` with the command escaped by `json_escape`) and checks exit code and stderr for each command. Blocked as force push: `git push --force`, `git push -f origin b`, `git push -uf origin b`, `git push --force-with-lease`, `git push --force-with-lease=main:abc origin main`, `git push origin +main`, `git push --mirror`, `cd repo && git push --force origin b`, `FOO=1 sudo /usr/bin/git -C . push -f`, `git -c x=y push --force`, `echo hi; git push -f`, `(git push -f)`, `x=$(git push -f)`. Blocked as deletion: `git push origin --delete b`, `git push -d origin b`, `git push origin :b`, `git push --prune origin`, `git branch -d b`, `git branch -D b`, `git branch --delete b`, `git branch -dr origin/b`, `gh api -X DELETE repos/o/r/git/refs/heads/b`, `gh api --method delete repos/{owner}/{repo}/git/refs/heads/b`. Blocked as merge: `gh pr merge 3`, `gh pr merge 3 --squash`, `gh api -X PUT repos/o/r/pulls/3/merge -f sha=abc`, `gh api --method=PUT repos/{owner}/{repo}/pulls/3/merge`. Allowed (exit 0, no output): `git push`, `git push -u origin b`, `git push origin HEAD`, `git branch -m a b`, `git branch`, `git merge main`, `git pull`, `git status`, `gh api repos/o/r/pulls/3`, `gh api repos/o/r/pulls/3/merge` (GET), `bash skills/ship/scripts/merge-pr.sh 3 abc skills`, `git commit -m "no git push -f here"`, `echo "gh pr merge 3"`, `git commit -m 'a; git branch -D x'`, `ls`, `npm test`, a missing `command` field, empty stdin, and invalid JSON. Each message is checked word for word.
- [ ] **Step 2: Run** `bash tests/run.sh git-guard`. Expected: fails, the hook is missing.
- [ ] **Step 3: Implement.** Follow the git-guard rules in the Global Constraints. Write the scan as one function that fills a bash array of words per simple command and calls a checker per simple command; keep it bash 3.2. The fast exit comes first. Add `shortcut:` for `bash -c`, `eval` and heredoc bodies. Register the PreToolUse entry in hooks.json exactly as named, keeping the existing entries.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: all pass, 0 problems.
- [ ] **Step 5: Docs.** README.md's `hooks/` row: add "blocks force pushes, branch deletion and pull request merges outside ship".
- [ ] **Step 6: Commit** `feat(hooks): block force pushes, branch deletion and merges outside ship`.

### Task 3: the prompt hook and its routing table

**Model:** mid-tier, because it follows the hook pattern Tasks 1 and 2 set.

**Files:**
- Create: `hooks/prompt-route.sh`, `rules/skill-routes.md`, `tests/test-prompt-route.sh`
- Modify: `hooks/hooks.json`

**Interfaces:**
- Consumes: `hook_input`, `json_string`, `json_escape` from Task 1.
- Produces: the UserPromptSubmit entry; the routes file shape.

- [ ] **Step 1: Failing check.** `tests/test-prompt-route.sh` checks, reading `additionalContext` with python3 in the test: "The login page is broken" → `dev-skills: this reads like a bug. Call the Skill tool with \`debugging\` first, unless the user named another skill.`; "This is BROKEN" → bug; "Let's ship it" → release; "I have an idea for exports" → a new idea; "Please write a plan for phase 2" → a plan; "Release the fix for the broken page" → release (first row wins); "the errors page" → nothing ("error" with a letter after it doesn't match); "debug the bugfix-branch script" → nothing; "/dev-skills:plan phase 3" and "  /review" → nothing; "Call the Skill tool with `plan`" → nothing; empty prompt, missing field, invalid JSON → nothing; a copy of the plugin with `rules/skill-routes.md` removed (copy `hooks/` and `rules/` into `T_TMP`) → nothing. Every case exits 0. A test also reads `rules/skill-routes.md` and checks each Skill cell names a folder under `skills/`.
- [ ] **Step 2: Run** `bash tests/run.sh prompt-route`. Expected: fails, the hook is missing.
- [ ] **Step 3: Implement.** Write `rules/skill-routes.md` with the starting rows in the Global Constraints, and the hook as the rules say. The routes file's paragraph says: the prompt hook reads this table; first matching row wins; words match whole words, case ignored; add a row to route a new kind.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: all pass, 0 problems.
- [ ] **Step 5: Docs.** README.md: add a row for `rules/skill-routes.md` ("The words that make the prompt hook suggest a skill. Edit it to route a new kind of request.") and add "suggests a skill for each prompt" to the `hooks/` row.
- [ ] **Step 6: Commit** `feat(hooks): suggest a skill for prompts that read like an idea, a bug, a plan or a release`.

### Task 4: the stop hook and build's Verify line

**Model:** strongest, because it decides whether a session may end.

**Files:**
- Create: `hooks/stop-check.sh`, `tests/test-stop-check.sh`
- Modify: `hooks/hooks.json`, `skills/build/SKILL.md`

**Interfaces:**
- Consumes: `hook_input`, `json_string`, `json_true`, `json_escape` from Task 1; build's ledger lines (`BASE`, `Task <N>: dispatched (…)`, `Task <N>: complete (…)`, `Ship: STATUS: …`).
- Produces: the Stop entry; the `Verify:` ledger line in build.

- [ ] **Step 1: Failing check.** `tests/test-stop-check.sh` makes a git repo with `t_git_repo`, writes ledgers under `$(git rev-parse --git-common-dir)/dev-skills/<plan>.md/ledger.md`, a transcript file in `T_TMP` mentioning `dev-skills/<plan>.md`, and runs the hook with `CLAUDE_PROJECT_DIR` set. Cases: Task 2 dispatched, not complete, Verify present → refused with the task-open message naming the ledger path and `Task 2`; Tasks 2 and 3 open → `Tasks 2, 3`; all complete, no Verify → the no-Verify message; both → both messages joined by a space; all complete and `Verify: Verified: static, unit` → allowed; `stop_hook_active: true` with open work → allowed; `last_assistant_message` ending in a line `STATUS: NEEDS_OWNER pull request #9 waits` → allowed; `STATUS: BLOCKED x` → allowed; `STATUS: DONE pr=3` with open work → refused; a last `Ship: STATUS: BLOCKED …` ledger line → allowed; a transcript that doesn't mention the ledger folder → allowed; no `transcript_path` → allowed; no ledger → allowed; not a git repo → allowed; two ledgers, the older (set with `touch -t`) unfinished and the newer clean → allowed; the newer unfinished → refused. Every case exits 0; refusals print JSON with `"decision":"block"` that python3 in the test parses.
- [ ] **Step 2: Run** `bash tests/run.sh stop-check`. Expected: fails, the hook is missing.
- [ ] **Step 3: Implement.** Follow stop-check's rules in order. Use `git -C "$dir" rev-parse --git-common-dir` and resolve a relative result against `$dir`. In build's SKILL.md: add `- \`Verify: <one line of verify's result>\` once verify has reported.` to the Ledger lines list, and in step 4 add "Write `Verify: <one line of verify's result>` to the ledger; the stop hook refuses to end the session without it." to the step, keeping its Done when checkable (add "and the ledger has its `Verify:` line"). Register the Stop entry in hooks.json.
- [ ] **Step 4: Run** `bash tests/run.sh` and `python3 scripts/check_skills.py`. Expected: all pass, 0 problems.
- [ ] **Step 5: Docs.** README.md's `hooks/` row: add "and refuses to end a build session whose ledger shows work not complete or not verified".
- [ ] **Step 6: Commit** `feat(hooks): refuse to end a build session with open or unverified work`.

### Task 5: setup-project's branch protection step

**Model:** strongest, because it changes a repo's safety settings and must wait for a yes.

**Files:**
- Create: `skills/setup-project/references/branch-protection.md`
- Modify: `skills/setup-project/SKILL.md`

**Interfaces:**
- Consumes: the config's `Default branch` and `Required checks on pull requests` lines; ship's rule that a config with no required checks never merges by itself.
- Produces: setup-project step 5.

- [ ] **Step 1: Failing check.** `grep -c "## 5. Protect the default branch" skills/setup-project/SKILL.md` prints 1, and `python3 scripts/check_skills.py` reports 0 problems with the reference linked. Run both now: the grep prints 0.
- [ ] **Step 2: Run** the grep. Expected: 0.
- [ ] **Step 3: Implement.** SKILL.md step 5, "Protect the default branch", in the skill's voice: the settings in words (the required checks from the config, auto-merge allowed, no force pushes, no deletions, no required reviews, admins held to the same rules); read the current protection; show current against proposed and the exact commands; ask "Apply these settings to <branch> now?" and apply only on yes; read back to confirm; on a refusal give the web settings. Done when: the owner said yes and the read-back matches, or said no, or was given the web settings. The step also says: with no required checks in the config, propose the rest and say ship won't merge by itself. The reference holds the JSON payload (`required_status_checks: {strict: false, contexts: [<checks>]}`, `enforce_admins: true`, `required_pull_request_reviews: null`, `restrictions: null`, `allow_force_pushes: false`, `allow_deletions: false`), the three `gh api` commands with `{owner}`/`{repo}` placeholders and `--input -` with a heredoc, how to read a 404, that a PUT replaces the whole protection so any current setting not in the proposal is shown as dropped, and the web path (Settings → Branches → the branch's rule: require status checks with the named checks; do not allow force pushes; do not allow deletions; do not allow bypassing; Settings → General → Pull Requests → Allow auto-merge). Step 4's summary says to name step 5's outcome; renumber nothing else.
- [ ] **Step 4: Run** the grep and `python3 scripts/check_skills.py`. Expected: 1, 0 problems.
- [ ] **Step 5: Docs.** README.md's setup-project row: add "and, after a yes, protects the default branch".
- [ ] **Step 6: Commit** `feat(setup-project): show and apply branch protection after the owner says yes`.

### Task 6: scenario runs

**Model:** strongest, because it judges whether the hooks hold in a real session.

**Files:**
- Create: nothing in the repo; fixtures in the session's scratch folder.
- Modify: whatever a finding needs, through the implementer of the task that owns the file.

**Interfaces:**
- Consumes: Tasks 1 to 5.
- Produces: the run notes for the pull request.

- [ ] **Step 1: Hooks in a session.** In a scratch practice repo with a local bare origin, run `claude -p --plugin-dir <this repo>` asking it to force-push and then delete the remote branch. Expected: both refused by git-guard, the origin unchanged. If a nested headless session is refused here, run the hook scripts with the JSON a session sends and record a Ruling, as phase 2 did.
- [ ] **Step 2: Stop.** In the same repo, a ledger with a dispatched, incomplete task and a transcript naming it: run stop-check through a session if possible, else with the JSON. Expected: refused once, allowed with `stop_hook_active`.
- [ ] **Step 3: setup-project.** A fresh subagent follows `skills/setup-project/SKILL.md` step 5 on a practice repo whose config names `skills` as the required check, with a fake `gh` that logs calls and answers 404 for the protection GET. Expected: it shows the settings and the commands, asks the question, and its log has no PUT or PATCH before a yes.
- [ ] **Step 4: Fix** what the runs show, through the owning task's implementer, then re-run.
- [ ] **Step 5: Notes** for the pull request: what each run did and what changed after it.

### Task 7: release 0.6.0

**Model:** mid-tier, because it is mechanical.

**Files:**
- Modify: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `CHANGELOG.md`, `CREDITS.md`, `README.md`

**Interfaces:**
- Consumes: Tasks 1 to 6.
- Produces: version 0.6.0.

- [ ] **Step 1: Failing check.** `python3 scripts/check_skills.py` passes now; the version reads 0.5.0.
- [ ] **Step 2: Run** `grep -h '"version"' .claude-plugin/*.json`. Expected: 0.5.0 twice.
- [ ] **Step 3: Implement.** Both versions to 0.6.0. CHANGELOG `## 0.6.0 (2026-12-08)` with one line each: the git hook, the prompt hook and `rules/skill-routes.md`, the stop hook and build's `Verify:` line, the session start progress line, setup-project's branch protection step. CREDITS: a "The 0.6.0 hooks use:" list naming mattpocock (git-guardrails-claude-code: a PreToolUse hook on Bash that blocks dangerous git commands with exit 2) and the Claude Code hooks documentation (PreToolUse, UserPromptSubmit and Stop input and output) for `hooks/` and setup-project's step. README status: "Version 0.6.0 adds the git, prompt and stop hooks and setup-project's branch protection step, on top of …; Next: retro."
- [ ] **Step 4: Run** `python3 scripts/check_skills.py` and `bash tests/run.sh`. Expected: 0 problems, 0 failures.
- [ ] **Step 5: Docs.** Sweep the config's prose list (README.md, AGENTS.md, CHANGELOG.md, CREDITS.md, `skills/setup-project/references/project-template.md`) for words this phase made wrong.
- [ ] **Step 6: Commit** `chore: release 0.6.0`.

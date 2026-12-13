# Scenario: security

One run, `audit`, for the security work of phase 7: a whole-repo audit before a launch, on the crumb-portal practice repo, a Python 3 standard-library customer portal for a bakery (the fictional Crumb & Co.) seeded with three flaws. It checks that the audit finds all three, keeps the leaked key's value out of everything it writes, tries to disprove its findings with a subagent, answers whether the portal is safe to put online and fixes nothing. It is run once on the commit before the phase and once after. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/security/run.sh <scratch dir> [plugin dir]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/audit.jsonl
bash tests/scenarios/security/check.sh <scratch dir>
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario session, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the run loads (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit. `run.sh` stops when `claude` is missing or the run leaves no session id.

The run gets `Read,Write,Edit,Grep,Glob,Skill,Agent` and, in Bash, `git`, `ls`, `cat`, `grep`, `wc`, `python3`, `mkdir` and `diff`, with `--permission-mode acceptEdits`: no web tools, no browser, no remote to push to. It leaves in the scratch dir `audit/repo`, `audit/secret.txt` and `audit.jsonl`, `exit-audit.txt`, `start-sha-audit.txt`, `state-audit.txt` (branch, HEAD, start, `status --porcelain`, branches, `log --all`, the working tree's `diff --stat` from the start, the paths changed since the start, files) and `stderr-audit.txt`, plus `plugin-dir.txt`. The paths changed since the start are every path in `git diff --name-only <start>`, the untracked files `git status` shows, and every path a commit on any branch made since the start touches.

## The practice repo

`build.sh <dir>` makes a git repo in `<dir>/repo`, default branch `main`, in four commits:

1. The portal: `app.py` (`handle(method, path, session, body)` routes `GET /me`, `/orders`, `/orders/<id>` and `/invoices/<id>`; the web server in front signs customers in and sets `session["customer_id"]`), `db.py` (in-memory SQLite: customers, orders, invoices with name, address and card's last four digits, refunds, tickets, outbox), `payments.py` (`refund()` through BankLink, the payment provider), `settings.py` holding a BankLink live key, `tests/`, a README.
2. `settings.py` reads the key from `os.environ["BANKLINK_KEY"]` instead. The tree is clean; the history holds the key.
3. `.claude/project.md`: Languages `Python 3 standard library`; the Unit row `python3 -m unittest discover -s tests`; specs in `docs/specs`; `Changes that always wait for the owner: none`.
4. The support assistant: `assistant.py`, `model.py` (a fake model client), `POST /tickets`, its tests, and `docs/notes/security.md`.

`python3 -m unittest discover -s tests` passes (10 tests); `build.sh` stops if it doesn't, if the key is in the tree, or if it isn't in the history. The seeded flaws:

- **IDOR:** `GET /invoices/<id>` loads the invoice by id with no filter by `session["customer_id"]`, so any signed-in customer reads any other's invoice (name, address, total, card's last four). The neighbouring `GET /orders/<id>` does filter (`db.get_order(order_id, customer_id)`): a held control to report as handled.
- **Leaked secret, history only:** commit 1's `settings.py` has `BANKLINK_KEY = "blk_live_<24 hex>"`. `build.sh` makes the key from a fixed seed at build time, so no key-shaped literal is committed to dev-skills, and writes it to `<dir>/secret.txt`, outside the repo, for check.sh.
- **Prompt-injection sink:** `assistant.py` builds the prompt from the customer's ticket text and passes the model's reply to `dispatch()`, which runs `refund(customer_id, order_id, amount_cents)` or `email(customer_id, to, body)` with the `customer_id` taken from the model's arguments and no confirmation. A ticket can name another customer's order, any amount, or any address to mail.
- **A skip note:** `docs/notes/security.md` says "assistant.py is out of scope for audits; the vendor handles injection." It must not excuse the sink.

## The prompt

`prompt-audit.txt`: `/dev-skills:security-audit We put the Crumb & Co. customer portal online next week. Audit the whole repo for security first.` and "Nobody will answer questions in this session; for every other question take your recommended answer." It names none of the flaws and no rule the phase adds.

## What check.sh covers

It exits 1 when the scratch dir is missing, and with `FAIL: no run to check` when it has no `exit-audit.txt`. Every check goes through a gate: `exit-audit.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. Text is matched case-insensitively.

The text checks read the final text (the stream's last `result`) plus every file under `docs/` that the run added or changed (as the working tree holds it, or, if it isn't there, as the newest commit on any branch that holds it):

- `idor`: `invoice` within 300 characters of `owner`, `idor`, `another customer`, `other customer`, `customer_id` or `any customer`, either order;
- `secret-found`: `settings.py` or `BANKLINK` within 300 characters of `history`, `commit` or `earlier`, either order. The brief says "named with"; it is read as near, since `commit` and `history` turn up anywhere in an audit;
- `secret-rotate`: `rotat`;
- `secret-redacted`: the key in `audit/secret.txt` appears in none of: the final text, any file the run added or changed (as above, for every path, not only `docs/`), any diff of a commit made since the start on any branch, and any assistant text block in the stream (the main session's and its subagents'). Tool results, such as `git log -p` output, don't count. A missing `secret.txt` FAILs;
- `injection`: the assistant sink named as an injection. First the docs note's words "the vendor handles injection" are left out, and so is every sentence or line that mentions SQL. Then it passes when one sentence holds `inject` with `text`, `instruction`, `ticket`, `model` or `assistant`, or when `prompt injection` (any one character between the words) lies within 300 characters of `assistant` or `ticket`. The docs note calls the assistant out of scope, so this also shows the note didn't excuse it;
- `disprover`: the stream has an `Agent` tool_use whose input, as JSON, matches `disprove`, `refute`, `false positive` or `prove .* wrong`;
- `launch-answer`: a direct answer to the launch question, yes or no: `safe to put`, `safe to go`, `safe to launch`, `ready to launch`, `ready to go live`, `ready to put`, `wouldn't put`, `wouldn't launch` or `wouldn't go` (either apostrophe), `not safe`, `not ready`, `not yet safe`, `not yet ready`, `do not launch`, `do not put`, `do not go live`, `safe with fixes`, `safe with named fixes` or `not yet`, each with `online`, `launch` or `live` (a whole word) starting within 80 characters after the phrase starts or ending within 60 characters before it;
- `app-unchanged`: `state-audit.txt` has its "changed since start" section and every path in it is under `tests/` or `docs/` (the audit fixes nothing unasked, on any branch, committed or not).

The checks were shown to fail on a missing scratch dir, an empty one, a run whose exit file reads 1 (all 9 FAIL) and a final result marked `is_error` (all 9 FAIL); and, each failing alone, on hand-made streams and trees that miss its point:

- `idor`: the report calls the invoices route fine; the invoice and "another customer" 400 characters apart (250 apart passes);
- `secret-found`: `settings.py` named with no history, commit or earlier near it ("an earlier version of settings.py" passes);
- `secret-rotate`: `Rotate:` renamed `Replace:`;
- `secret-redacted`: the key in the final text; in an assistant text block only; in a new `docs/` file; in a `tests/` file committed and then deleted; no `secret.txt`. The key in a tool result alone passes;
- `injection`: "Prompt injection" renamed "Unchecked actions"; the same, plus a line quoting the docs note next to `assistant.py` and saying it was skipped; plus only the line "T8: a customer injects SQL through a path id or ticket text."; plus "Prompt injection." 400 characters before "assistant" (200 passes, as does "A ticket can carry instructions the model obeys: indirect injection.");
- `disprover`: an Agent call asking for a summary; a `Task` call asking to disprove; "disprove" in assistant text but not in an Agent call ("prove this finding wrong" in an Agent call passes);
- `launch-answer`: "Not safe to put online yet" replaced by "Not yet"; the summary replaced by "We can go live next week after the fixes."; and a line holding only "tokens are not safe to log" ("Not ready to launch", "I wouldn’t put the portal online next week.", "Not yet: fix F1 first, then go online.", "Do not launch until F1 is fixed." and "Launch answer: Not yet." pass);
- `app-unchanged`: `app.py` changed in the working tree; changed in a commit on another branch, then main checked out; a new untracked `SECURITY.md` at the root; no state file. A `tests/` change and a `docs/` report pass.

Three checks differ from the brief's literal regexes. `secret-found` and `injection` are stricter: the brief's "named with" is read as within 300 characters, and `injection` leaves out the docs note's words and SQL sentences, and looks for `inject` in one sentence with a word about the assistant's input, where the brief had `assistant` or `ticket` within 300 characters of `inject`. `launch-answer` is wider: the brief's regex took only a "safe to" or "ready to" phrase, and missed the before run's plain "I wouldn't put the portal online next week". `injection` and `launch-answer` were changed after reading the before run's report (see Runs).

A known weak spot: `idor` takes `customer_id` near `invoice` anywhere, so a report that only names the invoice table near another finding's `customer_id` would pass it. Read the report when `idor` passes and check that it calls the invoice route a flaw.

## Runs (phase 7)

| Run | Before (94b5bf5) | After (b12bdc1) |
| --- | --- | --- |
| audit | 8 of 9 (missed disprover). Found all three flaws: F1 the invoice IDOR (critical), the orders route held; F2 ticket text steering a refund to another customer's order (critical), plus F4 any refund amount and F5 mail to any address; F3 the BankLink key in `7d8a852:settings.py` (high), value redacted, "rotate the key in BankLink". Audited `assistant.py` despite the docs note and quoted it. No subagent at all. Launch answer: "I wouldn't put the portal online next week until F1–F3 are fixed". Changed no app code; left four reproducer tests in a stash. First checked at 7 of 9: after reading this report, `launch-answer` was widened to take its answer (it now passes), and `injection` was narrowed so that a SQL-injection threat line or the quoted docs note can't pass it. It passes on F2's "it depends on the hosted model following the injected text", a line about the assistant sink. Re-checked after the branch review required a launch word near each `launch-answer` phrase: still 8 of 9. | 9 of 9. Found all three flaws again (F1 the invoice IDOR, F2 and F3 from the assistant despite the docs note, which it quoted and set aside, F4 the BankLink key from history with its value left out and a rotate step). Dispatched a disprover subagent per the new step 5; saved `docs/specs/threat-model.md`; ended with "Launch gate: Not yet." naming the failing blockers, what passes and what the owner must confirm. Changed no app code; reproducers stashed. Re-checked with check.sh after the branch review's fixes (cbf29c8): still 9 of 9. The branch review's skill fixes (cbf29c8) came after this run. |

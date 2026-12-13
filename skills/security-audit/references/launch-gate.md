# Launch gate

Read this when the audit is for a first public launch ("is it safe to put online?"), or when a launch is near and the owner asks for a final check. It answers with a verdict, not a list of worries. If a blocker fails, the answer says so plainly.

Check each blocker in the code and config, with `file:line`, or list it under `Not checked:` with what the owner must confirm. Never probe the live site to check one (house rules, Safety). Reading the owner's own shipped bundle as a downloaded file, or the owner's own public pages read-only and within robots.txt, is analysis, not a probe. See [build-artifacts.md](build-artifacts.md). With no shell, hand the owner each command (the history search, for one) and mark the result unverified until they paste it.

## Blockers

Any one failing stops the launch.

1. **Every private route needs sign-in.** Look for a route with no check, and for one reachable by an empty token, a missing header or an alternate path.
2. **Each route that returns or changes one account's data checks the owner in the query.** Read the highest-value ones in full.
3. **No secret in the repo, its history or the build.** Search history as well as the tree (with git and a shell). Each one found goes on the report's `Rotate:` list, by location and kind. Never use a found secret.
4. **Debug off.** No debug mode, verbose error pages, admin console or open metrics route on the production path.
5. **Default or empty keys are refused at startup.** An unchanged key is a known key. The safe idiom for this, cookie flags and rate limits is in [secure-defaults.md](secure-defaults.md).
6. **HTTPS everywhere, with no certificate checks turned off, and the session cookie flagged `Secure`, `HttpOnly` and `SameSite`.**
7. **A rate limit on sign-in, reset and code checks.** This is the one missing-limit case that is a finding.
8. **Backups exist and one has been restored.** A backup never restored is a hope. This is usually an owner fact, so ask or list it under `Not checked:`.
9. **A key, session or user can be revoked now,** by a step the owner can name. Slow revocation turns a leak into a breach.
10. **Error pages and responses leak nothing:** no stack trace, query, path or other account's data.

Also blockers when they apply: the database or an internal service is reachable from the internet with default credentials; an injection is reachable before sign-in; uploads are served from the app's own origin where they can run.

## Should fix soon

Missing security headers, CSRF protection on cookie-authenticated changes, CORS that reflects any origin with credentials, size and page limits, signature checks on inbound webhooks, personal data in logs, and a different answer for a known and an unknown email.

## Readiness

Ask these. Each unanswered one goes under `Not checked:`:

- Would you notice an attack now? Is anything alerting on sign-in failures, refused permissions or admin actions?
- Who holds users' data besides you, and what happens when one of them is breached?
- Does a visitor have a way to report a vulnerability to you?
- Who acts at night if a key leaks, and do they know the first step?

## Answer

End with one of three lines, then the reasons:

- **Safe to put online.** Say it without hedging when every blocker was checked and passes. Manufactured doubt is its own failure.
- **Safe with named fixes.** Only should-fix or owner-confirm items remain. A blocker that couldn't be checked also lands here at best: name it as something the owner must confirm before launch. List each fix and who does it.
- **Not yet.** Any failing blocker. Name the failing blockers first, one line each, with the smallest change that clears it.

Under it, list what is already fine and what the owner must confirm because the code can't show it.

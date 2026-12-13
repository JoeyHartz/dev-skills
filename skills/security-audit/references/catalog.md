# Threat catalog

Read this while building the threat model and while assessing each threat. It lists the bug shapes that recur, by class. Draw threats from the classes the target can reach; skip the rest. Each shape is a place to look, not a finding: a finding still needs a source, a sink, the missing control, an exploit request and a real entry point.

Each section maps to a report category: Access control → `access control`; Injection → `injection`; Sign-in and secrets → `access control` for sign-in, session and token flaws, `secrets` for leaked or hard-coded secrets; Crypto and keys → `data leak`; Audit trail → `privacy`; Data leaks → `data leak`; Business logic → `business logic`; Web boundary → `web boundary`; Agents and model output → `agent`. An export or erase gap is `privacy`.

## Access control

Usually the class with the highest impact in an app with more than one account.

- A route that reads or changes someone's data with no sign-in check or no permission check.
- An internal, admin, debug or test route served on the same host as the public one. Treat any route with no sign-in check as reachable by anyone.
- A test, fixture or seed route guarded only by a "not production" setting that can be switched on or bypassed. It is as severe as the action it exposes.
- An old version of a route kept next to a hardened new one. Compare the two: the same resource with different guards is the finding.
- A permission check that allows when no rule matches. Every resource type added later is silently open.
- A check that runs for some request methods and not others: HEAD or OPTIONS skipped, a method-override header or field honored without checking again.
- A lookup by an id from the request that doesn't also filter by the caller's account. Look for:
  - a record loaded by id, then used, with no owner or account filter;
  - a related id in a request body (owner, account, parent record) that is never checked against the caller's account, including one a form or serializer layer accepts by default without declaring it;
  - an extra action on a resource that loads records its own way instead of through the resource's scoped lookup;
  - ids that are not numbers: slugs, random ids, time-ordered ids, short share codes, signed tokens. Hard to guess is not the same as checked;
  - a bulk route that checks the first item or the parent and trusts the rest;
  - an export or "download all" route that skips the per-row filter the list page applies;
  - a graph API that checks the top-level query and not each nested resolver, so a related object loads unchecked;
  - a status code that differs by whether another account's record exists (200 against 404, 201 against 500). With sequential ids, telling which exist is the impact.
- Privilege escalation: a non-admin reaches an admin path, or a role check reads the role from the request instead of the session.
- A check written in create that update, partial update or a custom action doesn't repeat. Treat each method as its own entry point.
- A check that asks about the wrong resource: the route edits record A, but the protected thing is record B that A links to, and the check only asks about A.
- Mass assignment: a write that accepts every field, or a field list that looks careful but leaves an owner, account, role or status field writable.
- A stored config that holds a field the user can write (a URL, a header, a path) next to a secret the server decrypts. Follow it into the worker that reads it: that worker sends the secret where the user chose.

## Injection

- SQL built by joining strings around a value from the request, including queries for a second query language or a reporting store.
- SQL where a table, column or schema name comes from the request. Parameter binding doesn't protect names. One unquoted name among many quoted ones is the bug.
- A shell command built from a string that includes request input, or any run-a-command call with the shell turned on.
- Server-side request forgery: an outbound request to a URL from the request with no allowlist. Watch for followed redirects, DNS rebinding, and localhost or cloud metadata addresses. Name the control that actually stops it: when an egress proxy is the defense, a missing in-app check is not a finding unless this path skips the proxy. A worker or self-hosted path that skips the proxy is. Even behind the proxy, probing an attacker-controlled server or trusting its response is still in scope.
- Path traversal: a file path joined from a base and request input that can hold `..` or be absolute.
- Archive extraction that writes each entry's path without rejecting `..` or absolute paths.
- An XML parser that resolves external entities on uploaded or posted XML: sign-in assertions, SVG, imports, office documents.
- Request input rendered as a template, not just inside one.
- Cross-site scripting: user content written into a page through a raw-HTML sink, a "mark this safe" call, or Markdown rendered without sanitizing.
- Formula injection: user text in a CSV or spreadsheet export that starts with `=`, `+`, `-`, `@`, a tab or a carriage return.
- CR/LF injection: request input in a response header, an email header (subject, from, display name, reply-to) or a log line, with line breaks left in.
- A regular expression with nested or overlapping repeats run on request input. Worst before sign-in.
- Deserializing untrusted bytes with a format that can build arbitrary objects, or a loader that turns names in the data into classes.
- A row another user wrote, read back later, is a source: stored XSS and second-order injection start there.
- Argument injection with no shell: a value that starts with `-` becomes a flag of the tool being run. Safe: `--` before the value.
- A sanitizer configured to allow event attributes (`on*`), `<svg>` or `javascript:` links.

## Sign-in and secrets

- A credential, API key or signing key committed to the code.
- A default encryption or signing key with no startup check that refuses it in production. Anyone who doesn't override it runs with a known key.
- Tokens: the signature not checked or weakened, `alg: none` accepted, a public key accepted as a shared secret, audience, issuer or expiry not checked, a key id put into a file path or a query without escaping (an attacker sets it to pick a key they control), a key embedded in the token trusted.
- Passwords stored in plain text or with a fast or unsalted hash, or compared with `==` instead of a constant-time compare.
- API keys and personal tokens stored readable, not hashed.
- API tokens, share links and signed URLs with no scope check, a guessable value or no expiry.
- OAuth and OIDC:
  - the redirect URI matched by prefix or substring instead of exactly;
  - no `state`, or `state` not checked;
  - no PKCE on a public client;
  - an authorization code that works twice or for another client;
  - more scope granted at the token step than was asked for;
  - an account linked by an unverified email at the identity provider, so an attacker who registered the victim's email first takes the account.
- Email verification and password reset tokens that aren't random from a secure source, single-use, short-lived, and free of a found/not-found oracle. The token sits in the emailed link by design; the finding is the page that uses it leaking it onward: a GET that consumes it while the page loads third-party resources (so `Referer` carries it), or the token written to logs, analytics or error reports.
- Two-factor sign-in:
  - enrolling, disabling or resetting it without passing it first;
  - a code check with no attempt limit and lockout (here a missing rate limit is a finding);
  - recovery codes that work twice or are stored unhashed;
  - "remember this device" tokens with no scope or expiry.
- Sessions not ended on password change, email change, two-factor removal or "sign out everywhere"; a session id not rotated at sign-in; no way to end other sessions.
- A password reset that skips two-factor, or an email change that doesn't tell the old address and uses the new one before it is verified.
- A login or code check whose limit can be dodged: a client address read from a request header the caller sets, or many attempts aliased into one batched request.
- Signed webhooks: the signature compared with `==` when other controls are also weak, no timestamp or nonce so a signed request replays, the check off behind a setting that reaches production, or the secret writable by the same user who sends the webhook.

## Crypto and keys

Ask who holds each key, where it lives and how it is replaced, not only which algorithm is used.

- A key stored next to the data it protects (same database, config or repo). It protects nothing.
- A nonce or IV that is fixed, all zero or repeated, or a counter that resets. With a counter-style authenticated mode, one repeat can leak plaintext and allow forged messages.
- Encryption with no integrity check (a block mode with no MAC), or a hand-made construction: custom encryption, XOR, a home-made MAC.
- Stored ciphertext with no algorithm or key version beside it, so nothing can be rotated without a full re-encrypt.
- Keys in config files, logs, error reports or crash dumps; one key used for encryption, signing and sessions alike.
- TLS certificate checks turned off, often left from a staging problem. Name where: a client option, a flag, a trust-everything handler.
- A hand-built handshake or protocol: replay a message, send them out of order, force an older version, or use one message in another session. Each message must be tied to its session.
- Data not worth storing: raw card numbers, security codes, full ID numbers, third-party passwords in plain text.

## Data leaks

- Personal data, tokens or secrets written to logs, sent to an error reporter, or returned in error pages.
- A response that returns a whole stored object, or all fields but a denylist, so every field added later leaks. Safe: an explicit field list.
- A private response a shared cache or CDN can serve to another user: no `no-store`, or a cache key with no sign-in context.
- A secret in a URL query string that goes on to reach `Referer` sent to a third party, analytics, error reports or logs. OAuth `code` and `state` belong in the callback URL; the finding is when the callback page passes them on to one of those places.
- Session tokens kept in browser storage that scripts can read, where a reachable XSS can take them.
- OAuth tokens, integration credentials or webhook secrets stored unencrypted.
- Weak crypto: ECB mode, tokens minted from a non-cryptographic random source.

## Audit trail

- A sign-in, permission change, admin action, export or erase that leaves no record of who, what, which record, when and the outcome. Not a finding on its own: when the action has real impact and the repo shows no record anywhere, add a `For the review standards:` line.
- An audit entry that holds more than the actor and the record id. Credentials and personal data in logs are a Data leaks shape.
- Reading or exporting the audit log is not itself logged, or the people it records can edit it.

## Business logic

- A check-then-write race on a quota, a balance or a uniqueness rule, with no lock or database constraint. The same for account merge, invite accept, two-factor enrollment and account linking.
- Negative quantities, a zero divisor, an off-by-one in a permission boundary.
- A payment, invite accept or destructive action that works twice when the same request is sent twice.
- A multi-step flow where a request can jump to step N without step N-1.
- A list or export with no page-size cap, or one that returns everything when the size is missing.
- An upload decompressed with no size cap.
- Expensive work (a heavy regex, image decoding, a query, an outside call) done before sign-in.
- An outside call with no timeout on a path an attacker can trigger, with a target they choose. It holds every worker.

## Web boundary

- An open redirect: a `next`, `return_to` or redirect field not checked against an allowlist.
- A password reset or verification link built from the request's `Host` header with no allowlist; the same header in a cache key.
- A path-prefix denylist that misses the same route with or without a trailing slash, or with different case or encoding.
- CORS that reflects any origin with credentials allowed, accepts the `null` origin, or matches subdomains with an unanchored pattern.
- A state-changing route exempt from CSRF protection with nothing in its place.
- A session cookie without `Secure`, `HttpOnly` or `SameSite`, when a flaw makes it matter (see the chain line below).
- Missing headers and cookie flags together with a real flaw: no `HttpOnly` plus an XSS, or no `Secure` plus a downgrade path, is a chain. Rate the chain.
- Uploads served from the app's own origin: an uploaded HTML or SVG file runs with the app's access. Safe: a separate origin, or `Content-Disposition: attachment` with `nosniff`.
- A `postMessage` handler that doesn't check the sender's origin, or checks it with a substring or suffix match.
- A WebSocket upgrade that doesn't check the session and the origin.
- A DNS record in the repo that points at a third-party service the project no longer holds.

## Agents and model output

An agent with private data, untrusted content in its context, and a way to act outside (tool calls, network, side effects) is one injected instruction away from leaking. Audit with those three in mind.

- List every untrusted source that reaches the model: user input, tool and fetched content, retrieved documents anyone can write, the agent's own memory and summaries, tool descriptions and schemas from third-party tool servers, file names, error messages, commit messages and pull request titles.
- A tool that runs with a shared service credential instead of the user's own rights.
- A tool that takes an id (project, user, record) and doesn't check on the server that the user may use it.
- A table per model tool: what it can do, whether it can be undone, and the worst call if the model is fully controlled. Finish the sentence "if an attacker fully controls this model's output, they can ___"; any answer about other accounts, money or code is the finding.
- A tool that takes the acting user from its arguments and not from the session.
- A destructive or outward action (delete, send email, post, transfer, publish, write query) with no fresh confirmation from the user in the interface. The model saying the user agreed is not consent.
- Tool input not validated on the server like a public route's input.
- Injection paths worth a finding: injected text that triggers a tool call with side effects, or leaks data through an auto-loaded image URL, a link unfurl, a fetch tool or a webhook target.
- Model output rendered as raw HTML, SVG or iframes; links with `javascript:`, `data:` or `vbscript:` schemes; output passed to a shell, a query, a template, an eval or a redirect.
- A sandbox that runs user or model code without a separate user, without default-deny egress (blocking metadata, loopback and internal ranges), with host paths mounted, with no CPU, memory, time or disk limits, with secrets in its environment or image, or shared between users.
- Agent memory written from untrusted content that later affects permissions, the system prompt or the tool list.
- A secret placed in a system prompt or tool definition.
- A third-party tool server whose version isn't pinned, or whose transport forwards the user's cookies or tokens.

## Not a finding

- "Consider adding input validation" with no bypass.
- "This function is complex and could have bugs."
- A dangerous call whose input is a constant.
- Input the platform already protects (typed fields, bound parameters, auto-escaping templates), unless this code bypasses the protection.
- A missing rate limit, firewall, monitoring or other defense-in-depth control. The one exception is a code or password check that can be brute-forced.
- Missing security headers with no exploit chain.
- Missing hardening with no chain: a setting that limits the damage after some other flaw (a non-root user, a resource limit, a network policy, encryption at rest) but opens nothing by itself. A stack file that calls a shape hardening means this; add a `For the review standards:` line instead, as attack-surface.md does for unused code.
- A library upgrade with no CVE that affects the way the library is used here.
- Dead code, code behind a feature flag that is off for everyone, and code no route or task reaches.
- "Prompt injection is possible" with no sink that turns it into data leaving, an unauthorized action or a privilege change.
- An agent tricked into being unhelpful, refusing, or saying something off-brand.
- "Add a human confirmation" as a general idea, when no destructive action runs unconfirmed today.
- Model mistakes or poor output called a security issue.
- Anything you wouldn't stake your name on as a real bug.

## Severity

- **Critical:** remote code execution before sign-in; reading or writing another account's data; taking over any account; leaking personal data in bulk; escaping an agent sandbox to the host; injected text that drives a destructive tool call across accounts without confirmation.
- **High:** remote code execution after sign-in; another account's sensitive record readable by id; SQL injection; privilege escalation to admin; a sign-in bypass; an agent tool that accepts another account's ids; injected text that leaks the conversation through auto-loaded output.
- **Medium:** stored XSS; server-side request forgery reaching the internal network, including from a sandbox; sensitive data shown to other signed-in users; CSRF on an important change; a sign-in token in logs; an agent service credential wider than it needs.
- **Low:** reflected XSS that needs the victim to follow a crafted link; a verbose error message; a sign-in or reset form that answers differently for a known email, so anyone can list which emails have accounts; a sandbox missing a limit that isn't load-bearing while the others hold.

Severity and confidence are separate: a Low can be 5/5 and a Critical 3/5. When torn between two levels, pick the lower and say why. Rate a read-only flaw by what the live store holds, not the sample data in the repo: a read-only injection still reaches every table the app can read. When the live store can't be seen, say so under `Not checked:` and use confidence 4/5.

## Confidence

- **5/5:** traced end to end in the code; you can name the exact input and the exact wrong outcome.
- **4/5:** the code path is verified, but one fact outside the repo (deploy setup, network layout, where a credential comes from) decides the impact.
- **3/5:** the code reads clearly, but reachability or impact depends on something not verified.
- **2/5:** plausible from reading, not traced to a caller.
- **1/5:** a guess for the author to check.

Drop anything below 3/5.

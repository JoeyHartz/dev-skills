# Cloudflare Workers catalog

Read with catalog.md; this file adds what is specific to Cloudflare Workers.

## Access control

- KV or R2 keys, or D1 row ids, taken from request input: `env.FILES.get(url.pathname.slice(1))`. Anyone reads or writes any key. Safe: a key that starts with the account id from the verified session, such as `` `${session.accountId}/${name}` ``, never an account id from the request. Look for `get`, `put`, `delete` and `list({ prefix })` calls with a key or prefix from the URL, the body or a header, and D1 queries by id with no account filter.
- A Durable Object reached by a name or id from the request: `env.ROOMS.idFromName(params.room)`. The object has no caller check of its own; it trusts the Worker that got the stub. Safe: check that the signed-in user may use that object before `get()`. Look for `idFromName` or `idFromString` with request input and no check above it.
- Cron, queue and Durable Object work also exposed through the fetch handler, such as a `/run-job` path that calls the same code as `scheduled()`. The schedule can't be called from outside, but the path can. Queue consumers trust every message, and any Worker with a producer binding can send one. Safe: no fetch path for job code, or one behind the same sign-in and permission check as the action it runs; and a consumer that loads each id in the message and checks it belongs to the account the message names before acting. Look for a path that triggers job code with no sign-in check, and for queue handlers that act on ids in the message without checking them.
- `workers.dev` and preview URLs left on beside a protected custom domain. Access or a route rule on the domain doesn't cover them. Safe: `workers_dev = false` and `preview_urls = false` in the Wrangler config, or the same check inside the Worker. Look for a Worker that relies on Access or a zone rule and doesn't turn those URLs off.
- Cloudflare Access checked by the presence of `Cf-Access-Jwt-Assertion` or by reading `Cf-Access-Authenticated-User-Email`. Both are plain headers on any path Access doesn't cover. Safe: verify the JWT's signature against the team's certs at `https://<team>.cloudflareaccess.com/cdn-cgi/access/certs`, and check its `aud` and `iss`. Look for header reads with no signature check.

## Injection

- D1 queries built with template strings: ``env.DB.prepare(`... WHERE id = ${id}`)``. Safe: `env.DB.prepare("... WHERE id = ?").bind(id)`. `env.DB.exec()` runs raw SQL and takes no bindings. Names can't be bound; use an allowlist. Look for `${` inside `prepare(` and for `exec(` with anything but a constant.
- `fetch()` to a URL from the request. It reaches any public host, including your own origins and admin APIs that trust Cloudflare's addresses. Forwarding the incoming request (`fetch(url, request)`) also sends its cookies and `Authorization` header there. A service binding (`env.API.fetch()`) trusts every call, so a user-chosen path passed to it reaches every route of that service. Safe: an allowlist of hosts, a new request with only the headers needed, and a fixed path set for service bindings. Look for `fetch(` and `.fetch(` with a URL or path from the request.
- `HTMLRewriter` with `{ html: true }`. `append`, `prepend`, `before`, `after`, `replace` and `setInnerContent` escape text by default; with that option they insert raw HTML. `setAttribute("href", value)` with a user URL lets `javascript:` through. Safe: leave `html` off for user text, and allow only `http:` and `https:` URLs in attributes. Look for the option on user text, and for URLs set without a scheme check.

## Sign-in and secrets

- Secrets in `vars` in the Wrangler config, or a committed `.dev.vars`. `vars` are plain text in the repo and the dashboard. Safe: `wrangler secret put`, and `.dev.vars` in `.gitignore`. Look for keys, tokens and passwords under `vars` or `[vars]`.
- Secrets compared with `===`. Safe: hash both values with SHA-256 through `crypto.subtle.digest()`, then compare the two digests with `crypto.subtle.timingSafeEqual()`. The digests always have the same length, so nothing returns early and leaks the length. Look for `===` or `!==` on a token, a signature or an API key.

## Data leaks

- The Cache API storing a signed-in response under a shared key. `caches.default` keys on the URL, and the Cache API doesn't split entries by `Vary: Cookie`. It never stores a response with `Set-Cookie`, so the risk is a signed-in page sent without one, with it removed before `cache.put()`, or marked `Cache-Control: private=Set-Cookie`, which drops the header and caches the body. The next visitor gets the first user's page. Safe: don't cache responses that depend on the session, or put the account in the cache key. Look for `cache.put()` after code that reads a cookie or an `Authorization` header, and for `private=Set-Cookie`.

## Web boundary

- Trusting `X-Forwarded-For`, `X-Forwarded-Host` or `X-Real-IP`. The client sets them. Safe: `CF-Connecting-IP` for the client's address, which Cloudflare sets on requests from the internet, and the request URL's host. Look for these headers in rate limits, allowlists, logs and links built for emails.
- CORS that copies the `Origin` header into `Access-Control-Allow-Origin` with `Access-Control-Allow-Credentials: true`. Any site then reads signed-in responses. Safe: an exact allowlist. Look for `request.headers.get("Origin")` written back into the response.

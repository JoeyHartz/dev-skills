# Secure defaults

Read this while writing or changing a route, query, sign-in step, upload, shell call, outbound request or secret. Each line is the safe pattern to reach for first, with its reason. Where a better way fits the case, take it and say why. An audit uses the same lines as the control to look for: [catalog.md](catalog.md) lists what goes wrong without each.

## Access

- **Put the owner check inside the query, using the account from the session.** A wrong id is then simply not found. Load-then-check and an owner id from the request both get forgotten on some path.
- **Do the same on writes, and on every link in a chain.** Update and delete paths are the ones that get missed. A child record needs its parent checked as well.
- **Enforce the account filter in one place (a scoped base query, row-level rules)** so forgetting it fails closed instead of open.
- **Take the acting identity from the verified session only.** A body field, header or query value is the caller's claim.
- **Deny by default for a new route, field or role.** Open it on purpose. A missing rule that allows turns every later addition into a hole.
- **Allowlist the fields a client may write.** A raw body into a model lets the caller set role, owner or status.
- **Return an explicit list of fields,** not the stored object. An eager relation leaks a hash or another person's email.

## Input reaching a sink

- **Bind parameters in every query.** A table, column or sort name can't be bound, so map it through a fixed list.
- **Pass a command and its argument list, not a shell string.** With no shell there is nothing to inject into. Put `--` before a name that came from outside so it can't become a flag.
- **Resolve a file path, then check it stays inside its base directory.** Generate the stored name yourself rather than trust the uploaded one.
- **Send outbound requests only to hosts on an allowlist.** With none possible, allow `https` only, refuse loopback, link-local, private and metadata addresses, and check again after every redirect, since the second hop can be internal.
- **Let the template or framework escape output.** A raw-HTML sink needs a maintained sanitizer and a stated reason. Check the scheme of any link built from input.
- **Use the safe loader for untrusted data,** and turn off external entities in XML. Loaders that build arbitrary objects run the sender's code.
- **Validate at the boundary with a schema, and allow what is permitted** instead of listing what is not.

## Sign-in and sessions

- **Hash passwords with a slow, salted function made for it** (for example argon2id or scrypt). A fast hash is cracked offline in hours.
- **Draw tokens, reset codes and ids from the platform's secure random source.** A timestamp or ordinary random call is guessable.
- **Compare secrets in constant time.** A normal comparison leaks how much matched.
- **Verify a token's signature, pin its algorithm, and check expiry, issuer and audience.**
- **Set `Secure`, `HttpOnly` and `SameSite` on the session cookie, and rotate the session at sign-in.** A fixed id can be planted.
- **Rate-limit sign-in, reset and code checks by account and by address,** and answer the same for a known and an unknown account.
- **Build reset links from configured hosts,** never the request's `Host` header.

## Secrets

- **Read secrets from the environment or a secret store, never from the repo.** A committed secret is in history for good, so it must be rotated. Editing the file doesn't fix it.
- **Never log a token, header, password or whole request body.** Logs travel further than the database does.
- **Treat a value that ships to the browser as public.** Build-time public variables are in every visitor's bundle.
- **Refuse default or empty keys at startup in production.** A key nobody changed is a known key.
- **Give a credential only the scope its job needs, and list what it reaches before widening it.** A restriction that another path around it defeats is worse than none, because people trust it.

## Limits and failure

- **Cap page size, upload size and type, body size and loop length; rate-limit costly work.** Unbounded input is a cost and availability bug.
- **Send the client a generic error and the log the detail.** A stack trace or query tells an attacker what to try next.
- **Log sign-in failures, refused permissions and admin actions with who, what and when.** They are what an incident needs.
- **Keep the protections the platform gives you.** Turning off certificate checks, CSRF protection or a lint rule to make something work is almost always the wrong fix. When it is needed, scope it narrowly and write why it is safe there.
- **Say so when you can't see how the account reaches the code.** A guess at ownership ships a hole; a question doesn't.

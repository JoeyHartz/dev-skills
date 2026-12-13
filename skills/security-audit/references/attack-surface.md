# Attack surface

Read this at step 1 when the target is a whole repo or a large area. A big target can't be read evenly, and an attacker doesn't read it evenly either: they start where the code is easiest to reach. Split the target by who reaches each part and how, rank the parts, and audit from the top.

## 1. Split by who reaches the code

Sort the code into parts by the first actor who can reach it:

- **Anyone, before sign-in:** public routes and pages, the sign-in, sign-up and reset flows themselves, inbound webhooks, file and form parsers, anything a link preview or crawler triggers.
- **Any signed-in user:** routes behind sign-in with no role check, and everything that takes an id.
- **A role or an admin:** admin pages, operator tools, internal APIs on the same host.
- **Another system:** queue consumers, scheduled jobs, integrations, callbacks from a provider.
- **Content a model reads:** tickets, emails, documents, web pages or tool output that reaches an agent.
- **The build and the release:** dependencies, CI config, deploy files ([supply-chain.md](supply-chain.md)).

Split finest where the code is most exposed: each public route or parser is its own part; a block of admin pages can be one.

## 2. Rank the parts

Rank each part by how early an attacker reaches it, times how much can go wrong inside it:

- **Reach:** no sign-in and no victim action is earliest; then any account; then a victim's click; then a role or admin.
- **Complexity:** parsers, decoders, file handling, hand-built protocols, permission logic and anything that builds a query or a command rank high; plain reads and writes through the framework rank low.

Audit from the top of the ranking. The ten threats SKILL.md step 1 keeps come mostly from the top parts.

## 3. Look for code that is on but unused

A feature, route, debug page, sample handler or plugin that is on by default but the project doesn't use is attack surface with no benefit. Turning it off removes bugs in it that nobody has found yet. List it under `For the review standards:` as a suggestion (`<feature> stays off unless the project uses it.`), not as a finding, unless it meets SKILL.md step 4's rules for a finding on its own.

## 4. Look for risky settings together

Some settings are safe alone and unsafe together: anonymous access on next to a default admin account, any origin allowed with credentials, debug output on a public bind, a permissive upload type served from the app's own origin. Read the shipped config (not only the code defaults) for combinations like these, and trace each one you find like any other threat.

## 5. Record what you skipped

List each part you didn't audit under `Not checked:`, with a one-line reason: vendored code, generated code, tests only, out of time, or ranked too low. A skipped part with no reason looks like a part that was checked.

A short table helps the report:

```
| Part | Who reaches it | Reach | Complexity | Audited? |
| --- | --- | --- | --- | --- |
| POST /import (file parser) | anyone | before sign-in | high | yes: T1, T2 |
| vendor/ | — | — | — | no: vendored, upstream's to fix |
```

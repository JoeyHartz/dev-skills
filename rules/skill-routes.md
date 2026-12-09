# Skill routes

The prompt hook reads this table. When a prompt contains one of a row's words, the hook tells the agent to call that row's skill first. The first matching row wins. Words match whole words, with case ignored. Add a row to route a new kind of request.

| Kind | Skill | Words |
| --- | --- | --- |
| a security audit | `security-audit` | security audit, security review, threat model, vulnerability, vulnerabilities, security hole, exploit, xss, sql injection, idor |
| a release | `ship` | ship it, release, merge the pull request, open a pull request, open a pr, bump the version, cut a release |
| a bug | `debugging` | bug, broken, crash, crashes, error, fails, failing, failed, doesn't work, not working, regression, flaky, slow |
| a plan | `plan` | plan the, write a plan, break it into tasks, break this into tasks, phase plan |
| a domain docs change | `domain-docs` | glossary, decision record, decision records, adr, adrs, invariant, invariants, locked decision, locked decisions, tried already, tried-already |
| a living docs update | `living-docs` | living docs, stale entry, stale entries, orphan entry, orphan entries, docs coverage, restamp, code note, code notes, agent reference |
| a prototype | `prototype` | prototype, prototypes, prototype it, mock up, mockup, mockups, wireframe, try a few layouts, layout options |
| a new idea | `shape` | idea, new feature, what if, i want to add, let's add, could we add, spec, brief, grill me |

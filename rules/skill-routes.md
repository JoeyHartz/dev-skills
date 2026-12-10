# Skill routes

The prompt hook reads this table. When a prompt contains one of a row's words, the hook tells the agent to call that row's skill first. The first matching row wins. Words match whole words, with case ignored. Add a row to route a new kind of request.

| Kind | Skill | Words |
| --- | --- | --- |
| a skill change | `writing-skills` | write a skill, writing a skill, write a new skill, edit the skill, tighten the skill, the skill's description, writing skills |
| a security audit | `security-audit` | security audit, security review, threat model, vulnerability, vulnerabilities, security hole, exploit, xss, sql injection, idor, prototype pollution |
| a release | `ship` | ship it, release, merge the pull request, open a pull request, open a pr, bump the version, cut a release |
| a copy change | `voice` | wording, reword, rewording, user-facing copy, microcopy, voice and tone, error message wording, button label, button labels, copy deck |
| a bug | `debugging` | bug, broken, crash, crashes, error, fails, failing, failed, doesn't work, not working, regression, flaky, slow |
| a plan | `plan` | plan the, write a plan, break it into tasks, break this into tasks, phase plan |
| a domain docs change | `domain-docs` | glossary, decision record, decision records, adr, adrs, invariant, invariants, locked decision, locked decisions, tried already, tried-already |
| a living docs update | `living-docs` | living docs, stale entry, stale entries, orphan entry, orphan entries, docs coverage, restamp, code note, code notes, agent reference |
| a prototype | `prototype` | prototype it, prototype this, prototype the, prototype a, prototype some, prototyping the, mock up a, mock up some, a mock-up of, a mockup of, try a few layouts, show me a few layouts, a few layout options, layout variants |
| an accessibility audit | `accessibility` | accessibility audit, accessibility review, accessibility check, accessibility target, accessibility baseline, a11y audit, a11y check, wcag |
| a design job | `design` | set up the design file, set up a design file, update the design file, write the design file, design tokens, token deck, design critique, critique the variants, critique these variants, critique the prototype, critique this screen, critique the screen, grill me on the users, the users for this screen, hard-coded colours, hard-coded colors |
| a new idea | `shape` | idea, new feature, what if, i want to add, let's add, could we add, spec, brief, grill me |

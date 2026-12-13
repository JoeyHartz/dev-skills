# Technology choice

Read this when choosing or adding a database, queue, cache, library or other technology.

Extend what the project already runs by default: each new technology brings its own backups, upgrades, monitoring, failure modes and skills to operate it for as long as it runs.

## Four questions before anything new

1. What can the current stack not do here, specifically, with numbers where there are any? "Scale", "cleaner" and "future-proof" are not answers.
2. What is the cheapest extension of the current stack that would do it: a column, an index, a table used as a queue, a job, a setting?
3. What does it cost to run over years: backups and restore, upgrades and breaking changes, monitoring, the knowledge to operate it?
4. Who fixes it when it breaks at night? With no answer, the current stack wins.

## Adding a library

- **Follow the house rules' order:** reuse what the codebase has, then the platform, then an installed dependency, then a new one.
- **Check upkeep, size and licence:** recent releases, issues answered, more than one maintainer; its size and its transitive dependencies; a licence compatible with the project's.
- **One deal-breaker outweighs any total score:** an incompatible licence, an abandoned project, a known unpatched vulnerability. A weighted total hides a disqualifier behind strong points elsewhere.

## Choosing a stack

- **Weigh the team's familiarity, the cost of migrating, and lock-in (the cost of leaving), not features alone.** A feature list says what is possible; familiarity and migration cost decide what it takes to get there and back.

## The verdict

End with one of three, and record it in the design's decisions table:

- **Adopt**, with the open risks.
- **Adopt with conditions:** what must be true first, such as a measured ceiling, a small trial, or a named person to run it.
- **Stick** with the current stack, naming the extension that does the job.

Add the evidence that would change the verdict, so the choice can be reopened on a signal rather than a preference.

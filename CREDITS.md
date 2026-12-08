# Credits

dev-skills adapts ideas and wording from these projects, each under the MIT License. Each skill that copies material lists its sources at the end of its own credits section as it is added.

| Project | Copyright | What dev-skills takes |
| --- | --- | --- |
| [PostHog](https://github.com/PostHog/posthog) (outside `ee/`) | PostHog Inc. | Test value gate, review validator, path-scoped rules, enforcement tags, untrusted-text rules, ratchet baselines |
| [ponytail](https://github.com/DietrichGebert/ponytail) | Dietrich Gebert | Smallest-complete-change rules, the `shortcut:` marker, injecting rules into subagents |
| [superpowers](https://github.com/obra/superpowers) | Jesse Vincent | Evidence before claims, planning and subagent-driven build, skill-testing method, session-start hook pattern |
| [mattpocock/skills](https://github.com/mattpocock/skills) | Matt Pocock | Per-repo setup config, grilling, specs and slices, domain glossary and ADRs, writing for agents |

The foundation release uses:

- `rules/house-rules.md`: ponytail (smallest change, never-cut list, `shortcut:` marker, closing risk line), superpowers (evidence before claims), PostHog (untrusted text, comments say why).
- `hooks/`: superpowers (session start) and ponytail (subagent start).
- `skills/setup-project/`: mattpocock (setup-matt-pocock-skills: explore, then ask with a recommended answer).

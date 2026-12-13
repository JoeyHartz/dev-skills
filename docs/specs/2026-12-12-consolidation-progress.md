# Plugin consolidation: progress

Brief: docs/specs/2026-12-12-consolidation-design.md

Read the whole log before planning a phase. Entries are oldest first. Each phase reads the last entry's "For the next phase" before anything else, and the code as built before trusting any plan written earlier.

## Phase 1: Source map

- Date: 2026-12-13
- Pull request: pending
- Status: DONE

### Shipped

- `docs/specs/2026-12-12-consolidation-source-map.md`: one row per skill, agent, command and hook in the 31 sources and in dev-skills (539 rows), each with a verdict, a target and a phase. It also covers the conflicts with a recommended side, the new skills (`architecture`, `prose`), no renames or removals, a trigger check against the 11 kept-separate plugins, a target of 21 skills, the app-mode gaps, and a recommended answer to each Open question.
- `tests/scenarios/consolidation/sources.txt` pins each source to the commit read, and `map_inventory.py` lists every part and checks the map has exactly one row per part (`check` reports 539 parts, 0 problems).
- Nothing the plugin ships changed; no version bump.

### Rulings

- Ruling: sources are read at the installed version where a tag exists (megapowers v0.34.0, mattpocock-skills v1.2.3, supermatt v0.22.0, zizi-skills v0.5.0, securitymaxxing v0.2.1, humanizer-blader v3.1.0, seo-aeo-geo-ultimate v3.3.0), else at the default branch — the brief names parts by the installed version, and megapowers' HEAD dropped deny-destructive, doctor and memory-hygiene — a newer idea may be missed; the pins make it easy to check.
- Ruling: four sources had no tag for the installed version and were read newer (ui-ux-behaves 1.7.0, reverse-engineering 2.2.11, unslop 1.8.5, anti-ai-writing 2.3.0) — no other copy was reachable — phase 12 compares their rows with the installed copies.
- Ruling: a part is what the plugin ships (plugin.json lists, else the default folders); repo-maintenance skills under `.agents/`, `docs/` or `in-progress/` and unlisted command folders get no row — the owner turns off the installed plugin — a few unshipped ideas go unread.
- Ruling: one hook row per event and matcher in hooks.json; a `|` in a matcher is written `\|` and the checker splits cells only on unescaped pipes — Claude Code runs hooks by event and matcher — none.
- Ruling: zizi-skills v0.5.0 is one plugin; its later split into awna-* plugins is noted in the map — the installed copy is v0.5.0 — none.
- Ruling: the map adds a Worth taking column to the brief's columns — later phases take their rows without rereading sources — a wider file.
- Ruling: reading went to 19 subagents (18 source slices plus dev-skills), the cross-source sections to one synthesis subagent; the controller assembled the map from their files and checked each rows file's columns and vocabulary — the phase writes one document — a misjudged verdict reaches the owner's review, the next gate anyway.
- Ruling: the whole-map review was a fresh reviewer, not the review skill's code lenses; it found 0 Must, 10 Should and 8 Nice findings, all fixed in one round — the change is a document — none.
- Ruling: the map recommends splitting phases 6, 7 and 8 into two sessions each and moving the house-rules additions to phase 2; both are recommendations for the owner, not changes to the brief — the brief's phases are the owner's — later phases follow whatever the owner approves.
- Ruling: CHANGELOG gets an Unreleased line and no version bump — nothing users see changed — none.

### Parked or left over

- The owner's review of the map (Decision 6): approve or change the verdicts, the two new skills, no renames or removals, the house-rules additions, the phase splits, and the four Open question answers.

### For the next phase

- Read the map's Summary, the owner's answers recorded in it, and only the rows whose Phase is yours. Worth taking is a summary; write each rule as a default with its reason, and credit it in CREDITS.md when it lands.
- Re-clone sources at the commits in `tests/scenarios/consolidation/sources.txt` (claude-security: the installed copy) to read a row's source in full; `map_inventory.py list <sources dir>` names each part's file.
- Phase 2 now also carries five house-rules rows (megapowers safe-effects, agent-protocols and zizi source-driven-development, agent-protocols karpathy-guidelines, supermatt dependency-vetting); house-rules changes need the trigger evals (evals/README.md).
- design, prototype and design's system reference point at the external frontend-design plugin today; phase 8 absorbs it and removes those pointers (Anti-goal 5).

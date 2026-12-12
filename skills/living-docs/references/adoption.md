# Adopting living docs

Read this when the person asks to start living docs in a repo, or when the project has no writing guide and a step needs the default shapes. It gives a recommendation on where to start, the build order, the default shapes, and the eight problems the first system ran into.

The project's own writing guide wins. These defaults apply only to a part you create; a part that exists keeps its shape and gets the same facts.

## Start light

Recommend light docs first: a README that says what the project is and how to run and test it, a short note per module or folder that isn't obvious from its names, and comments that say why. They cost little, an agent keeps them true with living-docs' prose sweep, and they are enough for most new and small projects. List them in the config's `Developer reference` and `Prose that no check covers`.

Hash-stamped entries pay off when the codebase is large, many people (or agents) read the docs instead of the code, and drift has already hurt. They are a real build (an indexer, a coverage report, stamping) and a cost on every change after. The owner can also take only part: entries for one folder, no facts, strict off.

## Starting hash-stamped docs

Living docs are new code in the owner's repo. Ask before building any of it, and agree which folders are in scope, where entries live, and the first slice; the shape skill helps settle that.

Build in this order. Each part works before the next one starts.

1. **Index units.** One extractor per language in the config's languages. Each reads one file and prints its named units as `{name, kind, start, end}` records, lines counted from 1, end included. The index command lists the tracked files in scope, minus `Exclude from coverage`, runs the right extractor on each, and gives every unit its id `<file>#<name>` and its hash. A second unit with the same name in one file gets `~2`. A text file with no named units, such as styles, settings or data, is a unit of its own, with the file path as its id. Binary and asset files go in `Exclude from coverage`; a project's own guide may cover them with a glob instead.
2. **Hash rule.** Use the default below unless the project already has one.
3. **Entries.** One entry per unit, carrying its id and the hash it was checked against. Write an entry only after reading the unit, the units it calls and the places that call it. Entries show code through one shared excerpt helper that pulls it in by unit id, and the docs check fails on a missing anchor or a broken link.
4. **Coverage report.** It compares the index with the entries and lists three problems: missing (a unit with no entry), orphan (an entry whose unit is gone) and stale (an entry whose hash differs from the unit's). Its last line gives the percentage of in-scope files and units with an entry. Start with strict off: it lists the problems and passes. Strict on fails on any of them and on a stale code note. One file sets strict.
5. **Stamp.** The stamp command takes a page and sets each entry's hash on it to its unit's current hash, printing `stamped` or `unchanged`. Before it runs, the coverage report lists the page's stale units and each one is re-read. A new setup's command may also take unit ids, so it stamps only those. A stamp means "I re-read this unit and the entry matches", not "I rewrote it".
6. **Facts.** One facts file per source file, keyed by unit name. A check rejects an unknown field or kind, and a call to an id the index lacks. "Called by", the data index and the trigger index are worked out from every unit's facts and never written by hand.
7. **Code notes.** One list of notes, with a command that stamps one note by id. A note whose unit changed since its hash is stale, and fails strict like a stale entry. A note whose unit is gone is an orphan.
8. **Agent reference.** Generated from the entries' summaries, the facts and the notes, with no line numbers or hashes, so a code change alone leaves it as it is. It opens by saying coverage is partial: a unit missing from it may still exist, so grep before trusting an absence. A check mode fails when the committed copy differs from what the command would write.

The first slice is one folder. Index the whole repo, but write entries, facts and notes for that folder only, then widen it folder by folder. Turn strict on when coverage reaches 100% of in-scope files and units; from then on the docs check runs in CI.

Fill the config's `Living docs` lines as each part lands: `Writing guide`, `Entries`, `Facts`, `Code notes`, `Index units`, `Coverage report`, `Strict`, `Stamp a checked page`, `Stamp a code note`, `Regenerate agent docs`, `Docs check`, `Unit extractors`, `Exclude from coverage`. Add the paths no hash covers to `Prose that no check covers`, and the agent reference to `Generated files, never edited by hand`. Ask the owner to run `/dev-skills:setup-project`, or write the lines with their yes. Leave out the lines for parts not built.

## Default shapes

**Entry marker.** An HTML comment above each entry's heading:

```
<!-- unit: <file>#<name> hash: <hash> -->
```

**Hash.** The first 10 hex characters of SHA-256 over the unit's lines, each with trailing whitespace removed, joined with `\n`. Lines come from the extractor's `start` and `end`; a file-level unit hashes the whole file.

**Facts.** Every field is optional. An empty set means "checked, nothing to record"; a unit with no facts at all is reported apart from coverage.

| Field | Holds |
| --- | --- |
| `triggers` | What makes it run, as `{ kind, name, note? }`. |
| `calls` | Units in this repo it calls, as unit ids. |
| `reads` | Data it reads, as `{ kind, name, note? }`. |
| `writes` | Data it writes, as `{ kind, name, note? }`. |
| `sends` | What leaves it, as `{ kind, name, note? }`. |
| `assumes` | What it takes as true and does not check, one sentence each. |

Kinds are generic categories. The project maps its own words onto them in its writing guide, and may add more.

- Trigger kinds: `call` (code outside any unit calls it), `route` (a request path), `event` (a hook, signal or interface event), `schedule` (a timer or scheduled job), `cli` (a command line), `workflow` (a CI trigger or job dependency), `test` (a test runner), `page-load` (a page or screen being drawn), `file-load` (the file being loaded).
- Data kinds: `table`, `record`, `setting`, `cache`, `file`, `request`, `cookie`, `session`, `env`, `global`, `other`.
- Send kinds: `email`, `http`, `redirect`, `response`, `header`, `output`, `event`, `log`, `other`.

A unit called by another unit is recorded in the caller's `calls`, never as a trigger. Name data exactly as the code does.

**Code notes.** One list. Each note has:

- `id`: a short slug that never changes.
- `unit`: the unit id.
- `hash`: the unit's hash when the note was written or last stamped.
- `kind`: `bug`, `security`, `text-mismatch` (words people read), `comment-mismatch` (a comment in the code), `dead-code`, `performance` or `question`.
- `status`: `open` (not decided), `intended` (the owner says it is meant) or `fixed`. Open and intended notes show beside the unit's entry; fixed ones stay in the agent reference as history.
- `summary`: one sentence saying what is wrong or odd.
- `evidence`: a short quote from the unit, never a line number.
- `found`: the piece of work that found it.

The entry says what the code does. The note says what looks wrong.

## The eight problems

The first system that ran this way found these. Each rule here is the fix.

1. **Line numbers in evidence went stale.** Evidence names the unit id and quotes a few words from it.
2. **Prose no hash covers drifted.** One lesson still said a page didn't exist that other lessons linked to. The config lists `Prose that no check covers`; after every change, search it for each changed unit's name and changed behaviour, and the docs check fails on a broken link.
3. **Generated pages got huge.** One reached 131 KB. The agent reference collapses repeated items into one line with a count, and a long caller list shows the first few with a count and points to the callers index.
4. **One source file mapped to several doc pages, and the generated header named only one.** The header lists every page that holds an entry for the file.
5. **Vendored code forced low-value pages.** `Exclude from coverage` lists vendored, generated, binary and asset paths; the index skips them, so the percentage counts only code the project owns.
6. **One stamp rewrote every hash on a page, so it could not prove each unit was re-read.** Stamp per unit. Before a page stamp, run the coverage report, re-read every unit on the page whose hash will change, and stamp only then; a command that takes unit ids stamps only those. The report lists the ids re-read.
7. **Each lesson re-declared the same excerpt helper.** One shared excerpt helper (step 3) pulls code in by unit id. Docs never hold pasted code.
8. **Indexing needed three language runtimes.** The index calls whatever extractor the config names for each language, and every extractor prints the same record. A language with no extractor gets file-level entries only, and the report says so.

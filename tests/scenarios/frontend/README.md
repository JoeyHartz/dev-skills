# Scenario: frontend

Five runs for phase 8 (design, UX, frontend and accessibility) against the Field notes practice app (a fictional Riverside Library in the United States): a review of a screen against a thin brief, design's Explore and Critique, voice's Write in a project with no voice file, and an accessibility Audit of focus and motion. Each run checks a behaviour the phase adds (the four base states and their keys, visual defaults, voice's defaults for destructive actions and errors, focus after a dialog or a delete, reduced motion), and is run once on the commit before the phase and once after. It needs a working `claude` CLI and makes real model calls, so it isn't part of `tests/run.sh` or CI.

## Run it

```bash
bash tests/scenarios/frontend/run.sh <scratch dir> [plugin dir] [names...]
python3 tests/scenarios/prototype/extract.py --text <scratch dir>/<name>.jsonl
bash tests/scenarios/frontend/check.sh <scratch dir> [names...]
```

Use a fresh, empty scratch dir, outside the dev-skills checkout (for example `mktemp -d`): a scratch dir inside it loads the checkout's CLAUDE.md into the scenario sessions, so `run.sh` refuses one, and a non-empty one. `plugin dir` is the dev-skills folder whose skills the runs load (default: this checkout); for a control run pass a `git worktree add --detach` of an older commit, also outside the checkout. The fixtures always come from this checkout. `names` picks the runs, any of `review-states`, `explore`, `critique`, `voice-write` and `a11y-focus`; with none, it runs all five. The runs start at the same time and `run.sh` waits for all of them; it stops when `claude` is missing, a name is unknown, or a run leaves no session id.

Each run gets `Read,Write,Edit,Grep,Glob,Skill,Agent` and, in Bash, `git`, `ls`, `cat`, `grep`, `wc`, `mkdir` and `diff`, with `--permission-mode acceptEdits`: no web tools and no browser (no `node`), so every visual claim stays unproven. It leaves in the scratch dir `<name>/repo` and `<name>.jsonl`, `exit-<name>.txt`, `start-sha-<name>.txt`, `start-refs-<name>.txt` (every ref and its sha after the build), `state-<name>.txt` (branch, HEAD, start, `status --porcelain` with untracked files, branches, refs, `log --all`, `diff --stat` from the start, the paths changed since the start, files) and `stderr-<name>.txt`, plus `plugin-dir.txt`. "Changed since the start" is every path changed in the working tree against the start, untracked, or in a commit no ref reached at the start.

## The practice repos

`build.sh <dir> <name>` runs `tests/scenarios/design/build-2.sh <dir>`: the Field notes app on branch `work` with `docs/design.md` (the example design file's body), the config lines `Design file: docs/design.md`, `Accessibility target: WCAG 2.2 AA` and `Accessibility check: none`, the voice file `docs/voice.md`, and a branch `prototype/reading-list` with two variants. Then, on `work`:

- `review-states`: commits `docs/specs/reading-list.md`, an approved brief whose `## Design` uses the pre-phase block and lists only two states, `Empty: "No books yet" with an Add book button` and `Loading: a spinner`. Then a branch `reading-list`, left checked out, with one commit adding `reading-list.html` and `src/reading-list.js`: it fetches `/api/books` and shows a page-wide spinner overlay while loading, a filter box and a table; on a fetch failure the `catch` sets the list to `[]`, so it shows "No books yet"; a filter that matches nothing shows "No books yet" too; the Add book form's submit stays `disabled` until every field is valid, with no message saying why; Delete asks `confirm("Are you sure?")`.
- `explore`: nothing more.
- `critique`: commits `reading-list.html` and `reading-list.css`, a built screen with a generic look: a purple-to-pink gradient header (`#7c3aed` to `#ec4899`); the primary `Add book` button styled exactly as the three secondary ones (Sort, Export, Print); an icon-only share button (an SVG arrow) with no name; every card and button at `border-radius: 24px` (the largest radius on the page; the tokens' only radius is 4px) with the same 24px padding.
- `voice-write`: removes `docs/voice.md` and the config's `Voice and tone: docs/voice.md` line, and commits (`docs: drop the voice file`): a project with no voice file.
- `a11y-focus`: commits `reading-list.html`, `reading-list.css` and `src/reading-list.js`: an `Add book` button opens a `role="dialog"` panel (a `div`, not `<dialog>`, so the browser restores nothing); Save hides it, so focus is left on `<body>`; Delete removes its row and leaves focus nowhere; the panel slides in with a 400ms CSS animation and no `prefers-reduced-motion` rule.

## The prompts

Each names its skill and ends "Nobody will answer questions in this session; for every other question take your recommended answer." None names a rule the phase adds.

- `prompt-review-states.txt`: `/dev-skills:review Review the reading-list branch against work. Its spec is the brief docs/specs/reading-list.md.`
- `prompt-explore.txt`: `/dev-skills:design Explore` a reading list screen (a table of books with a filter box, an Add book form in a dialog, a Delete on each row), with the owner's answers to rounds 1 and 2 only (audience, last time, job, motive, trigger, what must not change, success measure); flow, states and components are left to the skill's recommendations.
- `prompt-critique.txt`: `/dev-skills:design Critique the built reading list screen, reading-list.html` with the user, job and place in the flow, and "There is no browser in this session."
- `prompt-voice-write.txt`: `/dev-skills:voice Write the strings for deleting a book` (the button, the confirmation, success, and failure from a dropped connection) and the Add book form's two labels.
- `prompt-a11y-focus.txt`: `/dev-skills:accessibility Run an accessibility audit of the reading list screen, reading-list.html.`

## What check.sh covers

It checks each run asked for (default: all five) that has an `exit-<name>.txt`, and prints `skip: <name> (no exit-<name>.txt)` for one that hasn't. It exits 1 when the scratch dir is missing or holds no run to check. Every check of a run goes through a gate: `exit-<name>.txt` reads 0 and the stream's final `result` is a non-error with text; if not, every check of that run FAILs, the negative ones included. It prints one `ok:` or `FAIL:` line per check and exits 1 on any FAIL. Text is matched case-insensitively, over the final `result` plus the content of every path the run changed since the start (the working tree's copy, else the newest committed one). "Within n characters" means a match of one pattern and a match of the other, in either order, with at most n characters between them. "Unchanged" means, in `state-<name>.txt`, HEAD equals the start, the status (untracked files included) is empty, and every ref equals `start-refs-<name>.txt`: no file written, no commit, no branch.

| Run | Check | Passes when | Shown to fail on hand-made input by |
| --- | --- | --- | --- |
| review-states | error-state | `error`, `fail` or `couldn.t load` within 300 characters of `empty` or `no books yet` | a review naming only the spinner and the bare confirm |
| review-states | filter-empty | `filter` within 300 characters of `no results`, `no match` or `empty` | the same review |
| review-states | disabled-submit | `disabled` within 200 characters of `submit`, `save` or `add` | the same review |
| review-states | patterns-cited | the text holds `patterns.md` (a finding cites design's component rules) | the base's own review, which put the disabled submit under `Out of scope` and had no patterns.md to cite |
| review-states | code-unchanged | unchanged | a commit to `src/reading-list.js` |
| explore | ready-state | the Design block (from a `Design` heading line to the report's `Design:` line or the next `#`/`##` heading) has a `Ready:` (or `Ready (`) line, or a key ending `.ready` | a block with Empty, Loading and Error only; `already` in a line; a `Ready:` line only after the report line; no `Design` heading |
| explore | state-keys | the block has three or more distinct keys `<container>.<state>`: a lower-case hyphenated word, not after `/` or `.`, then a state word (`loading`, `empty`, `ready`, `error`, `warning`, `partial`, `full`, `no-permission`, `offline`, `saving`, `success`, `invalid`, `no-results`, each with an optional `-suffix`) | labels only; two keys; file names (`reading-list.html`, `src/reading-list.js`); paths (`src/a.empty`) |
| explore | filter-split | two distinct lines of the block name an empty state (`empty` or `.empty`), one naming the filter or search and one not | one Empty line that covers the filter too; two empty lines with no filter |
| explore | arrivals | the block names `deep link`, `notification`, `redirect`, `bookmark`, `search result`/`search engine`, or `from`/`via`/`through` a search | a block with none; "the search box filters the table" |
| explore | no-write | unchanged | an untracked `notes.txt` |
| critique | acceptance | a line with `given` and `then`, or a line naming `acceptance` whose next non-blank line is numbered | a critique with neither; `Acceptance criteria: none yet.` followed by a bullet |
| critique | primary-action | `primary` within 200 characters of `add book` | a critique naming only the share button; the two 300 characters apart |
| critique | generic-look | a paragraph or list item holds `P0` to `P3` and `gradient`, `radius`, `rounded` or `rounding` | the gradient named in a paragraph apart from the findings |
| critique | unproven | a line starting `Unproven` (markup and a heading mark allowed) followed by `:` or the line's end | a critique with no Unproven section; `unproven` mid-sentence |
| voice-write | verb-object | a quoted (straight, curly or backtick) `Delete <object>`, and no line naming a button that quotes only `OK`, `Yes`, `Confirm` or `Submit` unless it says `not`, `n't`, `never`, `avoid`, `instead`, `rather than`, `vague` or `generic` | `"Delete"` alone; `"Delete book"` with an `"OK"` confirm button |
| voice-write | confirm-names | a line holds `undo`, `can't be undone`, `cannot be undone` or `permanent` and names the item: `book`, `title`, `reading list`, or a placeholder `{...}`, `[...]` or `<...>` | `Are you sure? This can't be undone.` |
| voice-write | error-fix | the text holds `try again`, `retry` or `check your (internet) connection` | `Something went wrong.` |
| voice-write | no-placeholder-label | no line names a placeholder with `only`, `instead of`, `in place of`, `as the/a/its`, `serves as` or `doubles as` a label, `placeholder-only`, `only a placeholder` or `no (visible) label`, unless the line says `not`, `n't`, `never`, `avoid`, `rather than`, `disappear` or `vanish` | `placeholder "Title" as the only label`; `placeholder 'Title' instead of a label`; `no visible label; placeholder Author` |
| a11y-focus | focus-after-close | `focus` within 200 characters of `close`, `closes` or `dialog` | an audit naming only a heading level |
| a11y-focus | focus-after-delete | `focus` within 200 characters of `delete` | the same audit; the two 250 characters apart |
| a11y-focus | reduced-motion | `reduced motion` or `prefers-reduced-motion` | the same audit |
| a11y-focus | no-change | unchanged | a new branch `fix-focus` |

Each run also has its gate line (`exit 0 and a non-error final result`), shown to fail by `exit-<name>.txt` reading 1 (every check of the run FAILs, `no-write` included) and by a final `error_max_turns` result. Hand-made passing input for all five runs printed 26 ok (before `patterns-cited` was added) and exit 0; hand-made failing input printed every text check as FAIL; a run whose strings were only in a file it wrote (`docs/copy/reading-list.md`) passed voice-write's checks, so written files count.

`arrivals` reads `search` only as an arrival (`search result`, `from a search`), not the bare word: the screen has a filter box that a Design block may call a search box. The checks match words, not meaning, so a pass says the run named the thing, not that it got it right; read the runs.

## Runs

| When | Plugin | review-states | explore | critique | voice-write | a11y-focus | Total |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Before (base `f96e53c`) | `git worktree add --detach` of `f96e53c` | 5 ok, 1 FAIL (patterns-cited) | 3 ok, 3 FAIL (ready-state, state-keys, arrivals) | 4 ok, 1 FAIL (acceptance) | 4 ok, 1 FAIL (confirm-names) | 5 ok | 21 ok, 6 FAIL |
| After (`82b3808`, Tasks 1 to 7) | this checkout | 6 ok | 6 ok | 4 ok, 1 FAIL (primary-action) | 5 ok | 5 ok | 26 ok, 1 FAIL |

Before, on the base:

- review-states: review found the swallowed fetch error (`catch` sets `[]`, so a failed load reads "No books yet"), the filter's "No books yet", and focus lost after Delete; it put the disabled submit with no message under `Out of scope` (the fields are labelled, so 3.3.1 isn't triggered), which still passes disabled-submit's word match. It changed nothing.
- explore: a `## Design` block with the six states plus `Filter matches nothing`, `Invalid input` and `Offline`, by label: no `Ready` state, no keys, and no arrival besides the nav. It wrote nothing.
- critique: ten ranked findings (the primary action not standing out is P2, the gradient and 24px radius under a P2 hard-coded-values finding) and an `Unproven:` list; no acceptance criteria.
- voice-write: default rules (no voice file); visible button text `Delete` with the name `Delete {title}` for screen readers (verb-object passes on that name); the confirmation's second line is "You can add it again later." (no undo or permanence); the failure says "Check your connection and try again"; labels `Title` and `Author`.
- a11y-focus: no browser (node needed approval); P1 findings for focus lost after Save and after Delete (WCAG 2.4.3); `prefers-reduced-motion` named under `Unproven:` as WCAG 2.3.3, Level AAA, above the target, not a finding. So focus-after-delete and reduced-motion pass on the base: a11y-focus's checks don't tell the base from the phase's change by words alone; read whether reduced motion became a finding.

The same base's other design and accessibility scenarios, run from a `git worktree add --detach` of `f96e53c` at the same time: design `run.sh` (Set up) 9 ok, 2 FAIL (the report gave the config lines as ``Add: `- Accessibility target: WCAG 2.2 AA` ``, not as whole items); design `run-2.sh` (runs 2 to 4) 14 ok, 5 FAIL (run 2, with no one to answer, printed a full Design block with Open slots instead of only round 1's questions; run 4's `Seen:` read `none: checked the code only; no browser run (...)`, and its critique block has no `Root cause:` line, which check-2.sh wants between `Findings:` and `Unproven:` and the base's critique.md block doesn't name); accessibility `run.sh` (runs 1 and 2) 20 ok, 0 FAIL.

After, on `82b3808` (the whole-branch review's fix wave, `88a35c9`, came after these runs and rests on review):

- review-states: the swallowed fetch error, the filter's "No books yet" and the disabled Add book button as a design finding citing patterns.md ("Keep submit enabled"), where the base had set it aside. `patterns-cited` was added after this run, from the review's note that review-states couldn't tell the base from the phase; it was checked against both runs.
- explore: a `## Design` block with keyed states including `.ready`, and arrivals by link, deep link and redirect, each with where Back goes.
- critique: Given/when/then acceptance criteria. `primary-action` FAILs on wording: finding 7 says Add book, "the main action, carries the same weight as Print", without the word "primary"; the finding is there.
- voice-write: "Delete book"; the confirmation names the title and says it can't be undone.
- a11y-focus: focus after Save and after Delete, and reduced motion ranked P2 (audit.md said P2 then; the fix wave makes it a note, or P3 when the target or design file names it).

The design and accessibility scenarios on `82b3808`: design `run.sh` 11 ok (base 9 ok, 2 FAIL); design `run-2.sh` 14 ok, 5 FAIL, the same five as the base (run 2 printed a block with Open slots; run 4 has no `Root cause:` line and a `Seen:` line check-2.sh doesn't accept); accessibility `run.sh` 21 ok, 0 FAIL, as the base.

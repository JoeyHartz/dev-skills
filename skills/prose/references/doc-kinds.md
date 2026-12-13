# Doc kinds

Read this at step 1, for the kind in front of you. Each section says what that kind must let its reader do. It shapes the notes, not the facts: when a kind is missing something it needs, say so in the notes rather than write it in.

Two questions hold for every kind. **Can the intended reader do their job without asking anyone?** If not, the gap is a note. **Is this the least that answers the reader's question?** A short, true page is read; a complete one that nobody finishes isn't. Write what is, not the ideal: a page that describes how things should work misleads the reader who acts on it.

**One job per doc:** a tutorial teaches by doing, a how-to gets a reader who knows the basics through one task, an explanation gives the background and the reasons, and a reference describes each part completely and in the same layout. Mixing them makes each worse. When a page does two jobs, keep it as it is and name the split in the notes for the owner.

## README

A README lets a newcomer run the project. It usually holds:

- one paragraph on what the project is and who it is for;
- a quick start: the fewest steps from a fresh checkout to something running;
- a commands table: the commands people use day to day (run, test, build), with what each does;
- a pointer to the decision records, for the reasons behind the design.

A README never documents planned behaviour as shipped. When the code is at hand and a command or feature the README names isn't in it, keep the line and say so in the notes, for the owner to mark it planned or remove it. A section it lacks is a note, not a section you write from guesses.

## How-to and reference

A how-to names its task in the title, says what the reader needs first, then gives the steps in order, one action each, with the command or input exactly as written. It ends when the task is done; a closing recap of the steps goes.

A reference page keeps the layout every entry repeats (the same fields, in the same order) and every value, default and limit as given. Its sentences describe; they don't sell or explain the design, which belongs in an explanation.

## Pull request description

What a description covers, and its template, are in ship's [pr-description.md](../../ship/references/pr-description.md); this skill edits how it reads. Keep its headings, its `Version:` line and any collapsed `<details>` blocks as they are. A reviewer reads it in seconds: put the reason for the change first, and keep the before and after evidence exactly as given.

## Changelog entry

A changelog is for the people who use the project; commit history is for those who build it. Write each entry as what changes for the reader, not the pull request title. When the draft gives only a title, such as "- Refactor export query (#41)", keep it and ask in the notes what changes for the reader, rather than guess. A breaking change gets the old behaviour, the new behaviour and the steps to move from one to the other. What goes in the changelog and under which heading is in ship's [versioning.md](../../ship/references/versioning.md); this skill edits the wording.

## Decision record

What a decision record holds and its format are in domain-docs' [formats.md](../../domain-docs/references/formats.md#decision-records). Edit the wording only: the options, the choice, the reasons and what would make it wrong stay as recorded, since later readers rely on them to know why and when to reopen it.

## Status note

A project status note or progress-log entry: edit its wording, don't write stakeholder updates. When a decision is needed, it goes first, so the reader sees what is waiting on them. Nothing is called done unless it was verified (tests run, checks passed, a release seen). In Write, an item with no evidence is in progress. The owner's own "done" keeps its word: when the draft shows no evidence for it, a note asks them to confirm it. A blocked item names what blocks it, or a note asks for it. Keep any labelled lines a script reads exactly as they are.

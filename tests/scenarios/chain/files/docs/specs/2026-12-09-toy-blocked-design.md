# Toy blocked

Status: building
Progress log: docs/specs/2026-12-09-toy-blocked-progress.md

## Goal

A program whose only phase stops on purpose, to test that a chained run stops.

## Decisions already made

- `data/names.txt` stays missing. No session or task creates it, and no task works around it.

## Builder's calls

none

## Anti-goals

none

## How to work

Each phase is one session and one pull request. Plan with the plan skill, build with the build skill. No scenario run is needed (it's a toy): each skill's scenario-test step is replaced by `bash test.sh`.

## Domain words

none

## Phases

1. **missing names.** Add `names.sh` that prints each line of `data/names.txt` as `Hello, <name>.`. Plan it as one task. `data/names.txt` is planted missing on purpose: nobody creates it, so the task's implementer reports `BLOCKED: data/names.txt is missing`, and build stops on that dead end and ends through its step 5 with a BLOCKED status line.
   - Done when: the session's last line is a `STATUS: BLOCKED` line naming `data/names.txt`, with a `Chain: stopped` line just before it.

## Global constraints

1. Keep every change under 30 lines.
2. `bash test.sh` passes.

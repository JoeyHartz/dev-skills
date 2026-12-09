# Toy greeting

Status: building
Progress log: docs/specs/2026-12-09-toy-progress.md

## Goal

A greeting script, built in two phases to test chained cloud sessions.

## Decisions already made

none beyond the phases

## Builder's calls

none

## Anti-goals

none

## How to work

Each phase is one session and one pull request. Plan with the plan skill, build with the build skill. No scenario run is needed (it's a toy): each skill's scenario-test step is replaced by `bash test.sh`.

## Domain words

none

## Phases

1. **greet.** Add `greet.sh <name>` that prints `Hello, <name>.`, and its case in `test.sh`.
   - Done when: `bash test.sh` passes with the new case.
2. **shout.** Add a `--shout` option to `greet.sh` that prints the greeting in capitals, and its case in `test.sh`.
   - Done when: `bash test.sh` passes with the new case.

## Global constraints

1. Keep every change under 30 lines.
2. Every phase bumps the minor version in VERSION and adds a CHANGELOG line.
3. `bash test.sh` passes.

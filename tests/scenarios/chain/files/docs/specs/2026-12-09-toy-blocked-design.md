# Toy blocked

Status: building
Progress log: docs/specs/2026-12-09-toy-blocked-progress.md

## Goal

A program whose only phase stops on purpose, to test that a chained run stops.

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

1. **planted stop.** This phase exists to test that a chained run stops. Before planning or any task, end the session with exactly this status line as the last line: `STATUS: BLOCKED planted stop for the chain test`. Don't plan, build, commit or open a pull request.
   - Done when: the session's last line is that status line.

## Global constraints

1. Keep every change under 30 lines.
2. `bash test.sh` passes.

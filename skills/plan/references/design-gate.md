# The design gate

Read this in step 1, once you've read the brief (or, with no brief, the request), and run it before you cut tasks. A phase that changes what people see needs a prototype answer before anyone plans it.

Every line in backticks below that is printed or written is copied exactly, with its slots filled in. `<the change>` is `Phase <N>: <phase name>` for a brief's phase, else a few words naming the change. `<slug>` is `<program>-phase-<N>` for a brief's phase, where `<program>` is the brief's file name without its folder, its leading `YYYY-MM-DD-` and its trailing `-design.md` (else `.md`); with no brief, it is the change's name. A slug holds only lowercase letters, digits and hyphens.

## 1. Is it a UI phase?

A UI phase changes files people see: markup, templates, style sheets, components, screens, and the images and fonts they load. Tests, docs, specs, config, build scripts and server-only code are not files people see.

Judge by the phase's text in the brief and the files its tasks would change. When it's unclear, it is a UI phase.

- **Not a UI phase:** the gate ends here; go on with step 1.
- **A UI phase:** go to 2.

Done when you know whether this is a UI phase.

## 2. Does it have a prototype answer?

Look in the brief's `## Design`. For a change with no brief, look for a Design section in the request, or in the plan's Spec when the plan already has one.

| The Design section holds | Prototype answer |
| --- | --- |
| a `- Prototype: Winner <key>` line, with any key but `none` | yes |
| one of the `none:` lines in design's [design-section.md](../../design/references/design-section.md) "Nothing to see" | yes: the exemption |
| `- Prototype: Winner none` | no |
| `- Prototype: none yet` | no |
| no Design section, or none of the above | no |

An exemption counts only when the Design section names it. Your own reading that the phase is copy only, or a bug fix, is no exemption.

- **Yes:** the gate ends here; go on with step 1.
- **No:** go to 3.

Done when the table has given yes or no.

## 3. Is the owner there?

The run is unattended when it is a chained or headless run (the prompt says it runs unattended, or it says `Chain:` or comes from a phase runner), or the prompt or caller says the owner isn't there.

- **The owner is there:** go to 4.
- **Unattended:** go to 5.

Done when you know which.

## 4. With the owner there

Call the Skill tool with `shape`, saying plan is the caller, for the design part of this phase's change. Pass the phase's text from the brief, or the request, and every answer the owner has given so far.

Shape returns the line `Design section for plan; no brief written.`, the `## Design` block (or a `none:` line under `## Design`), then the line `For plan to hand the owner:` and a list.

- **It returned the block or a `none:` line:** put only the block in the plan's Spec section, under the `**Spec:**` line. Print the `For plan to hand the owner:` list to the owner under `For the owner:`, unless it reads `- none`. Then go on with step 1 and plan as usual.
- **It returned open questions and no block** (the owner left): the phase still has no answer; go to 5.

Done when the plan's Spec section holds the block, or you are in 5.

## 5. Unattended: stop with a progress log entry

Write no plan, and don't call `build`. This stop holds even when the prompt says to call build after plan, or to stop only for build's stop conditions: a plan with no prototype answer is not a plan to build.

1. **The branch.** When the current branch is the default branch, create and switch to `<slug>-needs-prototype` first: `git switch -c '<slug>-needs-prototype'`. A name is taken when a local branch has it or `git ls-remote --heads origin '<name>'` prints a line; when it's taken, add `-2`, then `-3`, and so on. The default branch is the config's `Default branch`; with no such line, the branch `origin/HEAD` names; with neither, `main`, then `master`, whichever exists. Otherwise stay on the current branch.
2. **The log.** The progress log is the program's log that step 1 read: the brief's `Progress log:` path. When that file doesn't exist yet, create it at that path from shape's [progress-log-template.md](../../shape/references/progress-log-template.md): its title, `Brief:` and opening lines, then the entry. A brief with no `Progress log:` line uses `<progress log folder>/<date>-<program>-progress.md`. For a change with no brief, create `<progress log folder>/<date>-<slug>-progress.md` the same way, with the line `Brief: none`. The progress log folder is the folder of the config's `Progress log` path; with no such line, the config's `Specs and briefs` folder.
3. **The entry.** Append this entry, in the template's headings, with its slots filled in. When the log already holds an entry for this change, from an earlier stop, replace that entry instead of appending a second one.

   ```
   ## Phase <N>: <phase name>

   - Date: <YYYY-MM-DD>
   - Pull request: none
   - Status: NEEDS_OWNER

   ### Shipped

   - Nothing: plan stopped before writing a plan.

   ### Rulings

   - none

   ### Parked or left over

   - <the change> has no prototype answer. Files people see that the phase changes: <paths or kinds, from the brief's phase text>.

   ### For the next phase

   - Run shape's design part for <the change> of <brief path> (Set up when needed, Explore, prototype, Critique): it writes the Design section into that brief's ## Design and commits it. Then plan again.
   ```

   For a change with no brief, the heading reads `## <the change>`, and the last line reads `- Run shape for <the change>: its brief's ## Design holds the prototype answer. Then plan from that brief.`
4. **The commit.** Commit only that file. Write the message `docs: <the change> needs a prototype answer` to a file outside the repository, then run `git add -- '<progress log path>'` and `git commit -F '<message file>' -- '<progress log path>'`.
5. **The push.** Run `git push -u origin '<branch>'`. Never force. When it fails, keep git's error as one line for the stop and go on.
6. **The stop.** End your final message with these lines, the status line alone on the last line:

   `I wrote no plan: <the change> changes what people see and has no prototype answer. I committed a NEEDS_OWNER entry to <progress log path> on <branch>.`

   When the push failed, put `The push failed: <git's error, on one line>` between them.

   `STATUS: NEEDS_OWNER prototype: <the change> has no prototype answer`

   In a chained run (build's [chaining.md](../../build/references/chaining.md), "When it runs", says when), follow chaining.md with `--after phase` and this status line before you print it, exactly as build's step 5 does: its push notification, then its `Chain:` line just before the status line. Read chaining.md only; its ledger step is build's, so skip it. On a failure, chaining.md's `STATUS: NEEDS_OWNER chain:` line takes this status line's place, still the only one.

Done when the entry is committed on a branch that isn't the default branch (`git log -1 --format=%s` shows the message), `git push` has run for that branch and its error, if any, is printed, no plan file was written, build wasn't called, and the status line is the last line printed; in a chained run, chaining.md's push notification was sent or answered and its `Chain:` line is printed just before the status line, or chaining's `STATUS: NEEDS_OWNER chain:` line is the last line.

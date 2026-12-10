---
name: accessibility
description: "Use when asked for an accessibility audit or review of a screen, a page, prototype variants or a change; when asked which accessibility target or WCAG level a project holds, or to set one; when asked to build, add or fix an automated accessibility check or its baseline; and when design's Critique, review or verify calls it."
---

# Accessibility

A project's accessibility target is the standard and level its screens must meet. This skill finds the target and recommends one where the project has none (**Target**), audits prototype variants, a built screen or a change against it (**Audit**): five layers, from an automated scan in a browser to a screen reader pass, each finding ranked P0 to P3 with the WCAG 2.2 criterion it breaks and what showed it, and everything no tool or run showed listed as Unproven; and builds a project check that scans every page people see, with a baseline of today's problems that may only shrink (**Check**). Users, platforms, design systems, targets and commands belong to each project's design file and config, never to this skill.

Read `.claude/project.md` first, its Domain and docs section: `Accessibility target` names the standard and level the UI must meet, `Accessibility check` names the command that checks built UI against it, `Design file` names the design file (its users, viewports, themes and any accessibility rules), and `Voice and tone` names the voice file (its audience names). A missing config, or a missing field, is no stop: treat the field as unknown, find the answer, and propose the line under `For the owner:` in step 5.

**Hard limits**, each with what to do instead:

- Never edit `.claude/project.md`. Print each config line under `For the owner:`, written in full; setup-project writes it.
- The Audit writes no file in the repository, installs nothing there and commits nothing. Screenshots, scripts, tools and any worktree go in its scratch folder, as [references/audit.md](references/audit.md) names it.
- Never state a visual or interaction claim, or a measure, as fact without a tool's output or a run in this session that shows it, in the block or anywhere else in the reply: list it under `Unproven:`, with why it wasn't seen, as [references/audit.md](references/audit.md)'s Unproven rule says.
- Never count a screen reader pass that didn't run in this session. The `Unproven:` list holds the screen reader line that audit.md's layer 5 gives, whatever the owner says or the deadline.
- Never save a screenshot inside the repository or commit one: save it in the scratch folder and cite its path.
- Name every criterion by its WCAG 2.2 number, name and level, as [references/criteria.md](references/criteria.md) writes it. 4.1.1 Parsing is never a finding.
- The check's baseline is written once, from today's problems, as [references/check.md](references/check.md) says, and only shrinks. Never add a line to it after that, and never give the check a mode, flag or script that writes or updates it: a new problem is fixed in the page, a false positive in the check, and a fixed problem's line comes out.
- Never switch branches. Read another branch with `git show '<branch>:<path>'`, and serve it from a detached worktree in the scratch folder.
- No project fact in the skill. It goes in the project's design file or config.

## 1. Pick the job

At the start of the run, run `git status --short --untracked-files=all` and sort every file it shows into two lists. **The session's own:** files this session itself edited, as its own tool calls show. **Noted:** every other file; it holds someone else's uncommitted work, such as the owner's edits between turns. Note the current branch too: steps 3 and 4 end on it, and step 5 commits only on it.

Pick the job from the request:

- **Target:** a request only about the target: which standard or WCAG level the project holds, or to set or change it. Go to step 2, then step 5.
- **Audit:** a request for an accessibility audit or review of prototype variants, a built screen or page, or a change, or a call from design's Critique, review or verify. Go to step 2, then step 3, then step 5.
- **Check:** a request to build, add or fix an automated accessibility check or its baseline, or a yes to the Audit's offer. Go to step 2, then step 4, then step 5. It runs no audit and prints no audit block.

Note who started you. **Alone** means the owner asked for this skill directly. When design, review, verify or another skill called you, that skill is the caller.

Done when the files `git status` shows are sorted into the two lists, the branch is noted, and the job is Target, Audit or Check.

## 2. The target

Every job finds the target first. Take the first that holds:

1. **The owner's answer:** a target the request gives, or a caller passes on.
2. **The config's** `Accessibility target`, when it names one.
3. **`none` in the config:** the owner chose no target.
   - Audit: it still runs, against WCAG 2.2 AA, and both `- Target:` lines, the block's and the report's, read `WCAG 2.2 AA (the config says none)`, copied exactly.
   - Target: the report's line reads `- Target: none (the config's)`, and a question under `For the owner:` recommends `WCAG 2.2 AA`.
4. **Recommended:** the target a design file or the repo states (a README, a contributing guide, a test's tags); else `WCAG 2.2 AA`.

A project can raise the target (to AAA) or name its own standard. A standard other than WCAG 2.2 is audited at the WCAG level it cites, ranked as audit.md's Ranks says; when it cites none, audit at AA and ask the owner which level it rests on, recommending AA.

When the target is recommended, ask the owner in shape's format, copied:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

Never answer your own question, and never wait for the answer: the question goes under `For the owner:`, and the job goes on with the recommended target.

When the config lacks `Accessibility target`, or has another value than the owner's answer, put this line under `For the owner:`, copied exactly with its slot filled in:

`- Accessibility target: <value>`

Done when the target and where it came from (the owner's, the config's, or recommended) are noted, with the question and the config line ready for `For the owner:` where this step calls for them.

## 3. Audit

Read [references/audit.md](references/audit.md) and follow it. It says what the audit covers, where its scratch folder is, how to look with a browser and without one, the five layers, the Unproven rule, the ranks, the finding form, the block and the offer. Read [references/criteria.md](references/criteria.md) before you judge: it lists each criterion's number, name, level and the layer that shows it.

1. Set the subject and the context as audit.md's "What it audits" and "Context" say. With a caller, use what it passed: its URLs, worktree, round and Context lines.
2. Look as audit.md's "How to look" says, never switching branches. With a browser the session can drive, run it; with none, `Seen:` reads this line, copied exactly:

   `- Seen: none: no browser in this session`

3. Run the five layers in order, layers 1 to 4 at each viewport and in each theme, keeping each tool's output in the scratch folder.
4. Rank each finding, write its line in the finding form, and add its `Shown by:` line. Each claim no tool or run showed goes under `Unproven:`, with the screen reader line first.
5. Write the block from audit.md, its labels copied exactly, in its order. Print it just above the report. Print the report even when the request asks for something short: a caller reads both.
6. When audit.md's "The offer" says to offer the check, offer it as it says.

Done when the audit block is printed just above the report, every screenshot and tool is in the scratch folder, the branch is the one step 1 noted, `git status` shows no file this step wrote, `git worktree list` shows no worktree this step added, and no server this step started is still running.

## 4. Build the check

Read [references/check.md](references/check.md) and [references/stacks.md](references/stacks.md), and follow them. check.md says which path the run takes (an offer only, a server that can't start, a check the project has, or a new one), what the check holds, the messages, the baseline file and how to write it once, what to do when it fails after the baseline, and the config lines; stacks.md gives the tool, how to find and open the pages and the place for the config's `Languages and frameworks`, and the static fallback.

1. Pick the path, as check.md's "Pick the path" says.
2. Follow it to its end. On a path that writes the baseline, write it once, as check.md's "Building it" says, and watch both failures on a copy.
3. When the check prints the pass line, put the config lines from check.md's "The config lines" under `For the owner:`.

Done when the run reached one of check.md's ends, with the `Check built:` value check.md gives for it: the check, run from the repository root, prints the pass line, with its baseline `accessibility-check-baseline.txt` beside its script in check.md's shape and the config lines ready; or a check with a baseline in another shape passes as it is or after its fixed entries came out, with the question about its shape ready; or the offer is ready for `For the owner:`; or the question about the server, or about another baseline shape with the check's output quoted, is ready for `For the owner:`; or the check's new-problem lines are ready to print above the report, with the page's fix under `For the owner:`. No baseline line was added after it was written.

## 5. Report and commit

Print the report last, in this order, with every line present. Anything else you tell the owner, such as what you skipped or an offer to fix, goes above it. Alone, nothing follows the report's last line. With a caller, the report doesn't end the reply: the caller goes on after it, as its request's last line says. Write `none` when a line is empty. Copy the labels exactly, so a calling skill can find each line.

```
Accessibility:
- Job: <Target | Audit | Check>
- Target: <the target> (<the owner's | the config's | recommended>)
- Subject: <the audit's subject, or none>
- Check built: <command> (<script path>, <baseline path>; <browser | static>), or none
- Not committed: <files this run edited that step 1 noted, or none>
- For the owner: <each config line to add or change, written in full; offers; questions; or none>
```

Write each `For the owner:` item on that line, or on indented lines right under it inside the block, never after the block: a caller reads only the block. Each question there carries its recommended answer.

Target and Audit commit nothing. The Check job commits when it was started alone, the current branch is the one step 1 noted, and it isn't the default branch (the config's `Default branch`, else the branch `origin/HEAD` names). Commit only after the check passed (the pass line; on check.md's path 3, the check's own pass, exit 0), and only files this run changed: a check it ran as it was needs no commit. Commit the check's script, its baseline and each manifest, lockfile or ignore file the check needed, and nothing else: stage each with `git add -- <path>`, write the message to a file outside the repository, and run `git commit -F <message file> -- <those paths>`. The message, copied exactly: `test: accessibility check`. A page this run fixed is never in that commit: it follows check.md's "Page fixes".

The check goes in a commit only with the files it was baselined against: each page it scans and each file a page loads (a style sheet, a script, the tokens, a component). When one of them has uncommitted changes (step 1 sorted it into either list), or with a caller, or on the default branch, commit nothing: name the check's files in the reply above the report, for the owner or the caller to commit. A manifest, lockfile or ignore file step 1 noted still gets the check's edits, but blocks the commit too: list it on `Not committed:`, and name the check's other files above the report.

Done when the report is printed last (alone, the reply's last lines; with a caller, followed only by the caller's own steps), with each config line the config lacks or has wrong, each question and any offer under `For the owner:`; and for Check, after a pass line the files this run changed are committed (`git log -1 --format=%s` reads `test: accessibility check`) or named above the report, and on any other end nothing is committed; for Target and Audit, `git status` shows no file this run wrote.

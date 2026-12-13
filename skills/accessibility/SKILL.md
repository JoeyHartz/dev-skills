---
name: accessibility
description: "Use when asked for an accessibility audit or review of a screen, a page, prototype variants or a change; when asked which accessibility target or WCAG level a project holds, or to set one; when asked to build, add or fix an automated accessibility check or its baseline; and when design's Critique, review or verify calls it."
---

# Accessibility

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

A project's accessibility target is the standard and level its screens must meet. This skill finds the target (**Target**), audits prototype variants, a built screen or a change against it (**Audit**), and builds a project check that scans every page people see, with a baseline of today's problems that may only shrink (**Check**). Users, platforms, targets and commands belong to each project's design file and config, never to this skill.

Read `.claude/project.md` first, its Domain and docs section: `Accessibility target`, `Accessibility check`, `Design file` (users, viewports, themes) and `Voice and tone` (audience names). A missing config or field is no stop: find the answer and propose the config line under `For the owner:`.

**Firm** (the house rules' tests and evidence rules):

- The check's baseline is written once, from today's problems, and only shrinks. Never add a line after that, and never give the check a mode or script that writes it: a new problem is fixed in the page, a false positive in the check, and a fixed problem's line comes out. [references/check.md](references/check.md) has the detail.
- A visual or interaction claim, or a measure, needs a tool's output or a run this session saw; otherwise it is Unproven. Design's [critique.md](../design/references/critique.md)'s "The Unproven rule" states it once for both skills.

**Defaults, and why:** the Audit writes nothing in the repository and installs nothing there (tools, screenshots and any worktree go in the scratch folder), so the owner's tree stays as it was; it leaves the checkout on its branch and serves other branches from a detached worktree. Name criteria by their WCAG 2.2 number, name and level, as [references/criteria.md](references/criteria.md) writes them; 4.1.1 Parsing is obsolete and no finding.

## 1. Pick the job

**Target** for a question about the standard or level only; **Audit** for a review of variants, a screen, a page or a change, or a call from design's Critique, review or verify; **Check** for building, adding or fixing the automated check or its baseline. Every job finds the target first.

## 2. The target

Take the first that holds: the owner's answer (in the request or from a caller); the config's `Accessibility target`; a target the design file or repo states; else recommend WCAG 2.2 AA, asking the owner with that recommendation and going on with it. When the config says `none`, audit against WCAG 2.2 AA anyway and say so. A standard other than WCAG 2.2 (Section 508, say) is audited at the WCAG level it cites. Propose `- Accessibility target: <value>` under `For the owner:` when the config lacks it or differs.

## 3. Audit

Read [references/audit.md](references/audit.md) (the five layers, the ranks, the finding form and a suggested block) and [references/criteria.md](references/criteria.md) before you judge.

1. Set the subject and context. With a caller, use what it passed: its URLs, worktree, round and context.
2. Pick the viewports and themes that matter for this subject: usually one narrow and one wide, and each theme the change could affect. Name the ones you skipped under `Unproven:`.
3. Run the layers in order: automated scan, keyboard pass, names and structure, visual measures, and a screen reader pass when one can run. With no browser, read the markup and style sheets and mark what that can't show as Unproven.
4. Rank each finding, give what showed it, and print the block just above the report.
5. Alone, when the config has no `Accessibility check`, offer to build one, recommending yes unless the owner declined or the pages need a server that can't start safely.

Without a shell or browser (app mode), audit the markup, styles or screenshots the owner pastes or attaches, in the same layers. Every measure and every layer that needs a running page is Unproven, since the house rules' evidence rule needs output this session saw.

## 4. Check

Read [references/check.md](references/check.md) and [references/stacks.md](references/stacks.md): which path to take (an offer only, an existing check, or a new one), what the check holds, its messages, the baseline file and how to write it once, and the config lines. In a new project with no pages yet, offer to set the check up with the first page, so the baseline starts empty. In app mode, hand the check over as a download or code block with the path each file belongs at, and say it hasn't run.

## 5. Report and commit

Tell the owner what you did, then end with a short report. A suggested shape; keep the labels another skill reads (`Check built:`, `Not committed:`, `For the owner:`):

```
Accessibility:
- Job: <Target | Audit | Check>
- Target: <the target> (<the owner's | the config's | recommended>)
- Subject: <the audit's subject, or none>
- Check built: <command> (<script path>, <baseline path>; <browser | static>), or none
- Not committed: <files you edited that had someone else's uncommitted changes, or none>
- For the owner: <config lines written in full, offers, questions with recommended answers, or none>
```

Put every `For the owner:` item inside the block: a caller reads only the block, and goes on after it.

Target and Audit commit nothing. Check, started alone on a branch other than the default and after the pass line, commits the check's script, baseline and any manifest, lockfile or ignore file it needed, by path (`test: accessibility check`); a page fix goes in its own commit first. The check commits only with the pages it was baselined against: when one has uncommitted changes, or with a caller, name the files instead. Other git hygiene follows the house rules.

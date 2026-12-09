# The chaining step

Read this only when the session's prompt has a line exactly `Chain: on`. Without that line, never: the session ends on its status line as usual.

A chained run starts each next step from the session that just ended. This session schedules a one-time task into itself, and when it fires, this same session starts the next one with `create_session`. The task fires into this session because a task that starts a fresh session gets no repo and none of these tools.

The tools are `list_triggers`, `send_later`, `create_session` and `PushNotification`. When one is deferred, load it with ToolSearch first.

Every line in backticks below that is printed or sent is copied exactly, with its slots filled in.

Run this once the session's status line is known and before it is printed. Build runs it with `--after phase`, retro with `--after retro`. `<program>` is the part of the task name before `: `; with no task name, it is the brief's file name without its folder, its leading `YYYY-MM-DD-` and its trailing `-design.md` (else `.md`) (`docs/specs/2026-01-05-billing-design.md` → `billing`).

In every path, make the tool calls first (`list_triggers`, `send_later`, `PushNotification`, the ledger write), then print the `Chain:` line and the status line together at the end of the final message, the `Chain:` line just before the status line. The dev-skills folder is the plugin's folder, or /tmp/dev-skills when the prompt had you clone it.

## 1. Next step

From the repo root run:

```
bash <build skill folder>/scripts/next-step.sh <brief> --after <phase|retro> --phase <n> --status '<status line>'
```

with the brief and phase number from the session's prompt. The status line goes in single quotes; write each `'` in it as `'\''`. The build skill folder is `skills/build` in the dev-skills folder. Keep its `NEXT:`, `TASK:`, `AT:`, `REASON:` and `PROMPT:` output: `PROMPT` is every line after `PROMPT:`.

- Exit 0 with `NEXT: phase` or `NEXT: retro`: go to step 2.
- Exit 0 with `NEXT: done`, or exit 2 (`NEXT: stop`): go to step 3.
- Any other exit (1, 64, 65 or 66, with an error line on stderr): go to step 3, "next-step.sh failed".

Done when the script has run and you know which step comes next.

## 2. Schedule the start (phase or retro)

1. Call `list_triggers`. When an enabled task has exactly the TASK name, schedule nothing; the line to print is `Chain: <TASK> is already scheduled (<id>).`
2. Otherwise call `send_later` with `name` TASK, `at` AT, `initiation` `human_schedule`, and as `message` this text, with `<this repo's origin URL>` from `git remote get-url origin`, PROMPT pasted whole, and `<program>` and `<TASK>` filled in; `<session id>` and `<reason>` stay as written, for the firing turn to fill:

   ```
   Chain: start <TASK>. Call create_session with source_url <this repo's origin URL>, title "<TASK>", and as prompt the text between the two --- lines, exactly. Then print "Chain: started <TASK> (<session id>)." When the call is refused, send the push notification "<program>: couldn't start <TASK>: <reason>", print "Next prompt, to paste in a new session:" with the prompt in a fenced block, and end with "STATUS: NEEDS_OWNER chain: could not start <TASK>: <reason>; paste the prompt above in a new session".
   ---
   <PROMPT>
   ---
   ```

3. The line to print is `Chain: scheduled <TASK> for <AT> (<id>). To stop the run, delete that scheduled task.`, with the id `send_later` returned.
4. Write the line to the ledger (step 7), then print it and the status line at the end of the final message.

When `list_triggers` or `send_later` is missing or refused, go to step 5.

Done when one `Chain:` line from this step is printed just before the status line, or step 5 has run.

## 3. Done or stop

Schedule nothing. Send the push notification and write the ledger first, then print.

- **done:** send the push notification `<program>: done after phase <n>.`, then print `Chain: <program> is done; nothing more is scheduled.` and the status line.
- **stop:** send the push notification `<program>: <the status line>`, then print `Chain: stopped; nothing is scheduled.` and the status line.
- **next-step.sh failed:** send the push notification `<program>: next-step.sh failed: <its error line>`, print the session's own status line, then end with `STATUS: NEEDS_OWNER chain: next-step.sh failed: <its error line>` alone on the last line.

Done when the push notification was sent or answered "not sent", and the `Chain:` line is printed just before the status line, or the `STATUS: NEEDS_OWNER` line ends the message.

## 4. When the scheduled task fires

The task fires as a later turn of this same session, a message starting `Chain: start <TASK>.` Act on it only when its TASK matches this session's `Chain: scheduled` line; otherwise call nothing and print `Chain: ignored <TASK>; this session didn't schedule it.` Call `create_session` as the message says: `source_url` as given, `title` the TASK, and `prompt` the text between the two `---` lines, exactly. Then, under build, write the line to the ledger, print `Chain: started <TASK> (<session id>).` and end the turn.

When the call is refused (the lineage limit included):

1. Send the push notification `<program>: couldn't start <TASK>: <reason>`.
2. Print `Next prompt, to paste in a new session:` and under it the prompt in a fenced block.
3. End with `STATUS: NEEDS_OWNER chain: could not start <TASK>: <reason>; paste the prompt above in a new session`

Done when the `Chain: started` or `Chain: ignored` line is printed, or the prompt and the `STATUS: NEEDS_OWNER` line are.

## 5. When scheduling fails

When `list_triggers` or `send_later` is missing or refused:

1. Print the session's DONE status line.
2. Print `Next prompt, to paste in a new session:` and under it PROMPT in a fenced block.
3. End with `STATUS: NEEDS_OWNER chain: could not schedule <TASK>: <reason>; paste the prompt above in a new session` in place of the DONE line, alone on the last line.

The DONE line stays above the block so the merge isn't hidden.

Done when the DONE line, the prompt and the `STATUS: NEEDS_OWNER` line are printed in that order.

## 6. Push notifications

Push notifications go through the `PushNotification` tool, sent before anything from this step is printed. A "not sent" answer is fine: the status line is the notice too.

Done when each push notification this step calls for was sent or answered.

## 7. The ledger (build only)

Under build, write the `Chain:` line to the ledger before printing it. Retro has no ledger and skips this.

Done when, under build, the ledger holds the `Chain:` line, or a `STATUS: NEEDS_OWNER chain:` line ends the message.

## Hard limits

Each with what to do instead:

- **Never a recurring task.** Use `send_later`, which fires once.
- **Never a second pending task with the same name.** Call `list_triggers` first; when TASK is already scheduled, print the `already scheduled` line.
- **Never schedule after a status other than DONE.** next-step.sh says stop; follow step 3.
- **Never a scheduled task aimed at another session.** Schedule into this session with `send_later`; when it fires, this session starts the next one with `create_session`.

# The chaining step

Read this only when the session's prompt has a line exactly `Chain: on`. Without that line, never: the session ends on its status line as usual.

A chained run starts each next step from the session that just ended. This session schedules a one-time task into itself, and when it fires, this same session starts the next one with `create_session`. The task fires into this session because a task that starts a fresh session gets no repo and none of these tools.

The tools are `list_triggers`, `send_later`, `create_session` and `PushNotification`. When one is deferred, load it with ToolSearch first.

Every line in backticks below that is printed or sent is copied exactly, with its slots filled in.

Run this once the session's status line is known and before it is printed. Build runs it with `--after phase`, retro with `--after retro`. `<program>` is the part of the task name before `: `; for done or stop, it is the brief's file name without its folder, its leading `YYYY-MM-DD-` and its trailing `-design.md` (`docs/specs/2026-01-05-billing-design.md` → `billing`). The dev-skills folder is the plugin's folder, or /tmp/dev-skills when the prompt had you clone it.

## 1. Next step

From the repo root run:

```
bash <build skill folder>/scripts/next-step.sh <brief> --after <phase|retro> --phase <n> --status "<status line>"
```

with the brief and phase number from the session's prompt. The build skill folder is `skills/build` in the dev-skills folder. Keep its `NEXT:`, `TASK:`, `AT:`, `REASON:` and `PROMPT:` output: `PROMPT` is every line after `PROMPT:`.

- Exit 0 with `NEXT: phase` or `NEXT: retro`: go to step 2.
- Exit 0 with `NEXT: done`, or exit 2 (`NEXT: stop`): go to step 3.
- Any other exit (an error line starting `next-step: `): go to step 3 as a stop.

Done when the script has run and you know which step comes next.

## 2. Schedule the start (phase or retro)

1. Call `list_triggers`. When an enabled task has exactly the TASK name, schedule nothing and print `Chain: <TASK> is already scheduled (<id>).`
2. Otherwise call `send_later` with `name` TASK, `at` AT, `initiation` `human_schedule`, and as `message` this text, with `<this repo's origin URL>` from `git remote get-url origin` and PROMPT pasted whole:

   ```
   Chain: start <TASK>. Call create_session with source_url <this repo's origin URL>, title "<TASK>", and as prompt the text between the two --- lines, exactly. Then follow skills/build/references/chaining.md step 4.
   ---
   <PROMPT>
   ---
   ```

3. Print `Chain: scheduled <TASK> for <AT> (<id>). To stop the run, delete that scheduled task.` just before the status line, with the id `send_later` returned.

When `list_triggers` or `send_later` is missing or refused, go to step 5.

Done when one `Chain:` line from this step is printed just before the status line, or step 5 has run.

## 3. Done or stop

Schedule nothing.

- **done:** print `Chain: <program> is done; nothing more is scheduled.` and send the push notification `<program>: done after phase <n>.`
- **stop:** print `Chain: stopped; nothing is scheduled.` and send the push notification `<program>: <the status line>`.

Done when the `Chain:` line is printed just before the status line and the push notification was sent or answered "not sent".

## 4. When the scheduled task fires

The task fires as a later turn of this same session, a message starting `Chain: start`. Call `create_session` as the message says: `source_url` as given, `title` the TASK, and `prompt` the text between the two `---` lines, exactly. Then print `Chain: started <TASK> (<session id>).` and end the turn.

When the call is refused (the lineage limit included):

1. Send the push notification `<program>: couldn't start <TASK>: <reason>`.
2. Print `Next prompt, to paste in a new session:` and under it the prompt in a fenced block.
3. End with `STATUS: NEEDS_OWNER chain: could not start <TASK>: <reason>; paste the prompt above in a new session`

Done when the `Chain: started` line is printed, or the prompt and the `STATUS: NEEDS_OWNER` line are.

## 5. When scheduling fails

When `send_later` is missing or refused:

1. Print the session's DONE status line.
2. Print `Next prompt, to paste in a new session:` and under it PROMPT in a fenced block.
3. End with `STATUS: NEEDS_OWNER chain: could not schedule <TASK>: <reason>; paste the prompt above in a new session` in place of the DONE line, alone on the last line.

The DONE line stays above the block so the merge isn't hidden.

Done when the DONE line, the prompt and the `STATUS: NEEDS_OWNER` line are printed in that order.

## 6. Push notifications

Push notifications go through the `PushNotification` tool. A "not sent" answer is fine: the status line is the notice too.

Done when each push notification this step calls for was sent or answered.

## 7. The ledger (build only)

Under build, write the printed `Chain:` line to the ledger. Retro has no ledger and skips this.

Done when, under build, the ledger holds the `Chain:` line.

## Hard limits

Each with what to do instead:

- **Never a recurring task.** Use `send_later`, which fires once.
- **Never a second pending task with the same name.** Call `list_triggers` first; when TASK is already scheduled, print the `already scheduled` line.
- **Never schedule after a status other than DONE.** next-step.sh says stop; follow step 3.
- **Never a scheduled task aimed at another session.** Schedule into this session with `send_later`; when it fires, this session starts the next one with `create_session`.

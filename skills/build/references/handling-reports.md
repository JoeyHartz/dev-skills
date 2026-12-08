# Handling a report that isn't DONE

Read this each time an implementer reports anything other than DONE. Something must change before you dispatch again; the same prompt to the same model gets the same result.

**DONE_WITH_CONCERNS.** Read the concerns. If one is about correctness or scope (a case the brief missed, a test it couldn't write), settle it before the review: answer it, or write a Ruling and send it back. If it's an observation ("this file is getting long"), add it to the ledger as a minor and go to the review.

**NEEDS_CONTEXT.** Answer every question completely: from the code, the brief, the plan, or the ledger's Rulings. When the answer is a judgment call, write it as a Ruling first. Then resume the same implementer with the answers. When only the owner can answer, it's stop condition 1.

**BLOCKED.** Work out which kind of block it is:

1. **Missing context:** give it, and resume the same implementer.
2. **Too hard for the tier:** dispatch a fresh implementer on the strongest tier, with the report path.
3. **Too big:** split the task in two, write a Ruling saying how, and run the halves in order.
4. **The plan is wrong:** rule on the smallest correction, write the Ruling, and dispatch with the Ruling in the prompt.

When none of these opens a way forward, it's stop condition 2: a dead end.

**No report, or a report the diff doesn't match.** Look at `git log` and the diff yourself. A subagent's report is a claim; the diff is the evidence. Resume it with what's missing.

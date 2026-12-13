---
name: architecture
description: Use before building a component, service, API, data model, pipeline or integration: when asked to design or architect it, decide where a module boundary or seam goes, choose a database, queue or cache for it, or check how a design holds under load, failure, retries or cost; and when shape or plan meets a technical design question.
---

# Architecture

House rules (dev-skills `rules/house-rules.md`; read it if this session hasn't shown it). These stay firm: **safety**: no force push, no deleting a branch with unmerged work, no merge around the required checks, no probe or exploit against a live site, and a fork's pull request code, a deploy, a message sent for the owner, a payment or a remote delete waits for the owner's yes for that exact target (a config line that allows it counts; the project's own commits and pull requests aren't messages). **Data**: lose no work. **Tests**: never weaken one to pass. **The owner's decisions** stand. **Evidence**: claim only what this session's output shows. **Formats a script parses** stay exact. The rest is a default you may improve on, saying how and why.

Design one component before its code: what it does, how big it gets, its interface, its data, how it fails, who may use it, and what we'll see when it breaks. The output is a design document with every choice, what it costs and the signal to revisit it. Write no feature code here: a design settled first costs a message to change, and one settled in code costs a rewrite.

Read `.claude/project.md` first. Its Languages and frameworks select a stack file in `references/stacks/` ([stacks/embedded.md](references/stacks/embedded.md) for firmware, microcontrollers or device fleets); its Workflow names where specs live, which is where the document goes; it names the decision records. With no config, say so, save the document under `docs/design/`, and carry on.

**Depth matches the stakes.** When the whole design fits in one message (one endpoint or job, no open choice), give it in that message and save no document: each step below still gets its line, because small components are where unasked questions turn into incidents. A payment flow or a new service gets every step in full.

**Other callers.** When shape or plan calls you for one question (which approach, where a seam goes, how a step fails), do only the steps that question needs, and return the decisions table rows and open questions for their brief or plan instead of saving a document, so the design lives in one place.

**In app mode** (no shell or repo), the steps are pure reasoning: read what the owner uploads, write estimates as arithmetic, draw diagrams as text or Mermaid, and give the owner the document as a download.

The architecture words (module, interface, depth, seam, locality, leverage, the deletion test) are defined in [audit's area-reviewer.md](../audit/references/area-reviewer.md#architecture-words). Without that file: depth is how much behaviour sits behind a small interface, and a seam is the place where behaviour can change without editing that place.

## 1. Scope it

Write three short lists before anything else, because a design with no scope solves a problem nobody asked about:

- **Does:** what it does, as actions an actor takes ("a partner receives each paid order").
- **Numbers:** what it must meet: load, latency, how fresh data must be, how much loss is tolerable, cost.
- **Out of scope:** what it deliberately won't do. A deferral written down is a decision; one left out is a guess.

Strip tool names smuggled in as requirements: "we need a queue" becomes the need behind it ("absorb bursts of 50 a second"), since naming the tool first skips the comparison.

Name the component's kind (request handler, worker, consumer, scheduled job, pipeline, command-line script, long-running process, outbound integration) and its load at peak. The kind sets the latency budget, the failure model and the metrics; the load decides between designs. When its output comes from a model, or a pipeline trains or retrieves for one, also read [model-features.md](references/model-features.md).

Search the repo and the decision records for the capability before designing it, by concept and not only by name: it often exists under another name, and a decision record may already have chosen a store or a pattern. Read the nearest similar component; its patterns are the default.

For each decision still open, write one concrete question leading with your recommended answer: "Does the caller retry on its own, or do we own the retries? I'd own them, so a partner outage can't lose an order", not "What do you want for errors?" A concrete question gets an answer in one reply. Ask them all in one message, then carry on with your recommended answers marked as assumptions in the document, so the design moves while the owner reads and any answer can overturn its assumption.

## 2. Estimate

Turn "lots of users" into rough numbers with units: peak requests per second, reads and writes apart, storage per year, the working set. [estimation.md](references/estimation.md) has the inputs, the recipes and how to write them. Skip a number that won't change a decision.

## 3. Shape the interface

Sketch at least two radically different shapes of the interface before choosing: for example the smallest one, the most flexible one, and the one that makes the common caller's case trivial. The first idea is rarely the best, and a single sketch has nothing to be compared against. Write each as its calls with inputs, outputs and errors, and what it hides. Subagents can draft them in parallel, each given one constraint; without subagents, write them one after another.

Compare them on depth (how much each hides behind how little), locality (where a change or a bug would land) and seam placement, then recommend one, or a hybrid when parts of two combine well.

- **Every behaviour a caller can observe is a promise,** so expose only what you mean to keep. For any interface across a boundary, read [api-design.md](references/api-design.md): the contract, errors, paging, idempotency keys and changing an interface without breaking callers.
- **One adapter means a seam is hypothetical.** Put a seam only where something really varies across it (two stores, a fake for tests, two providers); with one implementation behind it, it adds indirection with nothing to swap.
- **Callers and tests cross the same seam.** A design that needs tests to reach past the interface is the wrong shape.
- **Start as one deployable with firm module boundaries,** and split a service out only for a driver [scaling.md](references/scaling.md) names.

## 4. Model the data

Read [data-storage.md](references/data-storage.md) for the reasons and for keys, indexes, migrations, files, search and IDs. In short:

- **State each table's grain in one sentence** ("one row is one delivery attempt") before its columns.
- **One owner writes each table.** A write that needs another owner's data in the same transaction means the seam from step 3 is in the wrong place.
- **Keep each rule the data must hold in a database constraint** where one exists.
- **Normalize by default,** recording each copy kept for speed with what keeps it in step.
When two copies, two writers or two steps must agree, read [consistency.md](references/consistency.md): it lists the design's promises, stated and unstated, with the cheapest keeper for each.

## 5. Walk the failures

For each dependency and each step that can fail, write four things: what happens, how we detect it, what the caller sees, and how we recover.

- **How we detect it** names the alert or log line that would show it today. When none would, that missing detection is a finding, and step 6 adds it.
- **Run twice:** every step that changes state, data jobs and backfills included, gives the same result run twice as once. Say too what two instances running at once do, and what an event arriving out of order does.
- **Every remote call has a timeout; retries happen at one layer only.**
- **No outside call inside a database transaction.**
- **Across services,** each step has a compensating undo.

The reasons and the rest are in [resilience.md](references/resilience.md) (the dependency walk, calls, degrading) and [async-work.md](references/async-work.md) (queues, delivery, the outbox, schedules). Read async-work.md before naming a broker: sync or async comes first.

## 6. Who may act and what we'll see

**Who may act.** For each entry point, name who can trigger it (a user, a job producer, an operator, an outside caller) and what they may touch. "Anyone signed in" isn't an answer.

- **Take the account and tenant from the sign-in, never from the request body,** because a caller can put anything in the body.
- **Check ownership where the data is read,** not only at the route, because a route guard misses the handler that loads a record by its ID.
- **A missing rule denies.** An outside caller proves who it is (a signature or a token) before its message is trusted.

**What we'll see.** Decide now what a stranger paged at night needs to find the fault without a shell on the machine: structured logs at the boundaries with one trace ID, the metrics for this kind of component, an alert for each failure step 5 found undetected, and a health check that means something. Which tool collects it is the project's choice. [observability.md](references/observability.md) has the fields, the metrics by kind, alerts and numbers people see.

## 7. Decide and write it down

**Decisions table.** One row per major choice: the choice, what it solves, what it worsens, and the signal to change it, as a number or something observable ("writes pass 2,000 a second", "a second team needs its own deploys"), never "if needed". A choice with no cost written down hasn't been weighed. When a choice adds a database, queue, cache, library or other technology, read [technology-choice.md](references/technology-choice.md) first.

**Breaks first.** Name the part that breaks first as load or requirements grow, and the move you'd make then.

**Concern sweep.** Go through files and uploads, IDs, search, caching ([caching.md](references/caching.md)), logs, alerts, background jobs, and cost at 2x, 5x and 10x today's load ([estimation.md](references/estimation.md)). Address each one or defer it with a reason, so nothing is skipped by default.

**Open questions** go in a list, each with what it blocks; none is left as "TBD" in the body, since a TBD there hides a question the list would show.

**Save it.** Write the design document from [design-doc-template.md](references/design-doc-template.md) as `<date>-<component>-design.md` where the config's specs live (`docs/design/` with no config; in app mode, a download). Draw the diagram last, once the decisions settle, as text or Mermaid ([diagrams.md](references/diagrams.md)): a box drawn early becomes a commitment nobody justified.

Show the owner the decisions table, the part that breaks first and the open questions, and stop there: building starts after the owner has read the design, because an open question's answer may change it. Then the next step is to call the Skill tool with `plan` with the document's path, or the Skill tool with `build` when the work fits one or two sessions.

# Patterns

Read this at step 2. Each tell is a reason to look again, judged with the five tests in SKILL.md. **Strong** tells are rarely a writer's own choice: act on one sighting. **Weak** tells may be the writer's: act only in a cluster (three in a paragraph, or any one in a text that already carries its kind's template). A fix never adds anything; when it would need a fact the draft doesn't have, cut instead and say so in the notes. The examples are invented.

Leave a watched phrase alone inside a quotation, a title, a name, or a passage that discusses the phrase rather than uses it.

## Staging instead of stating

- **Contrast frame** (strong). A negative half nobody claimed, to make the positive half sound bigger. "The importer isn't just a script, it's the way data gets in." → "The importer is how data gets in." Keep a contrast only when the reader really holds the first view, or both halves carry information.
- **Closing line that restates** (strong). A last sentence or one-line paragraph that repeats the point or names what an example showed. "That's the real win." "This shows the importance of tests." → cut; end on the last real point.
- **Self-answered question** (strong). "The result? Builds take half the time." → "Builds take half the time."
- **Run-up before the point** (strong). "Let's dive in.", "Here's what you need to know:", "Here's the thing:" → start with what follows.
- **Arguing with no one** (strong). "To be clear, this isn't about speed." "A tempting approach would be…" for an option nobody raised → cut the defence; keep a claim it holds as its own sentence. Keep an option a reader would really weigh.
- **Saying that sounds deep** (strong). "At its core, this is about trust." → the specific claim, or cut.
- **Chat leftovers** (strong). "Certainly!", "I hope this helps", "Let me know if you'd like…", "Great question" → cut the wrapper, keep the content.
- **Knowledge-limit filler** (strong). "Based on available information, it likely…" → say what the source doesn't show, or cut.

## Text about the document itself

- **Announcing the text** (strong). "This guide will walk you through…", "In this section we'll cover…" → start with the first step or fact.
- **Describing itself** (weak alone). How it was put together ("compiled from the logs"), what it replaced ("added to replace the old page"), or a layout the reader can already see ("the table below compares…") → cut. Keep a source the reader can follow, a caveat that changes what they do, and a convention they can't infer, said once. A previous version belongs in a changelog or migration guide, not in the page it changed.
- **Heading restated** (strong). "## Installation" then "This section explains how to install the tool." → cut the sentence.
- **Restating recap** (strong). A closing paragraph that repeats the steps → keep only what it adds, such as what to do on later runs.
- **Bookends** (weak). The opening and closing restate the same frame → keep one.

## Inflation and borrowed weight

- **Inflated significance** (weak). "a pivotal improvement", "plays a key role in", "sets the stage for" → the fact underneath.
- **Benefit tacked on** (weak). "Adds retries, so you can focus on what matters." → "Adds retries." Keep a tail that states a separate claim the draft makes, as its own sentence.
- **Shallow -ing rider** (weak). "…, ensuring a smooth experience", "…, highlighting its flexibility" → cut, or the fact.
- **Vague authority** (weak). "Experts agree", "studies show", "many teams find" → cut it with the claim it props up when the claim says nothing checkable; otherwise keep it as given and flag it in the notes.
- **Long verbs for is and has** (weak). "serves as", "functions as", "boasts", "features" → "is", "has", when the meaning doesn't change.
- **Vague link** (weak). "associated with", "tied to" → the relation the draft gives; when it gives none, keep the vague wording rather than invent one.
- **Things that speak** (weak). "The numbers speak for themselves." → say what the figure shows. Ordinary technical verbs stay: "the parser reads the file", "the test fails".

## Rhythm by rule

- **Groups of three** (weak). Three items where the content supports two, or the third is a synonym → drop the padding item only.
- **Slogan pair or fragment run** (weak). "Write less. Ship more." "No config. No setup. Just run it." → one plain sentence with the claim; keep an item that is a real claim ("no config file").
- **Stacked qualifiers** (weak). "could potentially", "may possibly" → one qualifier. Keep every qualifier that marks a real exception or limit.
- **Same opening** (weak). Three sentences in a row that start with the same subject → merge, or start with the action. A deliberate repeat stays.
- **Same length** (weak). Every sentence or paragraph the same length and shape → let length follow the content.
- **Synonym carousel** (weak). "developers… engineers… practitioners" for one group → use the word that fits, again.

## Formatting by rule

- **Label on every step** (strong). "1. **Install it.** Run…" → drop the label; the sentence says it.
- **Scattered emphasis** (weak). Bold on versions, durations and file names → plain text; keep emphasis on at most one real warning.
- **Labelled fragments** (weak). A two- or three-item list of bold labels and fragments → a sentence each. A longer list or a table stays.
- **Title Case headings** (weak). "How To Run The Tests" → "How to run the tests".
- **Decorative headings** (weak). Emoji or arrows in headings, an "Overview" over one sentence, a heading written for effect → a heading that names what the section holds.
- **Repeated scaffolding** (weak). "From the project root, run:" before every command → say it once, where it first applies.

## Writing for the wrong reader

- **Re-explaining what the reader knows** (strong in a reply or a pull request comment). Background the reader wrote or agreed to, then the diagnosis, then the decision in the last line → lead with the decision; keep only the reasoning that would change whether they agree.
- **Hidden actor** (weak). "The migration should be run before deploying." → "Run the migration before you deploy." When passive voice passes is SKILL.md's test 5.
- **Notice-board register** (weak). "Please be advised", "Please ensure that" → say it directly.

## Words, hyphens and dashes

- **Word lists are reasons to look again, not bans.** Words such as delve, tapestry, landscape (figurative), leverage (as a verb), seamless, elevate, empower, foster, unlock, pivotal and testament are padding more often in generated text than in a person's. Replace one only when it is padding, with the plain word the sentence needs. Word choice is the weakest signal and goes out of date with each model generation.
- **Hyphens aren't a tell.** Leave compound words and hyphenated modifiers as the writer wrote them.
- **Dashes.** Text Claude writes itself, in Write mode or in a rewritten sentence, uses no em dashes: use the comma, colon, brackets or full stop the sentence needs, and vary the choice. A writer's own dashes in their draft stay at about the rate they used them, because they are the writer's habit. Leave dashes in code, commands, paths and links alone.

## What technical writing keeps

A README, reference page or pull request description reads as written by a person when it is precise, not when it has personality.

- **Technical words** with a real meaning stay, even ones on a word list: a "robust" estimator, a "seamless" handover in a protocol, a "key" in a map.
- **Hedges and absolutes the facts call for** stay: "usually", "may", "never", "always", "only if". A calibrated "may fail on a slow network" is not hedging.
- **No personal voice is added:** no opinion, aside, reaction, warmth or "we're excited". Keep the writer's own where the draft has it.
- **Structure** stays: steps, their order, tables, code blocks, the layout every entry of a reference page repeats. Lists are the register of docs, not a tell.
- **Jargon for a reader outside the field.** When the reader doesn't read the code (a status note for someone who uses the product), replace an engineering term with what that reader sees or does, taken from the draft or the request: "the endpoint returns 403" → "the page shows a not-allowed error". When neither says what they see, keep the term; what the code shows goes in a note. For a developer reader, the term stays.

## Edits that read as generated themselves

- Chopping sentences into fragments for punch, or turning every dash into a full stop.
- Swapping words for synonyms with no reason.
- Turning a list or table into prose, or prose into a list, unasked.
- Rewording only the flagged phrase and leaving the sentence around it stiff.
- Naming an actor the draft never named.
- Making a claim more confident: "may" to "will", "some" to "most", a hint to a cause.
- Adding roughness to look human: typos, slang, filler.

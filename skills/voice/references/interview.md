# The Set up interview

Read this at Set up. Facts are found, decisions are asked: look up what the repo and the web can tell you, and ask the owner only about audiences, goals, tone and wording choices.

## Facts to find first

Find these before round 1, and write each down with where it came from:

- **An existing guide to the words people read** (voice, tone, copy, UI text or content style) is the file to update, at its own path: move it into the template's headings and keep every rule it holds that the answers didn't change. A file at the config's `Voice and tone` path or at `docs/voice.md` is that guide. A file found by its name alone is adopted only after the owner says yes to a question with a recommended answer; a guide to code style is never one. When the adopted file's path isn't the config's `Voice and tone`, propose that line under `For the owner:`. Read it, and ask only about what it lacks or what the owner wants changed.
- **The organization:** who the product speaks for, from the README, the page titles, the footer or the license.
- **Its country and language:** from the copy itself, its spelling, and its date and time formats.
- **Where copy lives and how it's keyed:** the files where the strings people read are defined, and how each is named (a key such as `checkout.pay_failed`, an id, a label in a template). When strings sit across many code files with no one place, the value is `scattered`. This is the `Copy lives in` value.
- **A sample of existing copy:** about ten strings across buttons, errors, empty states and headings. Note what the copy already does well and which strings break a rule the owner is likely to pick.

## The question format

Ask in rounds, in the order below, each question in shape's format, copied:

```
❓ <the question, in the project's words>
➡️ Recommended: <your answer, and one line of why>
```

One decision per question. Word each so "yes" accepts your recommended answer. Base each recommendation on the facts you found. Skip a question the prompt, a caller or an existing voice file already answers.

After each round, wait for the answers. When no one answers, stop where SKILL.md's step 2 says.

## Round 1: audiences and speaker

- Who the audiences are, main audience first.
- Who is speaking: "we", the organization by name, or a person.
- The formality baseline. Recommend the default rules in [default-rules.md](default-rules.md) at the formality the existing copy shows. An answer that names a formality and rejects none of the default rules keeps them all; say so under `For the owner:` as `Kept dev-skills' default copy rules in The baseline; name any to drop.`
- The house style guide.
- The one reader to write for: the person in the main audience who knows least.

## Round 2: the style guide and shared pages

Look up the organization's published style guide, if the session can reach the web. When you find it, summarize what it changes for this project's copy (serial comma, times, dates, numbers, capitals, spelling, terms) and ask whether to follow it.

When you can't look it up, print one of these lines, copied exactly with its slot filled in, then ask which guide to follow:

- The session has no web search or fetch tool, or the search was refused or failed: `I can't reach the web from this session, so I couldn't look up a published style guide.`
- You searched and found none: `I found no published style guide for <organization>.`

Pick the line by what happened, not by what the owner said: the second line claims a search ran. With no web search or fetch tool, or a search that was refused or failed, print the first line, even when the owner says their guide isn't online.

Recommend the closest common guide for the project's country and language: AP style for American English. Print the line even when the owner already named a guide; then take that answer.

Then ask the order of priority when audiences share a page or screen, and what the others get there.

## Round 3: each audience

For each audience, one question each:

- The main action: what they should do next.
- What they should feel or believe.
- The tone for them.
- What never to write to them.

## Round 4: follow-ups

Ask what the answers so far opened, and these:

- Names to keep consistent: the product's and features' names as people see them, and the names they replace.
- Standing wording: sentences to reuse word for word, each with its topic.
- The reading level.
- A visual convention in text, such as an accent word in headings.

Ask about success measures per audience only when the owner asks for them.

## Where each answer goes

| Answer | Voice file section |
| --- | --- |
| What the file covers and doesn't | the paragraph under `# Voice and tone` |
| The speaker, the name to use, words never used for the speaker | `## Who is speaking` |
| Formality, the one reader, reading level, the default rules kept, heading and visual conventions | `## The baseline` |
| The style guide and its concrete rules | `## Editorial style` |
| Names to keep consistent | `## Names to keep consistent` (`\| Use \| Not \|`) |
| The order of priority on shared pages | `## When audiences share a page` |
| Each audience's main action, feeling, tone and never | `## Audiences`, one row per audience |
| Standing sentences | `## Standing wording` |
| Sample strings that break a rule, each with its fix | `## Examples` (`\| Audience \| Instead of \| Write \|`) |
| Measures, only when asked | `## Measures` (`\| Audience \| Measure \|`) |

Fill the file only from the owner's answers, the default rules they kept, and the facts you found. A template slot no answer fills (a tone scale, the one reader, a rule of your own) stays out of the file; put its question, with your recommended answer, under `For the owner:`.

The Examples come from the sample of existing copy: each row quotes a string as it is today and the same string fixed by the rules above. Set up writes the voice file only; it changes no copy. Revising existing copy is Audit's job, which arrives in phase 2 of the voice program.

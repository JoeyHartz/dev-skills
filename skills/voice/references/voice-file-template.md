# Voice file template

A suggested shape for the project's voice file: the path in the config's `Voice and tone`, or `docs/voice.md`. Keep the sections in this order so agents find them; a section the owner has nothing for holds the line `None yet.` Measures is only for an owner who asks for it.

A filled example from another project is [example-voice-file.md](example-voice-file.md). Copy its structure, never its rules.

Replace each slot in angle brackets with the project's own answer. The template holds no project's facts.

````markdown
# Voice and tone

<One paragraph: what the file covers (which strings a person reads), and what it doesn't (code comments, commit messages, developer docs).>

## Who is speaking

<Who the words come from: "we", the organization, or a person. The name to use when a sentence needs one, and any word never used for the speaker.>

## The baseline

<Rules for every string: the tone on a 1 to 5 scale and for whom, the one reader to write for, the reading level and sentence length, what to say and not say, how errors and empty states read, how headings read, the dash rule. One bullet per rule.>

## Editorial style

<The style guide the organization follows, found or chosen by the owner, and the concrete rules that apply: serial comma, times, dates, numbers, abbreviations, spelling, capitals. One bullet per rule.>

## Names to keep consistent

| Use | Not |
| --- | --- |
| <the name as people see it> | <the names it replaces> |

## When audiences share a page

<The order of priority when more than one audience reads a page or screen, and what the others get.>

## Audiences

| Audience | Main action | What they should feel or believe | Tone | Never |
| --- | --- | --- | --- | --- |
| <who> | <what they should do next> | <what they should come away feeling or believing> | <how to sound to them> | <what never to write to them> |

## Standing wording

<Sentences used word for word wherever their topic comes up. One bullet each: the topic, where it appears, and the sentence in quotes.>

## Examples

| Audience | Instead of | Write |
| --- | --- | --- |
| <who> | <a line that breaks a rule above> | <the same line, fixed> |

## Measures

<Only when the owner asked for measures; leave the section out otherwise.>

| Audience | Measure |
| --- | --- |
| <who> | <how to tell the copy works for them> |
````

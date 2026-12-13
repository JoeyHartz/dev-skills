# Questionnaire

Read this in shape's step 2 when a question on the frontier is one only someone other than the owner can answer: a finance lead, a partner team, a vendor, a lawyer. The owner can't decide it, so asking them again only stalls; a short document the other person answers in one pass moves it.

## Ask the owner about the send

Ask the owner two things, in one round, unless they already said them: who it goes to (their name or team, and what they know that the owner doesn't), and what the owner needs back (the decisions or facts, and by when). The owner can always answer these, even when they can't answer the question itself. With no one to answer, take both from what the owner wrote and say so.

## Write it

Save it beside the brief as `<specs dir>/<date>-<program>-questions-<who>.md` (with no specs directory in the config, `docs/specs/`, and tell the owner), where `<who>` is a lowercase hyphenated slug of the person or team (`sam-lee`, `billing-team`). A suggested shape:

```markdown
# Questions for <who, as written>

<Two or three sentences: what the project is, the decision riding on the answers, and how they'll be used. Enough for someone who wasn't in the conversation.>

"I don't know" and partial answers help; say what you're unsure of rather than skipping a question.

1. <The most important question.>
2. <The next one.>

What we need back: <the decisions or facts, and by when if the owner said>
```

- Keep the first line in that shape, so the file is easy to find and its reader knows it's for them.
- Number the questions, most important first: the reader may answer only once, and the first answers matter most.
- One idea per question, in the reader's words, answerable without this conversation. Add a one-line reason under a question only where it could be misread.
- Ask only what they know and the owner needs; leave out what the code or docs settle.

## After writing it

In the brief, the decision that waits is a numbered item under `## Decisions already made` reading `Waiting on <who>: <questionnaire path>`, followed by what waits for the answer. Keep anything that depends on it out of the phases until the answer comes back; shaping that part again starts from the answers.

Go on with the rest of the frontier rather than waiting. The owner sends the questionnaire; you don't (house rules: a message sent for the owner).

With no repo, give the questionnaire as a download beside the brief.

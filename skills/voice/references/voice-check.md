# The voice check

Read this when Set up or Audit offers the voice check, and when you build it. The voice check is a project check that scans the stored copy for the voice file's mechanical rules. A baseline lists today's problems, and it may only shrink.

## When to offer it

Offer it only when both hold:

- The config's `Copy lives in` names files or one store, not `scattered`.
- The config's `Voice check` is `none` or missing.

Set up offers it after writing the voice file; Audit, after its fixes or its deck. Ask in shape's question format, copied exactly with the slot filled in:

```
❓ Build a voice check that scans <where copy lives> for the voice file's mechanical rules, with a baseline of today's problems that may only shrink?
➡️ Recommended: yes; it catches banned words and punctuation in every change, and today's copy still passes until it's fixed.
```

When no one is there to answer, put the offer under `For the owner:` and build nothing, unless the prompt already answers it.

## Which rules it checks

The check holds only rules a script decides with no judgment. Read every rule in the voice file and sort it:

| Voice file section | Mechanical: the check holds it | Not mechanical: leave it to reviews |
| --- | --- | --- |
| The baseline | words and phrases it bans; punctuation it bans; a capitals rule, as all-caps; a stated limit a script can count, such as words per sentence | tone, reading level, what to say, how errors and empty states read |
| Editorial style | time and date formats; any other format written as allowed and banned forms | serial comma, spelling, numbers in words |
| Names to keep consistent | each name in the Not column | the Use column |
| Audiences | a word or phrase the Never column quotes | the rest of the Never column (such as "hype" or "jargon"), and the other columns |
| Who is speaking, Standing wording, Examples | none | all of them |

Sentence case is mechanical only for single labels (headings, buttons, field labels) whose keys mark them as labels, with the proper names the voice file lists written into the check. Otherwise leave it out.

## Rule ids and what fails

Each rule has an id. When a string breaks it, the check prints the new-problem message (below) with that id, unless the baseline lists the problem.

| Rule id | Fails when the string |
| --- | --- |
| `banned-word:<word or phrase, lowercase, as the voice file writes it>` | contains the word or phrase as whole words, in any case |
| `banned-punctuation:<name>` | contains the mark. Names: `em-dash` (—), `en-dash` (–), `exclamation` (!), or a word naming another mark, such as `semicolon` |
| `all-caps` | has four or more letters and no lower-case letter |
| `time-format` | holds a time not written in the voice file's form |
| `date-format` | holds a date not written in the voice file's form |
| `name:<the Not name, lowercase>` | contains the Not name as whole words. Match case when the Not name differs from its Use name only in capitals; otherwise any case |
| `<rule>:<detail>` or `<rule>` | breaks another mechanical rule the voice file states. The id is lowercase with hyphens, such as `sentence-case` or `sentence-length:15` |

A string that breaks one rule several times is one problem. A string that breaks two rules is two problems.

For example, with the voice file line "Never use exclamation marks.", the string `Payment failed!` at key `checkout.pay_failed` prints:

`voice check: new problem: copy/strings.json checkout.pay_failed: banned-punctuation:exclamation: Payment failed!. Fix the string; the baseline only shrinks.`

## Building it

1. **Its place and language.** Write the check in the project's own language and tooling: its runtime, in its script folder. The command runs from the repository root. Put the baseline file, `voice-check-baseline.txt`, in the same folder as the check's script.
2. **Its strings.** It reads every string in the files or store `Copy lives in` names, each with its file (the path from the repository root) and its key, as the project keys it: a dotted path for nested JSON.
3. **Its rules.** Write each rule into the check, with a comment just above it quoting the voice file line it comes from, word for word, in the language's own comment syntax. The check reads no rule from the voice file when it runs.
4. **Its baseline.** It reads the baseline: the first line is a header, and each other line is one known problem.
5. **Its result.** It compares the problems it finds with the baseline's lines and prints every failure, each on its own line, in sorted order, not only the first.

A problem the check finds that the baseline doesn't list fails as new, even when the baseline lists the same file and key with a different rule id. A baseline line the check doesn't find fails as fixed, whether the string was fixed or no longer exists.

## The messages

Print each on its own line, copied exactly with the slots filled in. `<the text that fails>` is the whole string, on one line. `<baseline path>` is the baseline's path from the repository root.

- A new problem (exit 1): `voice check: new problem: <file> <key>: <rule id>: <the text that fails>. Fix the string; the baseline only shrinks.`
- A fixed problem still listed (exit 1): `voice check: fixed but still in the baseline: <file> <key>: <rule id>. Remove its line from <baseline path>.`
- Pass (exit 0): `voice check: pass, <n> known problems in the baseline.`

`<n>` is the number of problem lines in the baseline. The check exits 1 when it prints any failure, and 0 with the pass line otherwise.

## The baseline file

`voice-check-baseline.txt` is a text file. Its first line, copied exactly:

`# Known voice check problems. Remove a line when its string is fixed; never add one.`

Then one line per known problem, sorted in byte order, with three fields separated by one tab:

```
<file>	<key>	<rule id>
```

`<file>` is the path from the repository root. `<key>` is how the project keys the string. An empty baseline holds the first line only.

Write the baseline once, when you build the check, from the problems left after this run's fixes:

1. Write the baseline with its first line only.
2. Run the check. Take the file, key and rule id from each new-problem line, and write them under the first line, one per line, tab-separated, sorted.
3. Run the check again and see the pass line. When it prints anything else, fix the check or the baseline and run it again.

Never add a line after that. A new problem is fixed in the string, not listed. When a string is fixed, its line comes out.

## The config lines

Once the check prints the pass line, put both of these under `For the owner:`, written in full:

- `- Voice check: <command>`
- `| Static (voice) | <command> | copy follows the voice file's mechanical rules; the baseline only shrinks | copy changes | seconds |`

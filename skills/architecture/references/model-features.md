# Model features

Read this when a feature's output comes from a model, or a pipeline trains or retrieves for one.

A model is a component with known failure modes: it invents facts, shifts with each prompt or model change, and can follow instructions hidden in its input. Design for them the way you design for a network call that can fail.

## Measure first

- **Build the evaluation set before the feature:** examples, what a good output must do, a score, and the bar to ship. A demo that looks right proves nothing, and the set is what tells a better prompt from a worse one. [Testing's llm-features.md](../../testing/references/llm-features.md) says how to build and score it.
- **Start with a simple baseline and a bar:** a rule, a lookup, today's behaviour, or the smallest model. Take a larger model only when it beats the baseline on the set by enough to pay for its cost and latency.
- **Check output against the source** before anyone sees it: parse structured output, check required fields, and match names, numbers and references to the data the model was given.

## Retrieval

- **Measure retrieval apart from the answer:** for each question in the set, is the right passage in the top few results? A bad answer can then be traced to search or to generation, and each fixed on its own.

## Training

- **Split time-ordered data by time, never at random:** train on the earlier period and test on the later one. A random split lets future rows leak into training, so the score is higher than the model will ever do.

## Running it

- **Decide what the user sees when the model is slow, down or fails the check:** a fallback, a retry or a plain error, as for any outside call (resilience.md).
- **Estimate cost and latency per call at 2x, 5x and 10x today's load** (estimation.md), since per-call charges grow with every user.

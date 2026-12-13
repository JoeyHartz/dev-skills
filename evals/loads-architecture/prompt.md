---
name: loads-architecture
tags: [triggering]
runs: 3
max_turns: 4
---
Before we write any code, design the part that sends order-paid webhooks to partner shops: how it retries, what happens if a partner is down for a day, and whether it needs a queue.

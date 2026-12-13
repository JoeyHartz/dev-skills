# Estimation

Read this when "lots of users" or "a lot of data" has to become numbers.

Estimate before choosing parts: one database and a sharded cluster are different designs, and the numbers say which. Write the arithmetic out, so it can be checked again when an input changes.

## The inputs

- Daily active users, actions per user per day, the read to write ratio, the size of each record or file, how long it is kept, and the peak factor (about 2x the average unless the load comes in bursts; say which).
- With nobody to give an input, pick a plausible value, label it an assumption, and say how the design changes if it is 10x off.

## The recipes

- Requests per second = users × actions per day ÷ 86,400 (about 100,000). Peak = that × the peak factor.
- Storage per year = writes per day × size × 365, plus indexes and copies (replicas, backups).
- Bandwidth = requests per second × response size, for reads and writes separately.
- Instances = peak requests per second ÷ what one instance handles, from a measurement where there is one.
- Working set: does the hot data fit in memory? If not, the design is disk-bound and each read is roughly 10 to 100 times slower.

## How to write them

- **One significant figure, and a unit on every number.** Precision the inputs don't have misleads, and a missing unit (a gigabyte a day, or a year?) hides a 365x error.
- **Reads and writes apart:** they pull the design in opposite directions, reads towards replicas and caches, writes towards partitioning.
- **Skip a number that won't change a decision.**
- **A rule of thumb gives the order of magnitude only.** Confirm a ceiling that decides the design with a measurement or a load test.

## Cost at 2x, 5x and 10x

- **Estimate monthly running cost now and at 2x, 5x and 10x today's load,** per component, with the cost per user or per request. Pricing tiers and plan limits create cost cliffs, where a small rise brings a large jump; name the first cliff and the load that reaches it.
- **Count outside services** (email, messages, model calls) as well as compute and storage, because per-call charges often grow fastest.

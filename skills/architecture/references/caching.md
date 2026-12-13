# Caching

Read this when the design adds or changes a cache or how static files are delivered.

## Before adding one

- **Add a cache only once a number shows reads are the bottleneck:** the read share, a slow query, the source's load. A cache is a second copy that can be wrong and one more thing that can fail.
- **For each cached thing, write how stale it may be and what change purges it, before choosing an expiry.** The expiry follows from the staleness the feature tolerates. Data that must be exactly current is read from the source.
- **Default to reading the cache and, on a miss, reading the source and filling the cache.** When the cache is down the system is then slower, not wrong.

## Entries

- **Give every entry an expiry with jitter,** so keys don't expire together and send their whole load to the source at once.
- **Name the event that invalidates each entry, and purge on it or version the key.** Expiry alone serves stale data for the entry's whole life.
- **Put every variant in the key (version, locale, role, tenant), and keep per-user data out of shared caches.** A key that misses a variant serves one user's data to another.
- **Let one request refill a hot key while the others wait, and cache "not found" briefly.** Otherwise a popular key expiring, or a flood of lookups for missing keys, sends every request to the source.
- **Plan the cold start: warm the hottest keys or ramp traffic after a deploy or a flush.** An empty cache gives the source its full load.
- **Watch the hit rate and the source's load after a restart.** They show whether the cache is earning its cost.

## Static files

- **Fingerprint static files and cache them for months.** An update is then a new URL instead of a race to purge every copy.
- **Keep the edge cache key small:** listed query parameters only, no cookies on static paths. Every extra variant lowers the hit rate.
- **Serve the stale copy while refetching where the content tolerates it,** so the edge keeps answering while the source is slow.

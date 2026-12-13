# Scaling

Read this when the design must take load beyond one instance, or a resource is running out.

## Find the bottleneck first

- **Ask at what load, and size for the peak.** Use peak requests per second, not the daily average, and count each request's fan-out to downstream calls: a page that runs ten queries is ten queries per request. The average hides the minute that breaks, and fan-out multiplies the load on whatever breaks first.
- **Name the one saturated resource before adding capacity:** compute, storage, network, connections, or an outside rate limit. More instances in front of a saturated database only add connections to the part that is already failing.
- **Say when each step breaks.** Write "this holds until writes pass about N a second", so the next person knows which signal calls for the next step.

## Climb in order

Take only the next step the numbers justify; each later step costs more to run and adds a failure mode.

1. Make the slow query fast: an index, a rewrite, fewer round trips. It often gains the most and costs nothing to run.
2. Pool connections in each instance, keeping pool size × instance count under the database's connection limit, so adding instances can't exhaust it.
3. Resize: a bigger machine needs no code change, up to its ceiling or the point where cost jumps.
4. Add a read replica for heavy reads and reports. A read that must see the caller's own write still goes to the primary, because a replica lags.
5. Cache the expensive read (caching.md).
6. Partition the work: queues by tenant, tables by time.
7. Distribute: shards, more regions. Last, because it brings cross-node consistency and the hardest operations.

## Many instances

- **Keep instances stateless.** Sessions, uploads and in-memory state go to a shared store, so a load balancer can send any request to any instance and scaling in drops nothing.
- **Two health checks.** A shallow liveness check (the process answers) decides restarts; a readiness check that includes dependencies decides whether the instance gets traffic. A dependency in the liveness check restarts the whole fleet when that one dependency blips.
- **Name lookup steers between regions; a load balancer spreads within one.** Failover by name lookup takes at least the record's time to live plus resolver caching, so promise minutes, not an instant cutover.

## Services

- **Start as one deployable with firm module boundaries.** Split one seam into its own service only for a real driver: a separate team that must deploy on its own schedule, or one part that needs far more resources than the rest. A split brings network failures, partial writes and debugging across services.
- **Write who owns each piece of data before drawing services.** A write that needs another service's data in the same transaction means the seam is in the wrong place.

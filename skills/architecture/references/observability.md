# Observability

Read this when deciding what to log, measure and alert on, and which numbers to show.

Decide before coding what a stranger paged at night needs to find the fault without a shell on the machine. Which tool collects it is the project's choice; this file decides what is collected.

## Logs

- **Structured lines at the boundaries:** one line at the entry, exit and failure of each request or job, with fields (level, time, service, version, an event name in the past tense, outcome, duration), not sentences. Fields can be searched; a line inside every loop buries the signal.
- **One trace ID from the edge through every hop.** Read it from the incoming request or create one, pass it on every call, message and job, and put it on every line. Without it, an incident is many unrelated streams.
- **The identifier the user knows** (an account, order or invoice number) goes on each line that touches it, so a complaint about one order can be followed across components.
- **Redact personal data and secrets in the logger,** not at each call: one forgotten call leaks them for the whole retention period.
- **Logging never blocks a request.** On overflow it drops or samples and counts the drops, so a slow log store doesn't become request latency and lost lines stay visible.

## Metrics by kind of component

- Request handler: rate, errors, and duration at p95 and p99 per route. An average hides the slow tail users feel.
- Worker or consumer: lag (the age of the oldest waiting item), throughput, retry rate, dead letters.
- Scheduled job: time of the last success, duration, items done. Alert when the last success is older than the interval.
- Outbound call: rate, errors by kind (rejected, server error, timeout), latency per remote.
- **No unbounded labels** such as a user ID or raw URL on a metric: each value makes a new series, so storage and cost explode. Those belong in logs.

## Alerts

- **Page on what users feel:** errors or latency past the agreed target, burning the error budget too fast. A resource threshold such as CPU becomes a ticket for capacity, not a page at night.
- **Every page has an owner and a runbook line:** what it means and what to check first. An alert nobody acts on teaches people to ignore pages.
- **Group alerts by cause,** so one database outage is one page, not fifty.

## Numbers people see

- **Each metric names its question, audience, chart and source** (the table and columns). A number that answers nobody's question is noise, and one with no audience has no screen and no access rule.
- **Check each one against real, current, populated data before building it:** the column exists, is mostly filled, covers the chart's time range, and its newest row is recent. A column filled in 2% of rows draws a chart that lies. With no access to real data, mark the metric unchecked and say what to check.
- Prefer a few numbers that drive a decision over a wall of counts.

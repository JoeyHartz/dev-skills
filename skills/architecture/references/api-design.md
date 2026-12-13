# API design

Read this when the design has an interface callers use across a boundary (HTTP, RPC, events, a library's public functions).

## The contract

- **Write the request, the response and the errors of each call before any code.** A box named "orders service" decides nothing until its calls are written, and callers can build against a written contract while it is built.
- **Start with plain request and response.** It is the cheapest to build, trace and cache. Move to push, streaming or a query language only when a number calls for it: the update rate, the fan-out, or how many different shapes callers need.
- **Validate input where it crosses the boundary, and treat replies from outside services the same way.** Code inside can then trust its types, and a bad reply never reaches the logic.
- **Give each call a named permission, or say it is public.** A call with no stated permission is usually open by accident.

## Errors

- **Use one error shape for every call:** a stable code the caller branches on, a message for people, structured details and a request ID. Callers can't handle an interface where one call throws, another returns nothing and a third returns an error field.
- **Separate the caller's faults from the system's.** A caller fault says what to fix and is never retried; a system fault says whether a retry is safe. That tells the caller whether to retry and the operator whether to be paged.

## Lists and retries

- **Page lists with a cursor over a stable sort key, with a default and a maximum page size.** Offsets skip or repeat rows when data changes and get slower the deeper they go. An offset is fine for a small list that rarely changes.
- **Cap every response:** page size, payload size, query depth. One request can then never use up the server's memory.
- **Require an idempotency key on a write that creates or charges.** Store the key with its response for a bounded window, return the stored response on a repeat, and refuse the same key with a different body. A timed-out write is then safe to retry. Reads, replace-by-ID and delete are already safe to repeat.

## Change

- **Treat every behaviour callers can observe as a promise (Hyrum's law):** field order, error text, defaults, timing. Expose only what you mean to keep, because someone will come to depend on the rest.
- **Add rather than change.** New optional fields and new calls keep old callers working; renaming, retyping or removing a field breaks every caller at once.
- **For a breaking change, add the new version beside the old one,** move callers over, and remove the old one once nothing calls it. Changing a call in place breaks the callers nobody found.

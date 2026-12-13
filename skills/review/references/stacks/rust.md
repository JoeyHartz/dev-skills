# Rust review notes

Read this when the config's `Languages and frameworks` names Rust; it adds the gotchas specific to Rust to every lens.

- **A lock guard held across an `.await`:** the task can be suspended or moved while holding it, so other tasks wait on it, and a blocking `Mutex` can deadlock the runtime. Drop the guard in a block before the await, or copy the data out.
- **Two locks taken in different orders** on two paths. Two calls at once deadlock.
- **`unwrap()`, `expect()` or `panic!` inside a helper** that a `Result`-returning function calls. The caller looks safe, but one bad input crashes the process. Return the error with `?`.
- **A child process spawned and never killed or waited on.** A crash or an early return leaves it running, holding its ports and files; one never waited on stays a zombie. Keep the handle, and kill and wait on every exit path, shutdown included.
- **An error turned into a string with no context** (`e.to_string()` at a boundary). The log says what failed but not which operation or file. Add what was being done.
- **A struct sent across a process or language boundary** whose field names' casing differs from the other side's, with no `serde` rename. The field arrives missing, often as a silent default.
- **A path joined from input** with no check. A `..` segment escapes the intended folder. Canonicalize it and check the prefix.
- **A file written in place,** or a temp file removed only on the success path. A crash halfway leaves a truncated file or litter. Write a temp file in the same folder, then rename it, and clean up on the error path too.

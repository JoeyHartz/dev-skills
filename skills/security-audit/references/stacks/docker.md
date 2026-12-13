# Docker catalog

Read with catalog.md; this file adds what is specific to Docker. Read it when the config names Docker or the repo holds a `Dockerfile` or a compose file.

## Access control

- The container runs as root. With no `USER` line the default is root, and a breakout then starts with the most rights. Safe: a numbered non-root user. Look for a final stage with no `USER`. Hardening unless a flaw or a reachable route makes it matter.
- The Docker socket mounted into a container. That container controls the host, so any bug in it is host root. A finding unless the file is dev-only. Look for `docker.sock` in volumes.
- `privileged: true`, added capabilities such as `SYS_ADMIN` or `NET_ADMIN`, host network or host PID mode. Each removes a wall. Safe: drop all capabilities, add back only what the service needs, and set `no-new-privileges`.
- A host folder mounted wider than needed or writable. Safe: the one folder, read-only.

## Sign-in and secrets

- A secret in `ARG`, `ENV` or a copied file. It stays in an image layer after a later line unsets it, and anyone who can pull the image reads it. Safe: a build secret mount, or a runtime secret from the platform. Look for tokens near `ARG`, `ENV` and `COPY .env`.
- No `.dockerignore`, so the build context holds `.env`, `.git` or key files. Look for `COPY . .` with no ignore file.

## Data leaks

- The final image holds build tools, source, `.git` or dev dependencies. Safe: a multi-stage build that copies only the result.
- A base image on a moving tag, or a full OS image with a shell and package manager. Safe: a slim or minimal base, pinned by digest. This is a finding only with a chain, such as a shell an attacker can use after a bug; call it hardening otherwise.
- A datastore or admin port published to all interfaces in compose (`6379:6379`). Safe: bind to `127.0.0.1` or keep it on the private network only.

## Business logic

- No memory or CPU limit, so one container can starve the host. Hardening, not a finding, unless an attacker can drive the load.

# Kubernetes catalog

Read with catalog.md; this file adds what is specific to Kubernetes. Read it when the config names Kubernetes or the repo holds manifests, Helm charts or kustomize files.

## Access control

- A pod with no `runAsNonRoot`, with `allowPrivilegeEscalation` left on, a writable root filesystem, or all capabilities kept. Safe: `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true` and all capabilities dropped. Hardening unless a flaw or a reachable route makes it matter.
- `hostPID`, `hostNetwork`, `hostPath` or `privileged` on a pod. Each reaches the node. Look for them in every workload kind, including jobs and daemon sets.
- A role with `*` for verbs or resources, or bound at cluster scope when one namespace would do. Check the binding too: a narrow role bound to a broad group is wide.
- A service account that every pod gets by default, with its token mounted into pods that never call the API. Safe: a named account per workload, and token mounting off where unused.
- No network policy, so any pod reaches any other. Safe: default deny in each namespace, then allow what is needed. Hardening unless a flaw or a reachable route makes it matter.
- An admin or internal service exposed through a public ingress or a load balancer.

## Sign-in and secrets

- A secret in a manifest. Base64 is encoding, not encryption, and the repo is the leak. Safe: an external or sealed secret, with encryption at rest on for the cluster store. Cluster settings usually aren't in the repo, so put that in `Not checked`.
- A secret passed as an environment variable and then printed by a debug route or a crash dump.

## Data leaks

- An image on a mutable tag, or from a registry nobody vets, with no admission check on signing. Safe: a digest, and a policy that rejects the rest.
- A TLS-less ingress for a route that carries sign-in.

## Business logic

- No resource requests or limits, so one pod can starve its node. Hardening, not a finding, unless an attacker can drive the load.

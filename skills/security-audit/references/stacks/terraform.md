# Terraform catalog

Read with catalog.md; this file adds what is specific to Terraform and the cloud accounts it builds. Read it when the config names Terraform or the repo holds `.tf` files.

## Access control

- A policy with `*` for actions and resources, an admin policy on a service role, or a trust policy that any account can assume. Rate by what the role can reach, not by the wildcard alone.
- Long-lived access keys where a workload role or federated sign-in would work. Hardening unless a flaw or a reachable route makes it matter.
- A storage bucket or snapshot readable or writable by the public, a database with a public address, or a network rule open to the whole internet on a login or datastore port (22, 3306, 5432, 6379, 27017, 9200).
- A server that still accepts the old metadata service version. With any server-side request flaw in the app, that turns a request bug into cloud credentials. Name the setting that requires the newer version.
- Two environments sharing a database, keys or a third-party account, so a flaw in staging reaches production.

## Sign-in and secrets

- A state file committed to the repo. State holds secrets in plain text. Safe: a remote backend with encryption and locking, and the state path in `.gitignore`. Treat a committed state file as a leak and put its secrets on the rotate list.
- A credential in a `.tf` or `.tfvars` file, or a default value for a secret variable. Safe: a variable with no default, filled from the pipeline's secret store.
- A module from an unpinned or unvetted source. Safe: a pinned version or commit.
- A pipeline that runs `apply` with cloud credentials that a pull request from a fork can reach. This is a finding; changes to workflows go to the owner, not into the fix.

## Data leaks

- A volume, bucket, database or backup with encryption off. Hardening unless the threat model names it.
- A stateful resource with deletion protection and backups off. Hardening: availability, not a finding.

## Audit trail

- Audit logs off, kept in the same account the attacker would own, or not kept long enough to use. Say what the account can't show from the repo.

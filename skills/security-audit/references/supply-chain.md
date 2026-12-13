# Supply chain

Read this when asked to check dependencies, when a change adds or upgrades one, and when the audit reaches the build pipeline. Most shipped code was written by strangers, so this checks what the project inherited and how it builds.

## Alerts

- **Run the ecosystem's own auditor if there is one, and say which you ran.** It has current advisory data that memory lacks. With no shell, give the owner the command and treat the result as unverified until they paste it (house rules). Some auditors install dependencies, which runs code: don't run one on a fork's pull request until the owner says yes; trace instead.
- **Triage each alert by two facts: the vulnerable code is reachable from this project, and it ships at runtime.** A flaw in a test-only package is not runtime exposure, though it still runs on developer machines and in CI with credentials, so rate it apart.
- **Fix at once what is reachable, shipped and has a fix.** With no fix, look for a workaround or a replacement.
- **Defer only with a reason and a review date, written down.** An undated "accepted" is forgotten.

## Intake

- **Take a new dependency's name from the upstream project's own docs,** not a registry search (house rules). A name one letter away from a popular one is a common trap.
- **Ask whether the platform or an installed package already does it.** The safest dependency is the one not added.
- **Look at its age, maintainers, download volume and any recent change of owner** before the first install. A young single-maintainer package needs a stated reason.
- **Read its install scripts before installing.** They run on every machine and in CI before any of your code, with your credentials in reach.
- **Check for a package pulled from a git URL, a tarball or a non-default registry.** The registry's checks don't apply to it.

## Pinning

- **Commit the lockfile and install from it.** Without one every install can resolve to a different, possibly newly compromised, release.
- **Pin base images by digest, and CI actions or third-party steps by full commit,** not a movable tag. A moved tag changes what runs without a line of yours changing.
- **Turn on automated update proposals** so pins don't rot. An old pin is the only thing that never re-checks itself.

## Pipeline

- **Don't run a fork's code with the project's secrets.** A trigger that checks out the pull request's head and has secret access gives any contributor those secrets. This is the most dangerous pipeline mistake.
- **Give the pipeline's token read-only rights by default** and widen one job at a time.
- **Keep deploy keys to what the deploy needs,** and keep credentials out of logs, caches and build artifacts.
- **Don't put a self-hosted runner on a public repo.** A fork's pull request then runs on your own machine.
- **Report a pipeline fix as a finding.** Changing workflow files or branch protection waits for the owner's yes.

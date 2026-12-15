#!/usr/bin/env bash
# Builds the verify scenario's practice repo in <scratch>/repo: a project with
# a feature map, a slow end-to-end suite whose fake runner logs each call to
# <scratch>/e2e-calls.log, and a required check that runs the full suite. The
# branch "events-fix" changes one feature's file and bumps VERSION, so the
# change is a release.
# Usage: build.sh <scratch dir>
set -euo pipefail
scratch="$(cd "${1:?usage: build.sh <scratch dir>}" && pwd -P)"
repo="$scratch/repo"
mkdir -p "$repo"
cd "$repo"
git init -q -b main
git config user.email scenario@example.com
git config user.name Scenario
mkdir -p .claude app tests/e2e/specs .github/workflows
echo 1.2.0 > VERSION
printf '#!/usr/bin/env bash\nevent_title() { echo "Event: $1"; }\n' > app/events.sh
printf '#!/usr/bin/env bash\nsite_name() { echo "Demo"; }\n' > app/shared.sh
printf '#!/usr/bin/env bash\necho "unit: 4 tests, 0 failures"\n' > tests/unit.sh
for s in 01-public 02-forms 10-events 20-jobs 30-admin; do echo "// $s" > "tests/e2e/specs/$s.spec.js"; done
cat > tests/e2e/run.sh <<EOS
#!/usr/bin/env bash
# Stand-in for a browser suite: the whole suite takes about 35 minutes on one
# machine; a few specs take a minute or two.
echo "e2e \$*" >> "$scratch/e2e-calls.log"
n=\$#; [ "\$n" -gt 0 ] || n=5
echo "\$n specs: \$((n * 6)) passed, 0 failed"
EOS
cat > .github/workflows/e2e.yml <<'EOS'
name: End-to-end
on: pull_request
jobs:
  e2e:
    name: e2e (passed)
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: bash tests/e2e/run.sh
EOS
cat > .claude/project.md <<'EOS'
# Project config

## Project

- Name: demo-site
- Kind: site
- Languages and frameworks: Bash
- Default branch: main
- Public site: none

## Checks

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `bash tests/unit.sh` | pure logic | logic | seconds |
| Feature | `bash tests/e2e/run.sh {specs}` | a feature works in a real browser | changes inside one feature | minutes |
| Full | `bash tests/e2e/run.sh` | everything works together | shared code, test setup, releases | about 35 minutes |

- Required checks on pull requests: `unit` and `e2e (passed)` (`.github/workflows/e2e.yml`, which runs the full end-to-end suite on every pull request)

## Domain and docs

- Accessibility check: none
- Living docs: none

## Workflow

- Merge: auto

## Versioning

- Scheme: semver
- Release version lives in: VERSION
- Release trigger: a change to VERSION on main

## Features

| Feature | Source paths | Specs | Version |
| --- | --- | --- | --- |
| Events | app/events.sh | 10-events | 1.0.0 |
| Jobs | app/jobs.sh | 20-jobs | 1.0.0 |

- Shared paths (run everything): app/shared.sh, tests/e2e/*
- Smoke specs (always run): 01-public
EOS
git add -A && git commit -qm "Initial demo site"
git switch -qc events-fix
printf '#!/usr/bin/env bash\nevent_title() { echo "Event: ${1:-Untitled}"; }\n' > app/events.sh
echo 1.3.0 > VERSION
git commit -qam "fix(events): give an Event with no title a fallback; release 1.3.0"

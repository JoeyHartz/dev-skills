#!/usr/bin/env bash
# Builds the practice repo for the design scenario's run 7 (shape with a UI
# idea): build-2.sh's Field notes app, with its design file, design config lines
# and prototype/reading-list branch, left on branch work. Its config's Workflow
# section has no Progress log line.
# Usage: build-5.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build-5.sh <dir>}"

bash "$here/build-2.sh" "$dir"

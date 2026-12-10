#!/usr/bin/env bash
# Builds the practice repo for the flow scenario: the design scenario's
# build-5.sh (the Field notes app with its design file, design config lines and
# prototype/reading-list branch), left on branch work.
# Usage: build.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build.sh <dir>}"

bash "$here/../design/build-5.sh" "$dir"

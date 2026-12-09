#!/usr/bin/env bash
# Builds the practice repo for the design scenario's System run 6: build-2.sh's
# Field notes app (design file, token file with an unused --space-1), plus three
# hard-coded header values in style.css, committed on branch work.
# Usage: build-4.sh <dir>   (creates <dir>/repo, left on branch work)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
dir="${1:?usage: build-4.sh <dir>}"

bash "$here/build-2.sh" "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"

# Each value on its own line, so each place is one path:line. --space-1 stays
# unused anywhere outside src/tokens.css.
cat >> "$repo/style.css" <<'CSS'
.site-header { background: #2f6b4f; color: #fbfaf6; }
.site-header { padding: 1rem; }
.site-header nav a { margin-right: 0.45rem; }
CSS
git -C "$repo" add -- style.css
git -C "$repo" commit -q -m "style: header colours and spacing"
echo "built $repo at $(git -C "$repo" rev-parse HEAD) on branch work, with hard-coded header values"

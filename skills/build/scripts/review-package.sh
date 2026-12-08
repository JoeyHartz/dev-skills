#!/usr/bin/env bash
# Write a review package (commit list, file summary, full diff) for a commit range to a file,
# so the diff reaches the reviewer as a file and never enters the controller's context.
# Usage: review-package.sh <base> <head> <output file>
# Prints the output path and a one-line size summary.
set -euo pipefail

if [ $# -ne 3 ]; then
  echo "usage: review-package.sh <base> <head> <output file>" >&2
  exit 64
fi
base=$1 head=$2 out=$3

git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "review-package: unknown commit $base" >&2; exit 65; }
git rev-parse --verify --quiet "$head^{commit}" >/dev/null || { echo "review-package: unknown commit $head" >&2; exit 65; }

mkdir -p "$(dirname "$out")"
{
  echo "# Review package: $(git rev-parse --short "$base")..$(git rev-parse --short "$head")"
  echo
  echo "## Commits"
  echo
  echo '```'
  git log --oneline "$base..$head"
  echo '```'
  echo
  echo "## Files"
  echo
  echo '```'
  git diff --stat "$base" "$head"
  echo '```'
  echo
  echo "## Diff"
  echo
  echo '````diff'
  git diff -U10 "$base" "$head"
  echo '````'
} > "$out"

commits=$(git rev-list --count "$base..$head")
lines=$(git diff --numstat "$base" "$head" | awk '{ a += $1; d += $2 } END { print a + 0 "+/" d + 0 "-" }')
echo "$out ($commits commits, $lines lines)"

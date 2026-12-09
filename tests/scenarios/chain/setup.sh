#!/usr/bin/env bash
# setup.sh <sandbox checkout>: puts the toy program's files on the sandbox's main.
set -u
dir="${1:-}"
if [ -z "$dir" ] || ! git -C "$dir" rev-parse --git-dir >/dev/null 2>&1; then
  echo "usage: setup.sh <sandbox checkout (a git repo)>" >&2
  exit 64
fi
here=$(cd "$(dirname "$0")" && pwd)
if [ -n "$(git -C "$dir" ls-remote --heads origin main)" ]; then
  echo "main already exists on origin; nothing to do"
  exit 0
fi
cp -R "$here/files/." "$dir/" || exit 1
git -C "$dir" checkout -B main || exit 1
git -C "$dir" add -A || exit 1
git -C "$dir" -c commit.gpgsign=false commit -m "chore: toy program for the chain test" || exit 1
git -C "$dir" push -u origin main

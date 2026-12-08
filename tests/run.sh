#!/usr/bin/env bash
# Runs every tests/test-*.sh, each in its own bash process, and prints one line per file.
# Usage: tests/run.sh [filter...]   (each filter keeps only files whose name contains it)
# Exits 1 when a file fails or no file ran, so a filter that matches nothing can't pass.

tests_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

total=0
passed=0
failed=0
for path in "$tests_dir"/test-*.sh; do
  [ -e "$path" ] || continue
  name="${path##*/}"
  if [ "$#" -gt 0 ]; then
    keep=0
    for filter in "$@"; do
      case "$name" in *"$filter"*) keep=1 ;; esac
    done
    [ "$keep" -eq 1 ] || continue
  fi
  total=$((total + 1))
  # A printed "not ok" fails the file even when it exits 0, so a broken t_done can't hide a failure.
  if output="$(bash "$path" 2>&1)" && ! printf '%s\n' "$output" | grep -q '^not ok - '; then
    passed=$((passed + 1))
    printf 'PASS tests/%s\n' "$name"
  else
    failed=$((failed + 1))
    printf 'FAIL tests/%s\n' "$name"
    printf '%s\n' "$output" | sed 's/^/  /'
  fi
done

printf '%s test files: %s passed, %s failed\n' "$total" "$passed" "$failed"
[ "$failed" -eq 0 ] && [ "$total" -gt 0 ]

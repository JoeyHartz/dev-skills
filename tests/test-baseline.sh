#!/usr/bin/env bash
# Tests skills/audit/scripts/baseline.sh in practice repos: the rows and BASELINE line for each
# outcome, pathspecs, what counts and what doesn't, line endings, errors and usage.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

script="$DEV_SKILLS_ROOT/skills/audit/scripts/baseline.sh"
T=$'\t'

# repo <name>: a fresh practice repo at $T_TMP/<name>; sets R.
repo() {
  R="$T_TMP/$1"
  t_git_repo "$R"
}

# put <path> <content>: writes <content> (printf %b, so \n works) to <path> in R and commits it.
put() {
  mkdir -p "$(dirname "$R/$1")"
  printf '%b' "$2" > "$R/$1"
  git -C "$R" add -- "$1"
  git -C "$R" -c commit.gpgsign=false commit -q -m "add $1"
}

# baselines <text>: writes the baseline file, outside the repo so it never counts itself; sets B.
baselines() {
  B="$T_TMP/baselines-$RANDOM.tsv"
  printf '%b' "$1" > "$B"
}

# run_in <dir> <args...>: runs the script from <dir>; sets out, err, code and last (out's last line).
run_in() {
  local dir=$1
  shift
  out="$(cd "$dir" && bash "$script" "$@" 2>"$T_TMP/err")"; code=$?
  err="$(cat "$T_TMP/err")"
  last="$(printf '%s\n' "$out" | tail -1)"
}

equal_passes() {
  repo a
  put src/one.txt 'TODO one\nfine\nTODO two\n'
  baselines "2\ttodo\tTODO\n"
  run_in "$R" "$B"
  check_eq "(a) equal: exit 0" "0" "$code"
  check_eq "(a) equal: row, then PASS" "todo${T}2${T}2${T}same"$'\n'"BASELINE: PASS" "$out"
}

above_rises() {
  repo b
  put src/one.txt 'TODO one\nTODO two\nTODO three\n'
  baselines "2\ttodo\tTODO\n"
  run_in "$R" "$B"
  check_eq "(b) rise: exit 1" "1" "$code"
  check_eq "(b) rise: row, then RISE" "todo${T}3${T}2${T}rise"$'\n'"BASELINE: RISE todo" "$out"
}

below_falls() {
  repo c
  put src/one.txt 'TODO one\n'
  baselines "2\ttodo\tTODO\n"
  run_in "$R" "$B"
  check_eq "(c) fell: exit 2" "2" "$code"
  check_eq "(c) fell: row, then FELL" "todo${T}1${T}2${T}fell"$'\n'"BASELINE: FELL todo" "$out"
}

rise_wins_over_fell() {
  repo d
  put src/one.txt 'TODO\nFIXME\nFIXME\n'
  baselines "3\ttodo\tTODO\n1\tfixme\tFIXME\n"
  run_in "$R" "$B"
  check_eq "(d) rise and fell: exit 1" "1" "$code"
  check_eq "(d) rise and fell: rows in file order, then RISE fixme" \
    "todo${T}1${T}3${T}fell"$'\n'"fixme${T}2${T}1${T}rise"$'\n'"BASELINE: RISE fixme" "$out"
}

two_rise() {
  repo e
  put src/one.txt 'x1\nx2\ny1\ny2\n'
  baselines "1\ta\tx\n1\tb\ty\n"
  run_in "$R" "$B"
  check_eq "(e) two rise: exit 1" "1" "$code"
  check_eq "(e) two rise: labels joined" "BASELINE: RISE a, b" "$last"
  baselines "1\ta\tx\n9\tsame one\tx|y\n5\tb\ty\n"
  run_in "$R" "$B"
  check_eq "(e) one rises, two fall: RISE names only the riser" "BASELINE: RISE a" "$last"
  baselines "3\ta\tx\n9\tb\tx|y\n"
  run_in "$R" "$B"
  check_eq "(e) two fell: exit 2" "2" "$code"
  check_eq "(e) two fell: labels joined" "BASELINE: FELL a, b" "$last"
}

pathspec_limits() {
  repo f
  put src/one.txt 'TODO\nTODO\n'
  put docs/notes.md 'TODO\n'
  put src/two.md 'TODO\n'
  baselines "4\twhole tree\tTODO\n3\tsrc only\tTODO\tsrc/\n1\tdocs and md\tTODO\tdocs/\t:(exclude)src/*.md\n"
  run_in "$R" "$B"
  check_eq "(f) pathspec: exit 0" "0" "$code"
  check_eq "(f) pathspec: each count follows its paths" \
    "whole tree${T}4${T}4${T}same"$'\n'"src only${T}3${T}3${T}same"$'\n'"docs and md${T}1${T}1${T}same"$'\n'"BASELINE: PASS" "$out"
  baselines "1\tglob\tTODO\t*.md\n"
  run_in "$R" "$B"
  check_eq "(f) pathspec: a glob matches in every folder" "glob${T}2${T}1${T}rise" "$(printf '%s\n' "$out" | head -1)"
}

comments_and_empty() {
  repo g
  put src/one.txt 'TODO\n'
  baselines "# a comment\n\n  \t \n1\ttodo\tTODO\n#2\tnot a row\tTODO\n\n"
  run_in "$R" "$B"
  check_eq "(g) comments and blanks: exit 0" "0" "$code"
  check_eq "(g) comments and blanks: one row" "todo${T}1${T}1${T}same"$'\n'"BASELINE: PASS" "$out"
  baselines ""
  run_in "$R" "$B"
  check_eq "(g) empty file: exit 0" "0" "$code"
  check_eq "(g) empty file: PASS alone" "BASELINE: PASS" "$out"
  baselines "# only comments\n\n"
  run_in "$R" "$B"
  check_eq "(g) only comments: PASS alone" "BASELINE: PASS" "$out"
}

no_match_is_zero() {
  repo h
  put src/one.txt 'clean\n'
  baselines "0\tnone yet\tTODO\n1\tgone\tFIXME\n0\tno such path\tclean\tnowhere/\n"
  run_in "$R" "$B"
  check_eq "(h) no match: exit 2" "2" "$code"
  check_eq "(h) no match: counts 0" \
    "none yet${T}0${T}0${T}same"$'\n'"gone${T}0${T}1${T}fell"$'\n'"no such path${T}0${T}0${T}same"$'\n'"BASELINE: FELL gone" "$out"
}

untracked_and_binary() {
  repo i
  put src/one.txt 'TODO\n'
  put src/blob.bin 'TODO\0binary\nTODO\n'
  printf 'TODO\nTODO\n' > "$R/src/untracked.txt"
  printf 'TODO\n' > "$R/src/ignored.txt"
  printf 'src/ignored.txt\n' > "$R/.git/info/exclude"
  baselines "1\ttodo\tTODO\n"
  run_in "$R" "$B"
  check_eq "(i) untracked and binary don't count" "todo${T}1${T}1${T}same"$'\n'"BASELINE: PASS" "$out"
  printf 'TODO\nTODO\n' >> "$R/src/one.txt"
  run_in "$R" "$B"
  check_eq "(i) the working tree counts, not the last commit" "todo${T}3${T}1${T}rise" "$(printf '%s\n' "$out" | head -1)"
}

from_subfolder() {
  repo j
  put src/deep/one.txt 'TODO\n'
  put top.txt 'TODO\n'
  mkdir -p "$R/conf"
  printf '2\ttodo\tTODO\n1\ttop\tTODO\ttop.txt\n' > "$R/conf/b.tsv"
  run_in "$R" conf/b.tsv
  local at_root=$out
  run_in "$R/src/deep" ../../conf/b.tsv
  check_eq "(j) subfolder: exit 0" "0" "$code"
  check_eq "(j) subfolder: same counts as at the root" "$at_root" "$out"
  check_eq "(j) subfolder: counts the whole repo" "todo${T}2${T}2${T}same"$'\n'"top${T}1${T}1${T}same"$'\n'"BASELINE: PASS" "$out"
}

line_endings() {
  repo k
  put src/one.txt 'TODO\nTODO\n'
  put src/two.txt 'x\ny\n'
  baselines "2\ttodo\tTODO\r\n# note\r\n\r\n1\tx\tx\tsrc/two.txt\r\n007\ty\ty"
  run_in "$R" "$B"
  check_eq "(k) CRLF, no last newline, 007: exit 2" "2" "$code"
  check_eq "(k) CRLF, no last newline, 007: rows" \
    "todo${T}2${T}2${T}same"$'\n'"x${T}1${T}1${T}same"$'\n'"y${T}1${T}7${T}fell"$'\n'"BASELINE: FELL y" "$out"
  baselines "0\tzero\tnothing here"
  run_in "$R" "$B"
  check_eq "(k) one line with no newline still counts" "zero${T}0${T}0${T}same"$'\n'"BASELINE: PASS" "$out"
}

# error_case <name> <expected reason part>: checks exit 4, ERROR line alone, and the reason.
error_case() {
  check_eq "(l) $1: exit 4" "4" "$code"
  check_eq "(l) $1: only the ERROR line" "1" "$(printf '%s\n' "$out" | wc -l | tr -d ' ')"
  check_contains "(l) $1: ERROR line" "BASELINE: ERROR " "$out"
  check_contains "(l) $1: reason" "$2" "$out"
}

errors() {
  repo l
  put src/one.txt 'TODO\n'
  run_in "$R" "$T_TMP/no-such-file.tsv"
  error_case "missing file" "no-such-file.tsv"
  run_in "$R" "$T_TMP"
  error_case "a folder, not a file" "$T_TMP"
  baselines "1\ttodo\tTODO\n# skip\n3\ttwo fields\n"
  run_in "$R" "$B"
  error_case "two fields" "line 3:"
  baselines "1\t\tTODO\n"
  run_in "$R" "$B"
  error_case "empty label" "line 1:"
  baselines "-1\ttodo\tTODO\n"
  run_in "$R" "$B"
  error_case "max -1" "line 1:"
  baselines "1\ttodo\tTODO\n3.0\ttodo\tTODO\n"
  run_in "$R" "$B"
  error_case "max 3.0" "line 2:"
  baselines "1\ttodo\tTODO\n1\tbad\t(\n"
  run_in "$R" "$B"
  error_case "regex git rejects" "line 2:"
  baselines "1\tbad path\tTODO\t:(nosuchmagic)src\n"
  run_in "$R" "$B"
  error_case "pathspec git rejects" "line 1:"
  baselines "1\ttodo\tTODO\n2\tdigits\tTODO \\\\d+\n"
  run_in "$R" "$B"
  error_case "a Perl-style \\d, which git grep -E reads as d" "line 2: \\d is not in git's extended regex; write [0-9] instead"
  baselines "0\tslash d\tTODO \\\\\\\\d\n"
  run_in "$R" "$B"
  check_eq "(l) an escaped backslash before d is no \\d: runs" "0" "$code"
  mkdir -p "$T_TMP/outside"
  baselines "1\ttodo\tTODO\n"
  out="$(cd "$T_TMP/outside" && GIT_CEILING_DIRECTORIES="$T_TMP" bash "$script" "$B" 2>/dev/null)"; code=$?
  error_case "outside a git work tree" "git"
}

regex_like_git_grep() {
  repo m
  put src/one.txt 'alpha\nbeta\nf(x)\n-flag\nplain\n'
  local regex='alpha|beta' expect
  expect="$(git -C "$R" grep -c -h -E -e "$regex" --)"
  baselines "2\talternation\talpha|beta\n1\tparen\tf\\\\(x\\\\)\n1\tdash\t-flag\n"
  run_in "$R" "$B"
  check_eq "(m) alternation counts as git grep -E does" "$expect" "$(printf '%s\n' "$out" | sed -n 1p | cut -f2)"
  check_eq "(m) regex: exit 0" "0" "$code"
  check_eq "(m) regex: rows" \
    "alternation${T}2${T}2${T}same"$'\n'"paren${T}1${T}1${T}same"$'\n'"dash${T}1${T}1${T}same"$'\n'"BASELINE: PASS" "$out"
}

own_file_left_out() {
  repo o
  put src/one.txt 'TODO\n'
  put docs/debt-baselines.tsv '# counts TODO lines\n1\ttodo\tTODO\n'
  run_in "$R" docs/debt-baselines.tsv
  check_eq "(o) tracked baseline file: exit 0" "0" "$code"
  check_eq "(o) tracked baseline file doesn't count itself" "todo${T}1${T}1${T}same"$'\n'"BASELINE: PASS" "$out"
  run_in "$R/src" ../docs/debt-baselines.tsv
  check_eq "(o) from a subfolder, still left out" "todo${T}1${T}1${T}same"$'\n'"BASELINE: PASS" "$out"
  baselines "1\ttodo\tTODO\n"
  run_in "$R" "$B"
  check_eq "(o) a file outside the repo leaves every tracked file in" "todo${T}3${T}1${T}rise" "$(printf '%s\n' "$out" | head -1)"
  repo o2
  put src/one.txt 'TODO\n'
  put 'odd [x]*.tsv' '1\ttodo\tTODO\n'
  put 'odd x1.tsv' 'TODO\n'
  run_in "$R" 'odd [x]*.tsv'
  check_eq "(o) a name with glob characters leaves out only itself" "todo${T}2${T}1${T}rise" "$(printf '%s\n' "$out" | head -1)"
}

symlinked_file_left_out() {
  repo q
  put src/one.txt 'TODO one\nTODO two\n'
  put docs/debt.tsv '# TODO here\n2\ttodo\tTODO\n'
  ln -s docs/debt.tsv "$R/debt.tsv"
  ln -s ../debt.tsv "$R/src/chain.tsv"
  git -C "$R" add -- debt.tsv src/chain.tsv
  git -C "$R" -c commit.gpgsign=false commit -q -m "links"
  run_in "$R" debt.tsv
  check_eq "(q) through a symlink: the real file is left out" "todo${T}2${T}2${T}same"$'\n'"BASELINE: PASS" "$out"
  run_in "$R/src" chain.tsv
  check_eq "(q) through a chain of symlinks: the real file is left out" "todo${T}2${T}2${T}same"$'\n'"BASELINE: PASS" "$out"
  ln -s "$R/docs/debt.tsv" "$T_TMP/outside-link.tsv"
  run_in "$R" "$T_TMP/outside-link.tsv"
  check_eq "(q) a link from outside the repo to a tracked file: left out" "todo${T}2${T}2${T}same"$'\n'"BASELINE: PASS" "$out"
}

byte_order_mark() {
  repo p
  put src/one.txt 'TODO\nTODO\n'
  baselines "\xef\xbb\xbf2\ttodo\tTODO\n"
  run_in "$R" "$B"
  check_eq "(p) byte-order mark: exit 0" "0" "$code"
  check_eq "(p) byte-order mark: line 1 reads normally" "todo${T}2${T}2${T}same"$'\n'"BASELINE: PASS" "$out"
}

usage() {
  repo n
  baselines "0\ttodo\tTODO\n"
  run_in "$R"
  check_eq "(n) no argument: exit 64" "64" "$code"
  check_contains "(n) no argument: usage on stderr" "Usage: baseline.sh" "$err"
  check_eq "(n) no argument: nothing on stdout" "" "$out"
  run_in "$R" --
  check_eq "(n) -- and nothing after: exit 64" "64" "$code"
  check_contains "(n) -- and nothing after: usage on stderr" "Usage: baseline.sh" "$err"
  run_in "$R" "$B" "$B"
  check_eq "(n) two arguments: exit 64" "64" "$code"
  check_contains "(n) two arguments: usage on stderr" "Usage: baseline.sh" "$err"
  run_in "$R" --help
  check_eq "(n) --help: exit 0" "0" "$code"
  check_contains "(n) --help: usage on stdout" "Usage: baseline.sh" "$out"
  run_in "$R" -h
  check_eq "(n) -h: exit 0" "0" "$code"
  run_in "$R" "$B" --help
  check_eq "(n) --help after the file: exit 0" "0" "$code"
  check_contains "(n) --help after the file: usage on stdout" "Usage: baseline.sh" "$out"
  run_in "$R" --verbose "$B"
  check_eq "(n) unknown option: exit 64" "64" "$code"
  cp "$B" "$R/-odd.tsv"
  run_in "$R" -- -odd.tsv
  check_eq "(n) after --, a file may start with a dash" "BASELINE: PASS" "$last"
}

equal_passes
above_rises
below_falls
rise_wins_over_fell
two_rise
pathspec_limits
comments_and_empty
no_match_is_zero
untracked_and_binary
from_subfolder
line_endings
errors
regex_like_git_grep
own_file_left_out
byte_order_mark
symlinked_file_left_out
usage
t_done

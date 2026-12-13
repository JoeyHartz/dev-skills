#!/usr/bin/env bash
# Count debt patterns against shrink-only baselines, so debt can fall but never quietly rise.
#
# Each baseline names a pattern (an extended regex, with optional git pathspecs) and the most
# matching lines the repo may hold. The script counts matching lines in tracked, non-binary files
# at the working tree, prints one row per baseline and a BASELINE line that says how it ended.
# A count below its max fails too (exit 2): the max should drop with it, or the room it leaves
# lets new debt back in unseen. Rows come out only when every line read and counted cleanly, so a
# caller never acts on half a result.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: baseline.sh [options] <baseline file>

Run from anywhere inside the repository. A relative file path is read from the current folder.
After --, the next word is the file, even when it starts with a dash.

Options:
  -h, --help           Show this help

The baseline file: UTF-8 text, one baseline per line,
  <max> TAB <label> TAB <extended regex> [TAB <pathspec>...]
<max> is a whole number. The regex is POSIX extended: write [0-9] and [[:space:]], since \d is not
in it and is refused. Pathspecs are git pathspecs from the repository root; with none, every
tracked file counts. Blank lines and lines starting with # are skipped. The baseline file itself
never counts, even when it is tracked.

Output, on stdout: one row per baseline, in file order,
  <label> TAB <count now> TAB <max> TAB <rise|same|fell>
then one last line:
  BASELINE: PASS                   exit 0, every count equals its max
  BASELINE: RISE <labels>          exit 1, a count is above its max
  BASELINE: FELL <labels>          exit 2, none rose and a count is below its max: lower the file
  BASELINE: ERROR <reason>         exit 4, no rows: the file, a line or git is at fault
Exit code 64 is a usage error.
EOF
}

# Options may come before or after the file, so "baseline.sh file --help" still shows the help.
args=()
while [ $# -gt 0 ]; do
  case $1 in
    -h|--help) usage; exit 0 ;;
    # bash 3.2 under set -u calls an empty "$@" unbound, so append only when words follow.
    --) shift; [ $# -eq 0 ] || args+=("$@"); break ;;
    -*) echo "baseline: unknown option $1" >&2; usage >&2; exit 64 ;;
    *) args+=("$1"); shift ;;
  esac
done
if [ ${#args[@]} -ne 1 ]; then
  echo "baseline: give exactly one baseline file" >&2
  usage >&2
  exit 64
fi
file=${args[0]}

fail() {
  printf 'BASELINE: ERROR %s\n' "$1"
  exit 4
}

# Read the whole file before changing to the repository root, so a relative path means what the
# caller meant. A CR left by a Windows editor would otherwise end up inside the regex or label.
[ -f "$file" ] && [ -r "$file" ] || fail "cannot read $file"
lines=()
while IFS= read -r line || [ -n "$line" ]; do
  lines+=("${line%$'\r'}")
done < "$file" || fail "cannot read $file"
# Some Windows editors start UTF-8 files with a byte-order mark, which would end up in line 1's max.
[ ${#lines[@]} -gt 0 ] && lines[0]=${lines[0]#$'\xef\xbb\xbf'}
# Follow a symlinked baseline file to the real one, so that is the file left out of the counts.
# Plain readlink in a loop, because old macOS has no readlink -f. The ./ keeps a name starting
# with a dash from reading as an option; the bound stops a link loop.
target=$file
case $target in /*) ;; *) target=./$target ;; esac
hops=0
while [ -L "$target" ] && [ "$hops" -lt 40 ]; do
  link=$(readlink "$target") || fail "cannot read $file"
  case $link in /*) target=$link ;; *) target=$(dirname "$target")/$link ;; esac
  hops=$((hops + 1))
done
file_dir=$(cd "$(dirname "$target")" && pwd -P) || fail "cannot read $file"
file_abs="$file_dir/$(basename "$target")"

root=$(git rev-parse --show-toplevel 2>/dev/null) || fail "not inside a git work tree"
root=$(cd "$root" && pwd -P)
cd "$root"

# A tracked baseline file names its own patterns, so it would count itself and never reach 0.
own=()
case $file_abs in "$root"/*) own=(":(exclude,top,literal)${file_abs#"$root"/}") ;; esac

errfile=$(mktemp)
trap 'rm -f "$errfile"' EXIT

# split_tabs <text>: sets fields to the tab-separated parts of <text>. read -a would merge two
# tabs in a row, and an empty label must be caught, not shifted into the regex.
split_tabs() {
  local rest=$1
  fields=()
  while :; do
    case $rest in
      *$'\t'*) fields+=("${rest%%$'\t'*}"); rest=${rest#*$'\t'} ;;
      *) fields+=("$rest"); return ;;
    esac
  done
}

rows="" risen="" fallen="" n=0
for line in ${lines[@]+"${lines[@]}"}; do
  n=$((n + 1))
  # A line of only spaces and tabs is blank too: an editor's stray indent shouldn't fail the run.
  [ -z "${line//[$' \t']/}" ] && continue
  case $line in '#'*) continue ;; esac
  split_tabs "$line"
  if [ ${#fields[@]} -lt 3 ] || [ -z "${fields[1]}" ] || [ -z "${fields[2]}" ]; then
    fail "line $n: needs <max>, <label> and <regex>, separated by tabs"
  fi
  max=${fields[0]} label=${fields[1]} regex=${fields[2]}
  # git grep -E reads \d as a plain d, so a Perl-style pattern matches nothing and reads as debt paid off.
  if [[ $regex =~ (^|[^\\])(\\\\)*\\[dD] ]]; then
    fail "line $n: \\d is not in git's extended regex; write [0-9] instead"
  fi
  case $max in ''|*[!0-9]*) fail "line $n: max \"$max\" is not a whole number" ;; esac
  # Read it as decimal: shell arithmetic takes a leading 0 as octal, so 08 would crash.
  # shortcut: a max over 18 digits overflows shell arithmetic, upgrade if a repo ever needs one.
  max=$((10#$max))
  # A trailing tab leaves an empty pathspec, which git rejects; skip it rather than fail.
  paths=()
  for p in "${fields[@]:3}"; do
    [ -n "$p" ] && paths+=("$p")
  done
  # git grep exits 1 when nothing matches; anything else non-zero is a bad regex or pathspec.
  # Submodules are another repository's files, so they never count, whatever git's config says.
  rc=0
  counts=$(git grep --no-recurse-submodules -I -h -c -E -e "$regex" -- ${paths[@]+"${paths[@]}"} ${own[@]+"${own[@]}"} 2>"$errfile") || rc=$?
  if [ "$rc" -gt 1 ]; then
    fail "line $n: git grep rejected it: $(head -1 "$errfile")"
  fi
  now=0
  for c in $counts; do
    now=$((now + c))
  done
  if [ "$now" -gt "$max" ]; then
    state=rise risen="${risen:+$risen, }$label"
  elif [ "$now" -lt "$max" ]; then
    state=fell fallen="${fallen:+$fallen, }$label"
  else
    state=same
  fi
  rows+="$label"$'\t'"$now"$'\t'"$max"$'\t'"$state"$'\n'
done

printf '%s' "$rows"
if [ -n "$risen" ]; then
  printf 'BASELINE: RISE %s\n' "$risen"
  exit 1
elif [ -n "$fallen" ]; then
  printf 'BASELINE: FELL %s\n' "$fallen"
  exit 2
fi
echo "BASELINE: PASS"

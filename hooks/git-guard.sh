#!/usr/bin/env bash
# PreToolUse guard for Bash calls: blocks force pushes, branch deletion and pull request merges outside ship.
# Allow = exit 0 with no output. Block = exit 2 with one message line on stderr.
# Pure bash 3.2 (stock macOS): no jq, python, ${var,,}, mapfile or associative arrays.
# It fails open: anything it can't read or parse is allowed, and branch protection is the backstop.
# shortcut: it reads only the top-level command line. Commands inside `bash -c '...'`, `eval`, a heredoc body,
# or a $( ) or backtick inside double quotes stay inside their quoted word and are not inspected;
# parse those when a session is seen getting around the guard that way.

case "$0" in
  */*) hooks_dir="${0%/*}" ;;
  *) hooks_dir="." ;;
esac
. "$hooks_dir/lib.sh" 2>/dev/null || exit 0

# Byte-wise indexing keeps the character scan fast on long commands.
LC_ALL=C
export LC_ALL

force_msg="dev-skills blocked a force push. Push without --force; if the push is refused, fetch and merge the remote branch, or stop and tell the owner."
delete_msg="dev-skills blocked deleting a branch. Leave the branch in place; the owner or the host removes it after the merge."
merge_msg="dev-skills blocked a pull request merge outside ship. Call the Skill tool with ship: it merges with skills/ship/scripts/merge-pr.sh once the required checks pass."

block_msg=""
# Regexes live in variables so bash 3.2 and 5 read them the same way.
short_re='^-[A-Za-z]+$'
assign_re='^[A-Za-z_][A-Za-z0-9_]*='
merge_re='pulls/[0-9]+/merge$'
git_or_gh_re='(^|[^[:alnum:]_])(git|gh)([^[:alnum:]_]|$)'

# check_git <args after git...>: sets block_msg when the git command force-pushes or deletes a branch.
check_git() {
  local sub="" word
  while [ "$#" -gt 0 ]; do
    case "$1" in
      -C|-c) shift ;;
      # The separate-value form of these global options would otherwise read the value as the subcommand.
      --git-dir|--work-tree|--namespace|--config-env) shift ;;
      -*) ;;
      *) sub="$1"; shift; break ;;
    esac
    [ "$#" -gt 0 ] && shift
  done
  case "$sub" in
    push)
      for word in "$@"; do
        case "$word" in
          --force|--force-with-lease|--force-with-lease=*|--force-if-includes|--mirror|+*) block_msg="$force_msg"; return 1 ;;
          --*) ;;
          -*f*) [[ $word =~ $short_re ]] && { block_msg="$force_msg"; return 1; } ;;
        esac
      done
      for word in "$@"; do
        case "$word" in
          --delete|--prune|:*) block_msg="$delete_msg"; return 1 ;;
          --*) ;;
          -*d*) [[ $word =~ $short_re ]] && { block_msg="$delete_msg"; return 1; } ;;
        esac
      done
      ;;
    branch)
      for word in "$@"; do
        case "$word" in
          --delete) block_msg="$delete_msg"; return 1 ;;
          --*) ;;
          -*[dD]*) [[ $word =~ $short_re ]] && { block_msg="$delete_msg"; return 1; } ;;
        esac
      done
      ;;
  esac
  return 0
}

# check_gh <args after gh...>: sets block_msg when the gh command merges a pull request or deletes a branch.
check_gh() {
  local word method="GET" path next="" first="" second=""
  if [ "$1" = "api" ]; then
    shift
    for word in "$@"; do
      if [ "$next" = "method" ]; then
        method="$word"; next=""; continue
      fi
      case "$word" in
        -X|--method) next="method" ;;
        --method=*) method="${word#--method=}" ;;
        -X*) method="${word#-X}" ;;
      esac
    done
    method="$(printf '%s' "$method" | tr '[:lower:]' '[:upper:]')"
    case "$method" in
      PUT|DELETE) ;;
      *) return 0 ;;
    esac
    for word in "$@"; do
      case "$word" in -*) continue ;; esac
      path="${word%%\?*}"
      if [ "$method" = "PUT" ] && [[ $path =~ $merge_re ]]; then
        block_msg="$merge_msg"; return 1
      fi
      if [ "$method" = "DELETE" ]; then
        case "$path" in *git/refs/heads/*) block_msg="$delete_msg"; return 1 ;; esac
      fi
    done
    return 0
  fi
  # gh takes flags between its subcommands, so read the first two words that aren't options.
  while [ "$#" -gt 0 ]; do
    case "$1" in
      -R|--repo) shift ;;
      -*) ;;
      *) if [ -z "$first" ]; then first="$1"; else second="$1"; break; fi ;;
    esac
    [ "$#" -gt 0 ] && shift
  done
  if [ "$first" = "pr" ] && [ "$second" = "merge" ]; then
    block_msg="$merge_msg"; return 1
  fi
  return 0
}

# check_simple <words...>: picks the rule by the first word after leading assignments and wrappers.
check_simple() {
  local name
  while [ "$#" -gt 0 ]; do
    case "${1##*/}" in
      sudo|command|env|exec) shift ;;
      *) [[ $1 =~ $assign_re ]] && shift || break ;;
    esac
  done
  [ "$#" -gt 0 ] || return 0
  name="${1##*/}"
  shift
  case "$name" in
    git) check_git "$@" ;;
    gh) check_gh "$@" ;;
    *) return 0 ;;
  esac
}

# end_simple: closes the current word and simple command, and checks it. Uses scan's locals.
end_simple() {
  if [ "$have_word" -eq 1 ]; then words[${#words[@]}]="$word"; fi
  word=""
  have_word=0
  if [ "${#words[@]}" -gt 0 ]; then
    check_simple "${words[@]}" || return 1
  fi
  words=()
  return 0
}

# scan <command>: splits the command into simple commands with a quote-aware scan, fills the array
# words for each, and calls check_simple on it. Returns 1 at the first one that blocks.
# Bash's ${var:i:1} costs time in proportion to the whole string, so it walks the text in short chunks.
# A backslash or a $ waits for the next character in the escape and dollar states, so no step looks ahead.
scan() {
  local text="$1" len=${#1} pos=0 chunk clen j c run quote="" have_word=0 word="" escape=0 dollar=0
  local -a words
  words=()
  while [ "$pos" -lt "$len" ]; do
    chunk="${text:pos:256}"
    clen=${#chunk}
    pos=$((pos + clen))
    j=0
    while [ "$j" -lt "$clen" ]; do
      c="${chunk:j:1}"
      j=$((j + 1))
      if [ "$escape" -eq 1 ]; then
        # A backslash keeps the next character in the word; before a newline it joins the lines.
        escape=0
        if [ "$c" != $'\n' ]; then word="$word$c"; have_word=1; fi
        continue
      fi
      if [ "$dollar" -eq 1 ]; then
        dollar=0
        if [ "$c" = "(" ]; then
          end_simple || return 1
          continue
        fi
        word="$word\$"
        have_word=1
      fi
      if [ "$quote" = "'" ]; then
        if [ "$c" = "'" ]; then
          quote=""
        else
          # Copies the rest of the quoted text in this chunk in one step, so a long quoted word stays fast.
          run="${chunk:j-1}"
          run="${run%%"'"*}"
          word="$word$run"
          j=$((j + ${#run} - 1))
        fi
        continue
      fi
      if [ "$c" = '\' ]; then
        escape=1
        continue
      fi
      if [ "$quote" = '"' ]; then
        if [ "$c" = '"' ]; then
          quote=""
        else
          run="${chunk:j-1}"
          run="${run%%[\\\"]*}"
          word="$word$run"
          j=$((j + ${#run} - 1))
        fi
        continue
      fi
      case "$c" in
        "'"|'"') quote="$c"; have_word=1 ;;
        '$') dollar=1 ;;
        $'\n'|';'|'&'|'|'|'('|')'|'`') end_simple || return 1 ;;
        ' '|$'\t')
          if [ "$have_word" -eq 1 ]; then words[${#words[@]}]="$word"; fi
          word=""
          have_word=0
          ;;
        *) word="$word$c"; have_word=1 ;;
      esac
    done
  done
  if [ "$dollar" -eq 1 ]; then word="$word\$"; have_word=1; fi
  end_simple || return 1
  return 0
}

hook_input
command="$(json_string command)" || exit 0
# Fast exit: most commands never name git or gh.
[[ $command =~ $git_or_gh_re ]] || exit 0
if ! scan "$command"; then
  printf '%s\n' "$block_msg" >&2
  exit 2
fi
exit 0

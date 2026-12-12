#!/usr/bin/env bash
# PreToolUse guard for Bash calls: blocks force pushes, branch deletion and pull request merges outside ship.
# Allow = exit 0 with no output. Block = exit 2 with one message line on stderr.
# Pure bash 3.2 (stock macOS): no jq, python, ${var,,}, mapfile or associative arrays.
# It fails open: anything it can't read or parse is allowed, and branch protection is the backstop.
# Leading VAR=value words and the words sudo, command, env, exec, if, while, until, do, then, else, elif, {, !, time, nohup,
# xargs, and timeout with its duration, are dropped before the command is matched.
# Comments and heredoc bodies are skipped: they are text, not commands.
# shortcut: it reads only the top-level command line. Commands inside `bash -c '...'` or `eval`, or a $( ) or
# backtick inside double quotes, stay inside their quoted word, and heredoc bodies are skipped, so a body fed
# to a shell (bash <<EOF) is not inspected; parse those when a session is seen getting around the guard that way.

case "$0" in
  */*) hooks_dir="${0%/*}" ;;
  *) hooks_dir="." ;;
esac
. "$hooks_dir/lib.sh" 2>/dev/null || exit 0

force_msg="dev-skills blocked a force push. Push without --force; if the push is refused, fetch and merge the remote branch, or stop and tell the owner."
delete_msg="dev-skills blocked deleting a branch: it may hold work that exists nowhere else. Leave it for the owner or the host; a local branch whose work is merged can go with git branch -d, which refuses unmerged work."
merge_msg="dev-skills blocked a pull request merge outside ship. Call the Skill tool with \`ship\`: it merges with skills/ship/scripts/merge-pr.sh once the required checks pass."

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
      # git branch -d refuses to delete a branch with unmerged work, so it loses nothing and is allowed.
      # -D, or -d with --force, deletes unmerged work and is blocked.
      local del=0 force=0
      for word in "$@"; do
        case "$word" in
          --delete) del=1 ;;
          --force) force=1 ;;
          --*) ;;
          -*)
            if [[ $word =~ $short_re ]]; then
              case "$word" in *D*) block_msg="$delete_msg"; return 1 ;; esac
              case "$word" in *d*) del=1 ;; esac
              case "$word" in *f*) force=1 ;; esac
            fi
            ;;
        esac
      done
      if [ "$del" -eq 1 ] && [ "$force" -eq 1 ]; then block_msg="$delete_msg"; return 1; fi
      ;;
  esac
  return 0
}

# check_gh <args after gh...>: sets block_msg when the gh command merges a pull request, deletes a branch,
# or force-updates one through the REST API. GraphQL calls are not inspected.
check_gh() {
  local word method="GET" path next="" first="" second="" field="" force=0
  if [ "$1" = "api" ]; then
    shift
    for word in "$@"; do
      if [ "$next" = "method" ]; then
        method="$word"; next=""; continue
      fi
      if [ "$next" = "field" ]; then
        field="$word"; next=""
      else
        field=""
        case "$word" in
          -X|--method) next="method" ;;
          --method=*) method="${word#--method=}" ;;
          -X*) method="${word#-X}" ;;
          -f|-F|--field|--raw-field) next="field" ;;
          --field=*|--raw-field=*) field="${word#*=}" ;;
          -f*|-F*) field="${word#-?}" ;;
        esac
      fi
      if [ -n "$field" ] && [ "$(printf '%s' "$field" | tr '[:upper:]' '[:lower:]')" = "force=true" ]; then
        force=1
      fi
    done
    method="$(printf '%s' "$method" | tr '[:lower:]' '[:upper:]')"
    case "$method" in
      PUT|DELETE) ;;
      PATCH) [ "$force" -eq 1 ] || return 0 ;;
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
      # A ref update with force=true moves a branch the way a force push does.
      if [ "$method" = "PATCH" ]; then
        case "$path" in *git/refs/heads/*) block_msg="$force_msg"; return 1 ;; esac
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

# check_simple <words...>: picks the rule by the first word after leading assignments, keywords and wrappers.
check_simple() {
  local name
  while [ "$#" -gt 0 ]; do
    case "${1##*/}" in
      sudo|command|env|exec|if|while|until|do|then|else|elif|'{'|'!'|time|nohup|xargs) shift ;;
      timeout) shift; [ "$#" -gt 0 ] && shift ;;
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

# push_word: ends the current word. A word right after a << operator is that heredoc's end word.
# Uses scan's locals.
push_word() {
  if [ "$have_word" -eq 1 ]; then
    # A word starting with a digit follows a bit shift such as 1 << 3, not a heredoc.
    if [ "$hd_wait" -eq 1 ] && [[ $word != [0-9]* ]]; then
      hd_list[${#hd_list[@]}]="$hd_dash$word"
      hd_wait=0
    else
      hd_wait=0
      words[${#words[@]}]="$word"
    fi
  fi
  word=""
  have_word=0
}

# end_simple: closes the current word and simple command, and checks it. Uses scan's locals.
end_simple() {
  push_word
  if [ "${#words[@]}" -gt 0 ]; then
    check_simple "${words[@]}" || return 1
  fi
  words=()
  return 0
}

# scan <command>: splits the command into simple commands with a quote-aware scan, fills the array
# words for each, and calls check_simple on it. Returns 1 at the first one that blocks.
# Bash's ${var:i:1} costs time in proportion to the whole string, so it walks the text in short chunks.
# shortcut: the scan grows faster than linear (many backslash escapes are the worst case), so a command past
# about 100 KB may hit the hook's timeout and is then allowed; upgrade the scan if real commands get that large.
# A backslash, a $ or a < waits for the next character in the escape, dollar and lt states, so no step looks ahead.
# A # that starts a word skips to the end of the line. A heredoc body (<<WORD, <<-WORD, <<'WORD', <<"WORD")
# is skipped from the end of the operator's line to the line that is exactly WORD (after leading tabs for <<-).
scan() {
  local text="$1" len=${#1} pos=0 chunk clen j c run quote="" have_word=0 word="" escape=0 dollar=0
  local skip="" lt=0 arith=0 prev="" p hd_wait=0 hd_dash=0 hd_i=0 hd_end line
  local -a words hd_list
  words=()
  hd_list=()
  while [ "$pos" -lt "$len" ]; do
    chunk="${text:pos:256}"
    clen=${#chunk}
    pos=$((pos + clen))
    j=0
    while [ "$j" -lt "$clen" ]; do
      c="${chunk:j:1}"
      j=$((j + 1))
      if [ "$skip" = "heredoc" ]; then
        if [ "$c" = $'\n' ]; then
          line="${line%$'\r'}"
          hd_end="${hd_list[hd_i]}"
          if [ "${hd_end:0:1}" = "1" ]; then
            while [ "${line:0:1}" = $'\t' ]; do line="${line#?}"; done
          fi
          if [ "$line" = "${hd_end#?}" ]; then
            hd_i=$((hd_i + 1))
            if [ "$hd_i" -ge "${#hd_list[@]}" ]; then
              skip=""
              hd_list=()
              hd_i=0
            fi
          fi
          line=""
        else
          run="${chunk:j-1}"
          run="${run%%$'\n'*}"
          line="$line$run"
          j=$((j + ${#run} - 1))
        fi
        continue
      fi
      if [ "$skip" = "comment" ]; then
        if [ "$c" != $'\n' ]; then
          run="${chunk:j-1}"
          run="${run%%$'\n'*}"
          j=$((j + ${#run} - 1))
          continue
        fi
        # The newline that ends a comment still ends the command.
        skip=""
      fi
      if [ "$lt" -gt 0 ]; then
        # Exactly two < make a heredoc operator; three make a here-string, which has no body.
        if [ "$c" = "<" ]; then
          lt=$((lt + 1))
          continue
        fi
        # Inside (( )) or $(( )), << is a bit shift.
        if [ "$lt" -eq 2 ] && [ "$arith" -eq 0 ]; then
          hd_wait=1
          hd_dash=0
          lt=0
          if [ "$c" = "-" ]; then
            hd_dash=1
            continue
          fi
        fi
        lt=0
      fi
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
          prev="("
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
      # prev is the last unquoted character, so (( and )) can open and close an arithmetic expression.
      p="$prev"
      prev="$c"
      case "$c" in
        "'"|'"') quote="$c"; have_word=1 ;;
        '$') dollar=1 ;;
        '#')
          if [ "$have_word" -eq 1 ]; then word="$word$c"; else skip="comment"; fi
          ;;
        '<') push_word; lt=1 ;;
        $'\n')
          end_simple || return 1
          hd_wait=0
          if [ "${#hd_list[@]}" -gt 0 ]; then
            skip="heredoc"
            hd_i=0
            line=""
          fi
          ;;
        '(')
          [ "$p" = "(" ] && arith=$((arith + 1))
          end_simple || return 1
          ;;
        ')')
          if [ "$p" = ")" ] && [ "$arith" -gt 0 ]; then
            arith=$((arith - 1))
            prev=""
          fi
          end_simple || return 1
          ;;
        ';'|'&'|'|'|'`') end_simple || return 1 ;;
        ' '|$'\t') push_word ;;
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

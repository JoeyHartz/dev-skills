#!/usr/bin/env bash
# PreToolUse guard for Bash calls. Blocks force pushes, branch deletion, pull request merges outside ship, and wipes
# (a recursive rm, chmod or chown of the root, a home or a system folder; mkfs, wipefs, blkdiscard, shred, dd or a
# > redirect onto a raw disk; a fork bomb). Pauses a git discard once per exact command and session. Asks before
# pkill, killall and a git config write with --global or --system.
# Allow = exit 0 with no output. Block and pause = exit 2 with one message line on stderr.
# Ask = exit 0 with one line of PreToolUse JSON on stdout whose permissionDecision is "ask".
# A block anywhere in the command wins over a pause or an ask, and a pause wins over an ask.
# Pure bash 3.2 (stock macOS): no jq, python, ${var,,}, mapfile or associative arrays. No network.
# It fails open: anything it can't read or parse is allowed, and branch protection is the backstop.
# Leading VAR=value words and the words sudo, doas, command, env, exec, if, while, until, do, then, else, elif, {, !,
# time, nohup, nice, ionice, setsid, stdbuf, xargs and timeout, with their options, and function <name>, are dropped
# before the command is matched.
# Comments and heredoc bodies are skipped: they are text, not commands.
# Scanned inside, up to 8 levels deep: the string after -c for bash, sh, zsh and dash; the words after eval; the
# remote command after ssh <host>. Past 8 levels the inner command is allowed.
# shortcut: a heredoc body fed to a shell (bash <<EOF) and a $( ) or backtick inside double quotes stay unread;
# parse those when a session is seen getting around the guard that way.

case "$0" in
  */*) hooks_dir="${0%/*}" ;;
  *) hooks_dir="." ;;
esac
. "$hooks_dir/lib.sh" 2>/dev/null || exit 0

force_msg="dev-skills blocked a force push. Push without --force; if the push is refused, fetch and merge the remote branch, or stop and tell the owner."
delete_msg="dev-skills blocked deleting a branch: it may hold work that exists nowhere else. Leave it for the owner or the host; a local branch whose work is merged can go with git branch -d, which refuses unmerged work."
merge_msg="dev-skills blocked a pull request merge outside ship. Call the Skill tool with \`ship\`: it merges with skills/ship/scripts/merge-pr.sh once the required checks pass."
wipe_msg="dev-skills blocked a command that would wipe a disk, the root folder, a home folder or a system folder. Nothing brings that back; if the owner really wants it, hand them the command to run themselves."
discard_msg="dev-skills paused a git command that throws away uncommitted, stashed or untracked work. Run git status and git stash list, make sure nothing there is the owner's or unsaved, then run the exact same command again; it pauses once per command."
ask_reason="dev-skills asks first: this command can stop processes or change git settings outside this project, and those may belong to the owner's other work."

block_msg=""
# A discard or an ask found anywhere in the command; acted on only when nothing blocks.
discard_hit=0
ask_hit=0
scan_depth=0
max_depth=8
# Regexes live in variables so bash 3.2 and 5 read them the same way.
short_re='^-[A-Za-z]+$'
assign_re='^[A-Za-z_][A-Za-z0-9_]*='
merge_re='pulls/[0-9]+/merge$'
# The fast exit: a command that names none of these words, no /dev/ path and no function definition runs no scan.
guard_re='(^|[^[:alnum:]_])(git|gh|rm|chmod|chown|mkfs|wipefs|blkdiscard|shred|dd|pkill|killall|bash|sh|zsh|dash|eval|ssh)([^[:alnum:]_]|$)|/dev/|\)[[:space:]]*\{'
system_re='^/(bin|boot|cores|dev|etc|home|lib|lib32|lib64|libx32|opt|proc|root|run|sbin|srv|sys|usr|var|Applications|Library|Network|System|Users|Volumes|private|private/etc|private/var)$'
user_home_re='^/(home|Users)/[^/]+$'
home_var_re='^\$(HOME|\{HOME(:[^}]*)?\})$'
digits_re='^[0-9]+$'
dup_re='^[0-9]*-?$'
fn_open_re='\(\)[[:space:]]*\{'
fn_re='([A-Za-z_:][A-Za-z0-9_:]*)[[:space:]]*\(\)[[:space:]]*\{([^{}]*)\}'
session_re='^[A-Za-z0-9_-][A-Za-z0-9._-]*$'

# check_git <args after git...>: sets block_msg when the git command force-pushes or deletes a branch, sets
# discard_hit when it throws away work, and sets ask_hit through check_git_config.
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
    # A discard is marked, not blocked, so the scan goes on to find any block later in the line.
    reset) has_word --hard "$@" && discard_hit=1 ;;
    clean)
      if { has_word --force "$@" || has_short f "$@"; } && ! has_word --dry-run "$@" && ! has_short n "$@"; then
        discard_hit=1
      fi
      ;;
    checkout) { has_word --force "$@" || has_short f "$@" || whole_tree "$@"; } && discard_hit=1 ;;
    restore)
      # --staged alone only unstages; with --worktree (-W) it also overwrites the files.
      if whole_tree "$@" && ! { { has_word --staged "$@" || has_short S "$@"; } &&
        ! has_word --worktree "$@" && ! has_short W "$@"; }; then
        discard_hit=1
      fi
      ;;
    stash)
      for word in "$@"; do
        case "$word" in
          -*) ;;
          drop|clear) discard_hit=1; break ;;
          *) break ;;
        esac
      done
      ;;
    config) check_git_config "$@" ;;
  esac
  return 0
}

# has_word <word> <words...>: returns 0 when one of the words is exactly <word>.
has_word() {
  local want="$1" word
  shift
  for word in "$@"; do
    [ "$word" = "$want" ] && return 0
  done
  return 1
}

# has_short <letter> <words...>: returns 0 when a short-option bundle before -- holds the letter, so -fdx counts as -f.
has_short() {
  local letter="$1" word
  shift
  for word in "$@"; do
    case "$word" in
      --) return 1 ;;
      --*) ;;
      -*"$letter"*) [[ $word =~ $short_re ]] && return 0 ;;
    esac
  done
  return 1
}

# whole_tree <words...>: returns 0 when a pathspec names the whole working tree.
whole_tree() {
  local word
  for word in "$@"; do
    case "$word" in .|./|:/|:/.|'*'|':(top)') return 0 ;; esac
  done
  return 1
}

# check_git_config <args after config>: sets ask_hit when the command writes --global or --system settings.
# Reads (--get*, --list, -l, the get and list verbs, or a single key with no value) stay allowed.
check_git_config() {
  local word wide=0 write=0 read=0 skip=0 verb="" positional=0
  for word in "$@"; do
    if [ "$skip" -eq 1 ]; then skip=0; continue; fi
    case "$word" in
      --global|--system) wide=1 ;;
      --get|--get-all|--get-regexp|--get-urlmatch|--get-color|--get-colorbool|--list|-l) read=1 ;;
      --unset|--unset-all|--add|--replace-all|--edit|-e|--rename-section|--remove-section) write=1 ;;
      --type|--default|--comment|--value|--blob|--file|-f) skip=1 ;;
      -*) ;;
      *)
        if [ "$positional" -eq 0 ] && [ -z "$verb" ]; then
          case "$word" in
            get|list) verb="read"; continue ;;
            set|unset|rename-section|remove-section|edit) verb="write"; continue ;;
          esac
        fi
        positional=$((positional + 1))
        ;;
    esac
  done
  [ "$wide" -eq 1 ] || return 0
  if [ "$write" -eq 1 ] || [ "$verb" = "write" ]; then
    ask_hit=1
  elif [ "$read" -eq 0 ] && [ "$verb" != "read" ] && [ "$positional" -ge 2 ]; then
    ask_hit=1
  fi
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

# is_wipe_target <path>: returns 0 when the path is the root, a home or a system folder, or everything in one.
# // and /./ collapse and a trailing / or /. drops, so /etc//, /etc/. and /home//alice are caught.
is_wipe_target() {
  local t="$1" base home sl=/ dsl=// dot=/./
  [ -n "$t" ] || return 1
  while [[ $t == *//* ]]; do t="${t//"$dsl"/$sl}"; done
  while [[ $t == */./* ]]; do t="${t//"$dot"/$sl}"; done
  while :; do
    case "$t" in
      /.) t=/ ;;
      ?*/.) t="${t%/.}" ;;
      ?*/) t="${t%/}" ;;
      *) break ;;
    esac
  done
  base="$t"
  # A glob for everything in a folder (*, .*, .[!.]*, .??*) wipes the folder too.
  if [[ $t == */* ]]; then
    case "${t##*/}" in
      '*'|'.*'|'.[!.]*'|'.[^.]*'|'.??*') base="${t%/*}"; [ -n "$base" ] || base=/ ;;
    esac
  fi
  [ "$base" = / ] && return 0
  [[ $base =~ $system_re ]] && return 0
  [[ $base =~ $user_home_re ]] && return 0
  [[ $base =~ $home_var_re ]] && return 0
  [[ $base == "~"* && $base != */* ]] && return 0
  home="${HOME%/}"
  [ -n "$home" ] && [ "$base" = "$home" ] && return 0
  return 1
}

# is_raw_device <path>: returns 0 for a whole disk, partition or volume device (megapowers' list).
is_raw_device() {
  case "$1" in
    /dev/sd*|/dev/nvme*|/dev/vd*|/dev/xvd*|/dev/mmcblk*|/dev/disk*|/dev/rdisk*|/dev/mapper/*|/dev/dm-*|/dev/md*) return 0 ;;
    /dev/loop[0-9]*|/dev/hd*) return 0 ;;
  esac
  return 1
}

# check_tree <letters> <args...>: blocks a recursive rm, chmod or chown that names the root, a home or a system
# folder, or that says --no-preserve-root. Recursive means --recursive or a short-option bundle with one of the letters.
check_tree() {
  local letters="$1" word recursive=0 opts=1 nopreserve=0 target
  local -a targets
  targets=()
  shift
  for word in "$@"; do
    if [ "$opts" -eq 1 ]; then
      case "$word" in
        --) opts=0; continue ;;
        --recursive) recursive=1; continue ;;
        --no-preserve-root) nopreserve=1; continue ;;
        --*) continue ;;
      esac
      if [[ $word =~ $short_re ]]; then
        case "$word" in *[$letters]*) recursive=1 ;; esac
        continue
      fi
    fi
    targets[${#targets[@]}]="$word"
  done
  [ "$recursive" -eq 1 ] || return 0
  if [ "$nopreserve" -eq 1 ]; then block_msg="$wipe_msg"; return 1; fi
  for target in "${targets[@]}"; do
    if is_wipe_target "$target"; then block_msg="$wipe_msg"; return 1; fi
  done
  return 0
}

# check_disk <name> <args...>: blocks mkfs, shred, blkdiscard, an erasing wipefs, or dd of= aimed at a raw disk.
# wipefs without -a or -o only lists, and wipefs -n or blkdiscard --dry-run changes nothing, so those are allowed.
check_disk() {
  local name="$1" word device=0 erase=0 dry=0
  shift
  for word in "$@"; do
    if [ "$name" = "dd" ]; then
      case "$word" in of=*) is_raw_device "${word#of=}" && device=1 ;; esac
      continue
    fi
    is_raw_device "$word" && device=1
    case "$word" in
      --dry-run|--no-act) dry=1 ;;
      --all|--offset|--offset=*) erase=1 ;;
      --*) ;;
      -*)
        if [[ $word =~ $short_re ]]; then
          case "$word" in *[ao]*) erase=1 ;; esac
          case "$word" in *n*) [ "$name" = "wipefs" ] && dry=1 ;; esac
        fi
        ;;
    esac
  done
  [ "$device" -eq 1 ] || return 0
  case "$name" in
    wipefs) [ "$erase" -eq 1 ] && [ "$dry" -eq 0 ] || return 0 ;;
    blkdiscard) [ "$dry" -eq 0 ] || return 0 ;;
  esac
  block_msg="$wipe_msg"
  return 1
}

# fork_bomb <text>: returns 0 when the text defines a function that runs itself in the background.
# A function that only backgrounds a pipeline, such as f(){ tail -f log | grep x & }, is ordinary shell.
fork_bomb() {
  local rest="$1" name body bg op ch sp=" "
  while [[ $rest =~ $fn_re ]]; do
    name="${BASH_REMATCH[1]}"
    body="${BASH_REMATCH[2]}"
    rest="${rest#*"${BASH_REMATCH[0]}"}"
    bg="$body"
    for op in '&&' '>&' '<&' '&>'; do bg="${bg//"$op"/}"; done
    case "$bg" in *'&'*) ;; *) continue ;; esac
    for ch in '|' '&' ';' '(' ')' '{' '}' '<' '>' $'\t' $'\n'; do body="${body//"$ch"/$sp}"; done
    case " $body " in *" $name "*) return 0 ;; esac
  done
  return 1
}

# scan_nested <command>: scans a command found inside another one level deeper; past max_depth it is allowed.
scan_nested() {
  local rc
  [ -n "$1" ] || return 0
  [ "$scan_depth" -lt "$max_depth" ] || return 0
  scan_depth=$((scan_depth + 1))
  scan "$1"
  rc=$?
  scan_depth=$((scan_depth - 1))
  return "$rc"
}

# scan_shell <args after bash, sh, zsh or dash>: scans the string after -c (or a bundle such as -lc).
scan_shell() {
  local word take=0
  for word in "$@"; do
    if [ "$take" -eq 1 ]; then
      scan_nested "$word"
      return
    fi
    case "$word" in
      --*) ;;
      -*c*) [[ $word =~ $short_re ]] && take=1 ;;
    esac
  done
  return 0
}

# scan_ssh <args after ssh>: skips ssh's options and the host, then scans the remote command.
scan_ssh() {
  local opt ch
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --) shift; break ;;
      -?*)
        opt="${1#-}"
        shift
        # An option letter that takes a value takes the rest of the word, or the next word when none is left.
        while [ -n "$opt" ]; do
          ch="${opt:0:1}"
          opt="${opt#?}"
          case "$ch" in
            [BbcDEeFIiJLlmOoPpQRSWw]) [ -z "$opt" ] && [ "$#" -gt 0 ] && shift; break ;;
          esac
        done
        ;;
      *) break ;;
    esac
  done
  [ "$#" -gt 1 ] || return 0
  shift
  scan_nested "$*"
}

# check_simple <words...>: picks the rule by the first word after leading assignments, keywords and wrappers.
check_simple() {
  local name opt
  while [ "$#" -gt 0 ]; do
    name="${1##*/}"
    case "$name" in
      if|while|until|do|then|else|elif|'{'|'!') shift ;;
      function) shift; [ "$#" -gt 0 ] && shift ;;
      sudo|doas|command|env|exec|time|nohup|nice|ionice|setsid|stdbuf|xargs|timeout)
        shift
        # Drops the wrapper's options, the value of an option that takes one, and env's assignments.
        while [ "$#" -gt 0 ]; do
          case "$1" in
            --) shift; break ;;
            -*)
              opt="$1"
              shift
              case "$name:$opt" in
                sudo:-[CDghprtUu]|doas:-u|env:-[CSu]|env:--unset|env:--chdir|exec:-a|nice:-n|ionice:-[cnp]) [ "$#" -gt 0 ] && shift ;;
                stdbuf:-[eio]|timeout:-[ks]|timeout:--signal|timeout:--kill-after|xargs:-[EILPadns]) [ "$#" -gt 0 ] && shift ;;
              esac
              ;;
            *)
              if [ "$name" = "env" ] && [[ $1 =~ $assign_re ]]; then shift; else break; fi
              ;;
          esac
        done
        # timeout's first word after its options is the duration.
        [ "$name" = "timeout" ] && [ "$#" -gt 0 ] && shift
        ;;
      *) [[ $1 =~ $assign_re ]] && shift || break ;;
    esac
  done
  [ "$#" -gt 0 ] || return 0
  name="${1##*/}"
  shift
  case "$name" in
    git) check_git "$@" ;;
    gh) check_gh "$@" ;;
    rm) check_tree rR "$@" ;;
    chmod|chown) check_tree R "$@" ;;
    dd|mkfs|mkfs.*|wipefs|blkdiscard|shred) check_disk "$name" "$@" ;;
    pkill|killall) ask_hit=1 ;;
    bash|sh|zsh|dash) scan_shell "$@" ;;
    eval) scan_nested "$*" ;;
    ssh) scan_ssh "$@" ;;
    *) return 0 ;;
  esac
}

# push_word: ends the current word. A word right after a << operator is that heredoc's end word, and a word
# right after > is a redirect target, checked for a raw disk and kept out of the command's words.
# Uses scan's locals.
push_word() {
  if [ "$have_word" -eq 1 ]; then
    # A word starting with a digit follows a bit shift such as 1 << 3, not a heredoc.
    if [ "$hd_wait" -eq 1 ] && [[ $word != [0-9]* ]]; then
      hd_list[${#hd_list[@]}]="$hd_dash$word"
      hd_wait=0
    elif [ "$redir" -gt 0 ]; then
      hd_wait=0
      # After >& a number or - copies a file descriptor; any other word is a file, as after >.
      if [ "$redir" -eq 1 ] || ! [[ $word =~ $dup_re ]]; then
        is_raw_device "$word" && redir_hit=1
      fi
      redir=0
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
  redir=0
  if [ "${#words[@]}" -gt 0 ]; then
    check_simple "${words[@]}" || return 1
  fi
  words=()
  if [ "$redir_hit" -eq 1 ]; then
    block_msg="$wipe_msg"
    return 1
  fi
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
# When want_bare is 1, bare collects the unquoted text outside comments and heredocs for the fork-bomb check.
scan() {
  local text="$1" len=${#1} pos=0 chunk clen j c run quote="" have_word=0 word="" escape=0 dollar=0
  local skip="" lt=0 arith=0 prev="" p hd_wait=0 hd_dash=0 hd_i=0 hd_end line redir=0 redir_hit=0 bare=""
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
      [ "$want_bare" -eq 0 ] || bare="$bare$c"
      case "$c" in
        "'"|'"') quote="$c"; have_word=1 ;;
        '$') dollar=1 ;;
        '#')
          if [ "$have_word" -eq 1 ]; then word="$word$c"; else skip="comment"; fi
          ;;
        '<') push_word; lt=1 ;;
        '>')
          # >> and >| are one operator. A word of digits before > is the descriptor it redirects.
          if [ "$p" != ">" ]; then
            if [ "$have_word" -eq 1 ] && [[ $word =~ $digits_re ]]; then
              word=""
              have_word=0
            fi
            push_word
            redir=1
          fi
          ;;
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
        '&'|'|')
          if [ "$p" = ">" ] && [ "$c" = "&" ]; then
            redir=2
          elif [ "$p" != ">" ]; then
            end_simple || return 1
          fi
          ;;
        ';'|'`') end_simple || return 1 ;;
        ' '|$'\t') push_word ;;
        *) word="$word$c"; have_word=1 ;;
      esac
    done
  done
  if [ "$dollar" -eq 1 ]; then word="$word\$"; have_word=1; fi
  end_simple || return 1
  if [ "$want_bare" -eq 1 ] && fork_bomb "$bare"; then
    block_msg="$wipe_msg"
    return 1
  fi
  return 0
}

# discard_first_sight: returns 0 when this session hasn't run this exact command before, after writing the marker
# that lets it run next time. No usable session_id, or a marker that can't be written, returns 1, so the guard
# can never pause the same command twice. Writing a marker also removes markers older than 7 days.
discard_first_sight() {
  local session root dir
  session="$(json_string session_id)" || return 1
  [[ $session =~ $session_re ]] || return 1
  root="${TMPDIR:-/tmp}"
  root="${root%/}/dev-skills-guard"
  dir="$root/$session"
  # cksum prints the CRC and the byte count of the exact command text.
  set -- $(printf '%s' "$command" | cksum 2>/dev/null)
  [ "$#" -ge 2 ] || return 1
  (umask 077 && mkdir -p "$dir") 2>/dev/null || return 1
  (set -C && : > "$dir/$1-$2") 2>/dev/null || return 1
  find "$root" -type f -mmin +10080 -exec rm -f {} + 2>/dev/null
  find "$root" -mindepth 1 -type d -empty -mmin +10080 -exec rmdir {} + 2>/dev/null
  return 0
}

hook_input
command="$(json_string command)" || exit 0
# Fast exit: most commands name no guarded word. Quotes and backslashes are dropped first, as the shell drops
# them, so r"m" and \rm still name rm.
q='"'
a="'"
bs='\'
plain="${command//"$q"/}"
plain="${plain//"$a"/}"
plain="${plain//"$bs"/}"
[[ $plain =~ $guard_re ]] || exit 0
want_bare=0
[[ $command =~ $fn_open_re ]] && want_bare=1
if ! scan "$command"; then
  printf '%s\n' "$block_msg" >&2
  exit 2
fi
if [ "$discard_hit" -eq 1 ] && discard_first_sight; then
  printf '%s\n' "$discard_msg" >&2
  exit 2
fi
if [ "$ask_hit" -eq 1 ]; then
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}\n' \
    "$(json_escape "$ask_reason")"
fi
exit 0

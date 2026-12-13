#!/usr/bin/env bash
# PreToolUse guard for Bash calls. Blocks force pushes, branch deletion, pull request merges outside ship, and wipes
# (a recursive rm, chmod or chown, or a find -delete or -exec rm, of the root, a home or a system folder or a parent
# such as ../..; mkfs, wipefs, blkdiscard, shred, truncate, tee, cp, mv, dd or a > redirect onto a raw disk; a fork
# bomb). Pauses a git discard once per exact command and session. Asks before pkill, killall and a git config
# write with --global or --system.
# Allow = exit 0 with no output. Block and pause = exit 2 with one message line on stderr.
# Ask = exit 0 with one line of PreToolUse JSON on stdout whose permissionDecision is "ask".
# A block anywhere in the command wins over a pause or an ask, and a pause wins over an ask.
# Pure bash 3.2 (stock macOS): no jq, python, ${var,,}, mapfile or associative arrays. No network.
# It fails open: anything it can't read or parse is allowed, and branch protection is the backstop.
# Leading VAR=value words and the words sudo, doas, command, env, exec, if, while, until, do, then, else, elif, {, !,
# time, nohup, nice, ionice, setsid, stdbuf, xargs and timeout, with their options, and function <name>, are dropped
# before the command is matched.
# Comments and heredoc bodies are skipped: they are text, not commands.
# Scanned inside, up to 8 levels deep: the command string of bash, sh, zsh, dash, ksh and ash -c; the words after
# eval; env -S's string; su's and runuser's -c command; the remote command after ssh <host>; find's -exec, -execdir, -ok and -okdir commands.
# Past 8 levels the inner command is allowed.
# A $( ) inside double quotes is scanned as a command, and $'...' as a quote whose backslash escapes the next character.
# shortcut: these stay unread: a heredoc body fed to a shell (bash <<EOF); a backtick inside double quotes; the
# escapes in $'...' (rm -rf $'\x2f' is read as x2f); brace and glob targets the shell expands (/{etc,usr}, /e*); a
# target held in a variable other than HOME; other shells (fish, csh, python -c). Parse those when a session is seen
# getting around the guard that way.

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
# The fast exit: a command that names none of these words, no /dev/ path and no fork-bomb shape runs no scan.
guard_re='(^|[^[:alnum:]_])(git|gh|rm|chmod|chown|find|mkfs|wipefs|blkdiscard|shred|dd|pkill|killall|bash|sh|zsh|dash|ksh|ash|su|runuser|eval|env|ssh)([^[:alnum:]_]|$)|/dev/'
system_re='^/(bin|boot|cores|dev|etc|home|lib|lib32|lib64|libx32|opt|proc|root|run|sbin|srv|sys|usr|var|Applications|Library|Network|System|Users|Volumes|private|private/etc|private/var)$'
user_home_re='^/(home|Users)/[^/]+$'
home_var_re='^\$(HOME|\{HOME(:[^}]*)?\})$'
digits_re='^[0-9]+$'
dup_re='^[0-9]*-?$'
parent_re='^\.\.(/\.\.)*$'
# A function definition (name() { or function name {) whose body has a lone & that backgrounds a command, so
# ordinary definitions, even with && or 2>&1, never match and cost one regex test.
fn_re='(function[[:space:]]+([A-Za-z_:][A-Za-z0-9_:]*)([[:space:]]*\(\))?|([A-Za-z_:][A-Za-z0-9_:]*)[[:space:]]*\(\))[[:space:]]*\{([^{}]*[^{}&<>]&([^{}&>][^{}]*)?)\}'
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
          --force|--force=*|+*) block_msg="$force_msg"; return 1 ;;
          # git takes any unique prefix of a long option, so --force-w is --force-with-lease and --mi is --mirror.
          --*) if long_opt "$word" --force-with-lease 9 || long_opt "$word" --force-if-includes 9 ||
            long_opt "$word" --mirror 4; then block_msg="$force_msg"; return 1; fi ;;
          -*f*) [[ $word =~ $short_re ]] && { block_msg="$force_msg"; return 1; } ;;
        esac
      done
      for word in "$@"; do
        case "$word" in
          :*) block_msg="$delete_msg"; return 1 ;;
          --*) if long_opt "$word" --delete 4 || long_opt "$word" --prune 5; then block_msg="$delete_msg"; return 1; fi ;;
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
          --*)
            long_opt "$word" --delete 5 && del=1
            long_opt "$word" --force 6 && force=1
            ;;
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
    reset) has_long --hard 4 "$@" && discard_hit=1 ;;
    clean)
      if { has_long --force 4 "$@" || has_short f "$@"; } && ! has_long --dry-run 4 "$@" && ! has_short n "$@"; then
        discard_hit=1
      fi
      ;;
    checkout) { has_long --force 4 "$@" || has_short f "$@" || whole_tree "$@"; } && discard_hit=1 ;;
    # switch --force-create (-C) only resets a branch pointer, so only --force, -f and --discard-changes count.
    switch) { has_word --force "$@" || has_long --discard-changes 4 "$@" || has_short f "$@"; } && discard_hit=1 ;;
    restore)
      # --staged alone only unstages; with --worktree (-W) it also overwrites the files.
      if whole_tree "$@" && ! { { has_long --staged 5 "$@" || has_short S "$@"; } &&
        ! has_long --worktree 4 "$@" && ! has_short W "$@"; }; then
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

# long_opt <word> <option> <min>: returns 0 when the word, less any =value, is the option or a prefix of it at
# least <min> characters long. git and GNU tools take any unique prefix of a long option; <min> is where it gets unique.
long_opt() {
  local word="${1%%=*}"
  [ "${#word}" -ge "$3" ] || return 1
  case "$2" in "$word"*) return 0 ;; esac
  return 1
}

# has_long <option> <min> <words...>: returns 0 when a word before -- matches the option, as long_opt reads it.
has_long() {
  local option="$1" min="$2" word
  shift 2
  for word in "$@"; do
    case "$word" in
      --) return 1 ;;
      --*) long_opt "$word" "$option" "$min" && return 0 ;;
    esac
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

# is_prefix <word> <option>: returns 0 when the word is the option or a prefix of it at least 4 characters long.
is_prefix() {
  [ "${#1}" -ge 4 ] || return 1
  case "$2" in "$1"*) return 0 ;; esac
  return 1
}

# check_git_config <args after config>: sets ask_hit when the command writes --global or --system settings.
# Reads (--get*, --list, -l, the get and list verbs, or a single key with no value) stay allowed.
check_git_config() {
  local word wide=0 write=0 read=0 skip=0 verb="" positional=0
  for word in "$@"; do
    if [ "$skip" -eq 1 ]; then skip=0; continue; fi
    # git takes any unique prefix of a long option, so --glob is --global and --uns is --unset.
    case "$word" in
      --gl*) is_prefix "$word" --global && wide=1 ;;
      --sy*) is_prefix "$word" --system && wide=1 ;;
      --ge*|-l) read=1 ;;
      --li*) is_prefix "$word" --list && read=1 ;;
      --un*|--ad*|--re*|--ed*|-e) write=1 ;;
      --ty*|--def*|--com*|--val*|--bl*|--fi*|-f) [[ $word == *=* ]] || skip=1 ;;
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

# normalize_path <path>: sets norm to the path with empty and . segments dropped and each .. applied to the segment
# before it, as the kernel would. A .. after another .., a ~ segment or one with a $ or * stays, since its real
# folder isn't known here.
normalize_path() {
  local rest="$1" part acc="" abs=0
  case "$rest" in /*) abs=1 ;; esac
  while [ -n "$rest" ]; do
    part="${rest%%/*}"
    if [[ $rest == */* ]]; then rest="${rest#*/}"; else rest=""; fi
    case "$part" in
      ''|.) ;;
      ..)
        if [ -z "$acc" ]; then
          [ "$abs" -eq 1 ] || acc=".."
        else
          case "${acc##*/}" in
            ..|'~'*|*'$'*|*'*'*) acc="$acc/.." ;;
            *) if [[ $acc == */* ]]; then acc="${acc%/*}"; else acc=""; fi ;;
          esac
        fi
        ;;
      *) acc="${acc:+$acc/}$part" ;;
    esac
  done
  if [ "$abs" -eq 1 ]; then norm="/$acc"; else norm="${acc:-.}"; fi
}

# is_home <path>: returns 0 when the normalized path is a home folder: ~, ~user, $HOME, ${HOME...}, /home/<user>,
# /Users/<user> or the hook's own HOME.
is_home() {
  local home="${HOME%/}"
  [[ $1 =~ $home_var_re ]] && return 0
  [[ $1 =~ $user_home_re ]] && return 0
  [[ $1 == "~"* && $1 != */* ]] && return 0
  [ -n "$home" ] && [ "$1" = "$home" ] && return 0
  return 1
}

# is_wipe_target <path>: returns 0 when the path is the root, a home or a system folder, a parent such as ../.. or
# ~/.., or everything in one of those. Sets wipe_kind to home for a home folder, else to hard.
is_wipe_target() {
  local t base norm head
  wipe_kind=""
  [ -n "$1" ] || return 1
  normalize_path "$1"
  t="$norm"
  base="$t"
  # A glob for everything in a folder (*, .*, .[!.]*, .??*) wipes the folder too.
  if [[ $t == */* ]]; then
    case "${t##*/}" in
      '*'|'.*'|'.[!.]*'|'.[^.]*'|'.??*') base="${t%/*}"; [ -n "$base" ] || base=/ ;;
    esac
  fi
  if is_home "$base"; then wipe_kind="home"; return 0; fi
  wipe_kind="hard"
  [ "$base" = / ] && return 0
  [[ $base =~ $system_re ]] && return 0
  [[ $base =~ $parent_re ]] && return 0
  # A parent of a home folder: ~/.., $HOME/../.., ${HOME:?}/..
  if [[ $base == */* ]]; then
    head="${base%%/*}"
    if is_home "$head" && [[ ${base#*/} =~ $parent_re ]]; then return 0; fi
  fi
  wipe_kind=""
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
        --*)
          long_opt "$word" --recursive 5 && recursive=1
          long_opt "$word" --no-preserve-root 6 && nopreserve=1
          continue
          ;;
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

# check_disk <name> <args...>: blocks mkfs, shred, truncate, tee, blkdiscard, an erasing wipefs, dd of=, or a cp or
# mv whose destination is a raw disk. wipefs without -a or -o only lists, and wipefs -n or blkdiscard --dry-run
# changes nothing, so those are allowed.
check_disk() {
  local name="$1" word device=0 erase=0 dry=0 dest=""
  shift
  for word in "$@"; do
    case "$name" in
      dd) case "$word" in of=*) is_raw_device "${word#of=}" && device=1 ;; esac; continue ;;
      cp|mv) case "$word" in -*) ;; *) dest="$word" ;; esac; continue ;;
    esac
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
  case "$name" in cp|mv) is_raw_device "$dest" && device=1 ;; esac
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
  local rest="$1" name body ch sp=" "
  while [[ $rest =~ $fn_re ]]; do
    name="${BASH_REMATCH[2]}${BASH_REMATCH[4]}"
    body="${BASH_REMATCH[5]}"
    for ch in '|' '&' ';' '(' ')' '{' '}' '<' '>' $'\t' $'\n'; do body="${body//"$ch"/$sp}"; done
    case " $body " in *" $name "*) return 0 ;; esac
    # Cutting the text costs time in proportion to where the match is, so it happens only to look further.
    rest="${rest#*"${BASH_REMATCH[0]}"}"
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

# takes_value <letters> <word>: for a short-option bundle, returns 0 when its first letter that takes a value is
# last, so the value is the next word; a letter with text after it has its value attached.
takes_value() {
  local letters="$1" opt="${2#[-+]}" ch
  while [ -n "$opt" ]; do
    ch="${opt:0:1}"
    opt="${opt#?}"
    case "$letters" in *"$ch"*) [ -z "$opt" ]; return ;; esac
  done
  return 1
}

# scan_shell <args after bash, sh, zsh, dash, ksh or ash>: with -c (or a bundle such as -lc), scans the first
# argument that isn't an option, which is what the shell runs.
scan_shell() {
  local word take=0 skip=0 opts=1
  for word in "$@"; do
    if [ "$skip" -eq 1 ]; then skip=0; continue; fi
    if [ "$opts" -eq 1 ]; then
      case "$word" in
        --|-) opts=0; continue ;;
        --rcfile|--init-file) skip=1; continue ;;
        --*) continue ;;
        [-+]?*)
          case "$word" in -*c*) take=1 ;; esac
          takes_value oO "$word" && skip=1
          continue
          ;;
      esac
    fi
    if [ "$take" -eq 1 ]; then
      scan_nested "$word"
      return
    fi
    return 0
  done
  return 0
}

# scan_su <args after su or runuser>: scans the command given with -c, --command or --session-command, which
# runs in the user's shell as bash -c would, and the command runuser runs after --.
scan_su() {
  local word take=0 skip=0
  while [ "$#" -gt 0 ]; do
    word="$1"
    shift
    if [ "$take" -eq 1 ]; then scan_nested "$word"; return; fi
    if [ "$skip" -eq 1 ]; then skip=0; continue; fi
    case "$word" in
      --)
        if [ "$#" -gt 0 ]; then scan_nested "$(printf '%q ' "$@")"; return; fi
        return 0
        ;;
      --command=*|--session-command=*) scan_nested "${word#*=}"; return ;;
      --command|--session-command) take=1 ;;
      --shell|--group|--supp-group|--whitelist-environment) skip=1 ;;
      --*) ;;
      -*)
        if [[ $word =~ $short_re ]]; then
          case "$word" in *c*) take=1 ;; *[sgGwu]) skip=1 ;; esac
        fi
        ;;
    esac
  done
  return 0
}

# scan_ssh <args after ssh>: skips ssh's options, before and after the host, then scans the remote command.
scan_ssh() {
  local host=0 word
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --)
        shift
        if [ "$host" -eq 0 ]; then
          [ "$#" -gt 0 ] || return 0
          shift
          host=1
        fi
        break
        ;;
      -?*)
        word="$1"
        shift
        takes_value BbcDEeFIiJLlmOoPpQRSWw "$word" && [ "$#" -gt 0 ] && shift
        ;;
      *)
        [ "$host" -eq 1 ] && break
        host=1
        shift
        ;;
    esac
  done
  [ "$host" -eq 1 ] && [ "$#" -gt 0 ] || return 0
  scan_nested "$*"
}

# long_value <wrapper> <option>: returns 0 when the wrapper's long option takes the next word as its value.
# getopt_long takes a unique prefix, so --us is --user.
long_value() {
  local list option
  case "$1" in
    sudo) list="--chdir --chroot --close-from --command-timeout --group --host --other-user --prompt --role --type --user" ;;
    env) list="--unset --chdir" ;;
    timeout) list="--signal --kill-after" ;;
    nice) list="--adjustment" ;;
    ionice) list="--class --classdata --pid" ;;
    stdbuf) list="--input --output --error" ;;
    xargs) list="--arg-file --delimiter --max-args --max-procs --max-chars --process-slot-var" ;;
    *) return 1 ;;
  esac
  for option in $list; do
    is_prefix "$2" "$option" && return 0
  done
  return 1
}

# find_wipes: returns 0 when check_find's start paths make a delete a wipe. Uses check_find's locals.
find_wipes() {
  [ "$hard" -eq 1 ] && return 0
  [ "$home" -eq 1 ] && [ "$filtered" -eq 0 ] && return 0
  return 1
}

# check_find <args after find>: blocks -delete, or -exec, -execdir, -ok or -okdir running rm, unlink or shred, from
# the root, a system folder or a parent such as .., or from a home folder with no -name, -path or similar filter.
# Each -exec command is checked as a simple command of its own.
check_find() {
  local word starts=1 hard=0 home=0 filtered=0 branches=0 negate=0 inexec=0 first=0 pattern match_all='[*?.]'
  local -a ex
  ex=()
  while [ "$#" -gt 0 ]; do
    word="$1"
    shift
    if [ "$inexec" -eq 1 ]; then
      case "$word" in
        ';'|'+'|'\;'|'\+')
          inexec=0
          check_simple "${ex[@]}" || return 1
          ex=()
          continue
          ;;
      esac
      if [ "$first" -eq 1 ]; then
        first=0
        case "${word##*/}" in
          rm|unlink|shred) if find_wipes; then block_msg="$wipe_msg"; return 1; fi ;;
        esac
      fi
      ex[${#ex[@]}]="$word"
      continue
    fi
    if [ "$starts" -eq 1 ]; then
      case "$word" in
        -H|-L|-P|-D|-O*) continue ;;
        -*|'('|'!') starts=0 ;;
        *)
          if is_wipe_target "$word"; then
            if [ "$wipe_kind" = "home" ]; then home=1; else hard=1; fi
          fi
          continue
          ;;
      esac
    fi
    case "$word" in
      -o|-or|,) branches=1 ;;
      '!'|-not) negate=1; continue ;;
    esac
    case "$word" in
      -samefile|-inum|-newer*) [ "$negate" -eq 0 ] && filtered=1 ;;
      -name|-iname|-path|-ipath|-wholename|-iwholename|-regex|-iregex|-lname|-ilname)
        # A pattern of only *, ? and . matches everything, so it filters nothing.
        pattern="${1-}"
        pattern="${pattern//$match_all/}"
        [ "$negate" -eq 0 ] && [ -n "$pattern" ] && filtered=1
        ;;
    esac
    negate=0
    [ "$branches" -eq 1 ] && filtered=0
    case "$word" in
      -delete) if find_wipes; then block_msg="$wipe_msg"; return 1; fi ;;
      -exec|-execdir|-ok|-okdir) inexec=1; first=1 ;;
    esac
  done
  if [ "${#ex[@]}" -gt 0 ]; then
    check_simple "${ex[@]}" || return 1
  fi
  return 0
}

# check_simple <words...>: picks the rule by the first word after leading assignments, keywords and wrappers.
check_simple() {
  local name opt letters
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
              # env -S splits its string into the command and its first arguments.
              if [ "$name" = "env" ]; then
                case "$opt" in
                  --split-string=*) scan_nested "${opt#*=}${*:+ $*}"; return ;;
                  --sp*) is_prefix "$opt" --split-string && { scan_nested "$*"; return; } ;;
                  --*) ;;
                  -*S*)
                    if [[ $opt =~ $short_re ]]; then
                      if takes_value CSu "$opt"; then scan_nested "$*"; else scan_nested "${opt#*S}${*:+ $*}"; fi
                      return
                    fi
                    ;;
                esac
              fi
              case "$opt" in
                --*=*) ;;
                --*) long_value "$name" "$opt" && [ "$#" -gt 0 ] && shift ;;
                *)
                  case "$name" in
                    sudo) letters=CDghpRrTtUu ;;
                    doas) letters=Cu ;;
                    env) letters=Cu ;;
                    exec) letters=a ;;
                    nice) letters=n ;;
                    ionice) letters=cnp ;;
                    stdbuf) letters=eio ;;
                    timeout) letters=ks ;;
                    xargs) letters=EILPadns ;;
                    *) letters="" ;;
                  esac
                  takes_value "$letters" "$opt" && [ "$#" -gt 0 ] && shift
                  ;;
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
    find) check_find "$@" ;;
    dd|mkfs|mkfs.*|wipefs|blkdiscard|shred|truncate|tee|cp|mv) check_disk "$name" "$@" ;;
    pkill|killall) ask_hit=1 ;;
    bash|sh|zsh|dash|ksh|ash) scan_shell "$@" ;;
    su|runuser) scan_su "$@" ;;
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
  local skip="" lt=0 arith=0 prev="" p hd_wait=0 hd_dash=0 hd_i=0 hd_end line redir=0 redir_hit=0 bare="" cbare
  local ansi_escape=0 dq_dollar=0 last
  # nest holds one count of open parentheses per $( ) opened inside double quotes; its ) returns to the quotes.
  local -a words hd_list nest
  words=()
  hd_list=()
  nest=()
  while [ "$pos" -lt "$len" ]; do
    chunk="${text:pos:256}"
    clen=${#chunk}
    pos=$((pos + clen))
    j=0
    # Appending to a short per-chunk string keeps collecting bare text linear.
    cbare=""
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
        # $'...' is ANSI-C quoting: a backslash escapes the next character, so \' doesn't end it.
        if [ "$c" = "'" ]; then
          quote="ansi"
          have_word=1
          continue
        fi
        word="$word\$"
        have_word=1
      fi
      if [ "$quote" = "ansi" ]; then
        if [ "$ansi_escape" -eq 1 ]; then
          ansi_escape=0
          word="$word$c"
        elif [ "$c" = '\' ]; then
          ansi_escape=1
        elif [ "$c" = "'" ]; then
          quote=""
        else
          word="$word$c"
        fi
        continue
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
        if [ "$dq_dollar" -eq 1 ]; then
          dq_dollar=0
          # A $( inside double quotes runs a command, and its own quotes start afresh until the matching ).
          if [ "$c" = "(" ]; then
            quote=""
            nest[${#nest[@]}]=0
            end_simple || return 1
            prev="("
            continue
          fi
          word="$word\$"
        fi
        if [ "$c" = '"' ]; then
          quote=""
        elif [ "$c" = '$' ]; then
          dq_dollar=1
        else
          run="${chunk:j-1}"
          run="${run%%[\\\"\$]*}"
          word="$word$run"
          j=$((j + ${#run} - 1))
        fi
        continue
      fi
      # prev is the last unquoted character, so (( and )) can open and close an arithmetic expression.
      p="$prev"
      prev="$c"
      [ "$want_bare" -eq 0 ] || cbare="$cbare$c"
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
          if [ "${#nest[@]}" -gt 0 ]; then
            last=$((${#nest[@]} - 1))
            nest[last]=$((nest[last] + 1))
          fi
          end_simple || return 1
          ;;
        ')')
          if [ "$p" = ")" ] && [ "$arith" -gt 0 ]; then
            arith=$((arith - 1))
            prev=""
          fi
          end_simple || return 1
          if [ "${#nest[@]}" -gt 0 ]; then
            last=$((${#nest[@]} - 1))
            if [ "${nest[last]}" -gt 0 ]; then
              nest[last]=$((nest[last] - 1))
            else
              unset "nest[$last]"
              quote='"'
              have_word=1
            fi
          fi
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
    bare="$bare$cbare"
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
  # -delete (GNU and BSD find) removes what find itself walked, so a swapped symlink can't redirect it.
  find "$root" -type f -mmin +10080 -delete 2>/dev/null
  find "$root" -mindepth 1 -type d -empty -mmin +10080 -delete 2>/dev/null
  return 0
}

hook_input
command="$(json_string command)" || exit 0
# Fast exit: most commands name no guarded word. Backslash-newlines, quotes and backslashes are dropped first, as
# the shell drops them, so r"m", \rm and r\<newline>m still name rm.
q='"'
a="'"
bs='\'
bsnl=$'\\\n'
plain="${command//"$bsnl"/}"
plain="${plain//"$q"/}"
plain="${plain//"$a"/}"
plain="${plain//"$bs"/}"
# Only a command whose plain text has a fork-bomb shape collects unquoted text for the check after the scan, so
# a long command of ordinary function definitions costs one regex test.
want_bare=0
fork_bomb "$plain" && want_bare=1
[[ $plain =~ $guard_re ]] || [ "$want_bare" -eq 1 ] || exit 0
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

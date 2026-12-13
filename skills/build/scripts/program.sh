# shellcheck shell=bash
# Reads a program's brief and progress log, and writes its kickoff prompts.
#
# Sourced by next-step.sh (a chained cloud run's next step). It holds run-phases.sh's
# brief parsing and prompts, so both runners read a brief the same way.
# Each function prints to stdout and returns non-zero on error; none calls exit or
# changes the caller's shell options.

# program_log_path <brief>: the brief's "Progress log:" line, else <brief>-progress.md beside it. A Markdown
# link gives its target, and a path that names no file from the repository root is read from the brief's folder.
program_log_path() {
  local log dir
  log=$(sed -n 's/^Progress log:[[:space:]]*//p' "$1" | head -1 | sed 's/[`[:space:]]*$//; s/^`//') || return 1
  case "$log" in \[*\]\(*\)) log="${log#*](}"; log="${log%)}" ;; esac
  if [ -z "$log" ] || [ "${log#<}" != "$log" ]; then
    log="${1%-design.md}-progress.md"
  fi
  dir=$(dirname "$1")
  if [ ! -f "$log" ] && [ "${log#/}" = "$log" ] && [ -f "$dir/$log" ]; then
    log="$dir/$log"
  fi
  printf '%s\n' "$log"
}

# program_phases <brief>: "<n><TAB><name>" for each numbered bold item under "## Phases".
program_phases() {
  local phases
  phases=$(awk '
    /^## Phases[[:space:]]*$/ { on = 1; next }
    on && /^## / { exit }
    on && /^[0-9]+\. \*\*/ {
      n = $0; sub(/\..*/, "", n)
      name = $0; sub(/^[0-9]+\. \*\*/, "", name); sub(/\*\*.*/, "", name); sub(/\.$/, "", name)
      print n "\t" name
    }
  ' "$1") || return 1
  [ -n "$phases" ] || return 1
  printf '%s\n' "$phases"
}

# program_phase_name <brief> <n>: phase n's name.
program_phase_name() {
  local name
  name=$(program_phases "$1" | awk -F'\t' -v n="$2" '$1 == n { print $2 }') || return 1
  [ -n "$name" ] || return 1
  printf '%s\n' "$name"
}

# program_last_phase <brief>: the number of the brief's last phase.
program_last_phase() {
  local phases
  phases=$(program_phases "$1") || return 1
  printf '%s\n' "$phases" | tail -1 | cut -f1
}

# program_last_done <log>: the highest "## Phase <n>" whose Status is DONE; 0 when none or no log.
program_last_done() {
  [ -f "$1" ] || { echo 0; return 0; }
  awk '
    /^## Phase [0-9]+/ { p = $3; sub(/[^0-9].*/, "", p); next }
    /^## / { p = "" }
    p != "" && /^[-*][[:space:]]*Status:[[:space:]]*DONE/ { if (p + 0 > best) best = p + 0 }
    END { print best + 0 }
  ' "$1"
}

# program_name <brief>: the file name without a leading YYYY-MM-DD- and a trailing -design.md (else .md).
program_name() {
  local name=${1##*/}
  case $name in
    [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-*) name=${name#???????????} ;;
  esac
  case $name in
    *-design.md) name=${name%-design.md} ;;
    *) name=${name%.md} ;;
  esac
  printf '%s\n' "$name"
}

# program_status_pr <status line>: for a DONE line, exactly "STATUS: DONE pr=<digits>" (a "#"
# before the digits allowed) or "STATUS: DONE pr=none" once surrounding whitespace is trimmed,
# prints the digits or "none" and returns 0; for any other line returns 1. next-step.sh and
# run-phases.sh both decide DONE here, so they agree on every line.
program_status_pr() {
  local line=$1
  line=${line#"${line%%[![:space:]]*}"}
  line=${line%"${line##*[![:space:]]}"}
  [[ $line =~ ^STATUS:\ DONE\ pr=(none|#?[0-9]+)$ ]] || return 1
  printf '%s\n' "${BASH_REMATCH[1]#\#}"
}

# program_plugin_source: "<clone url> <branch>" for the dev-skills copy this file is in. The
# branch is empty unless the plugin root is a git checkout on a branch other than main, so a
# chained session can load the same skills as the session that scheduled it.
program_plugin_source() {
  local root url branch="" top
  # pwd -P because git reports the top level with symlinks resolved.
  root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd -P) || return 1
  url=$(sed -n 's/.*"repository"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" 2>/dev/null | head -1)
  [ -n "$url" ] || return 1
  top=$(git -C "$root" rev-parse --show-toplevel 2>/dev/null) || top=""
  if [ -n "$top" ] && [ "$(cd "$top" && pwd -P)" = "$root" ]; then
    branch=$(git -C "$root" symbolic-ref --quiet --short HEAD 2>/dev/null) || branch=""
    [ "$branch" != main ] || branch=""
  fi
  printf '%s %s\n' "$url" "$branch"
}

# _program_chain_lines <step> [retro]: the chained-run lines both chain prompts share. With retro 1,
# a "Retro: on" line follows "Chain: on", so the next session keeps the opt-in retro.
_program_chain_lines() {
  local src url branch clone
  src=$(program_plugin_source) || return 1
  url=${src%% *}
  branch=${src#* }
  clone="git clone --depth 1 $url /tmp/dev-skills"
  # The branch can be deleted mid-run, so fall back to the default branch. The line is run
  # by a shell and git allows & ; $ in branch names, so the branch is quoted. The URL comes
  # before --branch so a `Bash(git clone --depth 1 <url>:*)` allow rule matches both commands.
  [ -z "$branch" ] || clone="git clone --depth 1 $url --branch $(printf '%q' "$branch") /tmp/dev-skills || $clone"
  # A repo's own copy comes first, then the public clone; add_repo only when the clone fails,
  # since auto mode refuses add_repo in a session another session started.
  local retro_line=""
  [ "${2:-0}" != 1 ] || retro_line=$'\nRetro: on'
  cat <<EOF
Chain: on$retro_line
This is a chained run: when this session ends, it schedules the next step itself ($1).
When your skill list has no dev-skills skills, this session started without the dev-skills plugin. If this repo has a copy of dev-skills at \`.dev-skills/\`, call that folder DS. Otherwise run \`$clone\` and call /tmp/dev-skills DS; only if that clone fails, attach its repo ($url) for reading with the add_repo tool and run it again. Wherever a step says "Call the Skill tool with \`<name>\`", read DS/skills/<name>/SKILL.md and follow it; that skill's folder is DS/skills/<name>.
EOF
}

# program_phase_prompt <runner|chain> <brief> <log> <n> <name> [retro]: the kickoff prompt for phase n.
program_phase_prompt() {
  local mode=$1 brief=$2 log=$3 n=$4 name=$5 retro=${6:-0} chain
  case $mode in
    runner)
      cat <<EOF
Run phase $n ($name) of the program in $brief.

Read .claude/project.md, then the brief's How to work section, then the whole progress log at $log.
Call the Skill tool with \`plan\` for phase $n. Then call the Skill tool with \`build\` with that plan.

run-phases.sh started this session; it starts the next session itself.
Chain: off
You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only for one of build's four stop conditions.

End your final message with build's status line, alone on the last line.
EOF
      ;;
    chain)
      chain=$(_program_chain_lines "build's step 5" "$retro") || return 1
      cat <<EOF
Run phase $n ($name) of the program in $brief.

$chain

Read .claude/project.md, then the brief's How to work section, then the whole progress log at $log.
Call the Skill tool with \`plan\` for phase $n. Then call the Skill tool with \`build\` with that plan.

You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only for one of build's four stop conditions.

End your final message with build's status line, alone on the last line.
EOF
      ;;
    *) return 1 ;;
  esac
}

# program_retro_prompt <runner|chain> <brief> <log> <n> <name> <pr>: the kickoff prompt for the
# retro of phase n's merged pull request.
program_retro_prompt() {
  local mode=$1 brief=$2 log=$3 n=$4 name=$5 pr=$6 chain
  case $mode in
    runner)
      cat <<EOF
/dev-skills:retro $pr — the merged pull request of phase $n ($name) of the program in $brief. Progress log: $log.

run-phases.sh started this session; it starts the next session itself.
Chain: off
You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only where the retro skill says to.

End your final message with the retro's status line, alone on the last line.
EOF
      ;;
    chain)
      chain=$(_program_chain_lines "the chaining step at the top of retro" 1) || return 1
      cat <<EOF
Run the retro skill for pull request #$pr, the merged pull request of phase $n ($name) of the program in $brief. Progress log: $log.

$chain
The retro skill is started by hand, so the Skill tool can't load it: read skills/retro/SKILL.md in the dev-skills folder (the plugin's folder, or DS) and follow it, with \`$pr\` as its argument.

You are running unattended: nobody will answer questions in this session. Take the most reasonable reading of anything unclear, record it as a Ruling, and stop only where the retro skill says to.

End your final message with the retro's status line, alone on the last line.
EOF
      ;;
    *) return 1 ;;
  esac
}

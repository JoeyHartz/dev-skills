#!/usr/bin/env bash
# Tests hooks/git-guard.sh by feeding it PreToolUse JSON. No test runs a real push, delete or merge.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

hook="$DEV_SKILLS_ROOT/hooks/git-guard.sh"
. "$DEV_SKILLS_ROOT/hooks/lib.sh" || exit 1

force_msg="dev-skills blocked a force push. Push without --force; if the push is refused, fetch and merge the remote branch, or stop and tell the owner."
delete_msg="dev-skills blocked deleting a branch: it may hold work that exists nowhere else. Leave it for the owner or the host; a local branch whose work is merged can go with git branch -d, which refuses unmerged work."
merge_msg='dev-skills blocked a pull request merge outside ship. Call the Skill tool with `ship`: it merges with skills/ship/scripts/merge-pr.sh once the required checks pass.'

# Feeds the raw text $1 to the hook; prints "<exit code>|<stderr>|<stdout>".
guard_raw() {
  local out err code
  out="$(printf '%s' "$1" | bash "$hook" 2>"$T_TMP/err")"; code=$?
  err="$(cat "$T_TMP/err")"
  printf '%s|%s|%s' "$code" "$err" "$out"
}

# Feeds a PreToolUse Bash call running the command $1.
guard() {
  guard_raw "$(printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$(json_escape "$1")")"
}

blocks() {
  local msg="$1" command
  shift
  for command in "$@"; do
    check_eq "blocks: $command" "2|$msg|" "$(guard "$command")"
  done
}

allows() {
  local command
  for command in "$@"; do
    check_eq "allows: $command" "0||" "$(guard "$command")"
  done
}

blocks "$force_msg" \
  'git push --force' \
  'git push -f origin b' \
  'git push -uf origin b' \
  'git push --force-with-lease' \
  'git push --force-with-lease=main:abc origin main' \
  'git push origin +main' \
  'git push --mirror' \
  'cd repo && git push --force origin b' \
  'FOO=1 sudo /usr/bin/git -C . push -f' \
  'git -c x=y push --force' \
  'echo hi; git push -f' \
  '(git push -f)' \
  'x=$(git push -f)'

blocks "$delete_msg" \
  'git push origin --delete b' \
  'git push -d origin b' \
  'git push origin :b' \
  'git push --prune origin' \
  'git branch -D b' \
  'git branch -df b' \
  'git branch --delete --force b' \
  'git branch -d -f b' \
  'gh api -X DELETE repos/o/r/git/refs/heads/b' \
  'gh api --method delete repos/{owner}/{repo}/git/refs/heads/b'

# git branch -d refuses to delete unmerged work, so it is allowed.
allows \
  'git branch -d b' \
  'git branch --delete b' \
  'git branch -dr origin/b'

blocks "$merge_msg" \
  'gh pr merge 3' \
  'gh pr merge 3 --squash' \
  'gh api -X PUT repos/o/r/pulls/3/merge -f sha=abc' \
  'gh api --method=PUT repos/{owner}/{repo}/pulls/3/merge'

allows \
  'git push' \
  'git push -u origin b' \
  'git push origin HEAD' \
  'git branch -m a b' \
  'git branch' \
  'git merge main' \
  'git pull' \
  'git status' \
  'gh api repos/o/r/pulls/3' \
  'gh api repos/o/r/pulls/3/merge' \
  'bash skills/ship/scripts/merge-pr.sh 3 abc skills' \
  'git commit -m "no git push -f here"' \
  'echo "gh pr merge 3"' \
  "git commit -m 'a; git branch -D x'" \
  'ls' \
  'npm test'

check_eq "allows a call with no command field" "0||" "$(guard_raw '{"tool_name":"Bash","tool_input":{}}')"
check_eq "allows empty stdin" "0||" "$(guard_raw '')"
check_eq "allows invalid JSON" "0||" "$(guard_raw '{"tool_input":{"command": git push -f')"

# Force is checked before deletion, and the first blocking simple command wins.
check_eq "force wins over deletion in one push" "2|$force_msg|" "$(guard 'git push -d -f origin b')"
check_eq "the first blocking command wins" "2|$delete_msg|" "$(guard 'git branch -D x && gh pr merge 3')"

# Fix round 1: shell comments, keywords and wrappers, heredocs, a REST force push, and the options skipped beyond the brief.
blocks "$force_msg" \
  $'# Push it, it\'s ready\ngit push --force origin b' \
  $'git status # what\'s this\ngit push -f' \
  'for b in a c; do git push -f origin $b; done' \
  'if true; then git push -f; fi' \
  'if false; then :; else git push -f; fi' \
  'if false; then :; elif git push -f; then :; fi' \
  '{ git push -f; }' \
  '! git push -f' \
  'time git push -f' \
  'nohup git push -f' \
  'timeout 60 git push -f' \
  $'cat > a.md <<EOF\nIt\'s done\nEOF\ngit push --force' \
  $'cat > a.md << "EOF"\ntext\nEOF\ngit push --force' \
  $'cat > a.md <<-EOF\n\tgit status\n\tEOF\ngit push --force' \
  $'cat <<A <<B\nA\ngit status\nB\ngit push -f' \
  'gh api -X PATCH repos/o/r/git/refs/heads/main -f sha=abc -F force=true' \
  'gh api --method patch repos/o/r/git/refs/heads/main -F force=TRUE' \
  'git --git-dir .git push -f' \
  $'git push \\\n  --force origin b'

blocks "$delete_msg" \
  'xargs git branch -D < list' \
  $'git branch -D old  # don\'t keep'

blocks "$merge_msg" \
  'gh api -XPUT repos/o/r/pulls/3/merge' \
  'gh -R o/r pr merge 3' \
  'gh pr --repo o/r merge 3' \
  'gh api -X PUT repos/o/r/pulls/3/merge?x=1'

allows \
  'git push origin b  # no --force here' \
  $'# git push -f\ngit status' \
  'echo a#b git' \
  $'cat >> CHANGELOG.md <<\'EOF\'\n- The hook blocks `git push --force` and `gh pr merge`.\nEOF' \
  $'cat > notes.md <<\'EOF\'\ngit push --force is blocked\nEOF' \
  $'cat > notes.md <<EOF\ngit push --force is blocked\nEOFX\nstill the body: git push -f' \
  $'git commit -m "$(cat <<\'EOF\'\nfix: git push -f is blocked\n\nEOF\n)"' \
  'git log <<< "git push -f"' \
  'gh api -X PATCH repos/o/r/git/refs/heads/main -f sha=abc' \
  'gh api -X PATCH repos/o/r/git/refs/heads/main -F force=false' \
  $'git status \\\n push -f'

# Fix round 2: a bit shift is not a heredoc, and while and until are dropped like do and then.
blocks "$force_msg" \
  $'(( n = 1 << 3 ))\ngit push -f' \
  $'echo $((1<<2))\ngit push -f' \
  $'(( n = 1 << k ))\ngit push -f' \
  'while git push -f; do :; done' \
  'until git push -f; do :; done'

allows \
  $'cat <<EOF\ngit push -f\nEOF' \
  $'(( n = 1 << 3 ))\ncat <<EOF\ngit push -f\nEOF'

# Branch review: a guarded command right after if.
blocks "$force_msg" 'if git push --force origin main; then echo ok; fi'
blocks "$delete_msg" 'if ! git branch -D old; then echo kept; fi'
blocks "$merge_msg" 'if gh pr merge 3 --squash; then echo merged; fi'

guard_without_lib_allows() {
  local copy="$T_TMP/no-lib/hooks" out code
  mkdir -p "$copy"
  cp "$hook" "$copy/" 2>/dev/null
  out="$(printf '{"tool_input":{"command":"git push -f"}}' | bash "$copy/git-guard.sh" 2>&1)"; code=$?
  check_eq "git-guard.sh without lib.sh exits 0 with no output" "0|" "$code|$out"
}
guard_without_lib_allows

hooks_json_registers_the_guard() {
  if python3 -c 'import json,sys; e=json.load(open(sys.argv[1]))["hooks"]["PreToolUse"]; assert any(x.get("matcher")=="Bash" and any(h["command"]=="bash \"${CLAUDE_PLUGIN_ROOT}/hooks/git-guard.sh\"" and h["timeout"]==10 for h in x["hooks"]) for x in e)' \
    "$DEV_SKILLS_ROOT/hooks/hooks.json" 2>"$T_TMP/py.err"; then
    ok "hooks.json runs git-guard.sh before Bash calls, with a 10 second timeout"
  else
    not_ok "hooks.json runs git-guard.sh before Bash calls, with a 10 second timeout" "$(cat "$T_TMP/py.err")"
  fi
}
hooks_json_registers_the_guard

t_done

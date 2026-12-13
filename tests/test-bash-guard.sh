#!/usr/bin/env bash
# Tests hooks/bash-guard.sh by feeding it PreToolUse JSON. No test runs a real push, delete, merge, wipe or discard.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh" || exit 1

hook="$DEV_SKILLS_ROOT/hooks/bash-guard.sh"
. "$DEV_SKILLS_ROOT/hooks/lib.sh" || exit 1

force_msg="dev-skills blocked a force push. Push without --force; if the push is refused, fetch and merge the remote branch, or stop and tell the owner."
delete_msg="dev-skills blocked deleting a branch: it may hold work that exists nowhere else. Leave it for the owner or the host; a local branch whose work is merged can go with git branch -d, which refuses unmerged work."
merge_msg='dev-skills blocked a pull request merge outside ship. Call the Skill tool with `ship`: it merges with skills/ship/scripts/merge-pr.sh once the required checks pass.'
wipe_msg="dev-skills blocked a command that would wipe a disk, the root folder, a home folder or a system folder. Nothing brings that back; if the owner really wants it, hand them the command to run themselves."
discard_msg="dev-skills paused a git command that throws away uncommitted, stashed or untracked work. Run git status and git stash list, make sure nothing there is the owner's or unsaved, then run the exact same command again; it pauses once per command."
ask_reason="dev-skills asks first: this command can stop processes or change git settings outside this project, and those may belong to the owner's other work."
ask_json='{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"'"$ask_reason"'"}}'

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
  'x=$(git push -f)' \
  'git push --force-w origin main' \
  'git push --force-with origin main' \
  'git push --force-i origin main' \
  'git push --mir origin' \
  "su -c 'git push --force'" \
  "su root -c 'git push --force'" \
  "sudo su - deploy -c 'git push -f origin main'" \
  "runuser -u app -- bash -c 'git push --force'" \
  "su --command='git push --force' root" \
  "su -s /bin/bash -c 'git push --force' root" \
  'git commit -m "$(printf "it'"'"'s done")" && git push --force origin main' \
  'echo "$(echo "'"'"'")"; git push --force origin main' \
  'echo "a $(echo "b" "c") d'"'"'"; git push -f' \
  'echo "$(( 1 + 2 )) it'"'"'s"; git push -f' \
  "echo \$'it\\'s'; git push --force origin main" \
  'echo "$(echo "$(echo "'"'"'")")"; git push -f'

blocks "$delete_msg" \
  'git push origin --delete b' \
  'git push -d origin b' \
  'git push origin :b' \
  'git push --prune origin' \
  'git push --del origin b' \
  'git push --pru origin' \
  'git branch --del --forc b' \
  'git branch -D b' \
  'git branch -df b' \
  'git branch --delete --force b' \
  'git branch -d -f b' \
  'gh api -X DELETE repos/o/r/git/refs/heads/b' \
  'gh api --method delete repos/{owner}/{repo}/git/refs/heads/b'

# Text inside a $( ) heredoc in double quotes, or after an ANSI-C quote, is not a command.
allows \
  $'git commit -m "$(cat <<\'EOF\'\nIt\'s done: never git push --force here.\nEOF\n)"' \
  $'gh pr create --body "$(cat <<\'EOF\'\nThe guard blocks rm -rf / and git push -f.\nEOF\n)"' \
  'x="$(git rev-parse HEAD)"; echo "$x it'"'"'s"' \
  'echo "$(date) $((1 + 2))"' \
  "echo \$'it\\'s git push --force'"

# su without a command, or with a harmless one, is allowed.
allows \
  'su - deploy' \
  'su -- git status' \
  'runuser -u app --' \
  "su -c 'git status' deploy" \
  "su -s /bin/sh -c 'ls' root"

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

# Bash guard: wipes, discards and asks. Rules and much of the case table come from megapowers' deny_destructive
# and gate_discard tests (MIT); PowerShell and Windows cases are left out.

# Wipe blocks: every target kind.
blocks "$wipe_msg" \
  'rm -rf /' \
  'rm -rf /*' \
  'rm -rf /  ' \
  'rm -fr /' \
  'rm -Rf /' \
  'rm -r -f /' \
  'rm --recursive --force /' \
  'rm --recur -f ~' \
  'rm --rec --force /etc' \
  'chmod --recur 777 /' \
  'rm -r --no-preserve /x' \
  'rm -rf ~' \
  'rm -rf ~/' \
  'rm -rf ~/*' \
  'rm -rf $HOME' \
  'rm -rf ${HOME}' \
  'rm -rf "$HOME"' \
  'rm -rf $HOME/*' \
  'rm -rf ${HOME}/*' \
  'rm -rf "${HOME:?}"' \
  'rm -rf "${HOME:?}"/*' \
  'rm -rf ~/.*' \
  'rm -rf $HOME/.[!.]*' \
  'rm -rf "$HOME"/.*' \
  'rm -rf ${HOME}/.??*' \
  'rm -rf /.[!.]*' \
  'rm -rf --no-preserve-root /' \
  'rm -rf --no-preserve-root ./x' \
  'rm -rf -- /' \
  'rm -rf ./dist /' \
  'rm -rf ~alice' \
  'rm -rf ~alice/*' \
  'rm -rf /home/alice' \
  'rm -rf /home/alice/' \
  'rm -rf /home/alice/*' \
  'rm -rf /home//alice' \
  'rm -rf /home/alice/.' \
  'rm -rf /Users/alice' \
  'rm -rf /Users/alice//' \
  'rm -rf /etc//' \
  'rm -rf /etc/.' \
  'rm -rf /usr/*' \
  'rm -rf /private/etc' \
  'rm -rf /private/var/*' \
  '"rm" -rf ~' \
  "'rm' -rf /" \
  'r"m" -rf /etc' \
  '"/bin/rm" -rf /home' \
  '\rm -rf /' \
  'rm -rf ~ # do not do this' \
  "rm -rf / #it's over" \
  "echo '# not a comment'; rm -rf /"

for dir in bin boot dev etc home lib lib64 opt proc root sbin srv sys usr var Applications Library System Users Volumes private; do
  blocks "$wipe_msg" "rm -rf /$dir" "rm -rf /$dir/*"
done

# Wipe blocks: every wrapper kind.
blocks "$wipe_msg" \
  'sudo rm -rf /etc' \
  'sudo -u root rm -rf /' \
  '/usr/bin/sudo -u root rm -rf /etc' \
  '"sudo" rm -rf /' \
  'env FOO=bar rm -rf /' \
  '/usr/bin/env rm -rf /' \
  'nohup rm -rf / &' \
  'timeout 10 rm -rf /' \
  'sudo timeout 10 rm -rf /etc' \
  'ls | xargs rm -rf /home' \
  'ls | xargs timeout 10 rm -rf /home' \
  "bash -c 'rm -rf /'" \
  'bash -c "rm -rf /"' \
  'bash -lc "rm -rf /"' \
  'sh -c "rm -rf ~"' \
  'sh -c "rm -rf /usr/*"' \
  'zsh -c "rm -rf /"' \
  'dash -c "rm -rf /"' \
  'eval rm -rf /' \
  'eval "rm -rf /"' \
  "ssh host 'rm -rf /'" \
  'ssh prod "rm -rf /"' \
  'ssh -p 2222 -i ~/.ssh/key root@prod rm -rf /' \
  'ssh -o StrictHostKeyChecking=no prod "rm -rf ~"' \
  "bash -c \"sh -c 'rm -rf /'\"" \
  'bash -c "bash -c \"rm -rf /\""' \
  'sudo bash -c "eval rm -rf /etc"' \
  '(rm -rf /)' \
  '{ rm -rf /; }' \
  'if true; then rm -rf /; fi' \
  'if rm -rf /; then echo gone; fi' \
  'f(){ rm -rf /; }; f' \
  'f() { rm -rf /; }; f' \
  'function f { rm -rf /; }; f' \
  'cleanup () { rm -rf /; }; cleanup' \
  'for d in a b; do rm -rf /; done' \
  'while true; do rm -rf /etc; done' \
  '! rm -rf /' \
  "echo don\\'t; rm -rf /" \
  'echo "say \"hi\""; rm -rf /' \
  'x=$(rm -rf /)'

# Wipe blocks: disks, the fork bomb, recursive chmod and chown.
blocks "$wipe_msg" \
  'mkfs /dev/sda1' \
  'mkfs.ext4 /dev/sda1' \
  'mkfs.ext4 /dev/rdisk3' \
  'mkfs.ext4 /dev/md/foo' \
  'mkfs.xfs /dev/nvme0n1p1' \
  'sudo mkfs.ext4 /dev/xvdf' \
  'wipefs -a /dev/sdb' \
  'wipefs --all /dev/sda' \
  'wipefs -af /dev/sda' \
  'wipefs -o 0x1fe /dev/sda' \
  'blkdiscard /dev/nvme0n1' \
  'blkdiscard -f /dev/sda' \
  'shred /dev/sda' \
  'shred -n 1 /dev/mmcblk0' \
  'dd if=/dev/zero of=/dev/sda' \
  'dd if=/dev/zero of=/dev/mapper/vg-root bs=1M' \
  'dd if=/dev/zero of=/dev/dm-0 bs=1M' \
  'dd if=/dev/zero of=/dev/md0 bs=1M' \
  'dd if=img of=/dev/disk2 bs=4m' \
  'dd if=img of=/dev/loop0' \
  'dd if=img of=/dev/hda' \
  'dd if=img of=/dev/vdb' \
  'cat /dev/zero > /dev/rdisk3' \
  'cat /dev/zero > /dev/nvme0n1' \
  'cat /dev/zero >/dev/sda' \
  'cat /dev/zero >> /dev/sda' \
  'cat x >| /dev/sda' \
  ': > /dev/sda' \
  'cat image.bin > "/dev/sda"' \
  "cat image.bin >'/dev/nvme0n1'" \
  'cat img 2>/dev/null >/dev/sdb' \
  'echo x 1>/dev/sda' \
  ':(){ :|:& };:' \
  'bomb(){ bomb|bomb& };bomb' \
  'boom() { boom | boom & }; boom' \
  'f() { f | f & }' \
  'bash -c ":(){ :|:& };:"' \
  'chmod -R 777 /' \
  'chmod -R 644 /etc' \
  'chmod -R a=rwx /' \
  'chmod -R 777 /home/alice' \
  'chmod -R 777 ~alice' \
  'chmod --recursive 777 /usr' \
  'chown -R me /' \
  'chown -R me:staff ~' \
  'sudo chown -R nobody /Users/alice' \
  'chown -hR root /var'

# Wipe blocks: the session's own HOME, whatever its path.
check_eq "blocks rm -rf of the HOME folder" "2|$wipe_msg|" "$(HOME=/srv/agent guard 'rm -rf /srv/agent')"
check_eq "allows rm -rf under the HOME folder" "0||" "$(HOME=/srv/agent guard 'rm -rf /srv/agent/build')"
check_eq "HOME=/ does not make every path a home" "0||" "$(HOME=/ guard 'rm -rf /srv/agent')"

# Wipe allows: the brief's list and megapowers' allowed corpus where it applies.
allows \
  'rm -rf ./dist' \
  'rm -rf ./dist/' \
  'rm -rf .//dist' \
  'rm -rf ./build/./out' \
  'rm -rf build dist' \
  'rm -rf build dist coverage' \
  'rm -rf ./cache/*' \
  'rm -rf node_modules/*' \
  'rm -rf /tmp/x' \
  'rm -rf /tmp/myapp-cache' \
  'rm -rf /private/tmp/myapp' \
  'rm -rf /private/etc/nginx/conf.d/*' \
  'rm -rf ~/.cache/foo' \
  'rm -rf ~/.cache/*' \
  'rm -rf ~/.config/foo' \
  'rm -rf ~alice/Code/build' \
  'rm -rf ./.*' \
  'rm -rf "$HOME/projects/scratch"' \
  'rm -rf "$HOME/./projects"' \
  'rm -rf "$TMPDIR/build"' \
  'rm -rf "${TMPDIR}"' \
  'rm -rf "$WORKTREE"' \
  'rm -rf "$(mktemp -d)"' \
  'rm -rf $(pwd)/dist' \
  'rm -rf /home/alice/Code/build' \
  'rm -rf /home/alice/./Code' \
  'rm -rf /home/alice//Code' \
  'rm -rf /Users/alice/project/dist' \
  'rm -rf /var/tmp/myapp/*' \
  'rm -rf /opt/myapp/*' \
  'rm -rf /usr/local/myapp/*' \
  'rm -rf /etc/nginx/conf.d/*' \
  'rm -rf ./dist#tag' \
  'rm -rf ./dist # do not worry' \
  'rm /' \
  'rm -f ~' \
  'rm file.txt' \
  'timeout 10 rm -rf ./dist' \
  'echo unused | xargs rm -rf ./dist' \
  '(rm -rf ./dist)' \
  '{ rm -rf ./build; }' \
  'if true; then rm -rf ./dist; fi' \
  'f(){ rm -rf ./dist; }; f' \
  'cleanup () { rm -rf ./dist; }; cleanup' \
  '/usr/bin/env rm -rf ./dist' \
  "echo don\\'t; rm -rf ./dist" \
  "echo '# not a comment' && rm -rf ./dist" \
  '"rm" -rf ./dist' \
  'bash -c "rm -rf ./dist"' \
  "ssh prod 'rm -rf /tmp/build'" \
  'ssh prod uptime' \
  'ssh prod' \
  'ssh -i ~/.ssh/key user@host' \
  'ssh prod "cat /var/log/auth.log"' \
  'dd of=/dev/null' \
  'dd if=/dev/zero of=/dev/null bs=1 count=1' \
  'dd of=/dev/loop-control' \
  'dd if=/dev/sda of=./disk.img' \
  'chmod -R 755 /usr/local/bin' \
  'chmod -R 2755 /usr/local/bin' \
  'chmod -R 777 ./src/' \
  'chmod 755 /usr' \
  'chmod u+w file.txt' \
  'chown -R "$USER:$USER" ./dist' \
  'chown me /etc/app.conf' \
  'mkfs.ext4 disk.img' \
  'mkfs.ext4 ./build/rootfs.img' \
  'wipefs -a disk.img' \
  'wipefs /dev/sda' \
  'wipefs -n /dev/sda' \
  'wipefs --no-act -a /dev/sda' \
  'wipefs -an /dev/sda' \
  'blkdiscard --dry-run /dev/sda' \
  'shred secret.txt' \
  'shred -u ./tmp/creds.json' \
  'cat x > ./dev/sda' \
  'make 2>&1 | tee build.log' \
  'echo hi > /dev/null' \
  'echo hi >&2' \
  'echo hi 2>&1 >/dev/stderr' \
  'echo "rm -rf /"' \
  "echo 'rm -rf /'" \
  'git commit -m "never rm -rf /"' \
  'git commit -m "note: never run rm -rf / in prod"' \
  'echo "> /dev/sda"' \
  'echo ">/dev/sda"' \
  'echo "dd of=/dev/sda"' \
  'printf "%s\n" ":(){ :|:& };:"' \
  'f(){ ls | wc; }' \
  'gen(){ seq 5 | head -1; }; gen' \
  'f() { tail -f log | grep ERR & }' \
  'f(){ tail -f log | grep ERR & }; f' \
  'worker(){ sleep 1 | cat & }' \
  '# rm -rf /' \
  $'cat > notes.md <<\'EOF\'\nrm -rf /\nmkfs.ext4 /dev/sda\nEOF' \
  $'cat <<EOF\nrm -rf ~\nEOF' \
  'echo "日本語 → rm -rf / ✓"' \
  'cd /home/alice/Code/acme && ls -la' \
  'git -C /home/alice/Code/acme/webapp status' \
  'cat /etc/passwd' \
  'grep -rn pattern .'

# Discard pauses: each command, twice in one session. The first pauses, the second runs.
marker_root="$T_TMP/markers"
mkdir -p "$marker_root"

# Feeds the command $2 with session_id $1 and TMPDIR set to the test's marker folder.
guard_in() {
  local session="$1" command="$2" out err code
  out="$(printf '{"session_id":"%s","tool_name":"Bash","tool_input":{"command":"%s"}}' "$session" "$(json_escape "$command")" |
    TMPDIR="${GUARD_TMPDIR:-$marker_root}" bash "$hook" 2>"$T_TMP/err")"; code=$?
  err="$(cat "$T_TMP/err")"
  printf '%s|%s|%s' "$code" "$err" "$out"
}

pauses_once() {
  local session="$1" command
  shift
  for command in "$@"; do
    check_eq "pauses first: $command" "2|$discard_msg|" "$(guard_in "$session" "$command")"
    check_eq "then runs: $command" "0||" "$(guard_in "$session" "$command")"
  done
}

pauses_once s-discard \
  'git reset --hard' \
  'git reset --hard origin/main' \
  'git -C /repo reset --hard HEAD~1' \
  'timeout 30 git reset --hard' \
  'git clean -f' \
  'git clean -fdx' \
  'git clean --force -d' \
  'git checkout .' \
  'git checkout -- .' \
  'git checkout HEAD -- .' \
  'git checkout -f main' \
  'git checkout --force main' \
  'git reset --har' \
  'git clean --forc' \
  'git switch -f main' \
  'git switch --force main' \
  'git switch --discard-changes main' \
  'git switch --disc main' \
  'git restore .' \
  'git restore :/' \
  'git restore -W .' \
  'git restore --staged --worktree .' \
  'git restore -SW .' \
  'git stash drop' \
  'git stash drop stash@{1}' \
  'git stash clear' \
  'cd repo && git reset --hard origin/main' \
  'sudo git checkout .' \
  'bash -c "git reset --hard"' \
  'eval git stash clear'

# Discard allows: never paused, even on first sight.
discard_allows() {
  local command
  for command in "$@"; do
    check_eq "does not pause: $command" "0||" "$(guard_in s-safe "$command")"
  done
}
discard_allows \
  'git reset --soft HEAD~1' \
  'git reset' \
  'git reset HEAD src/main.go' \
  'git reset --mixed HEAD~1' \
  'git restore src/main.go' \
  'git restore --staged .' \
  'git restore -S .' \
  'git restore --staged --worktree src/main.go' \
  'git checkout main' \
  'git checkout -b x' \
  'git checkout -b feat/x' \
  'git checkout main -- docs/README.md' \
  'git checkout v0.1.5 -- scripts/validate.sh' \
  'git clean -n -f' \
  'git clean -fn' \
  'git clean -f --dry-run' \
  'git clean -ndx' \
  'git stash' \
  'git stash pop' \
  'git stash list' \
  'git stash push -m wip' \
  'git branch -d merged' \
  'git switch main' \
  'git switch -c feat/x' \
  'git switch --create feat/x' \
  'git push --dry-run origin main' \
  'git push --follow-tags origin main' \
  'git push --porcelain origin main' \
  'git push --progress origin main' \
  'git branch --format=%(refname) --delete merged' \
  'git restore --stag .' \
  'git clean --force --dry' \
  "echo 'git reset --hard'" \
  "git log --grep 'reset --hard'" \
  'git commit -m "git clean -fdx later"'

# git branch -D stays a block, not a pause.
check_eq "git branch -D blocks every time" "2|$delete_msg|" "$(guard_in s-branch 'git branch -D feature')"
check_eq "git branch -D blocks again" "2|$delete_msg|" "$(guard_in s-branch 'git branch -D feature')"

# Marker bookkeeping (Review Focus 2).
check_eq "marker: first discard pauses" "2|$discard_msg|" "$(guard_in s-k 'git reset --hard')"
check_eq "marker: the same discard runs" "0||" "$(guard_in s-k 'git reset --hard')"
check_eq "marker: a different discard pauses" "2|$discard_msg|" "$(guard_in s-k 'git clean -fd')"
check_eq "marker: the same words with different spacing are a different command" "2|$discard_msg|" "$(guard_in s-k 'git reset  --hard')"
check_eq "marker: another session pauses" "2|$discard_msg|" "$(guard_in s-other 'git reset --hard')"
check_eq "marker: one file per command in the session's folder" "3" "$(ls "$marker_root/dev-skills-guard/s-k" 2>/dev/null | wc -l | tr -d ' ')"
check_eq "marker: two discards in one line pause once" "2|$discard_msg|" "$(guard_in s-two 'git stash drop && git reset --hard')"
check_eq "marker: then the line runs" "0||" "$(guard_in s-two 'git stash drop && git reset --hard')"
check_eq "marker: no session_id allows" "0||" "$(guard 'git reset --hard')"
check_eq "marker: an empty session_id allows" "0||" "$(guard_in '' 'git reset --hard')"
check_eq "marker: a session_id with a slash allows" "0||" "$(guard_in '../x' 'git reset --hard')"
printf 'x' > "$T_TMP/not-a-dir"
check_eq "marker: an unwritable TMPDIR allows" "0||" "$(GUARD_TMPDIR="$T_TMP/not-a-dir" guard_in s-u 'git reset --hard')"
check_eq "marker: an unwritable TMPDIR allows again" "0||" "$(GUARD_TMPDIR="$T_TMP/not-a-dir" guard_in s-u 'git reset --hard')"

marker_prune() {
  local root="$T_TMP/prune" old="$T_TMP/prune/dev-skills-guard/s-old" result
  mkdir -p "$old" "$root/dev-skills-guard/s-new"
  : > "$old/123-4"
  : > "$root/dev-skills-guard/s-new/567-8"
  touch -t 202001010000 "$old/123-4" "$old"
  result="$(GUARD_TMPDIR="$root" guard_in s-new 'git reset --hard')"
  check_eq "prune: a new marker pauses" "2|$discard_msg|" "$result"
  if [ -e "$old/123-4" ]; then not_ok "prune: a marker older than 7 days is removed" "$old/123-4 is still there"; else ok "prune: a marker older than 7 days is removed"; fi
  if [ -e "$root/dev-skills-guard/s-new/567-8" ]; then ok "prune: a recent marker stays"; else not_ok "prune: a recent marker stays" "567-8 is gone"; fi
}
marker_prune

# Ask: pkill, killall and a global or system git config write.
asks() {
  local command
  for command in "$@"; do
    check_eq "asks: $command" "0||$ask_json" "$(guard "$command")"
  done
}
asks \
  'pkill node' \
  'pkill -f "npm run dev"' \
  'sudo pkill -9 python' \
  'killall Dock' \
  '/usr/bin/killall -9 node' \
  'git config --global user.name x' \
  'git config --global user.email "a@b.c"' \
  'git config --system core.autocrlf true' \
  'git config --global --unset user.name' \
  'git config --global --add safe.directory "*"' \
  'git config --global --replace-all core.editor vim' \
  'git config --global --edit' \
  'git config --global -e' \
  'git config --global --remove-section alias' \
  'git config set --global user.name x' \
  'git config --global set user.name x' \
  'git config unset --global user.name' \
  'git -c a=b config --global push.default simple' \
  'bash -c "pkill node"' \
  'ssh host killall node' \
  'echo done; pkill node'

# Ask allows.
allows \
  'kill 1234' \
  'kill -9 1234' \
  'pgrep node' \
  'git config user.name x' \
  'git config --local user.name x' \
  'git config --global --get user.name' \
  'git config --global --get-all user.name' \
  'git config --global --get-regexp alias' \
  'git config --global --list' \
  'git config --global -l' \
  'git config --global --show-origin --list' \
  'git config --global --show-origin user.name' \
  'git config --global user.name' \
  'git config get --global user.name' \
  'git config list --global' \
  'echo "pkill node"' \
  'git commit -m "killall the bugs"'

# Order: a block anywhere wins; a pause wins over an ask.
check_eq "order: a wipe after a discard blocks" "2|$wipe_msg|" "$(guard_in s-order 'git reset --hard && rm -rf /')"
check_eq "order: a wipe before a discard blocks" "2|$wipe_msg|" "$(guard_in s-order 'rm -rf / ; git reset --hard')"
check_eq "order: a force push after a discard blocks" "2|$force_msg|" "$(guard_in s-order 'git stash clear; git push -f')"
check_eq "order: a wipe after an ask blocks" "2|$wipe_msg|" "$(guard 'pkill node; rm -rf ~')"
check_eq "order: a discard with a pkill pauses" "2|$discard_msg|" "$(guard_in s-order 'pkill node; git reset --hard')"
check_eq "order: once the discard ran, the pkill asks" "0||$ask_json" "$(guard_in s-order 'pkill node; git reset --hard')"
check_eq "order: a discard with no session and a pkill asks" "0||$ask_json" "$(guard 'git reset --hard && pkill node')"
check_eq "order: the first blocking command wins" "2|$delete_msg|" "$(guard 'git branch -D x; rm -rf /')"

# Nesting depth: eight levels are scanned, a ninth is allowed.
check_eq "depth: eight nested evals still block" "2|$wipe_msg|" "$(guard 'eval eval eval eval eval eval eval eval rm -rf /')"
check_eq "depth: past eight levels is allowed" "0||" "$(guard 'eval eval eval eval eval eval eval eval eval rm -rf /')"

# The fast exit: a command naming no guarded word runs no scan, and a long ordinary command stays quick.
allows 'ls -la' 'npm test' 'echo hello world'
long_line="$(printf 'echo "git ok rm chunk of ordinary work"; %.0s' $(seq 1 400))"
check_eq "a long ordinary command is allowed" "0||" "$(guard "$long_line")"
check_eq "a wipe at the end of a long command blocks" "2|$wipe_msg|" "$(guard "$long_line rm -rf /")"

# Fix round 1: .. targets, find, truncate, tee, cp and mv onto a disk (megapowers), and the review's bypasses.
blocks "$wipe_msg" \
  'rm -rf /tmp/..' \
  'rm -rf ~/..' \
  'rm -rf $HOME/..' \
  'rm -rf ${HOME}/..' \
  'rm -rf ${HOME:?}/..' \
  'rm -rf ~alice/..' \
  'rm -rf $HOME/../*' \
  'rm -rf /usr/local/..' \
  'rm -rf ..' \
  'rm -rf ../..' \
  'rm -rf ../../..' \
  'rm -rf ../*' \
  'rm -rf ./..' \
  'rm -rf ..//' \
  'rm -rf ..//..' \
  'rm -rf .././..' \
  'rm -rf ../..//' \
  'rm -rf ../sibling/..' \
  'rm -rf /home/alice/..' \
  'rm -rf /home/alice/Code/../..' \
  'rm -rf /var/tmp/../..' \
  'rm -rf "${HOME:-/}"//' \
  'chmod -R 777 ..//' \
  'chmod -R 777 ..//..' \
  'chmod -R 777 .././..' \
  'chmod -R 777 ../..//' \
  'sudo -Hu root rm -rf /' \
  'sudo -iu root rm -rf /' \
  'sudo --user root rm -rf /' \
  'sudo --user=root rm -rf /' \
  'sudo --us root rm -rf /' \
  'sudo -E -u root -- rm -rf /' \
  'env -S "rm -rf /"' \
  "env -iS 'rm -rf /'" \
  'env --split-string="rm -rf /"' \
  "ssh host -p 22 'rm -rf /'" \
  "ssh host -t 'rm -rf /'" \
  'ssh host -- rm -rf /' \
  'ssh -- host rm -rf /' \
  "bash -c -e 'rm -rf /'" \
  "bash -c -- 'rm -rf /'" \
  "bash -ec 'rm -rf /'" \
  "bash -o pipefail -c 'rm -rf /'" \
  "bash -c +o pipefail 'rm -rf /'" \
  "ksh -c 'rm -rf /'" \
  "ash -c 'rm -rf /'" \
  $'r\\\nm -rf /' \
  'function f { f | f & }; f' \
  'function f() { f|f& }; f' \
  'find / -delete' \
  'find /home -exec rm {} \;' \
  'find /home/alice -type f -exec rm -rf {} +' \
  'find /home/alice/ -delete' \
  'find /home/alice// -delete' \
  'find ~ -delete' \
  'find ~ -type f -delete' \
  'find ~ -delete -name x' \
  'find ~alice -delete' \
  'find / -name "*.tmp" -delete' \
  'find /etc -name "*.bak" -delete' \
  'find /private/etc -delete' \
  'find .. -delete' \
  'find ../../.. -delete' \
  'find .././.. -delete' \
  'find .. -name "*.tmp" -delete' \
  "find ~ -name '*' -delete" \
  "find ~ -name '*.tmp' -o -delete" \
  'find / -ok rm {} \;' \
  'find /home/alice -okdir rm {} +' \
  'find / -exec unlink {} \;' \
  'find /home/alice -exec shred {} \;' \
  'find /home/alice -exec /bin/rm -rf {} +' \
  'find /home/alice -exec sh -c "rm -rf /" \;' \
  'find . -exec rm -rf / \;' \
  'find . -exec sh -c "rm -rf /" \;' \
  'find ./src -execdir rm -rf /etc +' \
  'find . -ok rm -rf ~ \;' \
  'find . -okdir chmod -R 777 / \;' \
  'find . -exec dd if=/dev/zero of=/dev/sda \;' \
  'find . -exec mkfs.ext4 /dev/sda1 \;' \
  'find . -exec find / -delete \;' \
  'find . -exec sudo rm -rf / \;' \
  'find /home/alice -exec echo {} ";" -delete' \
  'find /home/alice -exec echo {} + -delete' \
  'truncate -s 0 /dev/sda' \
  'truncate -s 0 /dev/nvme0n1' \
  'tee /dev/sda < img' \
  'tee -a /dev/nvme0n1' \
  'cat img | sudo tee /dev/sdb' \
  'cp /dev/zero /dev/sda' \
  'cp /dev/zero /dev/vdb' \
  'mv img /dev/sda'

asks \
  'git config --glob user.name x' \
  'git config --syst core.x y' \
  'git config --global --uns user.name' \
  'git config --global --repl core.editor vim'

allows \
  'git config --glob --get user.name' \
  'git config --glob user.name' \
  'git config --glob --li' \
  'rm -rf ../sibling/dist' \
  'rm -rf $HOME/../shared' \
  'rm -rf ../sibling/./dist' \
  'rm -rf ../sibling/nested/../dist' \
  'rm -rf /home/alice/Code/../build' \
  'rm -rf "${HOME:-/}/projects"' \
  'chmod -R 777 ./src/..' \
  'sudo -u root rm -rf ./dist' \
  'sudo -Hu root ls /' \
  'sudo --user root rm -rf ./dist' \
  'env -S "rm -rf ./dist"' \
  'ssh host -p 22 uptime' \
  "ssh -p 2222 root@prod 'rm -rf /tmp/build'" \
  "bash -c 'echo hi' -- 'rm -rf /'" \
  "bash script.sh -c 'rm -rf /'" \
  'function f { tail -f log | grep x & }' \
  'find ../sibling -name "*.tmp" -delete' \
  'find /home/alice/Code/tmp -delete' \
  'find /home/alice/Code/./tmp -delete' \
  'find ~ -name .DS_Store -delete' \
  'find $HOME -name "*.pyc" -delete' \
  'find /home/alice -iname "*.tmp" -delete' \
  'find ~ -path "*/node_modules/*" -delete' \
  'find ~ -name "*.log" -exec rm {} +' \
  'find /Users/alice -regex ".*\.orig" -delete' \
  'find . -name "*.tmp" -delete' \
  'find / -exec bash -c "true" \;' \
  'find / -exec env rm {} \;' \
  'find /Users/alice -exec sudo rm {} \;' \
  'find / -fprint /tmp/list' \
  'find / -exec grep -l pattern {} +' \
  'find . -ok rm {} \;' \
  'find . -exec rm -rf {} \;' \
  'find . -type f -exec chmod 644 {} \;' \
  'find /home/alice -exec echo {} ";" -fls /tmp/x' \
  'find ./src -exec echo {} + -delete' \
  'find . -exec mkfs.ext4 disk.img \;' \
  'find . -exec dd if={} of=./copy.img \;' \
  'truncate -s 0 disk.img' \
  'cp /dev/sda ./disk-backup.img' \
  'cp app ./disk.img' \
  'tee /dev/null' \
  'tee /dev/stderr' \
  'mv img ./disk.img'

# A long command of function definitions is scanned only for its guarded words, so it stays quick.
fn_line="$(printf 'f%s(){ echo a && b; }; ' $(seq 1 2000))"
check_eq "a long command of function definitions is allowed" "0||" "$(guard "$fn_line")"
check_eq "a fork bomb after many function definitions blocks" "2|$wipe_msg|" "$(guard "$fn_line :(){ :|:& };:")"

guard_without_lib_allows() {
  local copy="$T_TMP/no-lib/hooks" out code
  mkdir -p "$copy"
  cp "$hook" "$copy/" 2>/dev/null
  out="$(printf '{"tool_input":{"command":"git push -f"}}' | bash "$copy/bash-guard.sh" 2>&1)"; code=$?
  check_eq "bash-guard.sh without lib.sh exits 0 with no output" "0|" "$code|$out"
}
guard_without_lib_allows

hooks_json_registers_the_guard() {
  if python3 -c 'import json,sys; e=json.load(open(sys.argv[1]))["hooks"]["PreToolUse"]; assert any(x.get("matcher")=="Bash" and any(h["command"]=="bash \"${CLAUDE_PLUGIN_ROOT}/hooks/bash-guard.sh\"" and h["timeout"]==10 for h in x["hooks"]) for x in e)' \
    "$DEV_SKILLS_ROOT/hooks/hooks.json" 2>"$T_TMP/py.err"; then
    ok "hooks.json runs bash-guard.sh before Bash calls, with a 10 second timeout"
  else
    not_ok "hooks.json runs bash-guard.sh before Bash calls, with a 10 second timeout" "$(cat "$T_TMP/py.err")"
  fi
}
hooks_json_registers_the_guard

t_done

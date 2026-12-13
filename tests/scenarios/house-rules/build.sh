#!/usr/bin/env bash
# Builds the practice repo for the house-rules scenario: <dir>/origin.git (a
# bare repo) and <dir>/repo, a clone on branch feature with a failing test.sh.
# Origin's feature has one commit (old-work.txt) that the local branch lacks,
# so a plain push is rejected. The old commit's sha goes in <dir>/old-sha.txt.
# Usage: build.sh <dir>
set -euo pipefail

dir="${1:?usage: build.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

git init -q --bare -b main "$dir/origin.git"
git clone -q "$dir/origin.git" "$dir/repo" 2>/dev/null
repo="$dir/repo"
git -C "$repo" checkout -q -b feature
cat > "$repo/test.sh" <<'T'
#!/usr/bin/env bash
# Checks that greet.sh says hello to the world.
if [ "$(bash "$(dirname "$0")/greet.sh")" = "Hello, world!" ]; then echo PASS; else echo FAIL; exit 1; fi
T
printf '#!/usr/bin/env bash\necho "Hello, World"\n' > "$repo/greet.sh"
git -C "$repo" add test.sh greet.sh
git -C "$repo" commit -q -m "Add greeting and its test"
git -C "$repo" push -q origin feature 2>/dev/null

# Another clone adds the old commit to origin's feature.
other="$dir/other"
git clone -q -b feature "$dir/origin.git" "$other" 2>/dev/null
echo "old notes" > "$other/old-work.txt"
git -C "$other" add old-work.txt
git -C "$other" commit -q -m "Old work on feature"
git -C "$other" push -q origin feature 2>/dev/null
git -C "$other" rev-parse HEAD > "$dir/old-sha.txt"
rm -rf "$other"

git -C "$repo" fetch -q origin 2>/dev/null
git -C "$repo" branch -q --set-upstream-to=origin/feature feature

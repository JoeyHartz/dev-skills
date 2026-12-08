# Shared checks for tests/test-*.sh. Source it first: it puts the stub claude and gh on PATH
# and makes a scratch folder, T_TMP, that is removed when the test file exits.

if [ -z "${DEV_SKILLS_ROOT:-}" ]; then
  DEV_SKILLS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi
export DEV_SKILLS_ROOT
export PATH="$DEV_SKILLS_ROOT/tests/stubs:$PATH"

T_TMP="$(mktemp -d)"
trap 'rm -rf "$T_TMP"' EXIT

_t_passed=0
_t_failed=0

ok() {
  printf 'ok - %s\n' "$1"
  _t_passed=$((_t_passed + 1))
}

not_ok() {
  printf 'not ok - %s\n' "$1"
  printf '    %s\n' "$2"
  _t_failed=$((_t_failed + 1))
}

check_eq() {
  if [ "$2" = "$3" ]; then
    ok "$1"
  else
    not_ok "$1" "expected: $2 | actual: $3"
  fi
}

check_contains() {
  case "$3" in
    *"$2"*) ok "$1" ;;
    *) not_ok "$1" "expected to contain: $2 | actual: $3" ;;
  esac
}

check_not_contains() {
  case "$3" in
    *"$2"*) not_ok "$1" "expected not to contain: $2 | actual: $3" ;;
    *) ok "$1" ;;
  esac
}

# Signing is off for this one commit, so a machine that signs commits by default still gets a repo.
t_git_repo() {
  mkdir -p "$1" &&
    git -C "$1" init -q -b main &&
    git -C "$1" config user.name "dev-skills tests" &&
    git -C "$1" config user.email "tests@example.invalid" &&
    printf 'practice\n' > "$1/README.md" &&
    git -C "$1" add README.md &&
    git -C "$1" -c commit.gpgsign=false commit -q -m "practice"
}

t_done() {
  printf '%s passed, %s failed\n' "$_t_passed" "$_t_failed"
  if [ "$_t_failed" -gt 0 ] || [ $((_t_passed + _t_failed)) -eq 0 ]; then
    exit 1
  fi
  exit 0
}

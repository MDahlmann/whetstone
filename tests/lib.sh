# Shared helpers for the seam-2 shell tests. Sourced by tests/run.sh.
# POSIX sh only: these tests must pass on macOS /bin/sh and on Git for Windows' sh.

# Never let a test touch the developer's real git identity, config or ~/learning.
GIT_AUTHOR_NAME=whetstone-test
GIT_AUTHOR_EMAIL=test@example.invalid
GIT_COMMITTER_NAME=whetstone-test
GIT_COMMITTER_EMAIL=test@example.invalid
GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL GIT_CONFIG_NOSYSTEM

PLUGIN_ROOT=$(cd "$(dirname "$0")/.." && pwd)
SCRIPTS="$PLUGIN_ROOT/skills/whetstone/scripts"
TEMPLATES="$PLUGIN_ROOT/skills/whetstone/templates"

# Set up a fresh sandbox: $SANDBOX with a fake HOME, a bare remote and a work repo.
# Leaves the shell in $WORK.
new_sandbox() {
  SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/whetstone-test.XXXXXX")
  HOME="$SANDBOX/home"
  XDG_CONFIG_HOME="$HOME/.config"
  export HOME XDG_CONFIG_HOME
  mkdir -p "$HOME"
  WHETSTONE_LEARNING_DIR="$SANDBOX/learning"
  export WHETSTONE_LEARNING_DIR
  REMOTE="$SANDBOX/remote.git"
  WORK="$SANDBOX/work"
  git init -q --bare "$REMOTE"
  git init -q -b main "$WORK"
  cd "$WORK" || exit 1
  git config core.autocrlf false
  git remote add origin "$REMOTE"
  git commit -q --allow-empty -m "initial"
  git push -q origin main 2>/dev/null
}

commit() { git commit -q --allow-empty -m "$1"; }

run_init() { sh "$SCRIPTS/init.sh" "$@"; }
run_approve() { sh "$SCRIPTS/approve.sh" "$@"; }
run_delivery() { sh "$SCRIPTS/delivery.sh" "$@"; }
run_ledger() { sh "$SCRIPTS/ledger.sh" "$@"; }
run_waive() { sh "$SCRIPTS/waive.sh" "$@"; }
run_sync() { sh "$SCRIPTS/sync.sh" "$@"; }

# Runs the pre-push hook through a real push. Captures status in $STATUS, stderr in $ERR.
push() {
  ERR=$(git push "$@" 2>&1 >/dev/null)
  STATUS=$?
}

fail() {
  printf '    FAIL: %s\n' "$1"
  FAILED=1
}

assert_status() { [ "$STATUS" -eq "$1" ] || fail "expected status $1, got $STATUS. Output: $ERR"; }
assert_ok() { [ "$STATUS" -eq 0 ] || fail "expected success, got $STATUS. Output: $ERR"; }
assert_refused() { [ "$STATUS" -ne 0 ] || fail "expected a refusal, but it succeeded. Output: $ERR"; }
assert_contains() {
  case "$1" in *"$2"*) ;; *) fail "expected output to contain '$2'. Got: $1" ;; esac
}
assert_not_contains() {
  case "$1" in *"$2"*) fail "expected output not to contain '$2'. Got: $1" ;; *) ;; esac
}
assert_file() { [ -f "$1" ] || fail "expected file $1 to exist"; }
assert_no_path() { [ ! -e "$1" ] || fail "expected $1 not to exist"; }
assert_eq() { [ "$1" = "$2" ] || fail "expected '$2', got '$1'"; }
remote_has() { [ "$(git --git-dir="$REMOTE" rev-parse -q --verify "$1" 2>/dev/null)" = "$2" ]; }

# A fingerprint of everything init might change, for "changes nothing" checks.
snapshot() {
  {
    common=$(git rev-parse --path-format=absolute --git-common-dir)
    find "$common/hooks" "$common/whetstone" "$common/info" "$WHETSTONE_LEARNING_DIR" \
      -path '*/.git/objects' -prune -o -type f -print 2>/dev/null | LC_ALL=C sort | while read -r f; do
      printf '%s ' "$f"; cksum < "$f"
    done
    git -C "$WHETSTONE_LEARNING_DIR" log --format=%H 2>/dev/null
    git status --porcelain --ignored
    git config --list --local
  }
}

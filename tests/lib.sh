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

# Build the starting state every sandbox begins from, in directory $1: a fake HOME,
# a bare remote and a work repo with one pushed commit. Each step starts a program,
# which is slow on Windows, so run.sh builds this once and new_sandbox copies it.
build_sandbox_template() (
  # Keep the developer's own git config out, exactly as inside a test.
  HOME="$1/home"
  XDG_CONFIG_HOME="$HOME/.config"
  export HOME XDG_CONFIG_HOME
  mkdir -p "$HOME"
  git init -q --bare "$1/remote.git"
  git init -q -b main "$1/work"
  cd "$1/work" || exit 1
  git config core.autocrlf false
  git remote add origin "$1/remote.git"
  git commit -q --allow-empty -m "initial"
  git push -q origin main 2>/dev/null
)

# Set up a fresh sandbox: $SANDBOX with a fake HOME, a bare remote and a work repo.
# Copies $SANDBOX_TEMPLATE when run.sh has built one, else builds the state in place.
# Leaves the shell in $WORK.
new_sandbox() {
  SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/whetstone-test.XXXXXX")
  HOME="$SANDBOX/home"
  XDG_CONFIG_HOME="$HOME/.config"
  export HOME XDG_CONFIG_HOME
  WHETSTONE_LEARNING_DIR="$SANDBOX/learning"
  export WHETSTONE_LEARNING_DIR
  REMOTE="$SANDBOX/remote.git"
  WORK="$SANDBOX/work"
  if [ -n "${SANDBOX_TEMPLATE:-}" ]; then
    cp -R "$SANDBOX_TEMPLATE/." "$SANDBOX/"
    cd "$WORK" || exit 1
    # The copy still points at the template's remote.
    git config remote.origin.url "$REMOTE"
  else
    build_sandbox_template "$SANDBOX"
    cd "$WORK" || exit 1
  fi
}

commit() { git commit -q --allow-empty -m "$1"; }

run_init() { sh "$SCRIPTS/init.sh" "$@"; }
run_approve() { sh "$SCRIPTS/approve.sh" "$@"; }

# The blank marker word init recorded in this repo's whetstone config.
repo_marker() { repo_config marker; }

# One line's value from this repo's whetstone config: repo_config <key>.
repo_config() { tr -d '\r' < "$(git rev-parse --path-format=absolute --git-common-dir)/whetstone/config" | sed -n "s/^$1=//p"; }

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

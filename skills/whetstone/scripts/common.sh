# Shared helpers for whetstone's scripts. Sourced (after setting $here), never run.
# POSIX sh only.

# Remember an explicit override before config.sh fills in the default.
_env_learning=${WHETSTONE_LEARNING_DIR:-}
. "$here/config.sh"

say() { printf '%s\n' "$*"; }
# stop <status> <line>...: print the lines to stderr, prefixed, and exit.
stop() { _code=$1; shift; printf 'whetstone: %s\n' "$@" >&2; exit "$_code"; }

# The repo's shared git dir, the same from the main folder and every worktree.
git_common() { git rev-parse --path-format=absolute --git-common-dir 2>/dev/null; }

# The repo's name is its main folder's name, the same from every worktree.
repo_name() {
  _c=$(git_common) || return 1
  case "$_c" in
    */.git) basename "$(dirname "$_c")" ;;
    *) basename "$_c" .git ;;
  esac
}

# A key from this repo's <git-common-dir>/whetstone/config, empty if unset.
repo_setting() {
  _c=$(git_common) || return 0
  [ -f "$_c/whetstone/config" ] || return 0
  tr -d '\r' < "$_c/whetstone/config" | sed -n "s/^$1=//p" | head -n 1
}

# The learning repo: $WHETSTONE_LEARNING_DIR, else a `learning=` line in the repo's
# whetstone config (used only by eval fixtures, whose environment can't be set),
# else ~/learning.
learning_dir() {
  if [ -n "$_env_learning" ]; then
    printf '%s\n' "$_env_learning"
  else
    _l=$(repo_setting learning)
    printf '%s\n' "${_l:-$WHETSTONE_LEARNING_DIR}"
  fi
}

# Run git inside the learning repo via cd, not `git -C`: the path may be an
# MSYS-style /c/... path, which native git only understands when MSYS converts it.
in_learning() { (cd "$(learning_dir)" && git "$@"); }

# Today's date (UTC, YYYY-MM-DD). WHETSTONE_TODAY overrides it for tests.
today() { printf '%s\n' "${WHETSTONE_TODAY:-$(date -u +%Y-%m-%d)}"; }

# The current branch, or exit 1 with a message when HEAD is detached.
current_branch() {
  git symbolic-ref -q --short HEAD || {
    echo "whetstone: HEAD is detached; check out the delivery's branch first." >&2
    return 1
  }
}

# A branch name as one path segment.
branch_slug() { printf '%s\n' "$1" | sed -e 's/[^A-Za-z0-9._-]/-/g'; }

# A branch's delivery state dir: <git-common-dir>/whetstone/deliveries/<branch>,
# shared by the main folder and the practice worktree, never committed or synced.
delivery_dir() { printf '%s\n' "$(git_common)/whetstone/deliveries/$(branch_slug "$1")"; }

# Approved shas that still exist locally. Mirrors the pre-push hook's rule.
approved_shas() {
  _a="$(git_common)/whetstone/approvals"
  [ -f "$_a" ] || return 0
  for _sha in $(tr -d '\r' < "$_a" | awk '{ print $2 }'); do
    git cat-file -e "$_sha^{commit}" 2>/dev/null && printf '%s\n' "$_sha"
  done
}

# Record an approval: <branch> may be pushed up to <sha>. One line per branch.
record_approval() {
  _state="$(git_common)/whetstone"
  _a="$_state/approvals"
  mkdir -p "$_state"
  _tmp="$_a.tmp.$$"
  { [ -f "$_a" ] && tr -d '\r' < "$_a" | awk -v b="$1" '$1 != b'; printf '%s %s\n' "$1" "$2"; } > "$_tmp"
  mv "$_tmp" "$_a"
}

# Escape a one-line string for use inside a JSON string literal.
json_escape() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

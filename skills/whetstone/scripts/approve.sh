#!/bin/sh
# Approvals: the one thing the pre-push hook, /whetstone approve and the session
# must agree on. Run from inside an enabled repo.
#
#   approve.sh list [<git log option or ^ref>...]
#                                 the commits on HEAD that a push would refuse right now
#                                 (short sha, subject, author, date, newest first); extra
#                                 arguments go to git log, so --format=%H --reverse lists
#                                 full shas oldest first, and ^refs/heads/main also stops
#                                 at the default branch
#   approve.sh record [<commit> [<branch>]]
#                                 approve <branch> (default: the current one) up to <commit>
#                                 (default HEAD)
#
# An approval is one "<branch> <sha>" line per branch in
# <git-common-dir>/whetstone/approvals: the latest commit on that branch that may be
# pushed. A commit is covered when it is reachable from an approved sha or is on a remote.
set -u

common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || {
  echo "whetstone: this is not a git repository." >&2; exit 1; }
approvals="$common/whetstone/approvals"

# Approved shas that still exist locally. Mirrors the pre-push hook's rule.
approved_shas() {
  [ -f "$approvals" ] || return 0
  for _sha in $(tr -d '\r' < "$approvals" | awk '{ print $2 }'); do
    git cat-file -e "$_sha^{commit}" 2>/dev/null && printf '%s\n' "$_sha"
  done
}

record() {
  b=${2:-}
  [ -n "$b" ] || b=$(git symbolic-ref -q --short HEAD) || {
    echo "whetstone: HEAD is detached; check out the branch to approve first." >&2; exit 1; }
  sha=$(git rev-parse -q --verify "${1:-HEAD}^{commit}") || {
    echo "whetstone: '${1:-HEAD}' is not a commit." >&2; exit 1; }
  mkdir -p "$common/whetstone"
  tmp="$approvals.tmp.$$"
  { [ -f "$approvals" ] && tr -d '\r' < "$approvals" | awk -v b="$b" '$1 != b'; printf '%s %s\n' "$b" "$sha"; } > "$tmp"
  mv "$tmp" "$approvals"
  printf 'Approved %s up to %s.\n' "$b" "$(git rev-parse --short "$sha")"
}

list() {
  # shellcheck disable=SC2046 # one argument per sha
  git log --format='%h %s (%an, %ad)' --date=short "$@" HEAD --not --remotes $(approved_shas)
}

cmd=${1:-}
[ $# -gt 0 ] && shift
case "$cmd" in
  list) list "$@" ;;
  record) record "$@" ;;
  *) echo "usage: approve.sh list [<git log args>] | approve.sh record [<commit> [<branch>]]" >&2; exit 2 ;;
esac

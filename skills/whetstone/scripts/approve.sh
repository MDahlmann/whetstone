#!/bin/sh
# /whetstone approve, scripted part. Run from inside an enabled repo.
#
#   approve.sh list               the commits on HEAD that a push would refuse right now
#   approve.sh record [<commit>]  approve the current branch up to <commit> (default HEAD)
#
# An approval is one "<branch> <sha>" line per branch in
# <git-common-dir>/whetstone/approvals: the latest commit on that branch that may be pushed.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/common.sh"

git_common >/dev/null || stop 1 "this is not a git repository."

record() {
  b=$(current_branch) || exit 1
  sha=$(git rev-parse -q --verify "${1:-HEAD}^{commit}") || stop 1 "'${1:-HEAD}' is not a commit."
  record_approval "$b" "$sha"
  printf 'Approved %s up to %s.\n' "$b" "$(git rev-parse --short "$sha")"
}

# The commits the pre-push hook would refuse: not on any remote, not covered by an approval.
list() {
  # shellcheck disable=SC2046 # one argument per sha
  git log --format='%h %s (%an, %ad)' --date=short HEAD --not --remotes $(approved_shas)
}

cmd=${1:-}
[ $# -gt 0 ] && shift
case "$cmd" in
  list) list ;;
  record) record "$@" ;;
  *) echo "usage: approve.sh list | approve.sh record [<commit>]" >&2; exit 2 ;;
esac

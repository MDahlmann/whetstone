#!/bin/sh
# /whetstone approve, scripted part. Run from inside an enabled repo.
#
#   approve.sh list               the commits on HEAD that a push would refuse right now
#   approve.sh record [<commit>]  approve the current branch up to <commit> (default HEAD)
#
# An approval is one "<branch> <sha>" line per branch in
# <git-common-dir>/whetstone/approvals: the latest commit on that branch that may be pushed.
set -u

common=$(git rev-parse --path-format=absolute --git-common-dir) || exit 1
state="$common/whetstone"
approvals="$state/approvals"

branch() {
  b=$(git symbolic-ref -q --short HEAD) || {
    echo "whetstone: HEAD is detached; check out the branch you want to approve." >&2
    exit 1
  }
  printf '%s\n' "$b"
}

record() {
  b=$(branch) || exit 1
  sha=$(git rev-parse -q --verify "${1:-HEAD}^{commit}") || {
    echo "whetstone: '${1:-HEAD}' is not a commit." >&2
    exit 1
  }
  mkdir -p "$state"
  tmp="$approvals.tmp.$$"
  { [ -f "$approvals" ] && awk -v b="$b" '$1 != b' "$approvals"; printf '%s %s\n' "$b" "$sha"; } > "$tmp"
  mv "$tmp" "$approvals"
  printf 'Approved %s up to %s.\n' "$b" "$(git rev-parse --short "$sha")"
}

# Approved shas that still exist locally. Mirrors the pre-push hook's rule.
approved_shas() {
  [ -f "$approvals" ] || return 0
  for sha in $(tr -d '\r' < "$approvals" | awk '{ print $2 }'); do
    git cat-file -e "$sha^{commit}" 2>/dev/null && printf '%s\n' "$sha"
  done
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

#!/bin/sh
# The delivery: the commits on the current branch since its last approval, or since
# it split off from the default branch if it has none. Commits already on a remote
# are never part of it. Run from inside an enabled repo.
#
#   delivery.sh show      branch, delivery id and its commits, newest first, with author and date
#   delivery.sh commits   the delivery's full shas, oldest first
#   delivery.sh id        the delivery identifier, <branch>@<short sha of its last commit>
#   delivery.sh log       the delivery's commits with their changes, oldest first (for the scan)
#
# Exit status: 0 ok, 1 detached HEAD or not a repo, 2 bad usage, 3 the delivery is empty.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/common.sh"

git_common >/dev/null || stop 1 "this is not a git repository."

# The default branch: what origin/HEAD points at, else a local main or master,
# else init.defaultBranch.
default_branch() {
  if r=$(git symbolic-ref -q --short refs/remotes/origin/HEAD); then
    printf '%s\n' "${r#origin/}"
    return
  fi
  for b in main master; do
    git rev-parse -q --verify "refs/heads/$b" >/dev/null && { printf '%s\n' "$b"; return; }
  done
  git config --get init.defaultBranch
}

branch=$(current_branch) || exit 1
default=$(default_branch)

# What the delivery stops at: anything on a remote, every approval, and, on a
# feature branch, the default branch it split off from.
split=
if [ -n "$default" ] && [ "$branch" != "$default" ] &&
   git rev-parse -q --verify "refs/heads/$default" >/dev/null; then
  split="refs/heads/$default"
fi

range() {
  # shellcheck disable=SC2046,SC2086 # one argument per sha
  git log "$@" HEAD --not --remotes $(approved_shas) $split
}

commits=$(range --format=%H --reverse)

cmd=${1:-}
case "$cmd" in
  show|commits|id|log) ;;
  *) echo "usage: delivery.sh show | commits | id | log" >&2; exit 2 ;;
esac

if [ -z "$commits" ]; then
  stop 3 "there is no delivery on $branch: every commit is approved or already on a remote."
fi

head_short=$(git rev-parse --short HEAD)
case "$cmd" in
  show)
    n=$(printf '%s\n' "$commits" | wc -l | tr -d ' ')
    say "Branch: $branch (default branch: ${default:-unknown})"
    say "Delivery: $branch@$head_short, $n commit(s)"
    range --format='%h %s (%an <%ae>, %ad)' --date=short
    ;;
  commits) printf '%s\n' "$commits" ;;
  id) say "$branch@$head_short" ;;
  log) range --reverse --format='commit %H%nAuthor: %an <%ae>%nDate: %ad%n%n    %s%n' --date=short -p --stat ;;
esac

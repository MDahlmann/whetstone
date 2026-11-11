#!/bin/sh
# The delivery: the commits on the current branch since its last approval, or since
# it split off from the default branch if it has none. Commits already on a remote
# are never part of it. Run from inside an enabled repo.
#
#   delivery.sh show      branch, delivery id and its commits, newest first, with author,
#                         date, co-authors, and [excluded] on the commits excluded
#   delivery.sh commits   the delivery's full shas, oldest first
#   delivery.sh included  the full shas of the commits not excluded, oldest first
#   delivery.sh id        the delivery identifier, <branch>@<short sha of its last commit>
#   delivery.sh log       the included commits with their changes, oldest first (for the scan)
#   delivery.sh exclude [<commit>...]   exclude these commits (the developer's own work)
#                         from the scan and its blanks; replaces earlier exclusions, and
#                         no commits clears them
#
# Excluded commits stay part of the delivery (they are approved and pushed with it),
# but produce no techniques, blanks, evidence or appearances. They are kept in
# <git-common-dir>/whetstone/deliveries/<branch>/excluded, one full sha per line.
#
# Exit status: 0 ok, 1 detached HEAD or not a repo, 2 bad usage or not a commit of the
# delivery, 3 the delivery is empty (or, for log, every commit is excluded).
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
[ $# -gt 0 ] && shift
case "$cmd" in
  show|commits|included|id|log|exclude) ;;
  *) echo "usage: delivery.sh show | commits | included | id | log | exclude [<commit>...]" >&2; exit 2 ;;
esac

if [ -z "$commits" ]; then
  stop 3 "there is no delivery on $branch: every commit is approved or already on a remote."
fi

excluded_file="$(delivery_dir "$branch")/excluded"
# The excluded shas that are still commits of this delivery.
excluded() {
  [ -f "$excluded_file" ] || return 0
  tr -d '\r' < "$excluded_file" | while IFS= read -r _x; do
    printf '%s\n' "$commits" | grep -qx "$_x" && printf '%s\n' "$_x"
  done
}
included() {
  _ex=$(excluded)
  printf '%s\n' "$commits" | while IFS= read -r _c; do
    printf '%s\n' "$_ex" | grep -qx "$_c" || printf '%s\n' "$_c"
  done
}

exclude() {
  shas=
  for a in "$@"; do
    s=$(git rev-parse -q --verify "$a^{commit}" 2>/dev/null) ||
      stop 2 "'$a' is not a commit. Nothing was excluded."
    printf '%s\n' "$commits" | grep -qx "$s" ||
      stop 2 "$(git rev-parse --short "$s") is not a commit of the delivery on $branch. Nothing was excluded."
    shas="$shas$s
"
  done
  if [ -z "$shas" ]; then
    rm -f "$excluded_file"
    say "No commits are excluded."
    return
  fi
  mkdir -p "$(dirname "$excluded_file")"
  printf '%s' "$shas" | awk '!seen[$0]++' > "$excluded_file.tmp.$$"
  mv "$excluded_file.tmp.$$" "$excluded_file"
  n=$(wc -l < "$excluded_file" | tr -d ' ')
  say "Excluded $n commit(s) as the developer's own work: they get no blanks, evidence or appearances."
}

head_short=$(git rev-parse --short HEAD)
case "$cmd" in
  show)
    n=$(printf '%s\n' "$commits" | wc -l | tr -d ' ')
    ex=$(excluded)
    say "Branch: $branch (default branch: ${default:-unknown})"
    say "Delivery: $branch@$head_short, $n commit(s)"
    # Authorship clues for telling the AI's commits from the developer's own: the
    # author, and any Co-authored-by trailers.
    range --format='%H%x09%h %s (%an <%ae>, %ad)%x09%(trailers:key=Co-authored-by,valueonly,separator=%x3B%x20)' \
      --date=short | awk -F '\t' -v ex="$ex" '
        BEGIN { n = split(ex, e, "\n"); for (i = 1; i <= n; i++) x[e[i]] = 1 }
        { printf "%s%s%s\n", $2, ($3 == "" ? "" : " [co-author: " $3 "]"), ($1 in x ? " [excluded]" : "") }'
    ;;
  commits) printf '%s\n' "$commits" ;;
  included) included ;;
  id) say "$branch@$head_short" ;;
  log)
    inc=$(included)
    [ -n "$inc" ] || stop 3 "every commit of the delivery on $branch is excluded as the developer's own work;" \
      "there is nothing to scan. Approve them with /whetstone approve."
    # shellcheck disable=SC2086 # one argument per sha
    git log --no-walk=unsorted --format='commit %H%nAuthor: %an <%ae>%nDate: %ad%n%n    %s%n' \
      --date=short -p --stat $inc
    ;;
  exclude) exclude "$@" ;;
esac

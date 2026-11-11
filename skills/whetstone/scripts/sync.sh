#!/bin/sh
# Commit and push the learning repo after a whetstone session.
#
#   sync.sh "<commit message>"
#
# Commits only whetstone's own files (the ledger, enabled repos, waivers and
# bypasses), never anything else the developer keeps there. Pushes when the learning
# repo has a remote, first catching up with commits from another machine.
#
# Exit status: 0 ok (also when nothing changed, or there is no remote yet), 2 bad
# usage, 4 the learning repo doesn't exist, 5 the commit is made but the push failed.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/common.sh"

[ $# -eq 1 ] && [ -n "$1" ] || stop 2 'usage: sync.sh "<commit message>"'
message=$1

learning=$(learning_dir)
in_learning rev-parse --git-dir >/dev/null 2>&1 ||
  stop 4 "there is no learning repo at $learning; run /whetstone init first."

owned=
for p in .gitattributes ledger repos waivers-and-bypasses.jsonl; do
  [ -e "$learning/$p" ] && owned="$owned $p"
done

# shellcheck disable=SC2086 # $owned is a list of plain paths
if [ -n "$owned" ] && [ -n "$(in_learning status --porcelain -- $owned)" ]; then
  in_learning add -A -- $owned &&
    in_learning commit -q -m "$message" -- $owned ||
    stop 4 "could not commit in $learning (is git user.name/user.email set?)."
  say "Learning repo: committed \"$message\"."
else
  say "Learning repo: nothing new to commit."
fi

remote=$(in_learning remote | head -n 1)
if [ -z "$remote" ]; then
  say "Learning repo: no remote yet, so nothing was pushed. Add your own private remote to sync it between machines."
  exit 0
fi
branch=$(in_learning symbolic-ref -q --short HEAD) || stop 5 "the learning repo is not on a branch; nothing was pushed."

push() { in_learning push -q "$remote" "$branch" 2>&1; }
if ! err=$(push); then
  # Another machine may have pushed first: catch up, then try once more.
  if in_learning pull -q --rebase "$remote" "$branch" >/dev/null 2>&1; then
    err=$(push) || stop 5 "committed locally, but the push to '$remote' failed:" "$err"
  else
    in_learning rebase --abort >/dev/null 2>&1
    stop 5 "committed locally, but the push to '$remote' failed:" "$err"
  fi
fi
say "Learning repo: pushed to $remote."

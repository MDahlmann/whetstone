#!/bin/sh
# Waive the current delivery: the developer's logged decision to skip practice for it.
# Run from inside an enabled repo.
#
#   waive.sh "<one-line reason>"
#
# Appends one JSON line to <learning>/waivers-and-bypasses.jsonl (no code: date, repo,
# branch, delivery id, commit count and the developer's reason), then approves the
# branch up to the delivery's last commit, so the push goes through. It never
# commits the learning repo; sync.sh does that after the session.
#
# Exit status: 0 ok, 1 detached HEAD or not a repo, 2 missing or multi-line reason,
# 3 there is no delivery to waive, 4 the learning repo doesn't exist.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/common.sh"

[ $# -eq 1 ] || stop 2 'usage: waive.sh "<one-line reason>"'
case "$1" in
  *'
'*) stop 2 "the waiver reason must be one line." ;;
esac
reason=$(printf '%s' "$1" | tr -d '\r' | tr '\t' ' ' | sed -e 's/^ *//' -e 's/ *$//')
[ -n "$reason" ] || stop 2 "a waiver needs a one-line reason."

learning=$(learning_dir)
[ -d "$learning" ] || stop 4 "there is no learning repo at $learning; run /whetstone init first."

commits=$(sh "$here/delivery.sh" commits) || exit $?
branch=$(current_branch) || exit 1
id=$(sh "$here/delivery.sh" id) || exit $?
n=$(printf '%s\n' "$commits" | wc -l | tr -d ' ')
tip=$(printf '%s\n' "$commits" | tail -n 1)

printf '{"kind": "waiver", "date": "%s", "repo": "%s", "branch": "%s", "delivery": "%s", "commits": %s, "reason": "%s"}\n' \
  "$(today)" "$(json_escape "$(repo_name)")" "$(json_escape "$branch")" "$(json_escape "$id")" "$n" "$(json_escape "$reason")" \
  >> "$learning/waivers-and-bypasses.jsonl"
record_approval "$branch" "$tip"

say "Waived $id ($n commit(s)): $reason"
say "Approved $branch up to $(git rev-parse --short "$tip"); the push will go through."

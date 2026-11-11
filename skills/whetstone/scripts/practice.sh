#!/bin/sh
# The practice worktree for a delivery: where the blanks are cut and filled, and
# from where the developer's version is committed on top of the AI's (ADR-0007).
# Run from the repo's main folder or from the practice worktree.
#
#   practice.sh open                  create the practice worktree for the current delivery:
#                                     next to the repo (never under the learning repo), at
#                                     a detached HEAD on the branch tip
#   practice.sh blank "<technique>" <file>   register the next blank (its scene on stdin);
#                                     prints its number and marker, "<WORD> <n>"
#   practice.sh scene <n>             the blank's scene
#   practice.sh list                  one line per blank: <n> <status> <technique> <file>
#   practice.sh status                where an interrupted session picks up: its stage, then
#                                     the list
#   practice.sh verify                check the cut (markers in place, nothing else changed)
#   practice.sh hint <n>              give blank n the next rung of the hint ladder (1 to 3);
#                                     prints which rung
#   practice.sh solve <n> [<rung>]    the blank passed its check: record evidence in the ledger,
#                                     at the highest rung given (or <rung>, if higher)
#   practice.sh choose <n> mine|original   the developer's choice at the reveal
#   practice.sh commit "<message>"    commit the developer's version on top of the original,
#                                     rebase it onto the branch's new commits if it moved,
#                                     move the branch to it and approve it; after a
#                                     conflict, run it again to continue
#   practice.sh push                 push the branch (only after the developer confirmed)
#   practice.sh close                 remove the practice worktree and the delivery's state
#
# State lives in <git-common-dir>/whetstone/deliveries/<branch>/, shared by the main
# folder and the practice worktree, never committed or synced:
#   delivery      key=value lines: branch, id, original (the AI's tip), worktree, opened,
#                 practiced (the commit approved) once committed, and rebase_onto (the
#                 branch's new tip) while a rebase waits on a conflict
#   blanks        one line per blank: <n> TAB <status> TAB <file> TAB <technique>
#   scene-<n>.md  each blank's scene
#   rung-<n>      the highest hint rung given on blank n, if any
#   commits       the delivery's commits when it was opened, oldest first
#   excluded      the commits excluded as the developer's own work (delivery.sh exclude)
#
# Exit status: 0 ok, 1 not a repo, detached HEAD, or the cut isn't ready, 2 bad usage or
# not ready for that step, 3 no delivery or no practice open, 4 something is in the
# way (see message), 5 the push failed, 6 the branch was rewritten while the developer
# practised (it no longer holds the original), 7 a conflict with the branch's new commits.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/common.sh"

common=$(git_common) || stop 1 "this is not a git repository."

state_dir() { delivery_dir "$1"; }

# A key from a delivery state file.
state_get() { tr -d '\r' < "$1/delivery" | sed -n "s/^$2=//p" | head -n 1; }
state_set() {
  _f="$1/delivery"
  _tmp="$_f.tmp.$$"
  { tr -d '\r' < "$_f" | awk -v k="$2" 'index($0, k "=") != 1'; printf '%s=%s\n' "$2" "$3"; } > "$_tmp"
  mv "$_tmp" "$_f"
}

# The repo's main folder (the one holding the shared .git).
main_folder() {
  case "$common" in
    */.git) dirname "$common" ;;
    *) stop 4 "this repo has no main working folder." ;;
  esac
}

# Where practice worktrees go: next to the main folder, unless the repo's whetstone
# config has a practice= line (used only by eval fixtures, whose sandbox is the repo).
practice_parent() {
  _p=$(repo_setting practice)
  [ -n "$_p" ] || _p=$(dirname "$(main_folder)")
  printf '%s\n' "$_p"
}

# Is path $1 (whose parent exists) inside directory $2?
inside() {
  [ -d "$2" ] || return 1
  _d=$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1")
  _l=$(cd "$2" && pwd -P)
  case "$_d/" in "$_l"/*) return 0 ;; esac
  return 1
}

open() {
  branch=$(current_branch) || exit 1
  commits=$(sh "$here/delivery.sh" commits) || exit $?
  id=$(sh "$here/delivery.sh" id) || exit $?
  original=$(printf '%s\n' "$commits" | tail -n 1)
  state=$(state_dir "$branch")

  if [ -f "$state/delivery" ]; then
    say "Practice worktree: $(state_get "$state" worktree) (already open)"
    say "Delivery: $(state_get "$state" id)"
    return 0
  fi

  parent=$(practice_parent)
  mkdir -p "$parent" || stop 4 "could not create $parent."
  path="$parent/$(repo_name)-practice-$(branch_slug "$branch")"
  if inside "$path" "$(learning_dir)"; then
    stop 4 "the practice worktree would be inside the learning repo ($(learning_dir))," \
      "which syncs online; code never goes there. Nothing was changed."
  fi
  [ -e "$path" ] && stop 4 "$path already exists. Move it aside and try again. Nothing was changed."

  git worktree add -q --detach "$path" "$original" 2>/dev/null ||
    stop 4 "could not create the practice worktree at $path."
  worktree=$( (cd "$path" && git rev-parse --show-toplevel) )

  mkdir -p "$state"
  printf '%s\n' "$commits" > "$state/commits"
  {
    printf 'branch=%s\n' "$branch"
    printf 'id=%s\n' "$id"
    printf 'original=%s\n' "$original"
    printf 'worktree=%s\n' "$worktree"
    printf 'opened=%s\n' "$(today)"
  } > "$state/delivery"
  say "Practice worktree: $worktree"
  say "Delivery: $id (the original is $(git rev-parse --short "$original"))"
}

# --- The open delivery ---

# The state dir of the delivery this folder belongs to: the current branch's, or,
# from the practice worktree (a detached HEAD), the one whose worktree this is.
current_state() {
  if _b=$(git symbolic-ref -q --short HEAD); then
    _s=$(state_dir "$_b")
    [ -f "$_s/delivery" ] && { printf '%s\n' "$_s"; return 0; }
  else
    _top=$(git rev-parse --show-toplevel 2>/dev/null)
    for _s in "$common"/whetstone/deliveries/*; do
      [ -f "$_s/delivery" ] && [ "$(state_get "$_s" worktree)" = "$_top" ] &&
        { printf '%s\n' "$_s"; return 0; }
    done
  fi
  stop 3 "no practice is open for this delivery; run practice.sh open first."
}

load() {
  state=$(current_state) || exit $?
  branch=$(state_get "$state" branch)
  id=$(state_get "$state" id)
  original=$(state_get "$state" original)
  worktree=$(state_get "$state" worktree)
  blanks="$state/blanks"
  [ -f "$blanks" ] || : > "$blanks"
  marker=$(repo_setting marker)
  marker=${marker:-$DEFAULT_MARKER}
}

# Run git in the practice worktree.
in_worktree() { (cd "$worktree" && git "$@"); }

# The commits excluded as the developer's own work (delivery.sh exclude), and the
# delivery's other commits, as full shas.
excluded_shas() { [ -f "$state/excluded" ] && tr -d '\r' < "$state/excluded"; }
included_shas() {
  [ -f "$state/commits" ] || return 0
  _ex=$(excluded_shas)
  tr -d '\r' < "$state/commits" | while IFS= read -r _c; do
    printf '%s\n' "$_ex" | grep -qx "$_c" || printf '%s\n' "$_c"
  done
}

# Does the cut in file $1 remove at least one line an included commit wrote?
cuts_included_code() {
  _inc=$(included_shas)
  in_worktree diff -U0 "$original" -- "$1" | sed -n -E 's/^@@ -([0-9]+)(,([0-9]+))? .*/\1 \3/p' |
    while read -r _start _len; do
      [ "${_len:-1}" -gt 0 ] || continue
      in_worktree blame --porcelain -L "$_start,+${_len:-1}" "$original" -- "$1" |
        sed -n -E 's/^([0-9a-f]{40}) [0-9]+ [0-9]+.*/\1/p'
    done | while IFS= read -r _sha; do
      printf '%s\n' "$_inc" | grep -qx "$_sha" && { echo yes; break; }
    done | grep -q yes
}

# Blank lines are "<n><TAB><status><TAB><file><TAB><technique>"; status is open,
# solved, then mine or original once the developer has chosen at the reveal.
TAB=$(printf '\t')
blank_field() { awk -F "$TAB" -v n="$1" -v f="$2" '$1 == n { print $f }' "$blanks"; }
set_status() {
  _tmp="$blanks.tmp.$$"
  awk -F "$TAB" -v OFS="$TAB" -v n="$1" -v s="$2" '$1 == n { $2 = s } { print }' "$blanks" > "$_tmp"
  mv "$_tmp" "$blanks"
}
need_blank() {
  case "$1" in ''|*[!0-9]*) stop 2 "'$1' is not a blank number." ;; esac
  [ -n "$(blank_field "$1" 1)" ] || stop 2 "there is no blank $1 in this delivery."
}

# How many times blank $1's marker ("<WORD> <n>") occurs in file $2 of the worktree.
marker_count() {
  [ -f "$worktree/$2" ] || { echo 0; return; }
  tr -d '\r' < "$worktree/$2" | grep -cE "(^|[^A-Za-z0-9_])$marker $1([^0-9]|\$)"
}

blank() {
  [ $# -eq 2 ] || stop 2 'usage: practice.sh blank "<technique>" <file>   (the scene on stdin)'
  load
  technique=$(sh "$here/ledger.sh" match "$1") ||
    stop 2 "'$1' is not in the ledger; record it in the scan first."
  file=$2
  case "$file" in
    /*|*"$TAB"*|*..*) stop 2 "'$file': give the file's path relative to the repo root." ;;
  esac
  git cat-file -e "$original:$file" 2>/dev/null ||
    stop 2 "'$file' is not a file of the delivery's original."
  if [ -n "$(excluded_shas)" ] && ! included_shas | while IFS= read -r c; do
       git diff-tree --no-commit-id --name-only -r "$c"; done | grep -qxF -- "$file"; then
    stop 2 "'$file' was changed only by commits excluded as the developer's own work;" \
      "blanks come only from the AI's commits."
  fi
  scene=$(cat)
  [ -n "$(printf '%s' "$scene" | tr -d ' \t\r\n')" ] ||
    stop 2 "a blank needs a scene on stdin: what the delivery is for, where the blank fits," \
      "what depends on it and what it must achieve."
  # Numbers are never reused while the delivery is open.
  n=$(awk -F "$TAB" '$1 > m { m = $1 } END { print m + 1 }' "$blanks")
  printf '%s\t%s\t%s\t%s\n' "$n" open "$file" "$technique" >> "$blanks"
  printf '%s\n' "$scene" > "$state/scene-$n.md"
  say "Blank $n: $technique, in $file. Its marker is \"$marker $n\"."
}

scene() {
  [ $# -eq 1 ] || stop 2 "usage: practice.sh scene <n>"
  load
  need_blank "$1"
  cat "$state/scene-$1.md"
}

list() {
  load
  awk -F "$TAB" '{ print $1 " " $2 " " $4 " " $3 }' "$blanks"
}

# Where an interrupted session picks up: "Stage: <stage>", the practice worktree and
# delivery, then the blanks as list prints them. The stage is practice (blanks to cut
# or fill), reveal (all solved, some not chosen), finish (all chosen, nothing committed),
# conflict (a rebase onto new commits waits for the developer), or push (committed and
# approved; push and close are left).
status() {
  load
  if rebase_in_progress; then
    stage=conflict
  elif [ -n "$(state_get "$state" practiced)" ]; then
    stage=push
  elif [ ! -s "$blanks" ] || awk -F "$TAB" '$2 == "open" { o = 1 } END { exit !o }' "$blanks"; then
    stage=practice
  elif awk -F "$TAB" '$2 != "mine" && $2 != "original" { u = 1 } END { exit !u }' "$blanks"; then
    stage=reveal
  else
    stage=finish
  fi
  say "Stage: $stage"
  say "Practice worktree: $worktree"
  say "Delivery: $id (the original is $(git rev-parse --short "$original"))"
  [ "$stage" = conflict ] && say "Conflicts: $(conflicted | tr '\n' ' ')"
  # The blanks as list prints them, with the hint rung already given on each.
  while IFS="$TAB" read -r n st file technique; do
    r=$(rung_of "$n")
    printf '%s %s %s %s%s\n' "$n" "$st" "$technique" "$file" "$([ "$r" -gt 0 ] && printf ' (hint rung %s given)' "$r")"
  done < "$blanks"
}

# Tracked files that differ from the original but hold no blank, one per line.
# (Untracked files, such as build output, never count and are never committed.)
outside_blanks() {
  in_worktree diff --name-only "$original" | while IFS= read -r _f; do
    awk -F "$TAB" -v f="$_f" '$3 == f { found = 1 } END { exit !found }' "$blanks" || printf '%s\n' "$_f"
  done
}

# Checks the cut: the blanks are uncommitted changes on the original, each open
# blank's marker is in its file exactly once, and nothing outside the blanks' files changed.
verify() {
  load
  problems=
  add_problem() { problems="$problems
  - $1"; }
  [ "$(in_worktree rev-parse HEAD)" = "$original" ] ||
    add_problem "the practice worktree has commits of its own; the blanks must stay uncommitted changes on the original."
  [ -s "$blanks" ] || add_problem "the plan has no blanks yet."
  while IFS="$TAB" read -r n status file technique; do
    [ "$status" = open ] || continue
    c=$(marker_count "$n" "$file")
    [ "$c" = 1 ] || add_problem "$file must hold the marker \"$marker $n\" exactly once (found $c)."
  done < "$blanks"
  for f in $(outside_blanks); do
    add_problem "$f changed, but it holds no blank; restore it from the original."
  done
  if [ -n "$(excluded_shas)" ]; then
    for f in $(awk -F "$TAB" '$2 == "open" && !seen[$3]++ { print $3 }' "$blanks"); do
      cuts_included_code "$f" ||
        add_problem "the cut in $f removes only code from commits excluded as the developer's own work (or from before the delivery); cut code the AI wrote."
    done
  fi
  [ -z "$problems" ] || stop 1 "the cut is not ready:$problems"
  say "The cut is ready: $(wc -l < "$blanks" | tr -d ' ') blank(s) in $worktree."
}

# A blank passed its check: mark it solved and record the evidence in the ledger,
# freehand with no hints (rung 0), else aided. Solving it again records nothing.
solve() {
  [ $# -ge 1 ] && [ $# -le 2 ] || stop 2 "usage: practice.sh solve <n> [<rung>]"
  load
  need_blank "$1"
  rung=${2:-0}
  case "$rung" in ''|*[!0-9]*) stop 2 "the rung must be a number (0 for no hints)." ;; esac
  # The rungs given with practice.sh hint count, whatever the caller says.
  given=$(rung_of "$1")
  [ "$given" -gt "$rung" ] && rung=$given
  if [ "$(blank_field "$1" 2)" != open ]; then
    say "Blank $1 is already solved."
    return 0
  fi
  kind=freehand
  [ "$rung" -gt 0 ] && kind=aided
  sh "$here/ledger.sh" evidence "$(blank_field "$1" 4)" "$kind" "$rung" "$(repo_name)" "$id" >/dev/null ||
    stop 4 "could not record the evidence for blank $1 in the ledger."
  set_status "$1" solved
  say "Blank $1 solved: $kind evidence recorded for '$(blank_field "$1" 4)'."
}

# --- The hint ladder ---
# Each blank's highest rung given so far is in rung-<n> (absent: none). Rungs go up one
# at a time, only when the developer asks: 1 a problem-level nudge, 2 a structural
# nudge, 3 a worked example of a different instance. None ever reveals the original.

rung_of() { if [ -f "$state/rung-$1" ]; then tr -d '\r\n' < "$state/rung-$1"; else echo 0; fi; }

rung_name() {
  case "$1" in
    1) echo "a problem-level nudge" ;;
    2) echo "a structural nudge" ;;
    3) echo "a worked example of a different instance" ;;
  esac
}

hint() {
  [ $# -eq 1 ] || stop 2 "usage: practice.sh hint <n>"
  load
  need_blank "$1"
  [ "$(blank_field "$1" 2)" = open ] || stop 2 "blank $1 is already solved; hints are only for open blanks."
  next=$(( $(rung_of "$1") + 1 ))
  [ "$next" -le 3 ] || stop 2 "blank $1 has had all three rungs; there is no further hint." \
    "The developer can keep trying, or stop for now."
  printf '%s\n' "$next" > "$state/rung-$1"
  say "Blank $1: rung $next, $(rung_name "$next")."
}

# At the reveal: keep the developer's version of a solved blank, or take the original.
choose() {
  [ $# -eq 2 ] || stop 2 "usage: practice.sh choose <n> mine|original"
  load
  need_blank "$1"
  case "$2" in mine|original) ;; *) stop 2 "choose 'mine' or 'original' for blank $1." ;; esac
  [ "$(blank_field "$1" 2)" != open ] || stop 2 "blank $1 is not solved yet; it is revealed only once solved."
  set_status "$1" "$2"
  file=$(blank_field "$1" 3)
  if [ "$2" = original ] &&
     awk -F "$TAB" -v f="$file" '$3 == f && $2 != "original" { mixed = 1 } END { exit !mixed }' "$blanks"; then
    say "Blank $1: the original. $file holds other blanks the developer keeps, so put the original's code back into this blank's place by hand before committing."
  else
    say "Blank $1: $2."
  fi
}

# Delete blank markers from a file: a line that is only "// <WORD> <n>" (or "#"), or
# such a comment at the end of a line of code.
strip_markers() {
  _tmp="$1.tmp.$$"
  awk -v m="$marker" '
    { cr = sub(/\r$/, "")
      if ($0 ~ "^[ \t]*(//|#)[ \t]*" m " [0-9]+[ \t]*$") next
      sub("[ \t]*(//|#)[ \t]*" m " [0-9]+[ \t]*$", "")
      printf "%s%s\n", $0, (cr ? "\r" : "") }' "$1" > "$_tmp"
  mv "$_tmp" "$1"
}

# The worktree that has branch $1 checked out, if any.
checked_out_at() {
  git worktree list --porcelain | awk -v ref="refs/heads/$1" '
    /^worktree / { path = substr($0, 10) }
    $0 == "branch " ref { print path; exit }'
}

# Put the developer's commit ($practiced, on top of the original) onto the branch's
# new tip $1. Sets $practiced. A conflict stops with 7 and leaves the rebase in the
# practice worktree for the developer to resolve; commit continues it.
rebase_onto() {
  git merge-base --is-ancestor "$original" "$1" ||
    stop 6 "$branch was rewritten while you practised: it no longer contains the original $(git rev-parse --short "$original")." \
      "Your version is safe in $worktree; nothing on $branch was changed."
  new=$(git rev-list --count "$original..$1")
  if [ "$practiced" = "$original" ]; then
    practiced=$1
  else
    if ! in_worktree rebase -q --onto "$1" "$original" "$practiced" >/dev/null 2>&1; then
      state_set "$state" rebase_onto "$1"
      conflict_stop "$1"
    fi
    practiced=$(in_worktree rev-parse HEAD)
  fi
  state_set "$state" practiced "$practiced"
  say "$branch moved while you practised ($new new commit(s)); your version is now on top of them, at $(git rev-parse --short "$practiced")."
}

rebase_in_progress() {
  for _d in rebase-merge rebase-apply; do
    [ -d "$(in_worktree rev-parse --path-format=absolute --git-path "$_d")" ] && return 0
  done
  return 1
}

# The tracked files with a conflict in the practice worktree, one per line.
conflicted() { in_worktree diff --name-only --diff-filter=U; }

conflict_stop() {
  files=$(conflicted | while IFS= read -r f; do
    nums=$(awk -F "$TAB" -v f="$f" '$3 == f { printf "%s%s", (n++ ? ", " : ""), $1 }' "$blanks")
    printf '%s%s; ' "$f" "${nums:+ (blank $nums)}"
  done)
  stop 7 "$branch moved while you practised, and the new commits ($(git rev-parse --short "$original")..$(git rev-parse --short "$1")) change code your version changes too: ${files%; }." \
    "Resolve each conflict in $worktree: the new version is the original that counts, so keep" \
    "your version only where it still does what the new version does. Take out the conflict" \
    "markers, then run commit again. Nothing on $branch was changed."
}

# Continue a rebase whose conflicts the developer resolved. Sets $practiced.
continue_rebase() {
  left=$(conflicted | while IFS= read -r f; do
    [ -f "$worktree/$f" ] && grep -qE '^(<<<<<<< |=======$|>>>>>>> )' "$worktree/$f" && printf '%s ' "$f"
  done)
  [ -z "$left" ] || stop 7 "conflict markers are still in $left; resolve them in $worktree first."
  conflicted | while IFS= read -r f; do in_worktree add -- "$f"; done
  if in_worktree diff --cached --quiet HEAD; then
    # Their resolution is exactly the new version: nothing of theirs is left to commit.
    in_worktree rebase --skip >/dev/null 2>&1 || stop 4 "could not finish the rebase in $worktree."
  else
    (cd "$worktree" && GIT_EDITOR=true git rebase --continue) >/dev/null 2>&1 ||
      conflict_stop "$(state_get "$state" rebase_onto)"
  fi
  practiced=$(in_worktree rev-parse HEAD)
  state_set "$state" practiced "$practiced"
  say "Resolved: your version is on top of the new commits, at $(git rev-parse --short "$practiced")."
}

# Finish the delivery: commit the developer's version on top of the original in the
# practice worktree, move the branch to it, and approve the branch up to it.
commit() {
  [ $# -eq 1 ] || stop 2 'usage: practice.sh commit "<message>"'
  load
  message=$1
  [ -n "$(printf '%s' "$message" | tr -d ' \t\r\n')" ] || stop 2 "the commit message is empty."
  if printf '%s' "$message" | grep -qi -e whetstone -e "$marker"; then
    stop 2 "the commit message must not mention whetstone or its blank markers; keep it neutral."
  fi
  practiced=$(state_get "$state" practiced)
  rebase_in_progress && continue_rebase
  if [ -z "$practiced" ]; then
    unready=$(awk -F "$TAB" '$2 != "mine" && $2 != "original" { printf "%s ", $1 }' "$blanks")
    [ -z "$unready" ] || stop 2 "blank $unready: every blank must be solved and chosen (mine or original) first."
    stray=$(outside_blanks | tr '\n' ' ')
    [ -z "$stray" ] || stop 2 "$stray changed, but only the blanks' files go into the commit (the tests stay the original's)." \
      "Restore them from the original first."
    git merge-base --is-ancestor "$original" "refs/heads/$branch" ||
      stop 6 "$branch was rewritten while you practised: it no longer contains the original $(git rev-parse --short "$original")." \
        "Nothing was committed; your version stays in $worktree."
    # Files whose blanks all take the original go back to the original as a whole.
    awk -F "$TAB" '{ all[$3] = (all[$3] == "" || all[$3] == "yes") && $2 == "original" ? "yes" : "no" }
      END { for (f in all) if (all[f] == "yes") print f }' "$blanks" | while IFS= read -r f; do
      in_worktree checkout -q "$original" -- "$f"
    done
    in_worktree diff --name-only "$original" | while IFS= read -r f; do
      [ -f "$worktree/$f" ] && strip_markers "$worktree/$f"
    done
    left=$(in_worktree diff --name-only "$original" | while IFS= read -r f; do
      [ -f "$worktree/$f" ] && grep -lE "(^|[^A-Za-z0-9_])$marker [0-9]+" "$worktree/$f" >/dev/null && printf '%s ' "$f"
    done)
    [ -z "$left" ] || stop 2 "blank markers are still in $left; take them out first."
    # Only tracked files: build output and other untracked files never go in.
    if in_worktree diff --quiet "$original"; then
      practiced=$original
      say "Nothing differs from the original, so there is no new commit."
    else
      in_worktree commit -q -a -m "$message" || stop 4 "the commit failed in $worktree."
      practiced=$(in_worktree rev-parse HEAD)
      say "Committed $(git rev-parse --short "$practiced") on top of $(git rev-parse --short "$original"): $message"
    fi
    state_set "$state" practiced "$practiced"
  fi

  tip=$(git rev-parse "refs/heads/$branch")
  # The branch moved while they practised (say, a review fix): put their commit on
  # top of the new commits, which ship with it (ADR-0007).
  if ! git merge-base --is-ancestor "$tip" "$practiced"; then
    rebase_onto "$tip"
    tip=$(git rev-parse "refs/heads/$branch")
  fi
  if [ "$tip" != "$practiced" ]; then
    at=$(checked_out_at "$branch")
    if [ -n "$at" ]; then
      (cd "$at" && git merge -q --ff-only "$practiced") >/dev/null 2>&1 ||
        stop 4 "could not move $branch in $at: local changes there are in the way." \
          "Your commit $(git rev-parse --short "$practiced") is safe in $worktree; clear the way and run commit again."
    else
      git update-ref "refs/heads/$branch" "$practiced" "$original" || stop 4 "could not move $branch."
    fi
  fi
  record_approval "$branch" "$practiced"
  say "Approved $branch up to $(git rev-parse --short "$practiced")."
}

# Push the branch once it is committed and approved: to its upstream, else to origin
# (setting the upstream). Only after the developer has confirmed.
push() {
  load
  practiced=$(state_get "$state" practiced)
  [ -n "$practiced" ] || stop 2 "nothing is committed yet; run commit first."
  remote=$(git config --get "branch.$branch.remote") || remote=
  upstream=
  if [ -z "$remote" ]; then
    git remote | grep -qx origin || stop 4 "this repo has no origin remote to push to."
    remote=origin upstream=-u
  fi
  # shellcheck disable=SC2086 # $upstream is empty or one flag
  err=$(git push -q $upstream "$remote" "refs/heads/$branch:refs/heads/$branch" 2>&1) ||
    stop 5 "the push to '$remote' failed:" "$err"
  say "Pushed $branch to $remote."
}

# Remove the practice worktree and the delivery's state, once its version is committed.
close() {
  load
  [ -n "$(state_get "$state" practiced)" ] ||
    stop 2 "the developer's version isn't committed yet; the practice worktree stays."
  if [ -d "$worktree" ]; then
    in_worktree diff --quiet HEAD ||
      stop 4 "$worktree has changes that are not committed; nothing was removed."
    # Untracked files there are build output: --force removes them with the worktree.
    git worktree remove --force "$worktree" || stop 4 "could not remove $worktree."
  fi
  git worktree prune
  rm -rf "$state"
  say "Removed the practice worktree $worktree."
}

cmd=${1:-}
[ $# -gt 0 ] && shift
case "$cmd" in
  open) open ;;
  solve) solve "$@" ;;
  hint) hint "$@" ;;
  choose) choose "$@" ;;
  commit) commit "$@" ;;
  push) push ;;
  close) close ;;
  blank) blank "$@" ;;
  scene) scene "$@" ;;
  list) list ;;
  status) status ;;
  verify) verify ;;
  *) echo "usage: practice.sh open | blank \"<technique>\" <file> | scene <n> | list | status | verify | hint <n> | solve <n> [<rung>] | choose <n> mine|original | commit \"<message>\" | push | close" >&2; exit 2 ;;
esac

#!/bin/sh
# /whetstone init, scripted part. Run from inside the repo to enable.
#
#   init.sh [--marker WORD] [--without-lock]
#
# Checks everything first and changes nothing if any check fails. Then, each step
# only if it isn't already done (so running it twice changes nothing):
#   1. copies the pre-push hook verbatim from templates/ into the shared hooks dir
#      (skipped with --without-lock);
#   2. records the marker word in <git-common-dir>/whetstone/config;
#   3. creates the learning repo (~/learning, or $WHETSTONE_LEARNING_DIR) as a git
#      repo the first time, and records this repo as enabled there, committed.
#
# Exit status: 0 done, 2 bad usage, 3 core.hooksPath is set (re-run with
# --without-lock if the developer agrees), 4 something is in the way (see message).
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/config.sh"
template="$here/../templates/pre-push"

marker=$DEFAULT_MARKER
with_lock=yes
while [ $# -gt 0 ]; do
  case "$1" in
    --marker) [ $# -ge 2 ] || { echo "init.sh: --marker needs a word" >&2; exit 2; }; marker=$2; shift 2 ;;
    --without-lock) with_lock=no; shift ;;
    *) echo "usage: init.sh [--marker WORD] [--without-lock]" >&2; exit 2 ;;
  esac
done

say() { printf '%s\n' "$*"; }
stop() { code=$1; shift; printf 'whetstone: %s\n' "$@" >&2; exit "$code"; }

# --- Checks (no changes yet) ---

case "$marker" in
  ''|*[!A-Za-z0-9_]*) stop 2 "the marker word must be one word of letters, digits or underscores, e.g. WHETSTONE." ;;
esac

common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) ||
  stop 4 "this is not a git repository."
state="$common/whetstone"
hooks="$common/hooks"
hook="$hooks/pre-push"

if [ "$with_lock" = yes ]; then
  hooks_path=$(git config --get core.hooksPath)
  if [ -n "$hooks_path" ]; then
    origin=$(git config --show-origin --get core.hooksPath | cut -f1)
    stop 3 "core.hooksPath is set to '$hooks_path' ($origin)." \
      "This repo's git hooks are managed by another tool (such as Husky or Lefthook)," \
      "so git ignores .git/hooks and the push lock can't be installed without" \
      "changing files your team shares. Nothing was changed." \
      "Whetstone can still run here without the push lock: re-run with --without-lock."
  fi
  if [ -f "$hook" ] && ! grep -q '^# whetstone pre-push hook' "$hook"; then
    stop 4 "a pre-push hook that whetstone didn't install already exists at $hook." \
      "Nothing was changed. Move it aside (or merge it by hand) and run init again."
  fi
fi

learning=$WHETSTONE_LEARNING_DIR
if [ -e "$learning" ] && ! git -C "$learning" rev-parse --git-dir >/dev/null 2>&1; then
  stop 4 "$learning exists but is not a git repository. Nothing was changed."
fi

# The repo's name is its main folder's name, the same from every worktree.
case "$common" in
  */.git) name=$(basename "$(dirname "$common")") ;;
  *) name=$(basename "$common" .git) ;;
esac

# --- Changes ---

if [ "$with_lock" = yes ]; then
  if cmp -s "$template" "$hook"; then
    say "Push lock: already installed."
  else
    mkdir -p "$hooks"
    cp "$template" "$hook"
    chmod 755 "$hook"
    say "Push lock: installed $hook."
  fi
else
  say "Push lock: not installed (--without-lock)."
fi

config="$state/config"
wanted="marker=$marker"
if [ "$(cat "$config" 2>/dev/null)" = "$wanted" ]; then
  say "Marker word: $marker (unchanged)."
else
  mkdir -p "$state"
  printf '%s\n' "$wanted" > "$config"
  say "Marker word: $marker."
fi

if [ ! -e "$learning" ]; then
  mkdir -p "$learning"
  git -C "$learning" init -q -b main || stop 4 "could not create the git repo at $learning."
  say "Learning repo: created $learning (private; add your own remote to sync it)."
fi

entry="$learning/repos/$name.json"
if [ -f "$entry" ]; then
  say "Enabled repos: '$name' already recorded in $learning."
else
  mkdir -p "$learning/repos"
  json_name=$(printf '%s' "$name" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')
  printf '{\n  "name": "%s",\n  "enabled": "%s"\n}\n' "$json_name" "$(date -u +%Y-%m-%d)" > "$entry"
  git -C "$learning" add "repos/$name.json" &&
    git -C "$learning" commit -q -m "Enable $name" -- "repos/$name.json" ||
    stop 4 "recorded $entry but could not commit it in $learning."
  say "Enabled repos: recorded '$name' in $learning."
fi

#!/bin/sh
# /whetstone init, scripted part. Run from inside the repo to enable.
#
#   init.sh [--marker WORD] [--diff COMMAND] [--without-lock] [--without-claude-hook]
#
# Checks everything first and changes nothing if any check fails. Then, each step
# only if it isn't already done (so running it twice changes nothing):
#   1. creates the learning repo (~/learning, or $WHETSTONE_LEARNING_DIR) as a git
#      repo the first time, and records this repo as enabled there, committed;
#   2. copies the pre-push hook verbatim from templates/ into the shared hooks dir
#      (skipped with --without-lock);
#   3. installs the Claude Code hook (skipped with --without-claude-hook): copies it
#      verbatim from templates/ into <git-common-dir>/whetstone/, adds it to this
#      worktree's .claude/settings.local.json (never the committed settings.json),
#      and hides that file from git in <git-common-dir>/info/exclude;
#   4. records the marker word, and the diff command if --diff is given (`none` for
#      no editor), in <git-common-dir>/whetstone/config, keeping its other lines.
#
# Exit status: 0 done, 2 bad usage, 3 core.hooksPath is set (re-run with
# --without-lock if the developer agrees), 4 something is in the way (see message).
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/config.sh"
template="$here/../templates/pre-push"
claude_template="$here/../templates/claude-hook.sh"

marker=$DEFAULT_MARKER
diff_cmd=
with_lock=yes
with_claude_hook=yes
while [ $# -gt 0 ]; do
  case "$1" in
    --marker) [ $# -ge 2 ] || { echo "init.sh: --marker needs a word" >&2; exit 2; }; marker=$2; shift 2 ;;
    --diff) [ $# -ge 2 ] || { echo "init.sh: --diff needs a command" >&2; exit 2; }; diff_cmd=$2; shift 2 ;;
    --without-lock) with_lock=no; shift ;;
    --without-claude-hook) with_claude_hook=no; shift ;;
    *) echo "usage: init.sh [--marker WORD] [--diff COMMAND] [--without-lock] [--without-claude-hook]" >&2; exit 2 ;;
  esac
done

say() { printf '%s\n' "$*"; }
stop() { code=$1; shift; printf 'whetstone: %s\n' "$@" >&2; exit "$code"; }

# --- Checks (no changes yet) ---

case "$marker" in
  ''|*[!A-Za-z0-9_]*) stop 2 "the marker word must be one word of letters, digits or underscores, e.g. WHETSTONE." ;;
esac
case "$diff_cmd" in
  *'
'*) stop 2 "the diff command must be one line, e.g. code --diff." ;;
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

if [ "$with_claude_hook" = yes ]; then
  top=$(git rev-parse --show-toplevel 2>/dev/null) ||
    stop 4 "this repo has no working tree, so there is nowhere for the Claude Code hook."
  settings="$top/.claude/settings.local.json"
  command -v perl >/dev/null 2>&1 ||
    stop 4 "perl is needed to add the Claude Code hook to $settings. Nothing was changed."       "Install perl, or re-run with --without-claude-hook."
  check=$(perl "$here/claude-settings.pl" check "$settings" 2>&1) ||
    stop 4 "$check" "Fix it by hand, or re-run with --without-claude-hook. Nothing was changed."
fi

learning=$WHETSTONE_LEARNING_DIR
# Run git inside the learning repo via cd, not `git -C`: the path may be an
# MSYS-style /c/... path, which native git only understands when MSYS converts it.
in_learning() { (cd "$learning" && git "$@"); }

if [ -e "$learning" ] && ! in_learning rev-parse --git-dir >/dev/null 2>&1; then
  stop 4 "$learning exists but is not a git repository. Nothing was changed."
fi

# The repo's name is its main folder's name, the same from every worktree.
case "$common" in
  */.git) name=$(basename "$(dirname "$common")") ;;
  *) name=$(basename "$common" .git) ;;
esac

# --- Changes ---
# The learning repo goes first: it is the step most likely to fail, and a failure
# there must leave the repo itself untouched.

new_learning=
if [ ! -e "$learning" ]; then
  { mkdir -p "$learning" && in_learning init -q -b main; } ||
    stop 4 "could not create the git repo at $learning. Nothing in this repo was changed."
  # The ledger syncs between Windows and macOS: keep it LF on both.
  printf '* text=auto eol=lf\n' > "$learning/.gitattributes"
  new_learning=.gitattributes
  say "Learning repo: created $learning (private; add your own remote to sync it)."
fi

entry="$learning/repos/$name.json"
if [ -f "$entry" ]; then
  say "Enabled repos: '$name' already recorded in $learning."
else
  mkdir -p "$learning/repos"
  json_name=$(printf '%s' "$name" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')
  printf '{\n  "name": "%s",\n  "enabled": "%s"\n}\n' "$json_name" "$(date -u +%Y-%m-%d)" > "$entry"
  # Commit only whetstone's own files, never anything else the developer has staged.
  # shellcheck disable=SC2086 # $new_learning is empty or one path
  if ! { in_learning add -- "repos/$name.json" ${new_learning:-} &&
         in_learning commit -q -m "Enable $name" -- "repos/$name.json" ${new_learning:-}; }; then
    in_learning rm -q --cached "repos/$name.json" >/dev/null 2>&1
    rm -f "$entry"
    stop 4 "could not commit the enabled-repo record in $learning (is git user.name/user.email set?)." \
      "Nothing in this repo was changed."
  fi
  say "Enabled repos: recorded '$name' in $learning."
fi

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

if [ "$with_claude_hook" = yes ]; then
  claude_hook="$state/claude-hook.sh"
  mkdir -p "$state"
  cmp -s "$claude_template" "$claude_hook" || { cp "$claude_template" "$claude_hook" && chmod 755 "$claude_hook"; }
  # Hide the settings file before creating it, so it never shows in git status.
  exclude="$common/info/exclude"
  if ! tr -d '\r' < "$exclude" 2>/dev/null | grep -qxF "$CLAUDE_HOOK_EXCLUDE"; then
    mkdir -p "$common/info"
    printf '%s
' "$CLAUDE_HOOK_EXCLUDE" >> "$exclude"
  fi
  mkdir -p "$top/.claude"
  result=$(perl "$here/claude-settings.pl" install "$settings" "$CLAUDE_HOOK_MATCHER" "sh \"$claude_hook\"") ||
    stop 4 "could not add the Claude Code hook to $settings."
  if [ "$result" = unchanged ]; then
    say "Claude Code hook: already installed."
  else
    say "Claude Code hook: installed in $settings (local, not committed)."
  fi
else
  say "Claude Code hook: not installed (--without-claude-hook)."
fi

config="$state/config"
# Rewrite only the marker line, and the diff line when --diff is given; keep every other line.
old_config=$(tr -d '\r' < "$config" 2>/dev/null)
old_diff=$(printf '%s\n' "$old_config" | sed -n 's/^diff=//p')
[ -n "$diff_cmd" ] || diff_cmd=$old_diff
new_config=$(
  printf 'marker=%s\n' "$marker"
  [ -n "$diff_cmd" ] && printf 'diff=%s\n' "$diff_cmd"
  printf '%s\n' "$old_config" | grep -v -e '^marker=' -e '^diff=' -e '^$'
)
if [ "$old_config" = "$new_config" ]; then
  say "Marker word: $marker (unchanged)."
else
  mkdir -p "$state"
  printf '%s\n' "$new_config" > "$config"
  say "Marker word: $marker."
fi
if [ -n "$diff_cmd" ]; then
  say "Diff command: $diff_cmd."
else
  say "Diff command: none set (the reveal uses the practice notes)."
fi

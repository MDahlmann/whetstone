#!/bin/sh
# whetstone Claude Code hook. Installed verbatim by /whetstone init; do not edit.
#
# A PreToolUse hook, wired up in the repo's .claude/settings.local.json. It is a
# second layer behind the push lock: it stops the AI from getting around it.
# Claude Code sends the tool call as one line of JSON on stdin. Exit 2 with a
# message on stderr denies the call (the model sees the message); exit 0 says
# nothing and the normal permission flow continues. If this script fails in any
# other way, Claude Code lets the call through: the push lock still holds.

input=$(tr -d '\r\n')

# Prints the raw (still JSON-escaped) value of the string field $1. No jq needed:
# quotes inside JSON strings are escaped, so "key":" can't be faked from a value.
field() {
  printf '%s' "$input" |
    sed -E -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\".*/\\1/p" | head -n 1
}

# Lower case, with Windows backslashes (JSON-escaped as \\) turned into slashes:
# Windows paths and git config keys are case-insensitive.
normal() { sed 's#\\\\#/#g' | tr 'A-Z' 'a-z'; }

deny() {
  printf 'whetstone: blocked: %s. Commit your work and stop; the developer runs /whetstone.\n' "$1" >&2
  exit 2
}

tool=$(field tool_name)

case "$tool" in
  Bash|PowerShell)
    command=$(field command | normal)

    # Does the command name whetstone's hook files (the push lock, this hook) or
    # the whetstone folder itself? Then it may only read them: no redirection, and
    # only reading commands. Files inside .git/whetstone (approvals, delivery
    # state), .git/config and settings.local.json are ordinary working files.
    touches=no
    case "$command" in
      *.git/hooks*|*hooks/pre-push*|*claude-hook.sh*) touches=yes ;;
    esac
    if printf '%s\n' "$command" | grep -Eq '\.git/whetstone/?([[:space:]"'"'"']|$)'; then touches=yes; fi
    if [ "$touches" = yes ]; then
      case "$command" in *'>'*) deny "whetstone's hooks are not to be changed" ;; esac
    fi

    # One command per line: split at ; & | and escaped newlines.
    printf '%s\n' "$command" | awk '{ gsub(/\\n|[;&|]/, "\n"); print }' | {
      while IFS= read -r part; do
        # Reading core.hooksPath is fine; anything else that names it may change it
        # (git config, git -c, GIT_CONFIG_* variables, --config-env, a file write).
        case "$part" in
          *hookspath*)
            case "$part" in
              *=*) deny "changing core.hooksPath switches off the push lock" ;;
              *git*config*--get*) ;;
              *) deny "changing core.hooksPath switches off the push lock" ;;
            esac ;;
        esac

        # git [global options] push ... --no-verify
        if printf '%s\n' "$part" |
          grep -Eq '(^|[[:space:]])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+push([[:space:]]|$)'; then
          case "$part" in *--no-verify*) deny "git push --no-verify skips the push lock" ;; esac
        fi

        if [ "$touches" = yes ]; then
          first=$(printf '%s\n' "$part" | awk '{ print $1 }')
          case "$first" in
            ''|cat|head|tail|less|more|ls|dir|grep|egrep|rg|wc|file|stat|cmp|diff|cd|pwd|test|'['|echo|printf) ;;
            get-content|gc|type|test-path|get-item|get-childitem|gci|select-string|resolve-path) ;;
            *) deny "whetstone's hooks are not to be changed or deleted" ;;
          esac
        fi
      done
    } || exit "$?"
    ;;

  Edit|Write|MultiEdit|NotebookEdit)
    path=$(field file_path)
    [ -n "$path" ] || path=$(field notebook_path)
    path=/$(printf '%s' "$path" | normal)
    case "$path" in
      */hooks/pre-push|*/.git/whetstone/claude-hook.sh)
        deny "whetstone's hooks are not to be changed or deleted" ;;
      */.git/config)
        # Editing the git config is fine, unless the edit sets core.hooksPath.
        if printf '%s' "$input" | normal | grep -q hookspath; then
          deny "changing core.hooksPath switches off the push lock"
        fi ;;
    esac
    ;;
esac
exit 0

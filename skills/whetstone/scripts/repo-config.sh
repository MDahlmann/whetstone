#!/bin/sh
# Reads this repo's whetstone settings, kept in <git-common-dir>/whetstone/config.
#
#   repo-config.sh marker   prints the blank marker word chosen at init
#
# Exits 1 if the repo has not been set up with /whetstone init.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/config.sh"

common=$(git rev-parse --path-format=absolute --git-common-dir) || exit 1
config="$common/whetstone/config"
[ -f "$config" ] || { echo "whetstone: this repo is not enabled; run /whetstone init." >&2; exit 1; }

key=${1:-}
case "$key" in
  marker) ;;
  *) echo "usage: repo-config.sh marker" >&2; exit 2 ;;
esac
tr -d '\r' < "$config" | sed -n "s/^$key=//p" | head -n 1

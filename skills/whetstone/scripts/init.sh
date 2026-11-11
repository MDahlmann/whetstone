#!/bin/sh
# /whetstone init, scripted part. Run from inside the repo to enable.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/config.sh"
templates="$here/../templates"

hooks=$(git rev-parse --path-format=absolute --git-path hooks) || exit 1
mkdir -p "$hooks"
cp "$templates/pre-push" "$hooks/pre-push"
chmod 755 "$hooks/pre-push"

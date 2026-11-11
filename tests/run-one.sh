#!/bin/sh
# Runs one seam-2 test in its own sandbox. Called by run.sh: run-one.sh <file> <test>.
# Writes the test's output to $RESULTS/<file>.<test>.out and its status to .status,
# and prints one ok/FAIL line.

tests_dir=$(cd "$(dirname "$0")" && pwd)
name=$1
t=$2

(
  . "$tests_dir/lib.sh"
  FAILED=0
  . "$tests_dir/$name.test.sh"
  new_sandbox
  "$t"
  cd / && rm -rf "$SANDBOX"
  exit "$FAILED"
) > "$RESULTS/$name.$t.out" 2>&1
status=$?
printf '%s\n' "$status" > "$RESULTS/$name.$t.status"

if [ "$status" -eq 0 ]; then
  printf 'ok   %s\n' "$t"
else
  printf 'FAIL %s\n' "$t"
fi
exit 0

#!/bin/sh
# Seam-2 test runner: runs every test_* function in tests/*.test.sh, each in its own
# sandbox (temp HOME, temp ~/learning, scratch repos). Usage: sh tests/run.sh [filter]
#
# Never touches the real ~/learning: WHETSTONE_LEARNING_DIR and HOME point into a temp dir.

. "$(dirname "$0")/lib.sh"

filter=${1:-}
total=0
failures=0

for file in "$(dirname "$0")"/*.test.sh; do
  tests=$(sed -n -E 's/^(test_[A-Za-z0-9_]+)\(\).*/\1/p' "$file")
  for t in $tests; do
    case "$(basename "$file" .test.sh):$t" in *"$filter"*) ;; *) continue ;; esac
    total=$((total + 1))
    # Each test runs in a subshell so cd, env and sandbox state never leak.
    (
      FAILED=0
      . "$file"
      new_sandbox
      "$t"
      cd / && rm -rf "$SANDBOX"
      exit "$FAILED"
    )
    if [ $? -eq 0 ]; then
      printf 'ok   %s\n' "$t"
    else
      printf 'FAIL %s\n' "$t"
      failures=$((failures + 1))
    fi
  done
done

printf '\n%d tests, %d failed\n' "$total" "$failures"
[ "$failures" -eq 0 ]

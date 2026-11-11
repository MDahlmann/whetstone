#!/bin/sh
# Seam-2 test runner: runs every test_* function in tests/*.test.sh, each in its own
# sandbox (temp HOME, temp ~/learning, scratch repos), several at a time.
#
#   sh tests/run.sh [filter]
#
# filter matches "<file>:<test>", e.g. "push" or "practice:test_list".
# WHETSTONE_TEST_JOBS   tests run at once (default: the number of CPU cores, at most 8)
# WHETSTONE_TEST_TMPDIR where sandboxes are made (default: $TMPDIR, else /tmp); point it
#                       at a folder excluded from antivirus scanning to speed tests up
#
# Never touches the real ~/learning: WHETSTONE_LEARNING_DIR and HOME point into a temp dir.

tests_dir=$(cd "$(dirname "$0")" && pwd)
. "$tests_dir/lib.sh"

filter=${1:-}

TMPDIR=${WHETSTONE_TEST_TMPDIR:-${TMPDIR:-/tmp}}
export TMPDIR
mkdir -p "$TMPDIR"

jobs=${WHETSTONE_TEST_JOBS:-$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)}
[ "$jobs" -gt 8 ] && jobs=8
# The dotnet checks share build servers and caches, so they run one at a time.
[ "${WHETSTONE_DOTNET_TESTS:-}" = 1 ] && jobs=1

# Starting a program is slow on Windows, so the sandbox's starting state is built once
# here and copied per test, and the listing below uses only shell builtins per test.
RUN_DIR=$(mktemp -d "$TMPDIR/whetstone-run.XXXXXX")
SANDBOX_TEMPLATE="$RUN_DIR/template"
RESULTS="$RUN_DIR/results"
export SANDBOX_TEMPLATE RESULTS
trap 'rm -rf "$RUN_DIR"' EXIT
mkdir -p "$RESULTS"
build_sandbox_template "$SANDBOX_TEMPLATE"

# One "<file> <test>" line per selected test, in file order.
for file in "$tests_dir"/*.test.sh; do
  name=${file##*/}
  name=${name%.test.sh}
  for t in $(sed -n -E 's/^(test_[A-Za-z0-9_]+)\(\).*/\1/p' "$file"); do
    case "$name:$t" in *"$filter"*) printf '%s %s\n' "$name" "$t" ;; esac
  done
done > "$RUN_DIR/selected"

# Each test runs as its own process; run-one.sh prints its ok/FAIL line as it finishes.
xargs -n 2 -P "$jobs" sh "$tests_dir/run-one.sh" < "$RUN_DIR/selected"

# Summary, with each failure's details, in file order.
total=0
failures=0
while read -r name t; do
  total=$((total + 1))
  [ "$(cat "$RESULTS/$name.$t.status" 2>/dev/null)" = 0 ] && continue
  failures=$((failures + 1))
  printf '\nFAIL %s:%s\n' "$name" "$t"
  cat "$RESULTS/$name.$t.out" 2>/dev/null
done < "$RUN_DIR/selected"

printf '\n%d tests, %d failed (%d at a time)\n' "$total" "$failures" "$jobs"
[ "$failures" -eq 0 ]

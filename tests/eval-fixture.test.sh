# Seam 2 replay of the seam-1 eval fixture: builds evals/fixtures/csharp-delivery.sh
# and drives the scripts the way the scan-and-waive eval case expects the session to,
# so the fixture and the graders' expectations are checked on any machine, including
# ones where `claude plugin eval` can't run shell cases.

EVALS="$PLUGIN_ROOT/evals"

build_fixture() {
  # The fixture's whetstone config points at its own learning repo; don't override it.
  unset WHETSTONE_LEARNING_DIR
  FX="$SANDBOX/fixture"
  sh "$EVALS/fixtures/csharp-delivery.sh" "$FX" "$1" >/dev/null 2>&1 || fail "the fixture did not build"
  cd "$FX" || exit 1
}
FL() { (cd "$FX/learning" && git "$@"); }

# The delivery tip the graders expect to be approved.
expected_tip() { grep -o '[0-9a-f]\{40\}' "$EVALS/scan-and-waive/graders/approval.md" | head -n 1; }

test_fixture_delivery_on_main_is_the_two_ai_commits() {
  build_fixture main
  out=$(run_delivery show)
  assert_contains "$out" "Delivery: main@"
  assert_contains "$out" "2 commit(s)"
  assert_contains "$out" "Add the book catalogue endpoints"
  assert_contains "$out" "Add integration tests for the book endpoints"
  assert_not_contains "$out" "Scaffold"
  assert_eq "$(git rev-parse HEAD)" "$(expected_tip)"
}

test_fixture_delivery_on_the_feature_branch_is_the_two_ai_commits() {
  build_fixture feature
  out=$(run_delivery show)
  assert_contains "$out" "Branch: feature/book-catalogue (default branch: main)"
  assert_contains "$out" "2 commit(s)"
  assert_not_contains "$out" "Scaffold"
}

test_fixture_ledger_matches_by_name_and_alias() {
  build_fixture main
  assert_eq "$(run_ledger match "Minimal API endpoints")" "ASP.NET Core minimal APIs"
  assert_eq "$(run_ledger match "di")" "Dependency injection in ASP.NET Core"
  assert_eq "$(run_ledger match "C# Records")" "C# records"
  for t in "ASP.NET Core minimal APIs" "DI" "C# records" "Integration testing with WebApplicationFactory"; do
    assert_contains "$(run_ledger show "$t" 2>&1)" '"tier": "T'
  done
}

test_fixture_replay_of_scan_and_waive_leaves_what_the_graders_expect() {
  build_fixture main
  run_ledger alias "Integration testing with WebApplicationFactory" "ASP.NET Core integration testing" >/dev/null || fail "alias failed"
  run_ledger add "Repository pattern" T1 "DI" >/dev/null || fail "add failed"
  run_ledger add "Request validation in minimal APIs" T1 "Minimal API endpoints" >/dev/null || fail "add failed"
  run_waive "Hotfix for the outage, no time to practise today" >/dev/null || fail "waive failed"
  out=$(run_sync "Whetstone session: Bookshelf main@$(git rev-parse --short HEAD)")
  STATUS=$?
  assert_ok

  assert_eq "$(tr -d '\r' < .git/whetstone/approvals)" "main $(expected_tip)"
  assert_contains "$(cat learning/ledger/index.json)" '{"name": "Integration testing with WebApplicationFactory", "aliases": ["ASP.NET Core integration testing"], "parent": null}'
  assert_contains "$(cat learning/ledger/techniques/repository-pattern.json)" '"prerequisites": ["Dependency injection in ASP.NET Core"]'
  assert_contains "$(cat learning/waivers-and-bypasses.jsonl)" "\"delivery\": \"main@$(git rev-parse --short HEAD)\""
  assert_contains "$out" "pushed to origin"
  assert_eq "$(FL status --porcelain)" ""
  assert_eq "$(git --git-dir="$FX/learning-remote.git" rev-parse refs/heads/main)" "$(FL rev-parse HEAD)"
  assert_eq "$(git status --porcelain --untracked-files=all)" ""
}

# ADR-0004: nothing code-related ever enters the learning repo. Every substantial line
# the delivery added must be absent from every file the learning repo tracks.
test_fixture_replay_puts_no_source_code_in_learning() {
  build_fixture main
  run_ledger add "Repository pattern" T1 >/dev/null
  run_waive "Hotfix" >/dev/null
  run_sync "Whetstone session" >/dev/null
  added=$(git log -p --format= HEAD~2..HEAD | sed -n 's/^+\([^+].*\)$/\1/p' |
    sed -e 's/^ *//' -e 's/ *$//' | awk 'length($0) >= 12')
  [ -n "$added" ] || fail "the fixture delivery added no code to check against"
  learned=$(FL ls-files | while IFS= read -r f; do cat "$FX/learning/$f"; done)
  printf '%s\n' "$added" | while IFS= read -r line; do
    case "$learned" in *"$line"*) printf 'code in learning: %s\n' "$line" ;; esac
  done > "$SANDBOX/leaks"
  [ -s "$SANDBOX/leaks" ] && fail "$(cat "$SANDBOX/leaks")"
  return 0
}

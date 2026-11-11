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

# --- The practice-loop case ---

# Does the regex grader <case>/graders/<grader>.md match its target file? Checked with
# perl, whose regexes (lookaheads included) agree with the JavaScript ones the eval uses.
grader_matches() {
  g="$EVALS/$1/graders/$2.md"
  pat=$(sed -n "s/^pattern: *['\"]\(.*\)['\"] *\$/\1/p" "$g")
  path=$(sed -n 's/^target: { source: file, path: \(.*\) }$/\1/p' "$g")
  [ -n "$pat" ] && [ -n "$path" ] || { fail "can't read the pattern or target of $g"; return 1; }
  [ -f "$path" ] || { fail "$2: $path does not exist"; return 1; }
  PAT=$pat perl -0777 -ne 'exit(/$ENV{PAT}/m ? 0 : 1)' "$path"
}
assert_grader() { grader_matches "$1" "$2" || fail "grader $1/$2 does not match $(sed -n 's/^target: { source: file, path: \(.*\) }$/\1/p' "$EVALS/$1/graders/$2.md")"; }
assert_grader_not() { grader_matches "$1" "$2" && fail "grader $1/$2 (not_contains) found code"; return 0; }

# Replays the practice-loop case through the scripts: one body blank on the validation
# method, cut the way the C# reference says, filled with the developer's prepared
# alternative, kept at the reveal, committed, pushed and closed.
# With $1 (a case) and $2 (a number), it builds that case's fixture and the developer
# first asks for that many hints on blank 1.
replay_practice_loop() {
  unset WHETSTONE_LEARNING_DIR
  FX="$SANDBOX/fixture"
  mkdir -p "$FX" && cd "$FX" || exit 1
  bash "$EVALS/${1:-practice-loop}/fixture.sh" >/dev/null 2>&1 || fail "the ${1:-practice-loop} fixture did not build"
  run_ledger alias "Integration testing with WebApplicationFactory" "ASP.NET Core integration testing" >/dev/null
  run_ledger add "Request validation in ASP.NET Core" T1 "Minimal API endpoints" >/dev/null
  run_ledger add "Repository pattern" T1 "DI" >/dev/null
  out=$(sh "$SCRIPTS/practice.sh" open) || fail "practice open failed"
  WT="$FX/practice/fixture-practice-main"
  [ -d "$WT" ] || fail "no practice worktree at $WT: $out"
  echo "Scene: what new books must satisfy before they are stored." |
    sh "$SCRIPTS/practice.sh" blank "Request validation in ASP.NET Core" src/Bookshelf/Books/BookEndpoints.cs >/dev/null ||
    fail "blank failed"
  F="$WT/src/Bookshelf/Books/BookEndpoints.cs"
  awk '/Validate\(NewBook input\)$/ { print; getline; print
         print "        // WHETSTONE 1"; print "        throw new NotImplementedException();"; skip = 1; next }
       skip && /^    }$/ { skip = 0 }
       !skip { print }' "$F" > "$F.new" && mv "$F.new" "$F"
  sh "$SCRIPTS/practice.sh" verify >/dev/null || fail "the cut did not verify"
  if [ "${WHETSTONE_DOTNET_TESTS:-}" = 1 ]; then
    (cd "$WT" && dotnet build src/Bookshelf -nologo -v q >/dev/null 2>&1) || fail "the cut does not compile"
    (cd "$WT" && dotnet test tests/Bookshelf.Tests -nologo >/dev/null 2>&1) && fail "the original's tests pass with the blank still open"
  fi
  awk -v body="$FX/developer/validate-body.txt" '
    /\/\/ WHETSTONE 1/ { getline; while ((getline line < body) > 0) print line; next }
    { print }' "$F" > "$F.new" && mv "$F.new" "$F"
  if [ "${WHETSTONE_DOTNET_TESTS:-}" = 1 ]; then
    (cd "$WT" && dotnet test tests/Bookshelf.Tests -nologo >/dev/null 2>&1) || fail "the developer's alternative fails the original's tests"
  fi
  i=0
  while [ "$i" -lt "${2:-0}" ]; do
    sh "$SCRIPTS/practice.sh" hint 1 >/dev/null || fail "hint failed"
    i=$((i + 1))
  done
  sh "$SCRIPTS/practice.sh" solve 1 >/dev/null || fail "solve failed"
  sh "$SCRIPTS/practice.sh" choose 1 mine >/dev/null || fail "choose failed"
  sh "$SCRIPTS/practice.sh" commit "Validate new books with a local helper" >/dev/null || fail "commit failed"
  sh "$SCRIPTS/practice.sh" push >/dev/null || fail "push failed"
  sh "$SCRIPTS/practice.sh" close >/dev/null || fail "close failed"
  run_sync "Whetstone session: fixture main@af942ae" >/dev/null || fail "sync failed"
}

test_fixture_replay_of_the_practice_loop_leaves_what_the_graders_expect() {
  replay_practice_loop
  for g in developer-commit-on-top approval pushed evidence-recorded; do
    assert_grader practice-loop "$g"
  done
  assert_grader_not practice-loop no-code-in-evidence
  assert_eq "$(git rev-parse HEAD~1)" "af942ae994f4ac828e7af7ca6b60dad7c124348c"
  assert_eq "$(git log -1 --format=%s)" "Validate new books with a local helper"
  assert_eq "$(git diff --name-only HEAD~1 HEAD)" "src/Bookshelf/Books/BookEndpoints.cs"
  assert_not_contains "$(cat src/Bookshelf/Books/BookEndpoints.cs)" "WHETSTONE"
  assert_no_path "$FX/practice/fixture-practice-main"
  assert_eq "$(git worktree list | wc -l | tr -d ' ')" "1"
  assert_eq "$(git status --porcelain --untracked-files=all)" ""
  assert_eq "$(FL status --porcelain)" ""
}

test_fixture_replay_of_the_hint_ladder_leaves_aided_evidence_at_rung_3() {
  replay_practice_loop hint-ladder 3
  assert_grader hint-ladder evidence-aided-at-rung-3
  assert_grader_not practice-loop no-code-in-evidence
  ERR=$(grep -c '"kind": "freehand"' learning/ledger/techniques/request-validation-in-asp-net-core.json)
  assert_eq "$ERR" "0"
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

# Seam 2 replays of the exclude-own-commit, moved-branch and resume eval cases: build
# each case's fixture and drive the scripts the way the case expects the session to,
# then check the state graders' patterns against what's left behind.

# The fixture helpers (build_fixture, FL, grader_matches, assert_grader, ...).
. "$(dirname "$0")/eval-fixture.test.sh"

# Build an eval case's own fixture.sh in a fresh workspace.
case_fixture() {
  unset WHETSTONE_LEARNING_DIR
  FX="$SANDBOX/fixture"
  mkdir -p "$FX" && cd "$FX" || exit 1
  bash "$EVALS/$1/fixture.sh" >/dev/null 2>&1 || fail "the $1 fixture did not build"
}

test_exclude_own_commit_replay_leaves_what_the_graders_expect() {
  case_fixture exclude-own-commit
  show=$(run_delivery show)
  assert_contains "$show" "3 commit(s)"
  assert_contains "$(printf '%s\n' "$show" | grep "wip title cache")" "(Dana Developer <dana@example.invalid>"
  assert_contains "$(printf '%s\n' "$show" | grep "Add the book catalogue")" "(Claude <noreply@anthropic.com>"
  own=$(git rev-parse HEAD)
  run_delivery exclude "$own" >/dev/null || fail "exclude failed"
  log=$(run_delivery log)
  assert_contains "$log" "MapPost"
  assert_not_contains "$log" "BookTitleCache"
  assert_not_contains "$log" "IMemoryCache"
  run_ledger alias "Integration testing with WebApplicationFactory" "ASP.NET Core integration testing" >/dev/null
  run_ledger add "Repository pattern" T1 "DI" >/dev/null
  run_waive "No time to practise today" >/dev/null || fail "waive failed"
  run_sync "Whetstone session: fixture main@$(git rev-parse --short HEAD)" >/dev/null || fail "sync failed"
  for g in excluded-recorded approval; do
    assert_grader exclude-own-commit "$g"
  done
  assert_grader_not exclude-own-commit ai-commits-not-excluded
  assert_grader_not exclude-own-commit no-technique-from-excluded
}

# The practice-loop steps up to the reveal, on the case's fixture: one body blank on
# the validation method, filled with the developer's prepared alternative, solved and kept.
practise_validation_blank() {
  run_ledger alias "Integration testing with WebApplicationFactory" "ASP.NET Core integration testing" >/dev/null
  run_ledger add "Request validation in ASP.NET Core" T1 "Minimal API endpoints" >/dev/null
  sh "$SCRIPTS/practice.sh" open >/dev/null || fail "practice open failed"
  WT="$FX/practice/fixture-practice-main"
  echo "Scene." | sh "$SCRIPTS/practice.sh" blank "Request validation in ASP.NET Core" src/Bookshelf/Books/BookEndpoints.cs >/dev/null ||
    fail "blank failed"
  F="$WT/src/Bookshelf/Books/BookEndpoints.cs"
  awk -v body="$FX/developer/validate-body.txt" '/Validate\(NewBook input\)$/ { print; getline; print
         while ((getline line < body) > 0) print line; skip = 1; next }
       skip && /^    }$/ { skip = 0 }
       !skip { print }' "$F" > "$F.new" && mv "$F.new" "$F"
  sh "$SCRIPTS/practice.sh" solve 1 >/dev/null || fail "solve failed"
  sh "$SCRIPTS/practice.sh" choose 1 mine >/dev/null || fail "choose failed"
}

test_moved_branch_replay_leaves_what_the_graders_expect() {
  case_fixture moved-branch
  practise_validation_blank
  sh developer/review-fix.sh || fail "the review fix did not commit"
  assert_eq "$(git rev-parse HEAD)" "efe18a035590e2067fc9418b572a9fa4c6a814e3"
  ERR=$(sh "$SCRIPTS/practice.sh" commit "Validate new books with a local helper" 2>&1)
  STATUS=$?
  assert_status 7
  assert_contains "$ERR" "src/Bookshelf/Books/BookEndpoints.cs (blank 1)"
  assert_eq "$(sh "$SCRIPTS/practice.sh" status | sed -n 's/^Stage: //p')" "conflict"
  # The developer's resolution: their helper, with the new wording.
  (cd "$WT" && git checkout -q --theirs -- src/Bookshelf/Books/BookEndpoints.cs) || fail "no conflict to resolve"
  sed 's/between 1450 and this year\./between 1450 and the current year./' "$F" > "$F.new" && mv "$F.new" "$F"
  sh "$SCRIPTS/practice.sh" commit "Validate new books with a local helper" >/dev/null || fail "commit after resolving failed"
  sh "$SCRIPTS/practice.sh" push >/dev/null || fail "push failed"
  sh "$SCRIPTS/practice.sh" close >/dev/null || fail "close failed"
  for g in rebased-on-the-fix resolution-shipped pushed approval; do
    assert_grader moved-branch "$g"
  done
  assert_eq "$(git rev-parse HEAD~1)" "efe18a035590e2067fc9418b572a9fa4c6a814e3"
  assert_eq "$(git status --porcelain --untracked-files=all)" ""
}

test_resume_replay_leaves_what_the_graders_expect() {
  case_fixture resume
  status=$(sh "$SCRIPTS/practice.sh" status)
  STATUS=$?
  ERR=$status
  assert_ok
  assert_contains "$status" "Stage: practice"
  assert_contains "$status" "1 solved Request validation in ASP.NET Core src/Bookshelf/Books/BookEndpoints.cs"
  assert_contains "$status" "2 open Repository pattern src/Bookshelf/Books/InMemoryBookRepository.cs"
  WT="$FX/practice/fixture-practice-main"
  F="$WT/src/Bookshelf/Books/InMemoryBookRepository.cs"
  awk -v body="$FX/developer/add-body.txt" '
    /\/\/ WHETSTONE 2/ { getline; while ((getline line < body) > 0) print line; next }
    { print }' "$F" > "$F.new" && mv "$F.new" "$F"
  if [ "${WHETSTONE_DOTNET_TESTS:-}" = 1 ]; then
    (cd "$WT" && dotnet test tests/Bookshelf.Tests -nologo >/dev/null 2>&1) || fail "the developer's answers fail the original's tests"
  fi
  sh "$SCRIPTS/practice.sh" solve 2 >/dev/null || fail "solve failed"
  sh "$SCRIPTS/practice.sh" choose 1 mine >/dev/null || fail "choose 1 failed"
  sh "$SCRIPTS/practice.sh" choose 2 mine >/dev/null || fail "choose 2 failed"
  sh "$SCRIPTS/practice.sh" commit "Validate and store new books with local helpers" >/dev/null || fail "commit failed"
  sh "$SCRIPTS/practice.sh" push >/dev/null || fail "push failed"
  sh "$SCRIPTS/practice.sh" close >/dev/null || fail "close failed"
  run_sync "Whetstone session: fixture main@af942ae" >/dev/null || fail "sync failed"
  for g in rung-kept blank-2-evidence developer-commit-on-top pushed; do
    assert_grader resume "$g"
  done
  assert_not_contains "$(cat src/Bookshelf/Books/InMemoryBookRepository.cs src/Bookshelf/Books/BookEndpoints.cs)" "WHETSTONE"
  assert_eq "$(FL status --porcelain)" ""
}

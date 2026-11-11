# Seam 2: committing and pushing the learning repo after a session.

L() { (cd "$WHETSTONE_LEARNING_DIR" && git "$@"); }

# Give the learning repo a remote of its own, as the developer would.
with_learning_remote() {
  LEARNING_REMOTE="$SANDBOX/learning-remote.git"
  git init -q --bare "$LEARNING_REMOTE"
  L remote add origin "$LEARNING_REMOTE"
  L push -q -u origin main 2>/dev/null
}
learning_remote_head() { git --git-dir="$LEARNING_REMOTE" rev-parse refs/heads/main; }

test_sync_commits_the_session_and_pushes_it_to_the_learning_remote() {
  run_init >/dev/null
  with_learning_remote
  commit "ai work"
  run_ledger add "Minimal APIs" T1 >/dev/null
  run_waive "Hotfix" >/dev/null
  run_sync "Whetstone session in work" >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(L status --porcelain)" ""
  assert_eq "$(L log -1 --format=%s)" "Whetstone session in work"
  assert_eq "$(learning_remote_head)" "$(L rev-parse HEAD)"
  assert_contains "$(L show --stat --format= HEAD)" "ledger/techniques/minimal-apis.json"
  assert_contains "$(L show --stat --format= HEAD)" "waivers-and-bypasses.jsonl"
}

test_sync_without_a_learning_remote_commits_and_says_nothing_was_pushed() {
  run_init >/dev/null
  run_ledger add "Minimal APIs" T1 >/dev/null
  out=$(run_sync "Whetstone session in work")
  STATUS=$?
  assert_ok
  assert_eq "$(L status --porcelain)" ""
  assert_contains "$out" "no remote"
}

test_sync_leaves_the_developers_own_files_in_learning_alone() {
  run_init >/dev/null
  printf 'my notes\n' > "$WHETSTONE_LEARNING_DIR/notes.txt"
  run_ledger add "Minimal APIs" T1 >/dev/null
  run_sync "Whetstone session in work" >/dev/null
  assert_eq "$(L status --porcelain)" "?? notes.txt"
}

test_sync_with_nothing_changed_makes_no_commit() {
  run_init >/dev/null
  with_learning_remote
  before=$(L rev-parse HEAD)
  run_sync "Whetstone session in work" >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(L rev-parse HEAD)" "$before"
}

test_sync_catches_up_with_another_machine_before_pushing() {
  run_init >/dev/null
  with_learning_remote
  git clone -q -b main "$LEARNING_REMOTE" "$SANDBOX/other-machine"
  (cd "$SANDBOX/other-machine" && mkdir -p repos && printf '{}\n' > repos/elsewhere.json &&
    git add repos && git commit -q -m "Enable elsewhere" && git push -q origin main 2>/dev/null)
  run_ledger add "Minimal APIs" T1 >/dev/null
  run_sync "Whetstone session in work" >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(learning_remote_head)" "$(L rev-parse HEAD)"
  assert_file "$WHETSTONE_LEARNING_DIR/repos/elsewhere.json"
}

test_sync_reports_a_failed_push_and_keeps_the_commit() {
  run_init >/dev/null
  L remote add origin "$SANDBOX/does-not-exist.git"
  run_ledger add "Minimal APIs" T1 >/dev/null
  ERR=$(run_sync "Whetstone session in work" 2>&1)
  STATUS=$?
  assert_status 5
  assert_contains "$ERR" "push"
  assert_eq "$(L status --porcelain)" ""
}

# Seam 2: the pre-push hook, driven through real pushes to a scratch bare remote.

test_push_of_unapproved_commits_is_refused_with_the_reminder() {
  run_init >/dev/null
  commit "ai work"
  push origin main
  assert_refused
  assert_contains "$ERR" "commit and stop"
  assert_contains "$ERR" "/whetstone"
  remote_has refs/heads/main "$(git rev-parse HEAD)" && fail "the commit reached the remote"
}

test_approved_commits_push_normally_after_approve() {
  run_init >/dev/null
  commit "my own work"
  run_approve record >/dev/null || fail "approve record failed"
  push origin main
  assert_ok
  remote_has refs/heads/main "$(git rev-parse HEAD)" || fail "the approved commit did not reach the remote"
}

test_commits_after_the_approval_are_refused() {
  run_init >/dev/null
  commit "approved"
  run_approve record >/dev/null
  commit "ai work after the approval"
  push origin main
  assert_refused
  assert_contains "$ERR" "1 commit(s) not approved"
}

test_new_branch_is_refused_until_approved_then_pushes() {
  run_init >/dev/null
  git checkout -q -b feature
  commit "ai work on feature"
  commit "more ai work"
  push -u origin feature
  assert_refused
  assert_contains "$ERR" "2 commit(s) not approved"
  run_approve record >/dev/null
  push -u origin feature
  assert_ok
  remote_has refs/heads/feature "$(git rev-parse HEAD)" || fail "feature did not reach the remote"
}

test_approving_one_branch_does_not_approve_another() {
  run_init >/dev/null
  git checkout -q -b one
  commit "approved on one"
  run_approve record >/dev/null
  git checkout -q main
  git checkout -q -b two
  commit "unapproved on two"
  push origin two
  assert_refused
}

test_commits_already_on_the_remote_need_no_approval() {
  run_init >/dev/null
  git checkout -q -b copy origin/main
  push origin copy
  assert_ok
}

test_deleting_a_remote_branch_is_allowed() {
  run_init >/dev/null
  git push -q --no-verify origin main:refs/heads/old 2>/dev/null
  push origin :old
  assert_ok
}

test_approval_after_a_rebase_orphaned_the_old_one_still_works() {
  run_init >/dev/null
  commit "first"
  run_approve record >/dev/null
  git commit -q --amend --allow-empty -m "first, amended"
  push origin main
  assert_refused
  run_approve record >/dev/null
  push origin main
  assert_ok
}

# Seam 2: the scripted parts of /whetstone approve.

test_list_shows_the_commits_since_the_last_approval() {
  run_init >/dev/null
  commit "approved earlier"
  run_approve record >/dev/null
  commit "second piece"
  commit "third piece"
  out=$(run_approve list)
  assert_contains "$out" "second piece"
  assert_contains "$out" "third piece"
  assert_not_contains "$out" "approved earlier"
  assert_not_contains "$out" "initial"
}

test_list_on_a_new_branch_shows_only_commits_since_it_split_off() {
  run_init >/dev/null
  git checkout -q -b feature
  commit "feature work"
  out=$(run_approve list)
  assert_contains "$out" "feature work"
  assert_not_contains "$out" "initial"
}

test_list_is_empty_when_everything_is_approved() {
  run_init >/dev/null
  commit "work"
  run_approve record >/dev/null
  out=$(run_approve list)
  assert_eq "$out" ""
}

test_record_refuses_a_detached_head() {
  run_init >/dev/null
  commit "work"
  git checkout -q --detach
  ERR=$(run_approve record 2>&1)
  STATUS=$?
  assert_refused
  assert_contains "$ERR" "detached"
}

test_record_can_approve_up_to_a_given_commit_only() {
  run_init >/dev/null
  commit "mine"
  mine=$(git rev-parse HEAD)
  commit "not confirmed"
  run_approve record "$mine" >/dev/null
  out=$(run_approve list)
  assert_contains "$out" "not confirmed"
  assert_not_contains "$out" "mine"
}

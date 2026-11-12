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

test_list_takes_git_log_arguments_for_the_skill() {
  run_init >/dev/null
  commit "one"
  commit "two"
  out=$(run_approve list --format=%H --reverse)
  assert_eq "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" "2"
  assert_eq "$(printf '%s\n' "$out" | tail -n 1)" "$(git rev-parse HEAD)"
}

test_list_stops_at_a_named_ref() {
  run_init >/dev/null
  git checkout -q -b feature
  commit "feature work"
  git branch -q base HEAD~1
  out=$(run_approve list '^refs/heads/base')
  assert_eq "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" "1"
  assert_contains "$out" "feature work"
}

test_an_approval_whose_commit_is_gone_is_ignored() {
  run_init >/dev/null
  commit "work"
  printf 'main 1111111111111111111111111111111111111111\n' > "$(git rev-parse --git-common-dir)/whetstone/approvals"
  out=$(run_approve list)
  assert_contains "$out" "work"
}

test_record_can_name_the_branch_when_it_is_not_checked_out() {
  run_init >/dev/null
  git checkout -q -b feature
  commit "feature work"
  sha=$(git rev-parse HEAD)
  git checkout -q main
  run_approve record "$sha" feature >/dev/null
  assert_eq "$(cat "$(git rev-parse --git-common-dir)/whetstone/approvals")" "feature $sha"
}

test_record_keeps_one_line_per_branch() {
  run_init >/dev/null
  commit "a"
  run_approve record >/dev/null
  commit "b"
  run_approve record >/dev/null
  assert_eq "$(wc -l < "$(git rev-parse --git-common-dir)/whetstone/approvals" | tr -d ' ')" "1"
}

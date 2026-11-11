# Seam 2: the delivery, the commits /whetstone takes in as one unit.

test_delivery_on_a_feature_branch_is_the_commits_since_it_split_off() {
  run_init >/dev/null
  commit "main work before the split"
  git checkout -q -b feature
  commit "feature one"
  commit "feature two"
  out=$(run_delivery show)
  assert_contains "$out" "feature one"
  assert_contains "$out" "feature two"
  assert_not_contains "$out" "main work before the split"
  assert_not_contains "$out" "initial"
}

test_delivery_on_the_default_branch_is_the_commits_since_its_last_approval() {
  run_init >/dev/null
  commit "approved earlier"
  run_approve record >/dev/null
  commit "ai work one"
  commit "ai work two"
  out=$(run_delivery show)
  assert_contains "$out" "ai work one"
  assert_contains "$out" "ai work two"
  assert_not_contains "$out" "approved earlier"
  assert_contains "$out" "2 commit(s)"
}

test_delivery_on_the_default_branch_without_an_approval_stops_at_the_remote() {
  run_init >/dev/null
  commit "ai work"
  out=$(run_delivery show)
  assert_contains "$out" "ai work"
  assert_not_contains "$out" "initial"
}

test_delivery_on_a_feature_branch_stops_at_its_last_approval() {
  run_init >/dev/null
  git checkout -q -b feature
  commit "approved on feature"
  run_approve record >/dev/null
  commit "after the approval"
  out=$(run_delivery commits)
  assert_eq "$out" "$(git rev-parse HEAD)"
}

test_delivery_commits_are_oldest_first_and_the_id_names_branch_and_tip() {
  run_init >/dev/null
  git checkout -q -b feature
  commit "first"
  first=$(git rev-parse HEAD)
  commit "second"
  assert_eq "$(run_delivery commits)" "$first
$(git rev-parse HEAD)"
  assert_eq "$(run_delivery id)" "feature@$(git rev-parse --short HEAD)"
}

test_an_empty_delivery_is_reported_as_nothing_to_practise() {
  run_init >/dev/null
  commit "work"
  run_approve record >/dev/null
  ERR=$(run_delivery show 2>&1)
  STATUS=$?
  assert_status 3
  assert_contains "$ERR" "no delivery"
}

test_delivery_refuses_a_detached_head() {
  run_init >/dev/null
  commit "work"
  git checkout -q --detach
  ERR=$(run_delivery show 2>&1)
  STATUS=$?
  assert_status 1
  assert_contains "$ERR" "detached"
}

test_delivery_log_shows_the_changes_of_the_delivery_only() {
  run_init >/dev/null
  printf 'old\n' > old.txt && git add old.txt && commit "baseline" && run_approve record >/dev/null
  printf 'new line\n' > new.txt && git add new.txt && commit "ai adds new"
  out=$(run_delivery log)
  assert_contains "$out" "+new line"
  assert_not_contains "$out" "+old"
}

test_delivery_show_gives_each_commits_authorship_clues() {
  run_init >/dev/null
  git checkout -q -b feature
  git commit -q --allow-empty -m "ai work

Co-Authored-By: Claude Opus <noreply@anthropic.com>"
  GIT_AUTHOR_NAME=Dana GIT_AUTHOR_EMAIL=dana@example.invalid git commit -q --allow-empty -m "tweak by hand"
  out=$(run_delivery show)
  assert_contains "$out" "ai work (whetstone-test <test@example.invalid>"
  assert_contains "$out" "co-author: Claude Opus <noreply@anthropic.com>"
  assert_contains "$out" "tweak by hand (Dana <dana@example.invalid>"
  hand=$(printf '%s\n' "$out" | grep "tweak by hand")
  assert_not_contains "$hand" "co-author"
}

# A feature branch with an AI commit and the developer's own commit on top.
ai_and_own_commits() {
  run_init >/dev/null
  git checkout -q -b feature
  printf 'ai line\n' > ai.txt && git add ai.txt && commit "ai work"
  AI=$(git rev-parse HEAD)
  printf 'own line\n' > own.txt && git add own.txt && commit "own work"
  OWN=$(git rev-parse HEAD)
}

test_excluded_commits_are_marked_in_the_scan_and_left_out_of_its_log() {
  ai_and_own_commits
  out=$(run_delivery exclude "$(git rev-parse --short "$OWN")" 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_contains "$out" "Excluded 1 commit"
  show=$(run_delivery show)
  assert_contains "$(printf '%s\n' "$show" | grep "own work")" "[excluded]"
  assert_not_contains "$(printf '%s\n' "$show" | grep "ai work")" "[excluded]"
  log=$(run_delivery log)
  assert_contains "$log" "+ai line"
  assert_not_contains "$log" "+own line"
  assert_not_contains "$log" "own work"
  # The delivery itself is unchanged: its commits, id and tip stay the same.
  assert_eq "$(run_delivery commits)" "$AI
$OWN"
  assert_eq "$(run_delivery included)" "$AI"
}

test_excluding_nothing_clears_the_exclusions() {
  ai_and_own_commits
  run_delivery exclude "$OWN" >/dev/null
  run_delivery exclude >/dev/null
  assert_contains "$(run_delivery log)" "+own line"
  assert_not_contains "$(run_delivery show)" "[excluded]"
}

test_only_commits_of_the_delivery_can_be_excluded() {
  ai_and_own_commits
  ERR=$(run_delivery exclude "$(git rev-parse main)" 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "not a commit of the delivery"
  ERR=$(run_delivery exclude nonsense 2>&1)
  STATUS=$?
  assert_status 2
  assert_not_contains "$(run_delivery show)" "[excluded]"
}

test_a_delivery_whose_commits_are_all_excluded_has_nothing_to_scan() {
  ai_and_own_commits
  run_delivery exclude "$AI" "$OWN" >/dev/null
  ERR=$(run_delivery log 2>&1)
  STATUS=$?
  assert_status 3
  assert_contains "$ERR" "excluded"
}

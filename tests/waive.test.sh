# Seam 2: waiving a delivery, the developer's logged decision to skip practice for it.

waivers() { cat "$WHETSTONE_LEARNING_DIR/waivers-and-bypasses.jsonl"; }

test_a_waived_delivery_is_recorded_and_its_commits_push() {
  run_init >/dev/null
  commit "ai work one"
  commit "ai work two"
  WHETSTONE_TODAY=2026-11-11 run_waive "Prod outage, shipping the fix now" >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(waivers)" "{\"kind\": \"waiver\", \"date\": \"2026-11-11\", \"repo\": \"work\", \"branch\": \"main\", \"delivery\": \"main@$(git rev-parse --short HEAD)\", \"commits\": 2, \"reason\": \"Prod outage, shipping the fix now\"}"
  push origin main
  assert_ok
  remote_has refs/heads/main "$(git rev-parse HEAD)" || fail "the waived delivery did not reach the remote"
}

test_a_waiver_on_a_feature_branch_approves_that_branch() {
  run_init >/dev/null
  git checkout -q -b feature
  commit "ai feature work"
  run_waive "Spike, throwaway" >/dev/null
  push -u origin feature
  assert_ok
  assert_contains "$(waivers)" '"branch": "feature"'
}

test_a_waiver_needs_a_reason() {
  run_init >/dev/null
  commit "ai work"
  ERR=$(run_waive "   " 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "reason"
  assert_no_path "$WHETSTONE_LEARNING_DIR/waivers-and-bypasses.jsonl"
  push origin main
  assert_refused
}

test_a_waiver_reason_must_be_one_line() {
  run_init >/dev/null
  commit "ai work"
  ERR=$(run_waive "first line
second line" 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "one line"
  push origin main
  assert_refused
}

test_a_waiver_reason_with_quotes_is_stored_as_valid_json() {
  { command -v perl >/dev/null 2>&1 && perl -MJSON::PP -e 1 2>/dev/null; } || return 0
  run_init >/dev/null
  commit "ai work"
  run_waive 'Client said "ship it" \ today' >/dev/null
  got=$(perl -MJSON::PP -ne 'print decode_json($_)->{reason}' "$WHETSTONE_LEARNING_DIR/waivers-and-bypasses.jsonl")
  assert_eq "$got" 'Client said "ship it" \ today'
}

test_there_is_nothing_to_waive_without_a_delivery() {
  run_init >/dev/null
  ERR=$(run_waive "no reason needed" 2>&1)
  STATUS=$?
  assert_status 3
  assert_no_path "$WHETSTONE_LEARNING_DIR/waivers-and-bypasses.jsonl"
}

test_waivers_accumulate_one_line_each() {
  run_init >/dev/null
  commit "ai work one"
  run_waive "first" >/dev/null
  commit "ai work two"
  run_waive "second" >/dev/null
  assert_eq "$(waivers | wc -l | tr -d ' ')" "2"
  assert_contains "$(waivers | sed -n 2p)" '"reason": "second"'
  assert_contains "$(waivers | sed -n 2p)" '"commits": 1'
}

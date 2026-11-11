# Seam 2: the practice worktree, its blanks, and finishing a delivery on top of the
# AI's commit (ADR-0002, ADR-0007).

run_practice() { sh "$SCRIPTS/practice.sh" "$@"; }

# The practice worktree for branch main of the sandbox's "work" repo.
PRACTICE_DIR() { printf '%s\n' "$SANDBOX/work-practice-main"; }

# An AI delivery on main: one source file, committed after the initial commit.
ai_delivery() {
  mkdir -p src
  printf 'class Greeter\n{\n    string Greet() => "hi";\n}\n' > src/Greeter.cs
  printf 'class Other\n{\n}\n' > src/Other.cs
  git add -A
  git commit -q -m "Add the greeter"
  ORIGINAL=$(git rev-parse HEAD)
}

in_practice() { (cd "$(PRACTICE_DIR)" && "$@"); }

test_opening_practice_creates_a_detached_worktree_next_to_the_repo_at_the_branch_tip() {
  run_init >/dev/null
  ai_delivery
  out=$(run_practice open 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_contains "$out" "work-practice-main"
  [ -d "$(PRACTICE_DIR)" ] || fail "no practice worktree next to the repo"
  assert_eq "$(in_practice git rev-parse HEAD)" "$ORIGINAL"
  in_practice git symbolic-ref -q HEAD >/dev/null && fail "the practice worktree is not at a detached HEAD"
  assert_eq "$(git symbolic-ref --short HEAD)" "main"
  assert_eq "$(git status --porcelain)" ""
}

test_the_practice_worktree_is_never_placed_under_the_learning_repo() {
  run_init >/dev/null
  ai_delivery
  printf 'practice=%s\n' "$WHETSTONE_LEARNING_DIR/sub" >> .git/whetstone/config
  ERR=$(run_practice open 2>&1)
  STATUS=$?
  assert_status 4
  assert_contains "$ERR" "learning repo"
  assert_no_path "$WHETSTONE_LEARNING_DIR/sub/work-practice-main"
  assert_eq "$(git worktree list | wc -l | tr -d ' ')" "1"
}

test_opening_practice_twice_keeps_the_same_worktree() {
  run_init >/dev/null
  ai_delivery
  run_practice open >/dev/null
  out=$(run_practice open 2>&1)
  STATUS=$?
  assert_ok
  assert_contains "$out" "already open"
  assert_eq "$(git worktree list | wc -l | tr -d ' ')" "2"
}

practice_with_a_technique() {
  run_init >/dev/null
  run_ledger add "Expression-bodied members" T1 >/dev/null
  run_ledger add "C# classes" T0 >/dev/null
  ai_delivery
  run_practice open >/dev/null
}

# Cut blank $1 into src/Greeter.cs in the practice worktree, the way the session would.
cut_greeter() {
  printf 'class Greeter\n{\n    string Greet() => throw new System.NotImplementedException(); // WHETSTONE %s\n}\n' "$1" \
    > "$(PRACTICE_DIR)/src/Greeter.cs"
}

test_blanks_get_numbers_in_order_with_their_scene() {
  practice_with_a_technique
  out=$(echo "The greeting the app shows on start." | run_practice blank "Expression-bodied members" src/Greeter.cs 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_contains "$out" "Blank 1"
  assert_contains "$out" "WHETSTONE 1"
  out=$(echo "Second scene." | run_practice blank "c# CLASSES" src/Other.cs)
  assert_contains "$out" "Blank 2"
  assert_eq "$(run_practice scene 1)" "The greeting the app shows on start."
  list=$(run_practice list)
  assert_contains "$list" "1 open Expression-bodied members src/Greeter.cs"
  assert_contains "$list" "2 open C# classes src/Other.cs"
}

test_a_blank_needs_a_ledger_technique_a_file_and_a_scene() {
  practice_with_a_technique
  ERR=$(echo "scene" | run_practice blank "Not in the ledger" src/Greeter.cs 2>&1)
  STATUS=$?
  assert_status 2
  ERR=$(echo "scene" | run_practice blank "C# classes" src/Missing.cs 2>&1)
  STATUS=$?
  assert_status 2
  ERR=$(printf '' | run_practice blank "C# classes" src/Other.cs 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "scene"
  assert_eq "$(run_practice list)" ""
}

test_blank_numbers_work_from_the_practice_worktree_too() {
  practice_with_a_technique
  echo "scene" | run_practice blank "C# classes" src/Other.cs >/dev/null
  out=$(cd "$(PRACTICE_DIR)" && echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs)
  assert_contains "$out" "Blank 2"
}

test_verify_accepts_a_clean_cut() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  cut_greeter 1
  ERR=$(run_practice verify 2>&1)
  STATUS=$?
  assert_ok
}

test_verify_refuses_a_missing_marker_a_stray_change_or_a_commit() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  ERR=$(run_practice verify 2>&1)
  STATUS=$?
  assert_status 1
  assert_contains "$ERR" "WHETSTONE 1"
  cut_greeter 1
  echo "// stray" >> "$(PRACTICE_DIR)/src/Other.cs"
  ERR=$(run_practice verify 2>&1)
  STATUS=$?
  assert_status 1
  assert_contains "$ERR" "src/Other.cs"
  (cd "$(PRACTICE_DIR)" && git checkout -q -- src/Other.cs && git commit -qam "oops")
  ERR=$(run_practice verify 2>&1)
  STATUS=$?
  assert_status 1
  assert_contains "$ERR" "uncommitted"
}

technique_json() { cat "$WHETSTONE_LEARNING_DIR/ledger/techniques/$1.json"; }

test_a_solved_blank_is_recorded_as_evidence_once() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  id=$(run_delivery id)
  out=$(WHETSTONE_TODAY=2026-11-12 run_practice solve 1 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_contains "$(run_practice list)" "1 solved Expression-bodied members"
  assert_contains "$(technique_json expression-bodied-members)" \
    "{\"date\": \"2026-11-12\", \"kind\": \"freehand\", \"repo\": \"work\", \"delivery\": \"$id\", \"rung\": 0}"
  run_practice solve 1 >/dev/null
  assert_eq "$(technique_json expression-bodied-members | grep -c '"date"')" "1"
}

test_a_blank_solved_with_hints_is_aided_evidence() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  run_practice solve 1 2 >/dev/null
  assert_contains "$(technique_json expression-bodied-members)" '"kind": "aided"'
  assert_contains "$(technique_json expression-bodied-members)" '"rung": 2}'
}

# --- The hint ladder ---

test_hints_are_given_one_rung_at_a_time_in_order() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  out=$(run_practice hint 1 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_contains "$out" "rung 1"
  assert_contains "$out" "problem-level nudge"
  out=$(run_practice hint 1)
  assert_contains "$out" "rung 2"
  assert_contains "$out" "structural nudge"
  out=$(run_practice hint 1)
  assert_contains "$out" "rung 3"
  assert_contains "$out" "worked example of a different instance"
}

test_the_ladder_ends_after_the_third_rung() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  run_practice hint 1 >/dev/null
  run_practice hint 1 >/dev/null
  run_practice hint 1 >/dev/null
  ERR=$(run_practice hint 1 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "all three rungs"
}

test_the_highest_rung_given_is_on_the_evidence_and_makes_it_aided() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  echo "scene" | run_practice blank "C# classes" src/Other.cs >/dev/null
  run_practice hint 1 >/dev/null
  run_practice hint 1 >/dev/null
  run_practice hint 2 >/dev/null
  run_practice solve 1 >/dev/null
  run_practice solve 2 >/dev/null
  assert_contains "$(technique_json expression-bodied-members)" '"kind": "aided"'
  assert_contains "$(technique_json expression-bodied-members)" '"rung": 2}'
  assert_contains "$(technique_json csharp-classes)" '"kind": "aided"'
  assert_contains "$(technique_json csharp-classes)" '"rung": 1}'
}

test_hints_given_from_the_practice_worktree_count_too() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  (cd "$(PRACTICE_DIR)" && run_practice hint 1 >/dev/null)
  run_practice solve 1 >/dev/null
  assert_contains "$(technique_json expression-bodied-members)" '"rung": 1}'
}

test_hints_are_only_for_an_open_blank_asked_for_by_its_number() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  ERR=$(run_practice hint 2 2>&1)
  STATUS=$?
  assert_status 2
  ERR=$(run_practice hint 2>&1)
  STATUS=$?
  assert_status 2
  run_practice solve 1 >/dev/null
  ERR=$(run_practice hint 1 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "solved"
}

# A practice with blank 1 cut, filled by the developer (who left the marker in) and solved.
solved_greeter() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  cut_greeter 1
  printf 'class Greeter\n{\n    // WHETSTONE 1\n    string Greet()\n    {\n        return "hi";\n    }\n}\n' \
    > "$(PRACTICE_DIR)/src/Greeter.cs"
  run_practice solve 1 >/dev/null
}

test_a_blank_is_chosen_only_once_it_is_solved() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  ERR=$(run_practice choose 1 mine 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "solved"
  run_practice solve 1 >/dev/null
  ERR=$(run_practice choose 1 theirs 2>&1)
  STATUS=$?
  assert_status 2
  run_practice choose 1 mine >/dev/null
  assert_contains "$(run_practice list)" "1 mine Expression-bodied members"
}

test_the_developers_version_is_committed_on_top_of_the_ais_and_approved() {
  solved_greeter
  run_practice choose 1 mine >/dev/null
  out=$(run_practice commit "Write the greeting as a block body" 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  new=$(git rev-parse main)
  assert_eq "$(git rev-parse main~1)" "$ORIGINAL"
  assert_eq "$(git log -1 --format=%s main)" "Write the greeting as a block body"
  assert_eq "$(git log -1 --format=%an main)" "whetstone-test"
  assert_eq "$(git diff --name-only "$ORIGINAL" main)" "src/Greeter.cs"
  # The main folder's checkout moved along with the branch, and the marker is gone.
  assert_eq "$(git status --porcelain)" ""
  assert_contains "$(cat src/Greeter.cs)" 'return "hi";'
  assert_not_contains "$(cat src/Greeter.cs)" "WHETSTONE"
  assert_eq "$(tr -d '\r' < .git/whetstone/approvals)" "main $new"
  push origin main
  assert_ok
}

test_taking_the_original_for_every_blank_approves_the_original_with_no_new_commit() {
  solved_greeter
  run_practice choose 1 original >/dev/null
  out=$(run_practice commit "Unused message" 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_eq "$(git rev-parse main)" "$ORIGINAL"
  assert_eq "$(tr -d '\r' < .git/whetstone/approvals)" "main $ORIGINAL"
}

test_taking_the_original_restores_that_file_and_keeps_the_others() {
  practice_with_a_technique
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  echo "scene" | run_practice blank "C# classes" src/Other.cs >/dev/null
  cut_greeter 1
  printf 'class Other\n{\n    // mine\n}\n' > "$(PRACTICE_DIR)/src/Other.cs"
  run_practice solve 1 >/dev/null
  run_practice solve 2 >/dev/null
  run_practice choose 1 original >/dev/null
  run_practice choose 2 mine >/dev/null
  run_practice commit "Tidy the other class" >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(git diff --name-only "$ORIGINAL" main)" "src/Other.cs"
}

test_the_commit_message_never_mentions_whetstone() {
  solved_greeter
  run_practice choose 1 mine >/dev/null
  for m in "Whetstone practice" "Fill WHETSTONE 1" ""; do
    ERR=$(run_practice commit "$m" 2>&1)
    STATUS=$?
    assert_status 2
  done
  assert_eq "$(git rev-parse main)" "$ORIGINAL"
}

test_nothing_is_committed_until_every_blank_is_solved_and_chosen() {
  solved_greeter
  ERR=$(run_practice commit "Write the greeting" 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "blank 1"
  assert_eq "$(git rev-parse main)" "$ORIGINAL"
}

test_a_branch_that_moved_during_practice_is_not_overwritten() {
  solved_greeter
  run_practice choose 1 mine >/dev/null
  commit "more ai work"
  moved=$(git rev-parse HEAD)
  ERR=$(run_practice commit "Write the greeting" 2>&1)
  STATUS=$?
  assert_status 6
  assert_eq "$(git rev-parse main)" "$moved"
}

test_the_push_goes_through_the_push_lock_and_the_worktree_is_removed() {
  solved_greeter
  run_practice choose 1 mine >/dev/null
  ERR=$(run_practice close 2>&1)
  STATUS=$?
  assert_status 2
  run_practice commit "Write the greeting as a block body" >/dev/null
  mkdir -p "$(PRACTICE_DIR)/bin" && echo build > "$(PRACTICE_DIR)/bin/out.dll"
  ERR=$(run_practice push 2>&1)
  STATUS=$?
  assert_ok
  remote_has refs/heads/main "$(git rev-parse main)" || fail "the developer's commit did not reach the remote"
  ERR=$(run_practice close 2>&1)
  STATUS=$?
  assert_ok
  assert_no_path "$(PRACTICE_DIR)"
  assert_eq "$(git worktree list | wc -l | tr -d ' ')" "1"
  assert_no_path .git/whetstone/deliveries/main
}

test_a_new_branch_is_pushed_with_its_upstream_set() {
  run_init >/dev/null
  run_ledger add "C# classes" T0 >/dev/null
  git checkout -q -b feature/greeting
  ai_delivery
  run_practice open >/dev/null
  echo "scene" | run_practice blank "C# classes" src/Other.cs >/dev/null
  run_practice solve 1 >/dev/null
  run_practice choose 1 original >/dev/null
  run_practice commit "Unused" >/dev/null
  ERR=$(run_practice push 2>&1)
  STATUS=$?
  assert_ok
  remote_has refs/heads/feature/greeting "$ORIGINAL" || fail "the feature branch did not reach the remote"
  assert_eq "$(git rev-parse --abbrev-ref 'feature/greeting@{upstream}')" "origin/feature/greeting"
  run_practice close >/dev/null
  assert_no_path "$SANDBOX/work-practice-feature-greeting"
}

test_nothing_outside_the_blanks_is_committed_so_tests_stay_the_originals() {
  solved_greeter
  run_practice choose 1 mine >/dev/null
  echo "// a new test" >> "$(PRACTICE_DIR)/src/Other.cs"
  ERR=$(run_practice commit "Write the greeting" 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "src/Other.cs"
  assert_eq "$(git rev-parse main)" "$ORIGINAL"
}

test_with_no_practice_open_list_says_so() {
  run_init >/dev/null
  ai_delivery
  ERR=$(run_practice list 2>&1)
  STATUS=$?
  assert_status 3
}

test_there_is_no_practice_without_a_delivery() {
  run_init >/dev/null
  ERR=$(run_practice open 2>&1)
  STATUS=$?
  assert_status 3
  assert_no_path "$(PRACTICE_DIR)"
}

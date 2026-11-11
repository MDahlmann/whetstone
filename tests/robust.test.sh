# Seam 2: robust deliveries: excluding the developer's own commits, rebasing onto a
# branch that moved during practice, and resuming an interrupted session (ADR-0007).

# The practice helpers (run_practice, ai_delivery, cut_greeter, PRACTICE_DIR, ...).
. "$(dirname "$0")/practice.test.sh"

# The AI's delivery on main, then the developer's own commit on top of it, which
# adds src/Own.cs and rewrites the greeting by hand.
ai_then_own_commit() {
  run_init >/dev/null
  run_ledger add "Expression-bodied members" T1 >/dev/null
  run_ledger add "C# classes" T0 >/dev/null
  ai_delivery
  printf 'class Own\n{\n    int Count() => 1;\n}\n' > src/Own.cs
  git add -A
  git commit -q -m "My own helper"
  OWN=$(git rev-parse HEAD)
}

test_no_blank_is_cut_in_a_file_only_excluded_commits_changed() {
  ai_then_own_commit
  run_delivery exclude "$OWN" >/dev/null
  run_practice open >/dev/null
  ERR=$(echo "scene" | run_practice blank "C# classes" src/Own.cs 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "excluded"
  ERR=$(echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs 2>&1)
  STATUS=$?
  assert_ok
  assert_contains "$(run_practice list)" "1 open"
  # Cutting the AI's code passes the check of the cut.
  cut_greeter 1
  ERR=$(run_practice verify 2>&1)
  STATUS=$?
  assert_ok
}

test_the_cut_may_not_remove_only_code_from_excluded_commits() {
  ai_then_own_commit
  # The developer's own commit also rewrote the AI's greeting.
  printf 'class Greeter\n{\n    string Greet() => "hello";\n}\n' > src/Greeter.cs
  git commit -q -am "Change the greeting by hand"
  run_delivery exclude "$OWN" "$(git rev-parse HEAD)" >/dev/null
  run_practice open >/dev/null
  echo "scene" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  cut_greeter 1
  ERR=$(run_practice verify 2>&1)
  STATUS=$?
  assert_status 1
  assert_contains "$ERR" "excluded"
}

# --- Rebasing ---

# The developer's version of blank 1 is solved and kept; then the AI's session adds
# a commit to main in the main folder (a review fix) that changes $1.
moved_after_practice() {
  solved_greeter
  run_practice choose 1 mine >/dev/null
  case "$1" in
    other) printf 'class Other\n{\n    // reviewed\n}\n' > src/Other.cs ;;
    greeter) printf 'class Greeter\n{\n    string Greet() => "hello";\n}\n' > src/Greeter.cs ;;
  esac
  git commit -q -am "Review fix"
  FIX=$(git rev-parse HEAD)
}

test_a_moved_branch_gets_the_developers_commit_rebased_on_top_before_pushing() {
  moved_after_practice other
  out=$(run_practice commit "Write the greeting as a block body" 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_contains "$out" "moved"
  assert_eq "$(git rev-parse main~1)" "$FIX"
  assert_eq "$(git rev-parse main~2)" "$ORIGINAL"
  assert_eq "$(git log -1 --format=%s main)" "Write the greeting as a block body"
  assert_eq "$(git diff --name-only main~1 main)" "src/Greeter.cs"
  assert_contains "$(cat src/Other.cs)" "reviewed"
  assert_contains "$(cat src/Greeter.cs)" 'return "hi";'
  assert_eq "$(git status --porcelain)" ""
  assert_eq "$(tr -d '\r' < .git/whetstone/approvals)" "main $(git rev-parse main)"
  push origin main
  assert_ok
}

test_a_conflict_with_the_new_commits_is_guided_and_resumed() {
  moved_after_practice greeter
  ERR=$(run_practice commit "Write the greeting as a block body" 2>&1)
  STATUS=$?
  assert_status 7
  assert_contains "$ERR" "src/Greeter.cs (blank 1)"
  assert_contains "$ERR" "the new version is the original that counts"
  assert_eq "$(git rev-parse main)" "$FIX"
  assert_no_path .git/whetstone/approvals
  # Running commit again with the conflict unresolved changes nothing.
  ERR=$(run_practice commit "Write the greeting as a block body" 2>&1)
  STATUS=$?
  assert_status 7
  assert_contains "$ERR" "src/Greeter.cs"
  assert_eq "$(git rev-parse main)" "$FIX"
  # The developer resolves it: their block body, with the new greeting.
  printf 'class Greeter\n{\n    string Greet()\n    {\n        return "hello";\n    }\n}\n' \
    > "$(PRACTICE_DIR)/src/Greeter.cs"
  out=$(run_practice commit "Write the greeting as a block body" 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_eq "$(git rev-parse main~1)" "$FIX"
  assert_eq "$(git log -1 --format=%s main)" "Write the greeting as a block body"
  assert_contains "$(cat src/Greeter.cs)" 'return "hello";'
  assert_eq "$(tr -d '\r' < .git/whetstone/approvals)" "main $(git rev-parse main)"
  ERR=$(run_practice close 2>&1)
  STATUS=$?
  assert_ok
}

test_resolving_a_conflict_to_the_new_version_needs_no_commit_of_its_own() {
  moved_after_practice greeter
  run_practice commit "Write the greeting as a block body" >/dev/null 2>&1
  git show "$FIX:src/Greeter.cs" > "$(PRACTICE_DIR)/src/Greeter.cs"
  ERR=$(run_practice commit "Write the greeting as a block body" 2>&1)
  STATUS=$?
  assert_ok
  assert_eq "$(git rev-parse main)" "$FIX"
  assert_eq "$(tr -d '\r' < .git/whetstone/approvals)" "main $FIX"
}

test_a_blank_that_took_the_original_ships_the_new_version_of_it() {
  solved_greeter
  run_practice choose 1 original >/dev/null
  printf 'class Greeter\n{\n    string Greet() => "hello";\n}\n' > src/Greeter.cs
  git commit -q -am "Review fix"
  fix=$(git rev-parse HEAD)
  ERR=$(run_practice commit "Unused" 2>&1)
  STATUS=$?
  assert_ok
  assert_eq "$(git rev-parse main)" "$fix"
  assert_contains "$(cat src/Greeter.cs)" '"hello"'
  assert_eq "$(tr -d '\r' < .git/whetstone/approvals)" "main $fix"
}

test_a_rewritten_branch_is_not_overwritten() {
  solved_greeter
  run_practice choose 1 mine >/dev/null
  git reset -q --hard HEAD~1
  commit "rewritten ai work"
  moved=$(git rev-parse HEAD)
  ERR=$(run_practice commit "Write the greeting" 2>&1)
  STATUS=$?
  assert_status 6
  assert_contains "$ERR" "rewritten"
  assert_eq "$(git rev-parse main)" "$moved"
  assert_no_path .git/whetstone/approvals
}

# --- Resuming ---

# Each status call runs in a fresh process, as a new /whetstone session would.
stage_of() { run_practice status | sed -n 's/^Stage: //p'; }

test_with_no_practice_open_there_is_nothing_to_resume() {
  run_init >/dev/null
  ai_delivery
  ERR=$(run_practice status 2>&1)
  STATUS=$?
  assert_status 3
}

test_resuming_continues_with_the_same_blank_numbers_and_recorded_rungs() {
  practice_with_a_technique
  echo "scene one" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  echo "scene two" | run_practice blank "C# classes" src/Other.cs >/dev/null
  cut_greeter 1
  run_practice solve 1 2 >/dev/null
  # The session is interrupted here; the next /whetstone picks it up.
  out=$(run_practice status 2>&1)
  STATUS=$?
  ERR=$out
  assert_ok
  assert_contains "$out" "Stage: practice"
  assert_contains "$out" "1 solved Expression-bodied members src/Greeter.cs"
  assert_contains "$out" "2 open C# classes src/Other.cs"
  [ -d "$(PRACTICE_DIR)" ] || fail "the practice worktree did not stay"
  assert_contains "$(cat "$(PRACTICE_DIR)/src/Greeter.cs")" "WHETSTONE 1"
  assert_eq "$(run_practice scene 2)" "scene two"
  # The rung used on blank 1 stays recorded, and solving it again records nothing new.
  run_practice solve 1 >/dev/null
  assert_eq "$(technique_json expression-bodied-members | grep -c '"rung": 2}')" "1"
  assert_eq "$(technique_json expression-bodied-members | grep -c '"date"')" "1"
  # A further blank gets the next number, never a reused one.
  out=$(echo "scene three" | run_practice blank "C# classes" src/Other.cs)
  assert_contains "$out" "Blank 3"
}

test_resuming_keeps_the_hint_rungs_already_given_on_an_open_blank() {
  practice_with_a_technique
  echo "scene one" | run_practice blank "Expression-bodied members" src/Greeter.cs >/dev/null
  cut_greeter 1
  run_practice hint 1 >/dev/null
  run_practice hint 1 >/dev/null
  # The session is interrupted; the next one sees the rungs and goes on from them.
  out=$(run_practice status)
  assert_contains "$out" "1 open Expression-bodied members src/Greeter.cs (hint rung 2 given)"
  assert_contains "$(run_practice hint 1)" "rung 3"
  run_practice solve 1 >/dev/null
  assert_contains "$(technique_json expression-bodied-members)" '"rung": 3}'
}

test_resuming_names_the_stage_the_session_stopped_at() {
  solved_greeter
  assert_eq "$(stage_of)" "reveal"
  run_practice choose 1 mine >/dev/null
  assert_eq "$(stage_of)" "finish"
  run_practice commit "Write the greeting as a block body" >/dev/null
  assert_eq "$(stage_of)" "push"
}

test_resuming_after_an_unresolved_conflict_returns_to_it() {
  moved_after_practice greeter
  run_practice commit "Write the greeting as a block body" >/dev/null 2>&1
  out=$(run_practice status)
  assert_contains "$out" "Stage: conflict"
  assert_contains "$out" "src/Greeter.cs"
}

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

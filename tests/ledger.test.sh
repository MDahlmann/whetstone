# Seam 2: the ledger in the learning repo, an index plus one file per technique.

index() { cat "$WHETSTONE_LEARNING_DIR/ledger/index.json"; }
technique_file() { printf '%s\n' "$WHETSTONE_LEARNING_DIR/ledger/techniques/$1.json"; }

test_a_new_technique_is_stored_as_provisional_with_claim_date_and_prerequisites() {
  run_init >/dev/null
  WHETSTONE_TODAY=2026-11-11 run_ledger add "ASP.NET Core minimal APIs" T1 "Dependency injection" "C# lambdas" >/dev/null
  STATUS=$?
  assert_ok
  f=$(technique_file asp-net-core-minimal-apis)
  assert_file "$f"
  out=$(cat "$f")
  assert_contains "$out" '"name": "ASP.NET Core minimal APIs"'
  assert_contains "$out" '"tier": "T1"'
  assert_contains "$out" '"provisional": true'
  assert_contains "$out" '"claimed": "2026-11-11"'
  assert_contains "$out" '"prerequisites": ["Dependency injection", "C# lambdas"]'
  assert_contains "$out" '"evidence": []'
  assert_contains "$(index)" '{"name": "ASP.NET Core minimal APIs", "aliases": [], "parent": null}'
}

test_match_finds_a_technique_by_name_ignoring_case_and_punctuation() {
  run_init >/dev/null
  run_ledger add "ASP.NET Core minimal APIs" T1 >/dev/null
  assert_eq "$(run_ledger match "asp.net core Minimal-APIs")" "ASP.NET Core minimal APIs"
  run_ledger match "Entity Framework Core" >/dev/null
  STATUS=$?
  assert_status 1
}

test_same_as_adds_an_alias_that_matches_from_then_on() {
  run_init >/dev/null
  run_ledger add "Dependency injection in ASP.NET Core" T2 >/dev/null
  run_ledger alias "Dependency injection in ASP.NET Core" "DI container registration" >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(run_ledger match "DI container registration")" "Dependency injection in ASP.NET Core"
  assert_contains "$(index)" '"aliases": ["DI container registration"]'
  run_ledger alias "dependency injection in asp.net core" "Service lifetimes" >/dev/null
  assert_contains "$(index)" '"aliases": ["DI container registration", "Service lifetimes"]'
  assert_eq "$(ls "$WHETSTONE_LEARNING_DIR/ledger/techniques")" "dependency-injection-in-asp-net-core.json"
}

test_an_alias_already_belonging_to_another_technique_is_refused() {
  run_init >/dev/null
  run_ledger add "xUnit testing" T1 >/dev/null
  run_ledger add "Moq" T0 >/dev/null
  ERR=$(run_ledger alias "Moq" "xunit testing" 2>&1)
  STATUS=$?
  assert_status 3
  assert_contains "$ERR" "xUnit testing"
}

test_adding_a_name_the_ledger_already_knows_points_to_the_existing_entry() {
  run_init >/dev/null
  run_ledger add "Minimal APIs" T1 >/dev/null
  run_ledger alias "Minimal APIs" "Endpoint routing" >/dev/null
  ERR=$(run_ledger add "endpoint routing" T2 2>&1)
  STATUS=$?
  assert_status 3
  assert_contains "$ERR" "Minimal APIs"
  assert_eq "$(ls "$WHETSTONE_LEARNING_DIR/ledger/techniques")" "minimal-apis.json"
}

test_a_self_rating_above_T2_is_refused() {
  run_init >/dev/null
  ERR=$(run_ledger add "LINQ" T3 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$ERR" "at most T2"
  assert_no_path "$WHETSTONE_LEARNING_DIR/ledger/techniques/linq.json"
}

test_a_prerequisite_already_in_the_ledger_is_stored_under_its_ledger_name() {
  run_init >/dev/null
  run_ledger add "Dependency injection in ASP.NET Core" T2 >/dev/null
  run_ledger alias "Dependency injection in ASP.NET Core" "DI" >/dev/null
  run_ledger add "Options pattern" T0 "di" "C# records" >/dev/null
  assert_contains "$(run_ledger show "Options pattern")" '"prerequisites": ["Dependency injection in ASP.NET Core", "C# records"]'
}

test_the_index_holds_names_aliases_and_parents_only() {
  run_init >/dev/null
  run_ledger add "Minimal APIs" T2 "C# lambdas" >/dev/null
  run_ledger add "FluentValidation" T0 >/dev/null
  run_ledger alias "Minimal APIs" "Route handlers" >/dev/null
  out=$(index)
  assert_not_contains "$out" "tier"
  assert_not_contains "$out" "T2"
  assert_not_contains "$out" "provisional"
  assert_not_contains "$out" "evidence"
  assert_not_contains "$out" "prerequisites"
  assert_eq "$(run_ledger names)" "Minimal APIs (aliases: Route handlers)
FluentValidation"
}

test_ledger_files_are_valid_json() {
  { command -v perl >/dev/null 2>&1 && perl -MJSON::PP -e 1 2>/dev/null; } || return 0
  run_init >/dev/null
  run_ledger add "C# records" T1 >/dev/null
  run_ledger add "Minimal APIs" T2 "C# records" "ASP.NET Core routing" >/dev/null
  run_ledger alias "Minimal APIs" "Route handlers" >/dev/null
  for f in "$WHETSTONE_LEARNING_DIR"/ledger/index.json "$WHETSTONE_LEARNING_DIR"/ledger/techniques/*.json; do
    perl -MJSON::PP -0777 -ne 'decode_json($_)' "$f" 2>/dev/null || fail "$f is not valid JSON"
  done
}

test_a_technique_name_with_json_special_characters_is_refused() {
  run_init >/dev/null
  ERR=$(run_ledger add 'The "new" thing' T0 2>&1)
  STATUS=$?
  assert_status 2
  assert_no_path "$WHETSTONE_LEARNING_DIR/ledger/index.json"
}

valid_json() {
  { command -v perl >/dev/null 2>&1 && perl -MJSON::PP -e 1 2>/dev/null; } || return 0
  perl -MJSON::PP -0777 -ne 'decode_json($_)' "$1" 2>/dev/null || fail "$1 is not valid JSON: $(cat "$1")"
}

test_evidence_is_appended_to_the_technique_without_changing_its_tier() {
  run_init >/dev/null
  run_ledger add "C# records" T1 >/dev/null
  WHETSTONE_TODAY=2026-11-12 run_ledger evidence "c# Records" freehand 0 bookshelf "main@abc1234" >/dev/null
  STATUS=$?
  assert_ok
  f=$(technique_file csharp-records)
  assert_contains "$(cat "$f")" '{"date": "2026-11-12", "kind": "freehand", "repo": "bookshelf", "delivery": "main@abc1234", "rung": 0}'
  assert_contains "$(cat "$f")" '"tier": "T1"'
  assert_contains "$(cat "$f")" '"provisional": true'
  valid_json "$f"
  run_ledger evidence "C# records" aided 2 bookshelf "feature/x@def5678" >/dev/null
  assert_contains "$(cat "$f")" '"kind": "aided", "repo": "bookshelf", "delivery": "feature/x@def5678", "rung": 2}'
  assert_eq "$(grep -c '"date"' "$f")" "2"
  valid_json "$f"
}

test_evidence_is_appended_to_a_hand_laid_out_evidence_list() {
  run_init >/dev/null
  mkdir -p "$WHETSTONE_LEARNING_DIR/ledger/techniques"
  printf '{\n  "techniques": [\n    {"name": "LINQ", "aliases": [], "parent": null}\n  ]\n}\n' > "$WHETSTONE_LEARNING_DIR/ledger/index.json"
  f=$(technique_file linq)
  printf '{\n  "name": "LINQ",\n  "tier": "T2",\n  "provisional": false,\n  "claimed": "2026-10-01",\n  "prerequisites": [],\n  "evidence": [\n    {"date": "2026-10-20", "kind": "aided", "repo": "a", "delivery": "main@1", "rung": 1}\n  ],\n  "subtechniques": []\n}\n' > "$f"
  run_ledger evidence LINQ freehand 0 b "main@2" >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(grep -c '"date"' "$f")" "2"
  valid_json "$f"
}

test_evidence_needs_a_known_technique_and_a_valid_kind_and_rung() {
  run_init >/dev/null
  run_ledger add "C# records" T1 >/dev/null
  ERR=$(run_ledger evidence "LINQ" freehand 0 r "main@1" 2>&1)
  STATUS=$?
  assert_status 1
  ERR=$(run_ledger evidence "C# records" lucky 0 r "main@1" 2>&1)
  STATUS=$?
  assert_status 2
  ERR=$(run_ledger evidence "C# records" aided x r "main@1" 2>&1)
  STATUS=$?
  assert_status 2
  ERR=$(run_ledger evidence "C# records" aided 1 'r"' "main@1" 2>&1)
  STATUS=$?
  assert_status 2
  assert_contains "$(cat "$(technique_file csharp-records)")" '"evidence": []'
}

test_the_ledger_needs_the_learning_repo() {
  ERR=$(run_ledger add "LINQ" T1 2>&1)
  STATUS=$?
  assert_status 4
  assert_contains "$ERR" "/whetstone init"
}

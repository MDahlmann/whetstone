# Seam 2: the scripted parts of /whetstone init.

test_init_installs_the_pre_push_hook_verbatim_from_the_template() {
  run_init >/dev/null
  hook="$(git rev-parse --git-path hooks)/pre-push"
  assert_file "$hook"
  cmp -s "$hook" "$TEMPLATES/pre-push" || fail "installed hook differs from the template"
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) ;;
    *) [ -x "$hook" ] || fail "hook is not executable" ;;
  esac
}

test_init_uses_WHETSTONE_as_the_default_marker_word() {
  run_init >/dev/null
  assert_eq "$(repo_marker)" "WHETSTONE"
}

test_init_records_the_chosen_marker_word() {
  run_init --marker PRACTICE >/dev/null
  assert_eq "$(repo_marker)" "PRACTICE"
}

test_init_records_the_diff_command_and_keeps_it_on_a_rerun_without_one() {
  run_init --diff "code --diff" >/dev/null
  run_init --marker PRACTICE >/dev/null
  assert_eq "$(repo_config diff)" "code --diff"
  assert_eq "$(repo_marker)" "PRACTICE"
}

test_init_keeps_other_config_lines() {
  run_init >/dev/null
  printf 'practice=/somewhere\n' >> "$(git rev-parse --path-format=absolute --git-common-dir)/whetstone/config"
  run_init --marker PRACTICE --diff "rider diff" >/dev/null
  assert_eq "$(repo_config practice)" "/somewhere"
  assert_eq "$(repo_config diff)" "rider diff"
}

test_init_rejects_a_marker_that_is_not_a_single_word() {
  ERR=$(run_init --marker "two words" 2>&1)
  STATUS=$?
  assert_refused
  assert_no_path "$(git rev-parse --git-path hooks)/pre-push"
}

test_init_creates_learning_as_a_git_repo_and_records_the_repo_as_enabled() {
  assert_no_path "$WHETSTONE_LEARNING_DIR"
  run_init >/dev/null
  git -C "$WHETSTONE_LEARNING_DIR" rev-parse --git-dir >/dev/null 2>&1 || fail "learning is not a git repo"
  assert_file "$WHETSTONE_LEARNING_DIR/repos/work.json"
  assert_contains "$(cat "$WHETSTONE_LEARNING_DIR/repos/work.json")" '"name": "work"'
  assert_eq "$(git -C "$WHETSTONE_LEARNING_DIR" status --porcelain)" ""
}

test_init_defaults_learning_to_home() {
  unset WHETSTONE_LEARNING_DIR
  run_init >/dev/null
  assert_file "$HOME/learning/repos/work.json"
}

test_init_leaves_an_existing_learning_repo_alone_apart_from_the_new_repo() {
  run_init >/dev/null
  first=$(git -C "$WHETSTONE_LEARNING_DIR" rev-parse HEAD)
  printf 'keep me\n' > "$WHETSTONE_LEARNING_DIR/mine.txt"
  git init -q -b main "$SANDBOX/other"
  cd "$SANDBOX/other" || exit 1
  commit "x"
  run_init >/dev/null
  assert_eq "$(cat "$WHETSTONE_LEARNING_DIR/mine.txt")" "keep me"
  assert_eq "$(git -C "$WHETSTONE_LEARNING_DIR" rev-parse HEAD~1)" "$first"
  assert_file "$WHETSTONE_LEARNING_DIR/repos/work.json"
  assert_file "$WHETSTONE_LEARNING_DIR/repos/other.json"
}

test_running_init_twice_changes_nothing_the_second_time() {
  run_init --marker PRACTICE >/dev/null
  before=$(snapshot)
  run_init --marker PRACTICE >/dev/null
  STATUS=$?
  assert_ok
  assert_eq "$(snapshot)" "$before"
}

test_init_with_core_hooks_path_set_touches_nothing_and_explains_why() {
  mkdir .husky
  printf 'npx lint-staged\n' > .husky/pre-push
  git add .husky && commit "team husky setup"
  git config core.hooksPath .husky
  before=$(snapshot)
  husky_before=$(cksum < .husky/pre-push)
  ERR=$(run_init 2>&1)
  STATUS=$?
  assert_refused
  assert_contains "$ERR" "core.hooksPath"
  assert_eq "$(snapshot)" "$before"
  assert_eq "$(cksum < .husky/pre-push)" "$husky_before"
  assert_no_path "$(git rev-parse --git-common-dir)/hooks/pre-push"
  assert_no_path "$WHETSTONE_LEARNING_DIR"
}

test_init_without_the_lock_when_hooks_path_is_set_enables_the_rest() {
  git config core.hooksPath .husky
  run_init --without-lock >/dev/null
  STATUS=$?
  assert_ok
  assert_no_path "$(git rev-parse --git-common-dir)/hooks/pre-push"
  assert_no_path .husky
  assert_eq "$(repo_marker)" "WHETSTONE"
  assert_file "$WHETSTONE_LEARNING_DIR/repos/work.json"
}

test_init_detects_a_global_core_hooks_path_too() {
  git config --global core.hooksPath "$HOME/hooks"
  ERR=$(run_init 2>&1)
  STATUS=$?
  assert_refused
  assert_contains "$ERR" "core.hooksPath"
}

test_init_does_not_overwrite_a_pre_push_hook_it_did_not_install() {
  hook="$(git rev-parse --git-path hooks)/pre-push"
  mkdir -p "$(dirname "$hook")"
  printf '#!/bin/sh\necho mine\n' > "$hook"
  ERR=$(run_init 2>&1)
  STATUS=$?
  assert_refused
  assert_contains "$ERR" "pre-push"
  assert_eq "$(sed -n 2p "$hook")" "echo mine"
}

test_init_changes_nothing_in_the_repo_when_learning_cannot_be_created() {
  printf 'a file, not a folder\n' > "$SANDBOX/blocker"
  WHETSTONE_LEARNING_DIR="$SANDBOX/blocker/learning"
  before=$(snapshot)
  ERR=$(run_init 2>&1)
  STATUS=$?
  assert_refused
  assert_eq "$(snapshot)" "$before"
}

test_init_works_when_msys_path_conversion_is_off() {
  MSYS_NO_PATHCONV=1
  export MSYS_NO_PATHCONV
  run_init >/dev/null
  STATUS=$?
  assert_ok
  assert_file "$WHETSTONE_LEARNING_DIR/repos/work.json"
}

test_nothing_whetstone_creates_appears_in_git_status() {
  run_init >/dev/null
  commit "work"
  run_approve record >/dev/null
  assert_eq "$(git status --porcelain --untracked-files=all)" ""
}

test_init_from_a_linked_worktree_guards_pushes_from_every_worktree() {
  git worktree add -q --detach "$SANDBOX/practice"
  cd "$SANDBOX/practice" || exit 1
  run_init >/dev/null
  cd "$WORK" || exit 1
  commit "ai work"
  push origin main
  assert_refused
  assert_file "$WHETSTONE_LEARNING_DIR/repos/work.json"
}

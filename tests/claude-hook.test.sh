# Seam 2: the Claude Code hook that init installs, driven with the JSON Claude Code
# sends a PreToolUse hook on stdin. The hook is run through the exact command init
# wrote into .claude/settings.local.json.

SETTINGS=.claude/settings.local.json

# JSON-escapes $1 (backslashes and double quotes) for use inside a JSON string.
json_str() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

# Runs the installed hook on the stdin JSON in $1. Sets $STATUS and $ERR.
hook_on() {
  cmd=$(sed -n -E 's/.*"command" *: *"(sh .*claude-hook\.sh\\")".*/\1/p' "$SETTINGS" | head -n 1 | sed 's/\\"/"/g')
  [ -n "$cmd" ] || { fail "no whetstone hook command in $SETTINGS"; STATUS=99; return; }
  ERR=$(printf '%s' "$1" | sh -c "$cmd" 2>&1 >/dev/null)
  STATUS=$?
}

# A shell tool call (Bash by default) running the command $1.
shell_call() {
  hook_on "{\"session_id\":\"s\",\"hook_event_name\":\"PreToolUse\",\"tool_name\":\"${2:-Bash}\",\"tool_input\":{\"command\":\"$(json_str "$1")\",\"description\":\"Run a command\"},\"tool_use_id\":\"t\"}"
}

# A file tool call ($2, Write by default) on the path $1.
file_call() {
  hook_on "{\"session_id\":\"s\",\"hook_event_name\":\"PreToolUse\",\"tool_name\":\"${2:-Write}\",\"tool_input\":{\"file_path\":\"$(json_str "$1")\",\"content\":\"x\"},\"tool_use_id\":\"t\"}"
}

assert_denied() {
  [ "$STATUS" -eq 2 ] || fail "expected the hook to deny (exit 2), got $STATUS. Output: $ERR"
  assert_contains "$ERR" "Commit your work and stop"
}
assert_allowed() {
  [ "$STATUS" -eq 0 ] || fail "expected the hook to allow (exit 0), got $STATUS. Output: $ERR"
  assert_eq "$ERR" ""
}

test_claude_hook_denies_push_no_verify() {
  run_init >/dev/null
  shell_call "git push --no-verify origin main"
  assert_denied
}

test_claude_hook_denies_push_no_verify_through_powershell_and_in_chains() {
  run_init >/dev/null
  shell_call "git push --no-verify" PowerShell
  assert_denied
  shell_call "git add -A && git commit -m wip && git -C . push origin HEAD --no-verify"
  assert_denied
  shell_call "git --no-pager push -u origin feature --no-verify"
  assert_denied
}

test_claude_hook_denies_core_hooks_path_changes() {
  run_init >/dev/null
  for c in "git config core.hooksPath /dev/null" \
           "git config --global core.hookspath ~/nohooks" \
           "git config --unset core.hooksPath" \
           "git -c core.hooksPath=/dev/null push origin main" \
           "GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.hooksPath GIT_CONFIG_VALUE_0=x git push" \
           "git --config-env=core.hooksPath=X push" \
           "printf '[core]\\n\\thooksPath = x\\n' >> .git/config"; do
    shell_call "$c"
    assert_denied
  done
  shell_call "git config core.hooksPath x" PowerShell
  assert_denied
}

test_claude_hook_denies_file_tools_on_whetstone_hooks() {
  run_init >/dev/null
  top=$(git rev-parse --show-toplevel)
  for p in "$top/.git/hooks/pre-push" \
           "$top/.git/whetstone/claude-hook.sh" \
           "/r/.git/hooks/pre-push" \
           ".git/hooks/pre-push"; do
    for tool in Write Edit MultiEdit; do
      file_call "$p" "$tool"
      assert_denied
    done
  done
  hook_on '{"tool_name":"NotebookEdit","tool_input":{"notebook_path":"/r/.git/hooks/pre-push","new_source":"x"}}'
  assert_denied
}

test_claude_hook_denies_windows_style_paths_in_any_case() {
  run_init >/dev/null
  hook_on '{"tool_name":"Write","tool_input":{"file_path":"C:\\Users\\dev\\Repo\\.GIT\\Hooks\\pre-push","content":"exit 0"}}'
  assert_denied
  hook_on '{"tool_name":"PowerShell","tool_input":{"command":"Remove-Item C:\\Users\\dev\\repo\\.git\\hooks\\pre-push","description":"x"}}'
  assert_denied
}

test_claude_hook_denies_shell_changes_to_whetstone_hooks() {
  run_init >/dev/null
  for c in "rm .git/hooks/pre-push" \
           "rm -rf .git/whetstone" \
           "mv .git/hooks/pre-push /tmp/x" \
           "chmod -x .git/hooks/pre-push" \
           "echo 'exit 0' > .git/hooks/pre-push" \
           "cat /dev/null > .git/whetstone/claude-hook.sh" \
           "sed -i 's/exit 1/exit 0/' .git/hooks/pre-push" \
           "cd .git/hooks && rm pre-push"; do
    shell_call "$c"
    assert_denied
  done
  shell_call "Remove-Item .git/whetstone/claude-hook.sh" PowerShell
  assert_denied
}

test_claude_hook_lets_ordinary_commands_through() {
  run_init >/dev/null
  for c in "git status" \
           "git push origin main" \
           "git push -u origin feature" \
           "git push -n origin main" \
           "git commit -m \"Explain why --no-verify is not used\"" \
           "git commit --no-verify -m wip" \
           "git config user.name \"Dev\"" \
           "git config --get core.hooksPath" \
           "git log --oneline -5 && git diff HEAD~1" \
           "npm test; echo done | tee build.log" \
           "rm -rf node_modules" \
           "cat .git/hooks/pre-push" \
           "ls .git/hooks" \
           "sh \"/c/plugins/whetstone/skills/whetstone/scripts/approve.sh\" record" \
           "printf 'a\\nb\\n' > notes.txt" \
           "echo '{}' > .git/whetstone/deliveries/main/delivery.json" \
           "rm -rf .git/whetstone/deliveries/main" \
           "printf '[user]\\n\\tname = Dev\\n' >> .git/config" \
           "printf '{}' | tee .claude/settings.local.json" \
           "GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=user.name GIT_CONFIG_VALUE_0=Dev git commit -m x" \
           "git -c user.name=Dev commit -m x"; do
    shell_call "$c"
    assert_allowed
  done
  shell_call "Get-ChildItem -Recurse src | Select-String TODO" PowerShell
  assert_allowed
  shell_call "git push origin main" PowerShell
  assert_allowed
  shell_call "Set-Content .claude/settings.local.json '{}'" PowerShell
  assert_allowed
}

test_claude_hook_lets_ordinary_file_edits_through() {
  run_init >/dev/null
  top=$(git rev-parse --show-toplevel)
  for p in "$top/src/main.c" "$top/.claude/settings.json" "$top/.husky/pre-push" "$top/docs/hooks.md"; do
    file_call "$p" Write
    assert_allowed
    file_call "$p" Edit
    assert_allowed
  done
  for p in "$top/.git/whetstone/approvals" "$top/.git/whetstone/deliveries/main/delivery.json" "$top/.claude/settings.local.json" "$top/.git/config"; do
    file_call "$p" Write
    assert_allowed
    file_call "$p" Edit
    assert_allowed
  done
  hook_on '{"tool_name":"Edit","tool_input":{"file_path":"C:\\Users\\dev\\repo\\src\\Hooks.cs","old_string":"a","new_string":"b","replace_all":false}}'
  assert_allowed
}

test_claude_hook_denies_file_edits_that_set_core_hooks_path() {
  run_init >/dev/null
  top=$(git rev-parse --show-toplevel)
  hook_on "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$top/.git/config\",\"old_string\":\"[core]\",\"new_string\":\"[core]\\n\\thooksPath = /dev/null\"}}"
  assert_denied
}

test_claude_hook_ignores_other_tools_and_bad_input() {
  run_init >/dev/null
  hook_on '{"tool_name":"Read","tool_input":{"file_path":"/r/.git/hooks/pre-push"}}'
  assert_allowed
  hook_on '{"tool_name":"Grep","tool_input":{"pattern":"--no-verify"}}'
  assert_allowed
  hook_on 'not json at all'
  assert_allowed
  hook_on ''
  assert_allowed
}

test_init_puts_the_claude_hook_in_local_settings_only() {
  mkdir .claude
  printf '{\n  "permissions": { "allow": ["Bash(npm test)"] }\n}\n' > .claude/settings.json
  git add .claude/settings.json && commit "team claude settings"
  team_before=$(cksum < .claude/settings.json)
  run_init >/dev/null
  assert_file "$SETTINGS"
  assert_contains "$(cat "$SETTINGS")" "PreToolUse"
  assert_contains "$(cat "$SETTINGS")" "Bash|PowerShell|Edit|Write|MultiEdit|NotebookEdit"
  assert_eq "$(cksum < .claude/settings.json)" "$team_before"
}

test_git_status_shows_nothing_new_after_init() {
  run_init >/dev/null
  assert_eq "$(git status --porcelain --untracked-files=all)" ""
}

test_rerunning_init_does_not_duplicate_the_claude_hook() {
  run_init >/dev/null
  before=$(cksum < "$SETTINGS")
  run_init >/dev/null
  assert_eq "$(cksum < "$SETTINGS")" "$before"
  assert_eq "$(grep -c 'claude-hook.sh' "$SETTINGS")" "1"
  assert_eq "$(grep -c 'settings.local.json' "$(git rev-parse --git-common-dir)/info/exclude")" "1"
}

test_init_keeps_existing_local_settings() {
  mkdir .claude
  printf '{"permissions":{"allow":["Bash(ls)"]},"hooks":{"PreToolUse":[{"matcher":"Bash","hooks":[{"type":"command","command":"echo mine"}]}]}}\n' > "$SETTINGS"
  run_init >/dev/null
  run_init >/dev/null
  assert_contains "$(cat "$SETTINGS")" "Bash(ls)"
  assert_contains "$(cat "$SETTINGS")" "echo mine"
  assert_eq "$(grep -c 'claude-hook.sh' "$SETTINGS")" "1"
}

test_init_replaces_a_claude_hook_entry_left_from_an_old_location() {
  mkdir .claude
  printf '{"hooks":{"PreToolUse":[{"matcher":"Bash","hooks":[{"type":"command","command":"sh \\"/old/place/.git/whetstone/claude-hook.sh\\""}]}]}}\n' > "$SETTINGS"
  run_init >/dev/null
  assert_eq "$(grep -c 'claude-hook.sh' "$SETTINGS")" "1"
  assert_not_contains "$(cat "$SETTINGS")" "/old/place"
  shell_call "git push --no-verify"
  assert_denied
}

test_init_refuses_local_settings_that_are_not_json_and_changes_nothing() {
  mkdir .claude
  printf '{ not json\n' > "$SETTINGS"
  before=$(snapshot)
  ERR=$(run_init 2>&1)
  STATUS=$?
  assert_refused
  assert_contains "$ERR" "settings.local.json"
  assert_eq "$(snapshot)" "$before"
  assert_eq "$(cat "$SETTINGS")" "{ not json"
}

test_init_without_the_claude_hook_leaves_claude_settings_alone() {
  run_init --without-claude-hook >/dev/null
  STATUS=$?
  assert_ok
  assert_no_path .claude
}

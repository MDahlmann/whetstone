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

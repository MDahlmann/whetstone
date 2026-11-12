# What init.sh needs, and nothing else. Every threshold and setting the skill uses
# lives in skills/whetstone/references/settings.md.
DEFAULT_MARKER=WHETSTONE          # blank marker word offered by /whetstone init
# The personal, synced learning repo. Tests (and anyone else) override it with
# the WHETSTONE_LEARNING_DIR environment variable.
WHETSTONE_LEARNING_DIR=${WHETSTONE_LEARNING_DIR:-$HOME/learning}
# The Claude Code hook: which tools it sees (Bash and PowerShell for shell commands,
# the file tools for edits to whetstone's own files), and the .git/info/exclude line
# that keeps the uncommitted settings file out of git status.
CLAUDE_HOOK_MATCHER="Bash|PowerShell|Edit|Write|MultiEdit|NotebookEdit"
CLAUDE_HOOK_EXCLUDE=/.claude/settings.local.json

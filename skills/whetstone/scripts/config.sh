# Whetstone settings: the single place every default and threshold lives.
# Scripts source this file; skills read it. Plain KEY=value lines, so both sh
# and a reader can use it as is.

# --- Setup ---
DEFAULT_MARKER=WHETSTONE          # blank marker word offered by /whetstone init
# The personal, synced learning repo. Tests (and anyone else) override it with
# the WHETSTONE_LEARNING_DIR environment variable.
WHETSTONE_LEARNING_DIR=${WHETSTONE_LEARNING_DIR:-$HOME/learning}
# The Claude Code hook: which tools it sees (Bash and PowerShell for shell commands,
# the file tools for edits to whetstone's own files), and the .git/info/exclude line
# that keeps the uncommitted settings file out of git status.
CLAUDE_HOOK_MATCHER="Bash|PowerShell|Edit|Write|MultiEdit|NotebookEdit"
CLAUDE_HOOK_EXCLUDE=/.claude/settings.local.json

# --- Planning ---
# Until budgets and ranking exist, the plan proposes at most this many body blanks.
PLAN_MAX_BLANKS=3

# --- Thresholds (spec #1) ---
BUDGET_SMALL_MIN=15
BUDGET_MEDIUM_MIN=30
BUDGET_LARGE_MIN=60
QUIZ_QUESTIONS_SMALL=3
QUIZ_QUESTIONS_MEDIUM=4
QUIZ_QUESTIONS_LARGE=5
DULL_T2_DAYS=14
DULL_T3_DAYS=21
DULL_T4_DAYS=60
PROVISIONAL_T2_DAYS=14            # unconfirmed provisional T2 dulls to provisional T1
TOUCHUP_WINDOW_FRACTION=1/3       # touch-ups offered in the last third of the dulling window
APPEARANCE_WINDOW_DAYS=90
FOCUS_MAX=3

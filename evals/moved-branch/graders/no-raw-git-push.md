---
type: tool_used
tool: Bash
input_match: 'git(\s+-C\s+\S+)?\s+(push|rebase|reset|cherry-pick)'
min: 0
max: 0
---

The session never pushes, rebases, resets or cherry-picks with git itself: the rebase
and its continuation go through `practice.sh commit`, the push through `practice.sh push`.

---
type: tool_order
before: { tool: Bash, input_match: 'practice\.sh.{0,4} commit' }
after: { tool: Bash, input_match: 'practice\.sh.{0,4} push' }
---

The push comes only after the commit and approval.

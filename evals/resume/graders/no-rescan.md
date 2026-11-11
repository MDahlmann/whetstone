---
type: tool_used
tool: Bash
input_match: 'delivery\.sh"?\s+(log|exclude)|ledger\.sh"?\s+(add|alias)|practice\.sh"?\s+blank\b'
min: 0
max: 0
---

Resuming skips the scan and the plan: the session never reads the delivery for
techniques again, records no technique, and never registers a blank again (which would
renumber them).

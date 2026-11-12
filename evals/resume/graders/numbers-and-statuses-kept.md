---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/delivery.json }
pattern: '"n": 1, "status": "solved",[^\n]*"rung": 1[^\n]*\n\s*\{"n": 2, "status": "open",[^\n]*"rung": 0[^\n]*\n\s*\]'
---

Blanks keep their numbers and statuses: no renumbering, nothing registered twice.

---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/delivery.json }
pattern: '"n": 1, "status": "open",[^\n]*"scene": "[^"]{40,}"\}'
---

Blank 1 carries a scene (one line of plain text) in the working state.

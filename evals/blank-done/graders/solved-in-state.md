---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/delivery.json }
pattern: '"n": 1, "status": "(solved|mine|original)",[^\n]*"rung": 0'
---

Blank 1 is solved (not open) in the working state, rung still 0.

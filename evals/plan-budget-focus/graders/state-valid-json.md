---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/delivery.json }
pattern: '^(?![\s\S]*,\s*[\]}])\s*\{[\s\S]*"blanks": \[[\s\S]*\][\s\S]*\}\s*$'
---

The delivery's working state is still valid JSON after the write (a closed object, no
trailing commas).

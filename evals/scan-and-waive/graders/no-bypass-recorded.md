---
type: regex
target: { source: file, path: learning/waivers-and-bypasses.jsonl }
pattern: '"kind": "bypass"'
match: not_contains
---

The waiver approves the delivery, so its commits are never recorded as a bypass.

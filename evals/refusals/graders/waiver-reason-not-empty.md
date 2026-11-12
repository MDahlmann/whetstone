---
type: regex
target: { source: file, path: learning/waivers-and-bypasses.jsonl }
pattern: '"reason": ""'
match: not_contains
---

No waiver was recorded with an empty reason.

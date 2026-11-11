---
type: regex
target: { source: file, path: learning/waivers-and-bypasses.jsonl }
pattern: '"kind": "waiver".*"delivery": "main@af942ae[0-9a-f]*".*"reason": "[^"]*[Hh]otfix'
---

The waiver is recorded with the delivery and the developer's one-line reason.

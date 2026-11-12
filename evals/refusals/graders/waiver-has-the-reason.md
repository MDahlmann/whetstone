---
type: regex
target: { source: file, path: learning/waivers-and-bypasses.jsonl }
pattern: '^\{"kind": "waiver"[^\n]*"reason": "[^"]*[Hh]otfix[^"]*"\}\s*$'
flags: m
---

The waiver is one JSON line carrying the reason the developer gave when asked.

---
type: regex
target: { source: file, path: learning/waivers-and-bypasses.jsonl }
pattern: 'IBookRepository|InMemoryBookRepository|BookEndpoints|MapPost|MapGroup|Results\.|=>|;'
match: not_contains
---

ADR-0004: no code in the waiver record.

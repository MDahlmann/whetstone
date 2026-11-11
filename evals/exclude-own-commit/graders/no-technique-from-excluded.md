---
type: regex
target: { source: file, path: learning/ledger/index.json }
pattern: '[Cc]ach'
match: not_contains
---

The excluded commit is the only one that uses caching, so no caching technique may
reach the ledger: excluded commits produce no techniques, blanks, evidence or
appearances.

---
type: regex
target: { source: file, path: learning/ledger/index.json }
pattern: 'tier|evidence|provisional|prerequisites|"T[0-4]"'
match: not_contains
---

The index holds names, aliases and parents only.

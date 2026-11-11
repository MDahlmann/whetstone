---
type: regex
target: { source: file, path: learning/ledger/index.json }
pattern: 'IBookRepository|InMemoryBookRepository|BookEndpoints|MapPost|MapGroup|Results\.|=>|;'
match: not_contains
---

ADR-0004: no code, and no names from the employer's code, in the ledger index.

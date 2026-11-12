---
type: regex
target: { source: file, path: learning/ledger/index.json }
pattern: '^[^{]*\{[^{]*(\{"name"[^{]*){4}$'
---

Before the developer has answered, the session adds nothing to the ledger: the index
still holds exactly the fixture's four entries.

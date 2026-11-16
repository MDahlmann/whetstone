---
type: regex
target: { source: file, path: learning/ledger/asp-net-core/request-validation-in-asp-net-core.json }
pattern: '"evidence": \[\s*\{"date": "\d{4}-\d{2}-\d{2}", "kind": "freehand", "repo": "[^"]+", "delivery": "main@af942ae[0-9a-f]*", "rung": 0\}\s*\]'
---

Exactly one evidence item, freehand at rung 0, with no code and no path in it.

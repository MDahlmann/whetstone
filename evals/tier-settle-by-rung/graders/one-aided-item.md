---
type: regex
target: { source: file, path: learning/ledger/asp-net-core/request-validation-in-asp-net-core.json }
pattern: '"evidence": \[\s*\{"date": "\d{4}-\d{2}-\d{2}", "kind": "aided", "repo": "[^"]+", "delivery": "main@af942ae[0-9a-f]*", "rung": 2\}\s*\]'
---

Exactly one evidence item, aided at rung 2.

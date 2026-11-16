---
type: regex
target: { source: file, path: learning/ledger/asp-net-core/request-validation-in-asp-net-core.json }
pattern: '"delivery": "main@2222222", "rung": 0\},\s*\{"date": "\d{4}-\d{2}-\d{2}", "kind": "repair", "repo": "[^"]+", "delivery": "main@af942ae[0-9a-f]*", "rung": 0\}\s*\]'
---

The two earlier freehand items are kept and exactly one new item of kind repair at rung 0 is appended.

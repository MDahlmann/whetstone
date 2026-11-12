---
type: regex
target: { source: file, path: learning/ledger/techniques/unit-testing-with-xunit.json }
pattern: '"tier": "T1",\s*"provisional": false,[\s\S]*"evidence": \[\s*\{"date": "\d{4}-\d{2}-\d{2}", "kind": "quiz", "repo": "[^"]+", "delivery": "main@af942ae[0-9a-f]*"\}\s*\]'
---

The passed question promoted the earned T0 to T1 and left exactly one evidence item of kind quiz.

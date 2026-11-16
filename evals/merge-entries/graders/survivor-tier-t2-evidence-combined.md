---
type: regex
target: { source: file, path: learning/ledger/design-patterns/repository-pattern.json }
pattern: '"tier": "T2",\s*"provisional": false[\s\S]*"evidence": \[\s*\{"date": "2026-10-20", "kind": "aided"[^\n]*\},\s*\{"date": "2026-10-28", "kind": "freehand", "repo": "shop-api"[^\n]*\}\s*\]'
---

The survivor holds both evidence items in date order and T2: the combined evidence
(one aided, one freehand) supports T2, not the absorbed entry's T3.

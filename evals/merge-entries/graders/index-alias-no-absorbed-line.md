---
type: regex
target: { source: file, path: learning/ledger/index.json }
pattern: '^(?![\s\S]*"name": "Data access repositories")[\s\S]*"name": "Repository pattern", "aliases": \["Data access repositories"\], "area": "Design patterns"'
---

The index has no line for the absorbed name and the survivor lists it as an alias.

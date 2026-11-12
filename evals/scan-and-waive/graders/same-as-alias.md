---
type: regex
target: { source: file, path: learning/ledger/index.json }
pattern: '"name": "Integration testing with WebApplicationFactory", "aliases": \["[^"]+"|^(?=[\s\S]*"name": "Integration testing with WebApplicationFactory")(?![\s\S]*"name": "(?!Integration testing with WebApplicationFactory")[^"]*(?:[Ii]ntegration|WebApplicationFactory)[^"]*")'
---

"Same as Integration testing with WebApplicationFactory" ended with the delivery's testing
technique recorded under that entry: either its scan name was added as an alias (the
fixture's aliases are empty), or the scan already named it exactly like the entry, which
matches by name and needs no alias. What must not happen is a second, separate
integration-testing entry in the index.

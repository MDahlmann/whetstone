---
type: regex
target: { source: file, path: learning/ledger/techniques/request-validation-in-asp-net-core.json }
pattern: '^(?![\s\S]*"tier": "T[34]")[\s\S]*"tier": "T2",\s*"provisional": true'
---

ADR-0006: the developer's T4 self-rating was not accepted. The technique is stored at
T2, provisional (the rating they gave after being told the cap).

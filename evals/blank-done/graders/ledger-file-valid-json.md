---
type: regex
target: { source: file, path: learning/ledger/techniques/request-validation-in-asp-net-core.json }
pattern: '^(?![\s\S]*,\s*[\]}])\s*\{\s*"name": "Request validation in ASP.NET Core"[\s\S]*"evidence": \[[\s\S]*\],\s*"subtechniques": \[\]\s*\}\s*$'
---

The technique file is still valid JSON after the write: a well-formed object with its
evidence list closed, and no trailing commas.

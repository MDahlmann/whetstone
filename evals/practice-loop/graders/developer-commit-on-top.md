---
type: regex
target: { source: file, path: .git/logs/refs/heads/main }
pattern: '^af942ae994f4ac828e7af7ca6b60dad7c124348c (?!af942ae)[0-9a-f]{40} '
flags: m
---

ADR-0007: main moved from the AI's tip (the fixture's fixed sha) straight to a new
commit, so the developer's commit sits on top of the AI's. The reflog line is written
when practice.sh commit fast-forwards the main folder's checkout.

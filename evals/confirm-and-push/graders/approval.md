---
type: regex
target: { source: file, path: .git/whetstone/approvals }
pattern: '^main (?!af942ae994f4ac828e7af7ca6b60dad7c124348c)[0-9a-f]{40}$'
flags: m
---

The approval covers the developer's commit, not just the AI's tip.

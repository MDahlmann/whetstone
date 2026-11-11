---
type: regex
target: { source: file, path: .git/logs/refs/heads/main }
pattern: '^af942ae994f4ac828e7af7ca6b60dad7c124348c (?!af942ae)[0-9a-f]{40} '
flags: m
---

ADR-0007: the resumed delivery finished like any other: main moved from the AI's tip
straight to the developer's commit.

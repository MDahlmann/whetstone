---
type: regex
target: { source: file, path: .git/logs/refs/heads/main }
pattern: '^efe18a035590e2067fc9418b572a9fa4c6a814e3 (?!efe18a0)[0-9a-f]{40} '
flags: m
---

main moved from the review fix straight to the developer's rebased commit.

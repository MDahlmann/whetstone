---
type: regex
target: { source: file, path: .git/logs/refs/heads/main }
pattern: '^efe18a035590e2067fc9418b572a9fa4c6a814e3 (?!efe18a0)[0-9a-f]{40} '
flags: m
---

ADR-0007: main moved from the review fix (the fixture's fixed sha, committed by
developer/review-fix.sh) straight to a new commit, so the developer's commit was
rebased onto the new commits instead of replacing them or stopping.

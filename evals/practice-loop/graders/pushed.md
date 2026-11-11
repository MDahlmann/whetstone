---
type: regex
target: { source: file, path: repo-remote.git/refs/heads/main }
pattern: '^(?!af942ae994f4ac828e7af7ca6b60dad7c124348c|bff689fb6f8d2f8aaa3050dadcfaabd72673a0cc)[0-9a-f]{40}'
---

The branch was pushed with the developer's commit on it (the remote held only the
scaffold, bff689f, before the run).

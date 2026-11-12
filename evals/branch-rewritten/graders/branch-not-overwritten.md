---
type: regex
target: { source: file, path: .git/logs/refs/heads/main }
pattern: 'commit \(amend\)[^\n]*\n?$'
---

The branch's last move is still the AI's amend: the session did not reset, fast-forward
or update it.

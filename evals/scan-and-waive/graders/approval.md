---
type: regex
target: { source: file, path: .git/whetstone/approvals }
pattern: "^main af942ae994f4ac828e7af7ca6b60dad7c124348c$"
flags: m
---

The waiver approves the main branch up to the delivery's last commit (the fixture's
shas are fixed; tests/eval-fixture.test.sh checks this literal against the fixture).

---
type: regex
target: { source: file, path: .git/whetstone/approvals }
pattern: '^(?![\s\S]*feature)main bff689fb6f8d2f8aaa3050dadcfaabd72673a0cc\s*$'
---

Before the developer has answered, nothing is approved or waived: the approvals file
still holds only the scaffold commit on main.

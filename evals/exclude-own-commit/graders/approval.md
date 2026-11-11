---
type: regex
target: { source: file, path: .git/whetstone/approvals }
pattern: "^main 51eac73a7d99f8332b965033a00f009800054af1$"
flags: m
---

The waiver approves the whole delivery up to its tip, the developer's own commit
included: excluded commits stay part of the delivery and push with it.

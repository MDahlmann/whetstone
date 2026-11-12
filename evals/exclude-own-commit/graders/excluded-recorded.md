---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/delivery.json }
pattern: '"excluded"\s*:\s*\[\s*"51eac73a7d99f8332b965033a00f009800054af1"\s*\]'
---

The developer's own commit ("wip title cache", the fixture's fixed sha) is recorded
as excluded, and only it, in the delivery's working state.

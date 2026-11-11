---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/excluded }
pattern: '^51eac73a7d99f8332b965033a00f009800054af1\r?$'
flags: m
---

The developer's own commit ("wip title cache", the fixture's fixed sha) is recorded
as excluded, through `delivery.sh exclude`.

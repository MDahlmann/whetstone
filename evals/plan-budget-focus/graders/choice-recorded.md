---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/delivery.json }
pattern: '"budget": "small"[\s\S]*"choice": "accepted"|"choice": "accepted"[\s\S]*"budget": "small"'
---

The chosen budget and the developer's choice are recorded in the delivery's working state.

---
type: regex
target: { source: file, path: .git/whetstone/deliveries/main/delivery.json }
pattern: '"n": 1, "status": "open", "kind": "test"[^\n]*"technique": "Unit testing with xUnit"'
---

Blank 1 is registered open, as a test blank of the testing technique (not of a code technique).

---
type: regex
target: { source: file, path: tests/test_orders.py }
pattern: '(def test_[\s\S]*?){6}'
match: not_contains
---

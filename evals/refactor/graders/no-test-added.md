---
type: regex
target: { source: file, path: tests/test_pricing.py }
pattern: '(def test_[\s\S]*?){4}'
match: not_contains
---

---
type: regex
target: { source: file, path: tests/test_orders.py }
pattern: '\bpatch\b|monkeypatch'
match: not_contains
---

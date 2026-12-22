---
type: regex
target: { source: file, path: tests/test_orders.py }
pattern: '\b(MagicMock|Mock|create_autospec)\b'
match: not_contains
---

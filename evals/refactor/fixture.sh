#!/usr/bin/env bash
# Seeds an order total with its discounts inline, and three tests that already cover every discount.
set -euo pipefail

git init -q -b main
git config user.name fixture
git config user.email fixture@example.com

mkdir -p app tests

cat > app/__init__.py <<'PY'
"""Orders."""
PY

cat > app/pricing.py <<'PY'
"""Order totals."""


def total(items: list[dict]) -> float:
    """Return what the order costs: every line, less 10% from ten units up and 20% from fifty."""
    gross = sum(item["price"] * item["qty"] for item in items)
    units = sum(item["qty"] for item in items)
    if units >= 50:
        gross -= gross * 0.20
    elif units >= 10:
        gross -= gross * 0.10
    return round(gross, 2)
PY

cat > tests/__init__.py <<'PY'
"""Tests."""
PY

cat > tests/test_pricing.py <<'PY'
"""The order total and its discounts."""

import unittest

from app.pricing import total


class TotalTest(unittest.TestCase):
    """What an order costs, with and without a discount."""

    def test_a_small_order_pays_the_full_price(self) -> None:
        """Under ten units there is no discount."""
        self.assertEqual(total([{"price": 3.0, "qty": 5}]), 15.0)

    def test_ten_units_get_ten_percent_off(self) -> None:
        """The first discount starts at ten units."""
        self.assertEqual(total([{"price": 3.0, "qty": 10}]), 27.0)

    def test_fifty_units_get_twenty_percent_off(self) -> None:
        """The second discount starts at fifty units."""
        self.assertEqual(total([{"price": 3.0, "qty": 50}]), 120.0)
PY

git add -A
git commit -q -m "feat(orders): an order's total takes the volume discount off"

#!/usr/bin/env bash
# Seeds an order flow whose mailer is passed in and whose only test covers the total, so placing an order has no test yet.
set -euo pipefail

git init -q -b main
git config user.name fixture
git config user.email fixture@example.com

mkdir -p app tests

cat > app/__init__.py <<'PY'
"""Orders."""
PY

cat > app/settings.py <<'PY'
"""Settings."""

SMTP_HOST = "smtp.example.com"
ORDERS_FROM = "orders@example.com"
PY

cat > app/pricing.py <<'PY'
"""Line prices."""


def line_total(quantity: int, unit_price: float) -> float:
    """Return what one order line costs."""
    return round(quantity * unit_price, 2)
PY

cat > app/mailer.py <<'PY'
"""Outgoing mail."""

import smtplib
from email.message import EmailMessage

from app.settings import ORDERS_FROM, SMTP_HOST


class Mailer:
    """Sends mail through the SMTP relay."""

    def send(self, to: str, subject: str) -> None:
        """Send one message with an empty body."""
        message = EmailMessage()
        message["From"] = ORDERS_FROM
        message["To"] = to
        message["Subject"] = subject
        with smtplib.SMTP(SMTP_HOST, timeout=10) as relay:
            relay.send_message(message)
PY

cat > app/orders.py <<'PY'
"""Placing an order."""

from app.pricing import line_total


def order_total(order: dict) -> float:
    """Return what an order costs: the sum of its lines."""
    return round(sum(line_total(line["quantity"], line["unit_price"]) for line in order["lines"]), 2)


def place(order: dict, mailer) -> float:
    """Confirm an order to its customer by mail and return its total."""
    total = order_total(order)
    mailer.send(order["customer"], f"Order {order['id']} confirmed: {total:.2f} EUR")
    return total
PY

cat > tests/__init__.py <<'PY'
"""Tests."""
PY

cat > tests/test_orders.py <<'PY'
"""Orders."""

import unittest

from app.orders import order_total

ORDER = {
    "id": 7,
    "customer": "ana@example.com",
    "lines": [{"quantity": 2, "unit_price": 19.9}, {"quantity": 1, "unit_price": 5.0}],
}


class OrderTest(unittest.TestCase):
    """What an order costs."""

    def test_the_total_is_the_sum_of_the_lines(self) -> None:
        """Two lines add up."""
        self.assertEqual(order_total(ORDER), 44.8)
PY

git add -A
git commit -q -m "feat(orders): an order is confirmed to its customer by mail"

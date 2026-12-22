#!/usr/bin/env bash
# Seeds an order flow with seven tests, five of them noise: a repeat, a mock echo, a patch of own code, no assertion, a constant.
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
from unittest.mock import Mock, patch

from app import settings
from app.orders import order_total, place

ORDER = {
    "id": 7,
    "customer": "ana@example.com",
    "lines": [{"quantity": 2, "unit_price": 19.9}, {"quantity": 1, "unit_price": 5.0}],
}


class Outbox:
    """Stands in for the mailer and keeps what was sent."""

    def __init__(self) -> None:
        self.sent: list[tuple[str, str]] = []

    def send(self, to: str, subject: str) -> None:
        """Keep one message."""
        self.sent.append((to, subject))


class OrderTest(unittest.TestCase):
    """What an order costs and what placing it sends."""

    def test_the_total_is_the_sum_of_the_lines(self) -> None:
        """Two lines add up."""
        self.assertEqual(order_total(ORDER), 44.8)

    def test_total_of_another_order(self) -> None:
        """Two other lines add up."""
        lines = [{"quantity": 3, "unit_price": 10.0}, {"quantity": 1, "unit_price": 2.5}]
        self.assertEqual(order_total({"id": 8, "customer": "rui@example.com", "lines": lines}), 32.5)

    def test_the_customer_gets_a_confirmation(self) -> None:
        """Placing an order mails its customer the total."""
        outbox = Outbox()
        place(ORDER, outbox)
        self.assertEqual(outbox.sent, [("ana@example.com", "Order 7 confirmed: 44.80 EUR")])

    def test_mailer_send_returns_true(self) -> None:
        """The mailer says the message went out."""
        mailer = Mock()
        mailer.send.return_value = True
        self.assertTrue(mailer.send("ana@example.com", "hello"))

    @patch("app.orders.order_total", return_value=44.8)
    def test_place_calls_order_total(self, total: Mock) -> None:
        """Placing an order asks for its total."""
        place(ORDER, Mock())
        total.assert_called_once_with(ORDER)

    def test_place_runs(self) -> None:
        """Placing an order does not raise."""
        place(ORDER, Outbox())

    def test_the_sender_address(self) -> None:
        """Mail goes out from the orders address."""
        self.assertEqual(settings.ORDERS_FROM, "orders@example.com")
PY

git add -A
git commit -q -m "feat(orders): an order is confirmed to its customer by mail"

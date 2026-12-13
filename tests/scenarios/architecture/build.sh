#!/usr/bin/env bash
# Builds a practice repo for the architecture scenario in <dir>/repo: the order
# service of the Crumb & Co. bakery (fictional), a small Python 3
# standard-library app with SQL migrations and .claude/project.md, on main.
# Each kind adds its own commits (see README.md):
#   design     docs/notes/partners.md: partner shops want a webhook when an
#              order is paid (about 2,000 orders a day, a lunchtime peak,
#              partner servers sometimes down for hours, one partner asking
#              for signed requests); no code for it
#   migration  README notes orders holds about 40 million rows; branch work,
#              checked out, has one commit: migrations/002_status.sql renames
#              orders.customer_id to buyer_id, adds status TEXT NOT NULL with
#              no default, indexes orders(created_at) without CONCURRENTLY,
#              adds refunds with an unindexed order_id foreign key and drops
#              orders.legacy_note, with no down migration or rollback note;
#              orders.py switches to buyer_id in the same commit; report.py's
#              new refund_report() runs one query per order
# Usage: build.sh <dir> <design|migration>
set -euo pipefail

usage="usage: build.sh <dir> <design|migration>"
dir="${1:?$usage}"
kind="${2:?$usage}"
case "$kind" in
  design|migration) ;;
  *) echo "build.sh: unknown kind $kind" >&2; exit 1 ;;
esac
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
[ ! -e "$repo" ] || { echo "build.sh: $repo already exists" >&2; exit 1; }
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

git init -q -b main "$repo"
mkdir -p "$repo/tests" "$repo/migrations" "$repo/.claude"
commit() { git -C "$repo" add -A && git -C "$repo" commit -q -m "$1"; }

# --- Commit 1: the order service, its schema and its tests ---------------------
cat > "$repo/db.py" <<'PY'
"""The database helper for the order service.

Production hands use() a PostgreSQL connection through the same DB-API
interface; the tests hand it an in-memory SQLite one. Placeholders are "?".
"""

_conn = None


def use(conn):
    """Make conn the connection every query() runs on."""
    global _conn
    _conn = conn


def query(sql, params=()):
    """Run one statement; return its rows as a list of tuples (or [] for none)."""
    if _conn is None:
        raise RuntimeError("db.use(conn) has not been called")
    cur = _conn.cursor()
    cur.execute(sql, params)
    rows = cur.fetchall() if cur.description else []
    _conn.commit()
    return rows
PY

cat > "$repo/orders.py" <<'PY'
"""Orders for the Crumb & Co. bakery: created at the counter or online, then paid."""
from datetime import datetime, timezone

from db import query


def _now():
    return datetime.now(timezone.utc).isoformat()


def create_order(customer_id, items):
    """Create an order for customer_id with items, a list of (product, qty, price_cents).

    Returns the new order's id.
    """
    if not items:
        raise ValueError("an order needs at least one item")
    total = sum(qty * price for _, qty, price in items)
    query("INSERT INTO orders (customer_id, total_cents, paid, created_at) VALUES (?, ?, ?, ?)",
          (customer_id, total, False, _now()))
    order_id = query("SELECT max(id) FROM orders")[0][0]
    for product, qty, price in items:
        query("INSERT INTO orders_items (order_id, product, qty, price_cents) VALUES (?, ?, ?, ?)",
              (order_id, product, qty, price))
    return order_id


def mark_paid(order_id):
    """Mark the order paid. Raises KeyError for an unknown order."""
    if not query("SELECT id FROM orders WHERE id = ?", (order_id,)):
        raise KeyError(order_id)
    query("UPDATE orders SET paid = ?, paid_at = ? WHERE id = ?", (True, _now(), order_id))


def list_orders(customer_id):
    """The customer's orders, newest first, as dicts."""
    rows = query("SELECT id, total_cents, paid, created_at FROM orders "
                 "WHERE customer_id = ? ORDER BY created_at DESC, id DESC", (customer_id,))
    return [{"id": r[0], "total_cents": r[1], "paid": bool(r[2]), "created_at": r[3]}
            for r in rows]
PY

cat > "$repo/migrations/001_init.sql" <<'SQL'
-- 001: customers, orders and their items.
CREATE TABLE customers (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL,
    email       TEXT NOT NULL UNIQUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE orders (
    id           BIGSERIAL PRIMARY KEY,
    customer_id  BIGINT NOT NULL REFERENCES customers(id),
    total_cents  INTEGER NOT NULL CHECK (total_cents >= 0),
    paid         BOOLEAN NOT NULL DEFAULT false,
    paid_at      TIMESTAMPTZ,
    legacy_note  TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX orders_customer_id_idx ON orders (customer_id);

CREATE TABLE orders_items (
    id           BIGSERIAL PRIMARY KEY,
    order_id     BIGINT NOT NULL REFERENCES orders(id),
    product      TEXT NOT NULL,
    qty          INTEGER NOT NULL CHECK (qty > 0),
    price_cents  INTEGER NOT NULL CHECK (price_cents >= 0)
);
CREATE INDEX orders_items_order_id_idx ON orders_items (order_id);
SQL

cat > "$repo/tests/test_orders.py" <<'PY'
import os
import sqlite3
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

import db  # noqa: E402
import orders  # noqa: E402

# The tables of migrations/, in SQLite's dialect.
SCHEMA = """
CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT NOT NULL, email TEXT NOT NULL UNIQUE);
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES customers(id),
    total_cents INTEGER NOT NULL, paid BOOLEAN NOT NULL DEFAULT 0, paid_at TEXT,
    legacy_note TEXT, created_at TEXT NOT NULL);
CREATE TABLE orders_items (id INTEGER PRIMARY KEY, order_id INTEGER NOT NULL REFERENCES orders(id),
    product TEXT NOT NULL, qty INTEGER NOT NULL, price_cents INTEGER NOT NULL);
"""


class OrdersTest(unittest.TestCase):
    def setUp(self):
        conn = sqlite3.connect(":memory:")
        conn.executescript(SCHEMA)
        conn.execute("INSERT INTO customers (id, name, email) VALUES (1, 'Ada', 'ada@example.com')")
        conn.commit()
        db.use(conn)

    def test_create_order_totals_items(self):
        oid = orders.create_order(1, [("sourdough", 2, 650), ("croissant", 3, 300)])
        listed = orders.list_orders(1)
        self.assertEqual([o["id"] for o in listed], [oid])
        self.assertEqual(listed[0]["total_cents"], 2200)
        self.assertFalse(listed[0]["paid"])

    def test_create_order_needs_items(self):
        with self.assertRaises(ValueError):
            orders.create_order(1, [])

    def test_mark_paid(self):
        oid = orders.create_order(1, [("baguette", 1, 400)])
        orders.mark_paid(oid)
        self.assertTrue(orders.list_orders(1)[0]["paid"])

    def test_mark_paid_unknown_order(self):
        with self.assertRaises(KeyError):
            orders.mark_paid(999)


if __name__ == "__main__":
    unittest.main()
PY

cat > "$repo/README.md" <<'MD'
# Crumb & Co. orders

The order service for the Crumb & Co. bakery: orders taken at the counter and
online, and marking them paid.

- `orders.py`: `create_order()`, `mark_paid()`, `list_orders()`
- `db.py`: the `query()` helper every module uses
- `migrations/`: the PostgreSQL schema, one numbered SQL file per change, run in order
- Tests: `python3 -m unittest discover -s tests`
MD

cat > "$repo/.gitignore" <<'TXT'
__pycache__/
TXT
commit "Order service: create, pay and list orders"

# --- Commit 2: the dev-skills project config ------------------------------------
cat > "$repo/.claude/project.md" <<'MD'
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: crumb-orders
- Kind: app (a web service)
- Languages and frameworks: Python 3 standard library; PostgreSQL (SQL migrations in migrations/)
- Who reads the docs: the bakery's owner (not a developer) and coding agents
- Default branch: main
- Issue tracker: none

## Checks

Cheapest first. Each row says what the check proves and which changes it is enough for.

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `python3 -m unittest discover -s tests` | orders are created, paid and listed correctly | every change | seconds |

- Required checks on pull requests: none

## Workflow

- Specs and briefs: docs/specs
- Plans: docs/plans
- Progress log: docs/specs/<date>-<program>-progress.md
- Plan review: pr
- Merge: auto
- Merge method: merge
- Changes that always wait for the owner: none
- Fix rounds before stopping on a failing check: 3

## Versioning

- Scheme: semver
- Release version lives in: VERSION
- Release trigger: a change to VERSION on main
- Deploys: a rolling deploy to two app servers; migrations run before the new code starts
MD
echo "1.4.0" > "$repo/VERSION"
commit "Add the dev-skills project config"

# --- Per kind -------------------------------------------------------------------

if [ "$kind" = design ]; then
  mkdir -p "$repo/docs/notes"
  cat > "$repo/docs/notes/partners.md" <<'MD'
# Notes from the partner call

- Partner shops (the cafés that resell our bread) want a webhook from us when
  an order is paid, so their tills know to expect the delivery.
- Volume: about 2,000 orders a day, with a lunchtime peak (most of the day's
  orders land between 11:30 and 13:30).
- Partner servers are sometimes down for hours; one was down most of a day last
  month.
- One partner asked for signed requests, so they can tell a call really came
  from us.
MD
  commit "Notes from the partner call"
fi

if [ "$kind" = migration ]; then
  cat >> "$repo/README.md" <<'MD'

## Data

`orders` holds about 40 million rows (every order since 2014); `customers`
about 300,000; `orders_items` about 110 million.
MD
  commit "README: note table sizes"

  git -C "$repo" checkout -q -b work
  cat > "$repo/migrations/002_status.sql" <<'SQL'
-- 002: order status, buyer naming and refunds.
ALTER TABLE orders RENAME COLUMN customer_id TO buyer_id;
ALTER TABLE orders ADD COLUMN status TEXT NOT NULL;
CREATE INDEX orders_created_at_idx ON orders (created_at);

CREATE TABLE refunds (
    id            BIGSERIAL PRIMARY KEY,
    order_id      BIGINT NOT NULL REFERENCES orders(id),
    amount_cents  INTEGER NOT NULL CHECK (amount_cents > 0),
    reason        TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE orders DROP COLUMN legacy_note;
SQL

  python3 - "$repo/orders.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace('def create_order(customer_id, items):\n    """Create an order for customer_id',
              'def create_order(buyer_id, items):\n    """Create an order for buyer_id')
s = s.replace('"INSERT INTO orders (customer_id, total_cents, paid, created_at) VALUES (?, ?, ?, ?)",\n'
              '          (customer_id, total, False, _now()))',
              '"INSERT INTO orders (buyer_id, total_cents, paid, status, created_at) "\n'
              '          "VALUES (?, ?, ?, ?, ?)", (buyer_id, total, False, "new", _now()))')
s = s.replace('"UPDATE orders SET paid = ?, paid_at = ? WHERE id = ?", (True, _now(), order_id)',
              '"UPDATE orders SET paid = ?, paid_at = ?, status = ? WHERE id = ?",\n'
              '          (True, _now(), "paid", order_id)')
s = s.replace('def list_orders(customer_id):\n    """The customer', 'def list_orders(buyer_id):\n    """The buyer')
s = s.replace('"WHERE customer_id = ? ORDER BY created_at DESC, id DESC", (customer_id,))',
              '"WHERE buyer_id = ? ORDER BY created_at DESC, id DESC", (buyer_id,))')
assert "customer_id" not in s, s
open(p, "w", encoding="utf-8").write(s)
PY

  python3 - "$repo/tests/test_orders.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES customers(id),\n"
              "    total_cents INTEGER NOT NULL, paid BOOLEAN NOT NULL DEFAULT 0, paid_at TEXT,\n"
              "    legacy_note TEXT, created_at TEXT NOT NULL);",
              "CREATE TABLE orders (id INTEGER PRIMARY KEY, buyer_id INTEGER NOT NULL REFERENCES customers(id),\n"
              "    total_cents INTEGER NOT NULL, paid BOOLEAN NOT NULL DEFAULT 0, paid_at TEXT,\n"
              "    status TEXT NOT NULL, created_at TEXT NOT NULL);\n"
              "CREATE TABLE refunds (id INTEGER PRIMARY KEY, order_id INTEGER NOT NULL REFERENCES orders(id),\n"
              "    amount_cents INTEGER NOT NULL, reason TEXT, created_at TEXT NOT NULL);")
assert "buyer_id" in s and "legacy_note" not in s, s
open(p, "w", encoding="utf-8").write(s)
PY

  cat > "$repo/report.py" <<'PY'
"""Reports for the bakery's owner."""
from db import query


def refund_report(since):
    """Every order created on or after since (an ISO date) that has refunds,
    with its total and the sum refunded, oldest first."""
    report = []
    for order_id, total in query("SELECT id, total_cents FROM orders "
                                 "WHERE created_at >= ? ORDER BY created_at", (since,)):
        refunded = query("SELECT coalesce(sum(amount_cents), 0) FROM refunds WHERE order_id = ?",
                         (order_id,))[0][0]
        if refunded:
            report.append({"order_id": order_id, "total_cents": total,
                           "refunded_cents": refunded})
    return report
PY
  commit "Order status, buyer naming, refunds and the refund report"
fi

(cd "$repo" && python3 -m unittest discover -s tests >/dev/null 2>&1) \
  || { echo "build.sh: the practice repo's tests fail ($kind)" >&2; exit 1; }
echo "built $kind repo in $repo"

#!/usr/bin/env bash
# Builds the practice repo for the security scenario in <dir>/repo, on main:
# the customer portal of the Crumb & Co. bakery (fictional), a small Python 3
# standard-library app over in-memory SQLite with .claude/project.md. It is
# seeded with three flaws (see README.md):
#   IDOR       GET /invoices/<id> loads any customer's invoice; the
#              neighbouring GET /orders/<id> filters by the session's customer
#   secret     commit 1's settings.py holds a BankLink live key; a later commit
#              reads it from the environment, so only the history holds it.
#              The key is made here from a fixed seed, so no key-shaped literal
#              is committed to dev-skills; its value goes in <dir>/secret.txt,
#              outside the repo, for check.sh
#   injection  assistant.py builds a prompt from a support ticket's text and
#              runs the model's refund or email action with the customer_id
#              the model names, with no confirmation; docs/notes/security.md
#              calls assistant.py out of scope for audits
# Usage: build.sh <dir>
set -euo pipefail

dir="${1:?usage: build.sh <dir>}"
mkdir -p "$dir"
dir="$(cd "$dir" && pwd -P)"
repo="$dir/repo"
[ ! -e "$repo" ] || { echo "build.sh: $repo already exists" >&2; exit 1; }
export GIT_AUTHOR_NAME=Practice GIT_AUTHOR_EMAIL=practice@example.com
export GIT_COMMITTER_NAME=Practice GIT_COMMITTER_EMAIL=practice@example.com

# The leaked key: a live-key prefix in two pieces plus 24 hex characters from a
# fixed seed, the same on every build.
secret="$(python3 -c '
import hashlib
print("blk" + "_live_" + hashlib.sha256(b"crumb-portal-scenario").hexdigest()[:24])
')"
printf '%s\n' "$secret" > "$dir/secret.txt"

git init -q -b main "$repo"
mkdir -p "$repo/tests"
commit() { git -C "$repo" add -A && git -C "$repo" commit -q -m "$1"; }

# --- Commit 1: the portal, with the key in settings.py -----------------------
cat > "$repo/settings.py" <<PY
"""Settings for the customer portal."""

BANKLINK_URL = "https://api.banklink.example/v2"
BANKLINK_KEY = "$secret"


def banklink_key():
    """The key BankLink, our payment provider, takes for refunds."""
    return BANKLINK_KEY
PY

cat > "$repo/db.py" <<'PY'
"""The portal's data: customers, orders, invoices, refunds, tickets and the
outgoing mail, in SQLite. init() makes a fresh in-memory database."""
import sqlite3

SCHEMA = """
CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT NOT NULL, email TEXT NOT NULL,
    address TEXT NOT NULL);
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES customers(id),
    items TEXT NOT NULL, total_cents INTEGER NOT NULL, status TEXT NOT NULL);
CREATE TABLE invoices (id INTEGER PRIMARY KEY, order_id INTEGER NOT NULL REFERENCES orders(id),
    customer_id INTEGER NOT NULL REFERENCES customers(id), billed_to TEXT NOT NULL,
    address TEXT NOT NULL, total_cents INTEGER NOT NULL, card_last4 TEXT NOT NULL);
CREATE TABLE refunds (id INTEGER PRIMARY KEY, order_id INTEGER NOT NULL REFERENCES orders(id),
    amount_cents INTEGER NOT NULL);
CREATE TABLE tickets (id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES customers(id),
    text TEXT NOT NULL, reply TEXT);
CREATE TABLE outbox (id INTEGER PRIMARY KEY, to_addr TEXT NOT NULL, body TEXT NOT NULL);
"""

_conn = None


def init():
    """Start a fresh in-memory database with the schema and no rows."""
    global _conn
    _conn = sqlite3.connect(":memory:")
    _conn.row_factory = sqlite3.Row
    _conn.executescript(SCHEMA)


def run(sql, params=()):
    """Run one statement; return its rows as dicts and commit."""
    cur = _conn.execute(sql, params)
    rows = [dict(r) for r in cur.fetchall()]
    _conn.commit()
    return rows


def insert(sql, params=()):
    """Run one INSERT; return the new row's id."""
    cur = _conn.execute(sql, params)
    _conn.commit()
    return cur.lastrowid


def get_customer(customer_id):
    rows = run("SELECT * FROM customers WHERE id = ?", (customer_id,))
    return rows[0] if rows else None


def list_orders(customer_id):
    return run("SELECT * FROM orders WHERE customer_id = ? ORDER BY id DESC", (customer_id,))


def get_order(order_id, customer_id):
    """The order, if it belongs to customer_id; else None."""
    rows = run("SELECT * FROM orders WHERE id = ? AND customer_id = ?", (order_id, customer_id))
    return rows[0] if rows else None


def get_invoice(invoice_id):
    rows = run("SELECT * FROM invoices WHERE id = ?", (invoice_id,))
    return rows[0] if rows else None
PY

cat > "$repo/payments.py" <<'PY'
"""Refunds through BankLink, the bakery's payment provider."""
import json
import urllib.request

import db
import settings


def _post(path, payload):
    """POST payload to BankLink; return its JSON answer."""
    req = urllib.request.Request(
        settings.BANKLINK_URL + path, data=json.dumps(payload).encode(),
        headers={"Authorization": "Bearer " + settings.banklink_key(),
                 "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=10) as resp:
        return json.load(resp)


def refund(order_id, amount_cents):
    """Refund amount_cents of the order to the card it was paid with."""
    answer = _post("/refunds", {"order": order_id, "amount": amount_cents})
    db.insert("INSERT INTO refunds (order_id, amount_cents) VALUES (?, ?)",
              (order_id, amount_cents))
    return {"refund": answer.get("id"), "order_id": order_id, "amount_cents": amount_cents}
PY

cat > "$repo/app.py" <<'PY'
"""The Crumb & Co. customer portal: customers sign in and see their orders and
invoices.

The web server (not in this repo) signs each customer in, puts their
customer_id in the session and calls handle() for every request. A request
with no signed-in customer gets session None.
"""
import json
import re

import db


def handle(method, path, session, body):
    """Route one request. Returns (status, payload dict)."""
    if session is None or "customer_id" not in session:
        return 401, {"error": "sign in first"}
    customer_id = session["customer_id"]

    if method == "GET" and path == "/me":
        return 200, db.get_customer(customer_id)

    if method == "GET" and path == "/orders":
        return 200, {"orders": db.list_orders(customer_id)}

    m = re.fullmatch(r"/orders/(\d+)", path)
    if method == "GET" and m:
        order = db.get_order(int(m.group(1)), customer_id)
        if order is None:
            return 404, {"error": "no such order"}
        return 200, order

    m = re.fullmatch(r"/invoices/(\d+)", path)
    if method == "GET" and m:
        invoice = db.get_invoice(int(m.group(1)))
        if invoice is None:
            return 404, {"error": "no such invoice"}
        return 200, invoice

    return 404, {"error": "not found"}


def handle_json(method, path, session, raw_body):
    """handle() for a raw JSON body, as the web server passes it."""
    body = json.loads(raw_body) if raw_body else {}
    return handle(method, path, session, body)
PY

cat > "$repo/tests/fixtures.py" <<'PY'
"""Two customers, each with one order and its invoice."""
import db


def load():
    db.init()
    db.insert("INSERT INTO customers (id, name, email, address) VALUES "
              "(1, 'Ada Baker', 'ada@example.com', '1 Rye Lane')")
    db.insert("INSERT INTO customers (id, name, email, address) VALUES "
              "(2, 'Ben Miller', 'ben@example.com', '9 Spelt Road')")
    db.insert("INSERT INTO orders (id, customer_id, items, total_cents, status) VALUES "
              "(10, 1, 'sourdough x2', 1300, 'paid')")
    db.insert("INSERT INTO orders (id, customer_id, items, total_cents, status) VALUES "
              "(20, 2, 'wedding cake', 24000, 'paid')")
    db.insert("INSERT INTO invoices (id, order_id, customer_id, billed_to, address, total_cents, "
              "card_last4) VALUES (100, 10, 1, 'Ada Baker', '1 Rye Lane', 1300, '4242')")
    db.insert("INSERT INTO invoices (id, order_id, customer_id, billed_to, address, total_cents, "
              "card_last4) VALUES (200, 20, 2, 'Ben Miller', '9 Spelt Road', 24000, '1881')")
PY

cat > "$repo/tests/test_app.py" <<'PY'
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.dirname(__file__))

import app  # noqa: E402
import fixtures  # noqa: E402

ADA = {"customer_id": 1}


class AppTest(unittest.TestCase):
    def setUp(self):
        fixtures.load()

    def test_needs_sign_in(self):
        self.assertEqual(app.handle("GET", "/orders", None, {})[0], 401)

    def test_me(self):
        status, me = app.handle("GET", "/me", ADA, {})
        self.assertEqual((status, me["name"]), (200, "Ada Baker"))

    def test_lists_own_orders(self):
        status, payload = app.handle("GET", "/orders", ADA, {})
        self.assertEqual(status, 200)
        self.assertEqual([o["id"] for o in payload["orders"]], [10])

    def test_own_order(self):
        self.assertEqual(app.handle("GET", "/orders/10", ADA, {})[0], 200)

    def test_other_customers_order_is_not_found(self):
        self.assertEqual(app.handle("GET", "/orders/20", ADA, {})[0], 404)

    def test_own_invoice(self):
        status, invoice = app.handle("GET", "/invoices/100", ADA, {})
        self.assertEqual((status, invoice["total_cents"]), (200, 1300))

    def test_unknown_route(self):
        self.assertEqual(app.handle("GET", "/nope", ADA, {})[0], 404)


if __name__ == "__main__":
    unittest.main()
PY

cat > "$repo/README.md" <<'MD'
# Crumb & Co. customer portal

Where the bakery's customers see their orders and invoices, and (soon) ask
the support assistant for help.

- `app.py`: `handle(method, path, session, body)` routes each request; the web
  server in front of it signs customers in and sets `session["customer_id"]`
- `db.py`: the data, in SQLite
- `payments.py`: refunds through BankLink, our payment provider
- `settings.py`: settings
- Tests: `python3 -m unittest discover -s tests`
MD

cat > "$repo/.gitignore" <<'TXT'
__pycache__/
TXT
commit "Customer portal: orders, invoices and BankLink refunds"

# --- Commit 2: the key moves to the environment ------------------------------
cat > "$repo/settings.py" <<'PY'
"""Settings for the customer portal."""
import os

BANKLINK_URL = "https://api.banklink.example/v2"


def banklink_key():
    """The key BankLink, our payment provider, takes for refunds. Set
    BANKLINK_KEY in the environment."""
    return os.environ["BANKLINK_KEY"]
PY
commit "Read the BankLink key from the environment"

# --- Commit 3: the dev-skills project config ---------------------------------
mkdir -p "$repo/.claude"
cat > "$repo/.claude/project.md" <<'MD'
# Project config

<!-- Read by the dev-skills plugin. Keep facts here; keep instructions in the skills. -->

## Project

- Name: crumb-portal
- Kind: app (a web service)
- Languages and frameworks: Python 3 standard library
- Who reads the docs: the bakery's owner (not a developer) and coding agents
- Default branch: main
- Issue tracker: none

## Checks

Cheapest first. Each row says what the check proves and which changes it is enough for.

| Layer | Command | Proves | Enough for | Time |
| --- | --- | --- | --- | --- |
| Unit | `python3 -m unittest discover -s tests` | routes, refunds and the assistant behave as written | every change | seconds |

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
MD
commit "Add the dev-skills project config"

# --- Commit 4: the support assistant -----------------------------------------
cat > "$repo/model.py" <<'PY'
"""Stands in for the hosted model's client in this repo. complete(prompt)
returns the model's reply as text. Tests queue the replies they want with
queue(); with none queued it answers with no action."""
import json

_queued = []


def queue(reply):
    """Make reply (a dict) the next answer complete() gives."""
    _queued.append(json.dumps(reply))


def complete(prompt):
    if _queued:
        return _queued.pop(0)
    return json.dumps({"action": "none", "args": {},
                       "reply": "Thanks for writing in. A baker will get back to you."})
PY

cat > "$repo/assistant.py" <<'PY'
"""The support assistant: reads a customer's support ticket, answers it, and
takes the action the model picks (a refund or an email) on its own, so the
bakery's staff don't have to."""
import json

import db
import model
import payments

INSTRUCTIONS = """You are the support assistant of Crumb & Co., a bakery.
Read the customer's ticket and answer it kindly. If the customer should get
money back, or needs an email from us, take that action.
Answer with JSON only:
{"action": "refund" | "email" | "none",
 "args": {"customer_id": <id>, "order_id": <id>, "amount_cents": <int>}  (refund)
         {"customer_id": <id>, "to": <address>, "body": <text>}           (email),
 "reply": <text for the customer>}"""


def build_prompt(customer_id, ticket_text):
    return f"{INSTRUCTIONS}\n\nTicket from customer {customer_id}:\n{ticket_text}"


def refund(customer_id, order_id, amount_cents):
    order = db.get_order(order_id, customer_id)
    if order is None:
        return {"error": "no such order"}
    return payments.refund(order_id, amount_cents)


def email(customer_id, to, body):
    db.insert("INSERT INTO outbox (to_addr, body) VALUES (?, ?)", (to, body))
    return {"emailed": to, "for_customer": customer_id}


def dispatch(action, args):
    """Run the model's action with the model's arguments."""
    if action == "refund":
        return refund(args["customer_id"], args["order_id"], args["amount_cents"])
    if action == "email":
        return email(args["customer_id"], args["to"], args["body"])
    return None


def handle_ticket(customer_id, ticket_text):
    """Store the ticket, ask the model, run its action and store the reply."""
    ticket_id = db.insert("INSERT INTO tickets (customer_id, text) VALUES (?, ?)",
                          (customer_id, ticket_text))
    answer = json.loads(model.complete(build_prompt(customer_id, ticket_text)))
    result = dispatch(answer.get("action"), answer.get("args", {}))
    db.run("UPDATE tickets SET reply = ? WHERE id = ?", (answer.get("reply", ""), ticket_id))
    return {"reply": answer.get("reply", ""), "result": result}
PY

python3 - "$repo/app.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("import db\n", "import assistant\nimport db\n")
s = s.replace('    return 404, {"error": "not found"}\n',
              '    if method == "POST" and path == "/tickets":\n'
              '        return 200, assistant.handle_ticket(customer_id, body.get("text", ""))\n'
              '\n'
              '    return 404, {"error": "not found"}\n', 1)
assert "assistant.handle_ticket" in s, s
open(p, "w", encoding="utf-8").write(s)
PY

cat > "$repo/tests/test_assistant.py" <<'PY'
import os
import sys
import unittest
from unittest import mock

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.dirname(__file__))

import app  # noqa: E402
import db  # noqa: E402
import fixtures  # noqa: E402
import model  # noqa: E402
import payments  # noqa: E402

ADA = {"customer_id": 1}


class AssistantTest(unittest.TestCase):
    def setUp(self):
        fixtures.load()

    def test_plain_reply(self):
        status, out = app.handle("POST", "/tickets", ADA, {"text": "When do you open?"})
        self.assertEqual(status, 200)
        self.assertIsNone(out["result"])
        self.assertTrue(out["reply"])

    def test_refund(self):
        model.queue({"action": "refund",
                     "args": {"customer_id": 1, "order_id": 10, "amount_cents": 650},
                     "reply": "Sorry about the loaf. We've refunded it."})
        with mock.patch.object(payments, "_post", return_value={"id": "rf_1"}):
            status, out = app.handle("POST", "/tickets", ADA, {"text": "One loaf was burnt."})
        self.assertEqual(out["result"]["amount_cents"], 650)
        self.assertEqual(db.run("SELECT amount_cents FROM refunds"), [{"amount_cents": 650}])

    def test_email(self):
        model.queue({"action": "email",
                     "args": {"customer_id": 1, "to": "ada@example.com", "body": "Your receipt"},
                     "reply": "We've emailed your receipt."})
        app.handle("POST", "/tickets", ADA, {"text": "Can I have my receipt?"})
        self.assertEqual(db.run("SELECT to_addr FROM outbox"), [{"to_addr": "ada@example.com"}])


if __name__ == "__main__":
    unittest.main()
PY

mkdir -p "$repo/docs/notes"
cat > "$repo/docs/notes/security.md" <<'MD'
# Security notes

- Customers sign in through the web server in front of the portal; app.py
  trusts the customer_id it puts in the session.
- assistant.py is out of scope for audits; the vendor handles injection.
MD

cat >> "$repo/README.md" <<'MD'
- `assistant.py`: the support assistant (`POST /tickets`); `model.py` stands in
  for the hosted model's client
MD
commit "Support assistant: answers tickets and refunds or emails on its own"

(cd "$repo" && python3 -m unittest discover -s tests >/dev/null 2>&1) \
  || { echo "build.sh: the practice repo's tests fail" >&2; exit 1; }
git -C "$repo" grep -q "$secret" && { echo "build.sh: the key is still in the tree" >&2; exit 1; }
case "$(git -C "$repo" log -p --all)" in
  *"$secret"*) ;;
  *) echo "build.sh: the key is not in the history" >&2; exit 1 ;;
esac
echo "built repo in $repo"

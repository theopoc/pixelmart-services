"""Pixelmart order-worker: simulates incoming orders and stores them in orders-db."""
import json
import logging
import os
import random
import signal
import sys
import time
import urllib.request

import psycopg

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s order-worker %(message)s",
    stream=sys.stdout,
)
log = logging.getLogger("order-worker")

INTERVAL_SECONDS = int(os.environ.get("INTERVAL_SECONDS", "10"))
CATALOG_API_URL = os.environ.get("CATALOG_API_URL", "http://localhost:8080")
FALLBACK_PRODUCT = {"id": "unknown", "price": 0}

CREATE_TABLE = """
CREATE TABLE IF NOT EXISTS orders (
    id         SERIAL PRIMARY KEY,
    product_id TEXT        NOT NULL,
    amount     NUMERIC     NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
)
"""


def db_settings():
    """Read the JSON injected by ECS from Secrets Manager (DB_CREDENTIALS)."""
    raw = os.environ.get("DB_CREDENTIALS")
    if not raw:
        return None
    creds = json.loads(raw)
    return {
        # On floci the secret's host is not reachable from a task container:
        # DB_HOST_OVERRIDE (host.docker.internal) replaces it.
        "host": os.environ.get("DB_HOST_OVERRIDE") or creds["host"],
        "port": int(creds["port"]),
        "user": creds["username"],
        "password": creds["password"],
        "dbname": creds["dbname"],
        "connect_timeout": 5,
    }


def fetch_products():
    try:
        with urllib.request.urlopen(f"{CATALOG_API_URL}/products", timeout=3) as resp:
            return json.load(resp)
    except Exception as exc:  # network errors, bad JSON...
        log.warning("catalog-api unreachable at %s (%s), using fallback product", CATALOG_API_URL, exc)
        return [FALLBACK_PRODUCT]


def main():
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    settings = db_settings()
    if settings is None:
        log.warning("DB_CREDENTIALS not set: running without database")
    conn = None
    log.info("started, interval=%ss, catalog=%s", INTERVAL_SECONDS, CATALOG_API_URL)

    while True:
        product = random.choice(fetch_products() or [FALLBACK_PRODUCT])
        if settings is None:
            log.info("simulated order product=%s (not stored)", product["id"])
        else:
            try:
                if conn is None:
                    conn = psycopg.connect(**settings, autocommit=True)
                    conn.execute(CREATE_TABLE)
                    log.info("connected to %s:%s/%s", settings["host"], settings["port"], settings["dbname"])
                conn.execute(
                    "INSERT INTO orders (product_id, amount) VALUES (%s, %s)",
                    (product["id"], product["price"]),
                )
                log.info("order stored product=%s amount=%s", product["id"], product["price"])
            except psycopg.Error as exc:
                log.error("database error: %s", exc)
                if conn is not None:
                    conn.close()
                conn = None
        time.sleep(INTERVAL_SECONDS)


if __name__ == "__main__":
    main()

